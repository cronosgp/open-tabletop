class_name ModelImportBrowser
extends RefCounted
## Three-column visual Miniature Library & consolidated Setup & Advanced browser for ModelImportPanel.

const ImplementedCatalogScript = preload("res://scripts/implemented_army_catalog.gd")
const Assets = preload("res://scripts/local_models.gd")
const ModelDownloadScript = preload("res://scripts/model_download.gd")
const Matcher = preload("res://scripts/forceorg_matcher.gd")
const ModelImportTooltips = preload("res://scripts/ui/model_import_tooltips.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")


static func load_buildable_units() -> Array[Dictionary]:
	var catalog_node = ImplementedCatalogScript.new()
	catalog_node.select_edition("11e")
	var raw_units: Array = catalog_node.catalog.get("units", [])
	var items: Array[Dictionary] = []
	for raw_val: Variant in raw_units:
		if not raw_val is Dictionary:
			continue
		var unit: Dictionary = raw_val
		var def_id := str(unit.get("id", "")).strip_edges()
		var unit_name := str(unit.get("name", def_id)).strip_edges()
		var faction := str(unit.get("faction", "Datasheet")).strip_edges()
		if def_id.is_empty():
			continue
		items.append({
			"id": def_id,
			"name": unit_name,
			"faction": faction if not faction.is_empty() else "Datasheet",
			"role": str(unit.get("role", "")).strip_edges(),
			"label": "%s · %s" % [faction if not faction.is_empty() else "Datasheet", unit_name],
		})
	catalog_node.free()
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var fa := str(a.get("faction", ""))
		var fb := str(b.get("faction", ""))
		if fa != fb:
			return fa < fb
		return str(a.get("name", "")) < str(b.get("name", ""))
	)
	return items


static func build(panel, buildable_units: Array[Dictionary] = []) -> void:
	var original: Array = panel.get_children()
	var resolved_units := buildable_units if not buildable_units.is_empty() else load_buildable_units()
	var ui: Dictionary = {
		"buildable_units": resolved_units,
		"unit_scope": "all",
		"syncing_selection": false,
		"model_catalog_indices": [],
		"unit_definitions": [],
	}
	panel.browser_ui = ui

	# Hidden host retains panel.inventory (OptionButton) alive for internal/test API compatibility
	# while replacing the visual picker with the clean 3-column browser.
	var legacy_host := Control.new()
	legacy_host.name = "LegacyInventoryHost"
	legacy_host.visible = false
	panel.add_child(legacy_host)

	var tabs := TabContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.custom_minimum_size.x = 0
	panel.add_child(tabs)
	ui["tabs"] = tabs

	var library_page := VBoxContainer.new()
	library_page.name = "Miniature Library"
	library_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	library_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	library_page.custom_minimum_size.x = 0
	library_page.add_theme_constant_override("separation", UiTokens.SPACE_SM)
	tabs.add_child(library_page)

	var setup_scroll := ScrollContainer.new()
	setup_scroll.name = "Setup & Advanced"
	setup_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	setup_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_scroll.custom_minimum_size = Vector2(0, 380)
	setup_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(setup_scroll)

	var setup_page := VBoxContainer.new()
	setup_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	setup_page.custom_minimum_size.x = 0
	setup_page.add_theme_constant_override("separation", UiTokens.SPACE_SM)
	setup_scroll.add_child(setup_page)
	ui["setup_page"] = setup_page

	# --- Top visual rules & setup shortcut bar ---
	var top_bar := HFlowContainer.new()
	top_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.custom_minimum_size.x = 0
	top_bar.add_theme_constant_override("h_separation", UiTokens.SPACE_MD)
	top_bar.add_theme_constant_override("v_separation", UiTokens.SPACE_XS)
	library_page.add_child(top_bar)

	var matching_box := HBoxContainer.new()
	matching_box.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	top_bar.add_child(matching_box)

	var matching_label := Label.new()
	matching_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ModelImportTooltips.apply_control_copy(
		matching_label,
		"UI_MODEL_MATCHING_LABEL",
		"Squad matching",
		"UI_MODEL_MATCHING_TIP",
		ModelImportTooltips.matching_mode_tooltip()
	)
	matching_box.add_child(matching_label)
	ui["matching_label"] = matching_label

	var matching_picker := OptionButton.new()
	matching_picker.fit_to_longest_item = false
	matching_picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	matching_picker.custom_minimum_size = Vector2(265, 0)
	matching_picker.tooltip_text = ModelImportTooltips.matching_mode_tooltip()
	for opt: Dictionary in ModelImportTooltips.matching_mode_options():
		matching_picker.add_item(str(opt.get("label", "")))
		matching_picker.set_item_metadata(matching_picker.item_count - 1, str(opt.get("id", "cohesive_squad")))
	matching_picker.item_selected.connect(func(idx: int):
		var mode := str(matching_picker.get_item_metadata(idx))
		if panel.has_method("set_visual_preferences"):
			panel.set_visual_preferences(mode, panel.show_role_base_rims())
	)
	matching_box.add_child(matching_picker)
	ui["matching_mode_picker"] = matching_picker

	var role_rims_toggle := CheckBox.new()
	ModelImportTooltips.apply_control_copy(
		role_rims_toggle,
		"UI_MODEL_BASE_RIMS",
		"Role base rims",
		"UI_MODEL_BASE_RIMS_TIP",
		ModelImportTooltips.base_rims_tooltip()
	)
	role_rims_toggle.toggled.connect(func(pressed: bool):
		if panel.has_method("set_visual_preferences"):
			panel.set_visual_preferences(panel.visual_matching_mode(), pressed)
	)
	top_bar.add_child(role_rims_toggle)
	ui["role_rims_toggle"] = role_rims_toggle

	var open_setup_btn := Button.new()
	ModelImportTooltips.apply_control_copy(
		open_setup_btn,
		"UI_MODEL_CONFIGURE_BTN",
		"Setup & Catalog…",
		"UI_MODEL_CONFIGURE_TIP",
		"Choose your local ForceOrg/TTS save file, model download folder, or mesh scale adjustments."
	)
	WorkspaceTheme.decorate_button(open_setup_btn, "folder")
	open_setup_btn.pressed.connect(func(): tabs.current_tab = 1)
	top_bar.add_child(open_setup_btn)
	ui["open_setup_btn"] = open_setup_btn

	panel.retry_unavailable_variants_button = Button.new()
	panel.retry_unavailable_variants_button.pressed.connect(panel._allow_retry_unavailable_variants)
	panel.retry_unavailable_variants_button.tooltip_text = "Clear cached skip markers and try downloading previously unavailable unit models again."
	top_bar.add_child(panel.retry_unavailable_variants_button)
	panel._update_unavailable_variants_button()

	# --- 3-Column Browser ---
	var columns := HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.custom_minimum_size.x = 0
	columns.add_theme_constant_override("separation", UiTokens.SPACE_MD)
	library_page.add_child(columns)

	# Column 1: CHOOSE BUILDABLE UNIT
	var col_units := VBoxContainer.new()
	col_units.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_units.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_units.size_flags_stretch_ratio = 0.95
	col_units.custom_minimum_size = Vector2(180, 0)
	col_units.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	columns.add_child(col_units)

	var col_units_title := Label.new()
	ModelImportTooltips.apply_control_copy(
		col_units_title,
		"UI_MODEL_COL_UNIT",
		"1. CHOOSE BUILDABLE UNIT",
		"UI_MODEL_COL_UNIT_TIP",
		"Only units you can currently field in the 11th edition catalog are listed here. Unbuildable legacy profiles are hidden."
	)
	col_units_title.custom_minimum_size.x = 0
	col_units_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_units_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col_units.add_child(col_units_title)
	ui["col_units_title"] = col_units_title

	var scope_row := HBoxContainer.new()
	scope_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scope_row.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	col_units.add_child(scope_row)

	var scope_group := ButtonGroup.new()
	var scope_my := Button.new()
	scope_my.toggle_mode = true
	scope_my.button_group = scope_group
	scope_my.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scope_my.clip_text = true
	ModelImportTooltips.apply_control_copy(
		scope_my,
		"UI_MODEL_SCOPE_MY_ARMIES",
		"My Armies",
		"UI_MODEL_SCOPE_MY_ARMIES_TIP",
		"Show only units currently in your saved or active army rosters."
	)
	scope_row.add_child(scope_my)
	ui["scope_my_armies"] = scope_my

	var scope_all := Button.new()
	scope_all.toggle_mode = true
	scope_all.button_group = scope_group
	scope_all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scope_all.clip_text = true
	ModelImportTooltips.apply_control_copy(
		scope_all,
		"UI_MODEL_SCOPE_ALL",
		"All Buildable",
		"UI_MODEL_SCOPE_ALL_TIP",
		"Show every buildable unit in the current 11th edition army catalog."
	)
	scope_row.add_child(scope_all)
	ui["scope_all_buildable"] = scope_all

	var unit_faction_filter := OptionButton.new()
	unit_faction_filter.fit_to_longest_item = false
	unit_faction_filter.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	unit_faction_filter.custom_minimum_size.x = 0
	unit_faction_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unit_faction_filter.tooltip_text = "Filter buildable units by faction."
	col_units.add_child(unit_faction_filter)
	ui["unit_faction_filter"] = unit_faction_filter

	var unit_search := LineEdit.new()
	unit_search.custom_minimum_size.x = 0
	unit_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unit_search.placeholder_text = UiText.t("UI_MODEL_UNIT_SEARCH_PH", "Search buildable unit…")
	unit_search.tooltip_text = "Type a unit or faction name to narrow the unit list."
	col_units.add_child(unit_search)
	ui["unit_search"] = unit_search

	var follow_active_btn := Button.new()
	ModelImportTooltips.apply_control_copy(
		follow_active_btn,
		"UI_MODEL_FOLLOW_ACTIVE",
		"Follow active Army/Match unit",
		"UI_MODEL_FOLLOW_ACTIVE_TIP",
		"Target whichever unit is currently selected in the Army Workshop or on the battlefield."
	)
	follow_active_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	follow_active_btn.clip_text = true
	col_units.add_child(follow_active_btn)
	ui["follow_active_btn"] = follow_active_btn

	var unit_list := ItemList.new()
	unit_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unit_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	unit_list.custom_minimum_size = Vector2(180, 220)
	unit_list.allow_reselect = true
	unit_list.tooltip_text = "Select a unit type to preview or link a default 3D miniature to it."
	col_units.add_child(unit_list)
	ui["unit_list"] = unit_list

	var unit_empty_hint := Label.new()
	unit_empty_hint.visible = false
	unit_empty_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	unit_empty_hint.custom_minimum_size.x = 0
	unit_empty_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ModelImportTooltips.apply_control_copy(
		unit_empty_hint,
		"UI_MODEL_MY_ARMIES_EMPTY",
		"No units in saved armies yet. Switch to All Buildable to browse every 11e unit.",
		"",
		""
	)
	col_units.add_child(unit_empty_hint)
	ui["unit_empty_hint"] = unit_empty_hint

	# Column 2: CHOOSE 3D MINIATURE
	var col_models := VBoxContainer.new()
	col_models.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_models.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_models.size_flags_stretch_ratio = 1.25
	col_models.custom_minimum_size = Vector2(200, 0)
	col_models.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	columns.add_child(col_models)

	var col_models_title := Label.new()
	ModelImportTooltips.apply_control_copy(
		col_models_title,
		"UI_MODEL_COL_MINIATURE",
		"2. CHOOSE 3D MINIATURE",
		"UI_MODEL_COL_MINIATURE_TIP",
		"Clean catalog entries with raw TTS bases, utility objects, and loose sub-parts hidden by default."
	)
	col_models_title.custom_minimum_size.x = 0
	col_models_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_models_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col_models.add_child(col_models_title)
	ui["col_models_title"] = col_models_title

	var collection_filter := OptionButton.new()
	collection_filter.fit_to_longest_item = false
	collection_filter.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	collection_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collection_filter.tooltip_text = UiText.t("UI_MODEL_COLLECTION_FILTER_TIP", "Filter miniatures by their ForceOrg faction tile, TTS bag collection, or paint family.")
	collection_filter.add_item(UiText.t("UI_MODEL_ALL_COLLECTIONS", "All Collections"))
	collection_filter.set_item_metadata(0, "")
	col_models.add_child(collection_filter)
	ui["collection_filter"] = collection_filter

	var filter_row := HFlowContainer.new()
	filter_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_row.custom_minimum_size.x = 0
	filter_row.add_theme_constant_override("h_separation", UiTokens.SPACE_SM)
	filter_row.add_theme_constant_override("v_separation", 2)
	col_models.add_child(filter_row)

	var filter_matching_unit := CheckBox.new()
	ModelImportTooltips.apply_control_copy(
		filter_matching_unit,
		"UI_MODEL_FILTER_MATCHING",
		"Matching selected unit",
		"UI_MODEL_FILTER_MATCHING_TIP",
		"Show only miniatures whose name, datasheet tags, or weapons match the selected unit type."
	)
	filter_row.add_child(filter_matching_unit)
	ui["filter_matching_unit"] = filter_matching_unit

	var filter_ready_only := CheckBox.new()
	ModelImportTooltips.apply_control_copy(
		filter_ready_only,
		"UI_MODEL_FILTER_READY",
		"Ready locally",
		"UI_MODEL_FILTER_READY_TIP",
		"Show only miniatures whose 3D mesh files are already cached or downloaded on this computer."
	)
	filter_row.add_child(filter_ready_only)
	ui["filter_ready_only"] = filter_ready_only

	var filter_hide_bundles := CheckBox.new()
	filter_hide_bundles.button_pressed = false
	ModelImportTooltips.apply_control_copy(
		filter_hide_bundles,
		"UI_MODEL_FILTER_HIDE_BUNDLES",
		"Hide unconvertible bundles",
		"UI_MODEL_FILTER_HIDE_BUNDLES_TIP",
		"Hide Unity AssetBundle entries until the ForceOrg bundle converter is installed."
	)
	filter_row.add_child(filter_hide_bundles)
	ui["filter_hide_bundles"] = filter_hide_bundles

	var filter_show_raw := CheckBox.new()
	filter_show_raw.button_pressed = false
	ModelImportTooltips.apply_control_copy(
		filter_show_raw,
		"UI_MODEL_FILTER_SHOW_RAW",
		"Show bases & parts",
		"UI_MODEL_FILTER_SHOW_RAW_TIP",
		"Include raw base geometry (32mm, 40mm), loose child components, and generic TTS helper objects."
	)
	filter_row.add_child(filter_show_raw)
	ui["filter_show_raw"] = filter_show_raw

	var converter_banner := HBoxContainer.new()
	converter_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	converter_banner.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	converter_banner.visible = false
	col_models.add_child(converter_banner)
	ui["converter_banner"] = converter_banner

	var converter_banner_label := Label.new()
	converter_banner_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	converter_banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	converter_banner_label.add_theme_font_size_override("font_size", 12)
	converter_banner_label.text = UiText.t("UI_MODEL_CONVERTER_BANNER", "Unity bundle models require optional UnityPy converter.")
	converter_banner.add_child(converter_banner_label)
	ui["converter_banner_label"] = converter_banner_label

	var converter_install_btn := Button.new()
	converter_install_btn.text = UiText.t("UI_MODEL_INSTALL_CONVERTER_BTN", "Install Converter")
	converter_install_btn.tooltip_text = UiText.t("UI_MODEL_INSTALL_CONVERTER_TIP", "Create an isolated Python venv with UnityPy==1.25.4 in user://forceorg-converter so Unity AssetBundle models can be converted.")
	converter_install_btn.pressed.connect(func():
		if panel.has_method("start_bundle_converter_install"):
			panel.start_bundle_converter_install()
	)
	converter_banner.add_child(converter_install_btn)
	ui["converter_install_btn"] = converter_install_btn

	var converter_cancel_btn := Button.new()
	converter_cancel_btn.text = UiText.t("UI_COMMON_CANCEL", "Cancel")
	converter_cancel_btn.visible = false
	converter_cancel_btn.pressed.connect(func():
		if panel.has_method("cancel_bundle_converter_install"):
			panel.cancel_bundle_converter_install()
	)
	converter_banner.add_child(converter_cancel_btn)
	ui["converter_cancel_btn"] = converter_cancel_btn

	var model_list := ItemList.new()
	model_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	model_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	model_list.custom_minimum_size = Vector2(200, 220)
	model_list.fixed_icon_size = Vector2i(36, 36)
	model_list.allow_reselect = true
	model_list.tooltip_text = "Click a miniature to inspect its paint family and preview it. [Ready] = cached locally; [Online] = download required."
	col_models.add_child(model_list)
	ui["model_list"] = model_list

	var model_status_label := Label.new()
	model_status_label.custom_minimum_size.x = 0
	model_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	model_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col_models.add_child(model_status_label)
	ui["model_status_label"] = model_status_label

	# Column 3: PREVIEW & LINK
	var col_preview := VBoxContainer.new()
	col_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_preview.size_flags_stretch_ratio = 1.15
	col_preview.custom_minimum_size = Vector2(240, 0)
	col_preview.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	columns.add_child(col_preview)

	var col_preview_title := Label.new()
	ModelImportTooltips.apply_control_copy(
		col_preview_title,
		"UI_MODEL_COL_PREVIEW",
		"3. PREVIEW & LINK",
		"UI_MODEL_COL_PREVIEW_TIP",
		"Preview the 3D miniature on its rules base and link it as your default look for the selected unit type."
	)
	col_preview_title.custom_minimum_size.x = 0
	col_preview_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_preview_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col_preview.add_child(col_preview_title)
	ui["col_preview_title"] = col_preview_title

	var preview_scroll := ScrollContainer.new()
	preview_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col_preview.add_child(preview_scroll)

	var preview_body := VBoxContainer.new()
	preview_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_body.custom_minimum_size.x = 0
	preview_body.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	preview_scroll.add_child(preview_body)

	var preview_cached_btn := Button.new()
	panel.cached_preview_button = preview_cached_btn
	preview_cached_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_cached_btn.clip_text = true
	ModelImportTooltips.apply_control_copy(
		preview_cached_btn,
		"UI_MODEL_PREVIEW_CACHE_BTN",
		"Preview local cache",
		"UI_MODEL_PREVIEW_CACHE_TIP",
		"Search your local download/cache folder for this model's files and render a 3D preview without downloading."
	)
	preview_cached_btn.pressed.connect(panel.find_cached_files)

	# --- Route original controls cleanly into columns or Setup & Advanced ---
	var setup_sections := _build_setup_sections(setup_page)
	var destination := "source"
	var remove_button: Button = null
	var scan_button: Button = null
	var save_dl_button: Button = null
	var find_cache_btn: Button = null
	var save_cache_btn: Button = null
	var load_preview_btn: Button = null
	var prepare_glb_btn: Button = null

	for control_var: Variant in original:
		if not control_var is Control:
			continue
		var control: Control = control_var
		if control == panel.inventory:
			control.reparent(legacy_host)
			continue
		if control == panel.inventory_filter:
			control.custom_minimum_size.x = 0
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			control.tooltip_text = UiText.t("UI_MODEL_MINIATURE_SEARCH_TIP", "Search by model name, unit datasheet, weapon, or chapter.")
			control.reparent(col_models)
			col_models.move_child(control, 1)
			continue
		if control == panel.inventory_status:
			control.visible = false
			control.reparent(legacy_host)
			continue
		if control == panel.selected_description:
			control.custom_minimum_size.x = 0
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			control.max_lines_visible = 4
			control.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			control.reparent(preview_body)
			continue
		if control is SubViewportContainer:
			control.custom_minimum_size = Vector2(210, 155)
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			control.reparent(preview_body)
			continue
		if control in [panel.preview_views, panel.preview_fit_status, panel.target, panel.target_picker]:
			if control == panel.target_picker:
				control.fit_to_longest_item = false
				control.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				control.custom_minimum_size.x = 0
			elif control is Label:
				(control as Label).custom_minimum_size.x = 0
				(control as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			control.reparent(preview_body)
			continue
		if control in [panel.download_button, panel.download_cancel, panel.apply_button, panel.linked_unit_button]:
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if control is Button:
				(control as Button).clip_text = true
			control.reparent(preview_body)
			continue
		if control is Button and (control as Button).text.begins_with("Use built-in model"):
			remove_button = control as Button
			remove_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			remove_button.clip_text = true
			remove_button.reparent(preview_body)
			continue
		if control in [panel.notice, panel.download_status, panel.lookup_status]:
			control.custom_minimum_size.x = 0
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			(control as Label).max_lines_visible = 4
			(control as Label).text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			control.reparent(legacy_host) # Moved to tech_details_box below
			continue

		# Track setup section boundaries cleanly
		if control is Label:
			var ltxt := (control as Label).text
			if ltxt.begins_with("FORCEORG / TTS MODELS"):
				control.tooltip_text = ltxt
				ltxt = UiText.t("UI_MODEL_SETUP_SOURCE_INTRO", "Configure your local ForceOrg or TTS save once. Only needed when adding or updating your catalog.")
				(control as Label).text = ltxt
			elif ltxt == "Local OBJ mesh":
				destination = "files"
			elif ltxt.begins_with("Extra visual scale"):
				destination = "fit"
			(control as Label).custom_minimum_size.x = 0
			(control as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		elif control is LineEdit:
			control.custom_minimum_size.x = 0
		elif control is Button:
			var btxt := (control as Button).text
			(control as Button).clip_text = true
			if btxt == "Scan local save":
				scan_button = control as Button
			elif btxt == "Save download folder":
				save_dl_button = control as Button
			elif btxt == "Find selected object's local files":
				find_cache_btn = control as Button
			elif btxt == "Save cache folder setting":
				save_cache_btn = control as Button
			elif btxt == "Load model preview":
				load_preview_btn = control as Button
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var section_box: VBoxContainer = setup_sections.get(destination, setup_sections["source"])
		control.reparent(section_box)

	# Extract Prepare local GLB from preview_views into Setup -> Local Mesh Files
	if panel.preview_views != null:
		for pv_child: Node in panel.preview_views.get_children():
			if pv_child is Button and pv_child.text == "Prepare local GLB":
				prepare_glb_btn = pv_child as Button
				prepare_glb_btn.clip_text = true
				prepare_glb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				prepare_glb_btn.reparent(setup_sections["files"])

	var conv_row := HBoxContainer.new()
	conv_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conv_row.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	setup_sections["source"].add_child(conv_row)

	var setup_conv_label := Label.new()
	setup_conv_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	setup_conv_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	conv_row.add_child(setup_conv_label)
	ui["setup_converter_label"] = setup_conv_label

	var setup_conv_btn := Button.new()
	setup_conv_btn.text = UiText.t("UI_MODEL_INSTALL_CONVERTER_BTN", "Install Converter")
	setup_conv_btn.pressed.connect(func():
		if panel.has_method("start_bundle_converter_install"):
			panel.start_bundle_converter_install()
	)
	conv_row.add_child(setup_conv_btn)
	ui["setup_converter_btn"] = setup_conv_btn

	# Organize Column 3 body order cleanly with paired action buttons
	var preview_actions_row := HBoxContainer.new()
	preview_actions_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_actions_row.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	preview_body.add_child(preview_actions_row)
	preview_actions_row.add_child(preview_cached_btn)
	if panel.download_button != null:
		panel.download_button.reparent(preview_actions_row)

	var link_actions_row := HBoxContainer.new()
	link_actions_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	link_actions_row.add_theme_constant_override("separation", UiTokens.SPACE_XS)
	preview_body.add_child(link_actions_row)
	if panel.apply_button != null:
		panel.apply_button.reparent(link_actions_row)
	if remove_button != null:
		remove_button.reparent(link_actions_row)

	_reorder_preview_column(panel, preview_body, preview_actions_row, link_actions_row)

	# Collapsible Technical Details in Column 3 (collapsed by default)
	var tech_toggle := CheckBox.new()
	ModelImportTooltips.apply_control_copy(
		tech_toggle,
		"UI_MODEL_TECH_DETAILS",
		"Technical details",
		"UI_MODEL_TECH_DETAILS_TIP",
		"Show raw source JSON path, asset references, cache lookup logs, and download progress details."
	)
	tech_toggle.button_pressed = false
	preview_body.add_child(tech_toggle)
	ui["tech_details_toggle"] = tech_toggle

	var tech_box := VBoxContainer.new()
	tech_box.visible = false
	tech_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tech_box.custom_minimum_size.x = 0
	tech_box.add_theme_constant_override("separation", 4)
	preview_body.add_child(tech_box)
	ui["tech_details_box"] = tech_box
	for detail_lbl: Label in [panel.download_status, panel.lookup_status, panel.notice]:
		if detail_lbl != null:
			detail_lbl.reparent(tech_box)
	tech_toggle.toggled.connect(func(pressed: bool): tech_box.visible = pressed)

	# Apply plain-English tooltips to main actions & advanced setup
	if panel.download_button != null:
		ModelImportTooltips.apply_control_copy(
			panel.download_button,
			"UI_MODEL_DOWNLOAD_BTN",
			"Download & Preview",
			"UI_MODEL_DOWNLOAD_TIP",
			"Download this miniature's 3D mesh and textures into your local download folder and preview it."
		)
	if panel.apply_button != null:
		ModelImportTooltips.apply_control_copy(
			panel.apply_button,
			"UI_MODEL_LINK_BTN",
			"Link to Unit Type",
			"UI_MODEL_LINK_TIP",
			"Assign the previewed miniature as your local default visual for the selected unit type. Explicit Army Workshop slot choices take priority."
		)
	if remove_button != null:
		ModelImportTooltips.apply_control_copy(
			remove_button,
			"UI_MODEL_RESET_BUILTIN_BTN",
			"Use Built-in Look",
			"UI_MODEL_RESET_BUILTIN_TIP",
			"Remove your custom default link for this unit type and restore the built-in procedural model."
		)
	if panel.preview_views != null:
		for pv: Node in panel.preview_views.get_children():
			if pv is Button:
				(pv as Button).tooltip_text = "Move the 3D preview camera or reset its framing."
	ModelImportTooltips.apply_advanced_tooltips(panel)
	for btn: Button in [scan_button, save_dl_button, find_cache_btn, save_cache_btn, load_preview_btn, prepare_glb_btn]:
		if btn != null:
			btn.tooltip_text = "Local setup tool: " + btn.text

	# Wire reactive events
	scope_my.pressed.connect(func():
		ui["unit_scope"] = "my_armies"
		refresh_unit_list(panel)
	)
	scope_all.pressed.connect(func():
		ui["unit_scope"] = "all"
		refresh_unit_list(panel)
	)
	unit_faction_filter.item_selected.connect(func(_idx: int): refresh_unit_list(panel))
	unit_search.text_changed.connect(func(_txt: String): refresh_unit_list(panel))
	follow_active_btn.pressed.connect(func():
		if panel.target_picker != null and panel.target_picker.item_count > 0:
			panel.target_picker.select(0)
			panel.target_picker.item_selected.emit(0)
		unit_list.deselect_all()
		if filter_matching_unit.button_pressed:
			refresh_model_list(panel)
	)
	unit_list.item_selected.connect(func(idx: int):
		var defs: Array = ui.get("unit_definitions", [])
		if idx < 0 or idx >= defs.size():
			return
		var chosen_def := str(defs[idx])
		_select_target_picker_definition(panel, chosen_def)
		if filter_matching_unit.button_pressed:
			refresh_model_list(panel)
	)

	filter_matching_unit.toggled.connect(func(_v: bool): refresh_model_list(panel))
	filter_ready_only.toggled.connect(func(_v: bool): refresh_model_list(panel))
	filter_hide_bundles.toggled.connect(func(_v: bool): refresh_model_list(panel))
	filter_show_raw.toggled.connect(func(_v: bool): refresh_model_list(panel))
	collection_filter.item_selected.connect(func(_idx: int): refresh_model_list(panel))

	model_list.item_selected.connect(func(idx: int):
		if bool(ui.get("syncing_selection", false)):
			return
		var indices: Array = ui.get("model_catalog_indices", [])
		if idx < 0 or idx >= indices.size():
			return
		var cat_idx := int(indices[idx])
		_sync_inventory_to_catalog_index(panel, cat_idx)
	)

	panel.inventory.item_selected.connect(func(_inv_idx: int):
		panel.selected_catalog_index_override = -1
		_sync_model_list_from_inventory(panel)
	)

	if panel.target_picker != null:
		panel.target_picker.item_selected.connect(func(_idx: int):
			var picked_def := ""
			if panel.target_picker.selected > 0:
				picked_def = str(panel.target_picker.get_item_metadata(panel.target_picker.selected))
			_sync_unit_list_to_definition(panel, picked_def)
		)

	# Initial population & defaults
	var saved_defs := _saved_definition_set(panel)
	ui["unit_scope"] = "my_armies" if not saved_defs.is_empty() else "all"
	scope_my.set_pressed_no_signal(ui["unit_scope"] == "my_armies")
	scope_all.set_pressed_no_signal(ui["unit_scope"] == "all")
	_populate_faction_filter(unit_faction_filter, resolved_units)
	sync_preferences_ui(panel)
	refresh_unit_list(panel)
	refresh_collection_filter(panel)
	refresh_model_list(panel)
	refresh_converter_status(panel)


static func _build_setup_sections(setup_page: VBoxContainer) -> Dictionary:
	var sections := {}
	var section_defs := [
		["source", UiText.t("UI_MODEL_SETUP_SECTION_SOURCE", "Catalog & Folders")],
		["files", UiText.t("UI_MODEL_SETUP_SECTION_FILES", "Local Mesh & Texture Files")],
		["fit", UiText.t("UI_MODEL_SETUP_SECTION_FIT", "Scale, Pose & Base Fit")],
	]
	for spec: Array in section_defs:
		var key: String = spec[0]
		var heading := Label.new()
		heading.text = str(spec[1]).to_upper()
		heading.custom_minimum_size.x = 0
		heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		setup_page.add_child(heading)
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.custom_minimum_size.x = 0
		box.add_theme_constant_override("separation", UiTokens.SPACE_XS)
		setup_page.add_child(box)
		sections[key] = box
	return sections


static func _reorder_preview_column(panel, preview_body: VBoxContainer, preview_actions_row: HBoxContainer, link_actions_row: HBoxContainer) -> void:
	var desired: Array = []
	for child: Node in preview_body.get_children():
		if child is SubViewportContainer:
			desired.append(child)
			break
	for node_var: Variant in [
		panel.preview_views,
		panel.preview_fit_status,
		panel.target,
		panel.target_picker,
		panel.selected_description,
		preview_actions_row,
		panel.download_cancel,
		link_actions_row,
		panel.linked_unit_button,
	]:
		if node_var is Control and (node_var as Control).get_parent() == preview_body:
			desired.append(node_var)
	for index in desired.size():
		preview_body.move_child(desired[index], index)


static func _populate_faction_filter(filter_btn: OptionButton, buildable_units: Array[Dictionary]) -> void:
	filter_btn.clear()
	filter_btn.add_item(UiText.t("UI_MODEL_ALL_FACTIONS", "All Factions"))
	filter_btn.set_item_metadata(0, "")
	var seen: Dictionary = {}
	var factions: Array[String] = []
	for unit: Dictionary in buildable_units:
		var faction := str(unit.get("faction", "")).strip_edges()
		if not faction.is_empty() and not seen.has(faction):
			seen[faction] = true
			factions.append(faction)
	factions.sort()
	for faction: String in factions:
		filter_btn.add_item(faction)
		filter_btn.set_item_metadata(filter_btn.item_count - 1, faction)


static func _saved_definition_set(panel) -> Dictionary:
	var result: Dictionary = {}
	if panel != null and panel.saved_army_definitions.is_valid():
		var raw: Variant = panel.saved_army_definitions.call()
		if raw is Array:
			for def_var: Variant in raw:
				var def_id := str(def_var).strip_edges()
				if not def_id.is_empty():
					result[def_id] = true
		elif raw is Dictionary:
			for key: Variant in (raw as Dictionary).keys():
				var def_id := str(key).strip_edges()
				if not def_id.is_empty():
					result[def_id] = true
	return result


static func refresh_unit_list(panel) -> void:
	var ui: Dictionary = panel.browser_ui
	if ui.is_empty():
		return
	var unit_list: ItemList = ui.get("unit_list")
	var faction_filter: OptionButton = ui.get("unit_faction_filter")
	var unit_search: LineEdit = ui.get("unit_search")
	var empty_hint: Label = ui.get("unit_empty_hint")
	var scope_my: Button = ui.get("scope_my_armies")
	var scope_all: Button = ui.get("scope_all_buildable")
	if unit_list == null:
		return

	var scope := str(ui.get("unit_scope", "all"))
	if scope_my != null:
		scope_my.set_pressed_no_signal(scope == "my_armies")
	if scope_all != null:
		scope_all.set_pressed_no_signal(scope == "all")

	var saved_defs := _saved_definition_set(panel)
	var selected_faction := ""
	if faction_filter != null and faction_filter.selected > 0:
		selected_faction = str(faction_filter.get_item_metadata(faction_filter.selected))
	var query := unit_search.text.strip_edges().to_lower() if unit_search != null else ""

	unit_list.clear()
	var definitions: Array[String] = []
	var all_units: Array = ui.get("buildable_units", [])
	for unit_val: Variant in all_units:
		if not unit_val is Dictionary:
			continue
		var unit: Dictionary = unit_val
		var def_id := str(unit.get("id", ""))
		if scope == "my_armies" and not saved_defs.has(def_id):
			continue
		var faction := str(unit.get("faction", ""))
		if not selected_faction.is_empty() and faction != selected_faction:
			continue
		var unit_name := str(unit.get("name", ""))
		if not query.is_empty():
			var haystack := ("%s %s %s" % [faction, unit_name, str(unit.get("role", ""))]).to_lower()
			if not haystack.contains(query):
				continue
		var linked_marker := " ★" if panel.mappings.has(def_id) else ""
		var row_label := "%s (%s)%s" % [unit_name, faction, linked_marker]
		unit_list.add_item(row_label)
		var tip := "%s · %s" % [faction, unit_name]
		if panel.mappings.has(def_id):
			tip += "\n" + UiText.t("UI_MODEL_LINKED_BADGE", "Custom miniature linked")
		unit_list.set_item_tooltip(unit_list.item_count - 1, tip)
		definitions.append(def_id)

	ui["unit_definitions"] = definitions
	if empty_hint != null:
		empty_hint.visible = scope == "my_armies" and definitions.is_empty()
	var current_picked := ""
	if panel.target_picker != null and panel.target_picker.selected > 0:
		current_picked = str(panel.target_picker.get_item_metadata(panel.target_picker.selected))
	if not current_picked.is_empty():
		_sync_unit_list_to_definition(panel, current_picked)


static func refresh_collection_filter(panel) -> void:
	var ui: Dictionary = panel.browser_ui
	if ui.is_empty():
		return
	var picker: OptionButton = ui.get("collection_filter")
	if picker == null:
		return
	var previous := ""
	if picker.selected >= 0 and picker.selected < picker.item_count:
		previous = str(picker.get_item_metadata(picker.selected))
	picker.clear()
	var counts: Dictionary = {}
	var entries: Array = panel.catalog.get("entries", [])
	var converter_available := ModelDownloadScript.has_bundle_converter()
	var total_models := 0
	for entry_val: Variant in entries:
		if not entry_val is Dictionary:
			continue
		var entry: Dictionary = entry_val
		var info := Assets.classify_browser_entry(entry, converter_available)
		var category := str(info.get("category", "miniature"))
		if not bool(info.get("usable", false)) and category != "bundle_needs_converter":
			continue
		total_models += 1
		var fam := str(info.get("family_label", "")).strip_edges()
		if not fam.is_empty():
			counts[fam] = int(counts.get(fam, 0)) + 1
	picker.add_item("%s (%d)" % [UiText.t("UI_MODEL_ALL_COLLECTIONS", "All Collections"), total_models])
	picker.set_item_metadata(0, "")
	var names: Array = counts.keys()
	names.sort_custom(func(a: Variant, b: Variant) -> bool: return str(a).to_lower() < str(b).to_lower())
	var restore_idx := 0
	for fam_name: Variant in names:
		var label_str := str(fam_name)
		picker.add_item("%s (%d)" % [label_str, int(counts[fam_name])])
		var item_idx := picker.item_count - 1
		picker.set_item_metadata(item_idx, label_str)
		if label_str == previous:
			restore_idx = item_idx
	picker.select(restore_idx)


static func refresh_converter_status(panel) -> void:
	var ui: Dictionary = panel.browser_ui
	if ui.is_empty():
		return
	var cmd := ModelDownloadScript.converter_command()
	var available := not cmd.is_empty()
	var busy_installing := bool(panel.converter_installer != null and panel.converter_installer.busy)
	var banner: Control = ui.get("converter_banner")
	var banner_label: Label = ui.get("converter_banner_label")
	var install_btn: Button = ui.get("converter_install_btn")
	var cancel_btn: Button = ui.get("converter_cancel_btn")
	var setup_lbl: Label = ui.get("setup_converter_label")
	var setup_btn: Button = ui.get("setup_converter_btn")
	var status_msg := ""
	if busy_installing:
		status_msg = UiText.t("UI_MODEL_CONVERTER_INSTALLING", "Installing UnityPy bundle converter…")
	elif available:
		var mode := str(cmd.get("mode", "venv"))
		status_msg = UiText.t("UI_MODEL_CONVERTER_READY", "Unity Bundle Converter ready (%s).", [mode])
	else:
		status_msg = UiText.t("UI_MODEL_CONVERTER_BANNER", "Unity bundle models require optional UnityPy converter.")
	if banner != null:
		banner.visible = busy_installing or (not available and int(ui.get("visible_bundle_count", 0)) > 0)
	if banner_label != null and (not available or busy_installing):
		banner_label.text = status_msg
	if install_btn != null:
		install_btn.disabled = busy_installing
		install_btn.visible = not available or busy_installing
	if cancel_btn != null:
		cancel_btn.visible = busy_installing
	if setup_lbl != null:
		setup_lbl.text = status_msg
	if setup_btn != null:
		setup_btn.disabled = busy_installing
		setup_btn.text = UiText.t("UI_MODEL_REINSTALL_CONVERTER_BTN", "Reinstall Converter") if available else UiText.t("UI_MODEL_INSTALL_CONVERTER_BTN", "Install Converter")


static func set_converter_status_text(panel, text: String) -> void:
	var ui: Dictionary = panel.browser_ui
	if ui.is_empty():
		return
	var banner: Control = ui.get("converter_banner")
	var banner_label: Label = ui.get("converter_banner_label")
	var setup_lbl: Label = ui.get("setup_converter_label")
	if banner_label != null:
		banner_label.text = text
	if setup_lbl != null:
		setup_lbl.text = text
	if banner != null and not text.is_empty():
		banner.visible = true


static func refresh_model_list(panel) -> void:
	var ui: Dictionary = panel.browser_ui
	if ui.is_empty():
		return
	var model_list: ItemList = ui.get("model_list")
	var status_label: Label = ui.get("model_status_label")
	if model_list == null:
		return

	model_list.clear()
	var thumb_gen := int(ui.get("thumbnail_gen", 0)) + 1
	ui["thumbnail_gen"] = thumb_gen
	var shown_indices: Array[int] = []
	if panel.catalog.is_empty():
		ui["model_catalog_indices"] = shown_indices
		ui["visible_bundle_count"] = 0
		if status_label != null:
			status_label.text = UiText.t("UI_MODEL_NO_CATALOG", "No catalog loaded yet. Click 'Setup & Catalog…' to select your ForceOrg/TTS file.")
		refresh_converter_status(panel)
		return

	var converter_available := ModelDownloadScript.has_bundle_converter()
	var only_matching := bool((ui.get("filter_matching_unit") as CheckBox).button_pressed) if ui.get("filter_matching_unit") != null else false
	var ready_only := bool((ui.get("filter_ready_only") as CheckBox).button_pressed) if ui.get("filter_ready_only") != null else false
	var hide_bundles := bool((ui.get("filter_hide_bundles") as CheckBox).button_pressed) if ui.get("filter_hide_bundles") != null else false
	var show_raw := bool((ui.get("filter_show_raw") as CheckBox).button_pressed) if ui.get("filter_show_raw") != null else false
	var active_def := str(panel._definition()) if only_matching else ""
	var collection_picker: OptionButton = ui.get("collection_filter")
	var selected_collection := ""
	if collection_picker != null and collection_picker.selected > 0 and collection_picker.selected < collection_picker.item_count:
		selected_collection = str(collection_picker.get_item_metadata(collection_picker.selected))
	var query_terms: PackedStringArray = panel._normalize_catalog_search(panel.inventory_filter.text).split(" ", false) if panel.inventory_filter != null else PackedStringArray()

	var entries: Array = panel.catalog.get("entries", [])
	var download_dir: String = panel.download_path.text.strip_edges() if panel.download_path != null else ""
	var hidden_raw := 0
	var hidden_bundles := 0
	var visible_bundle_count := 0
	var max_visible := 400
	var family_sibling_counts: Dictionary = {}
	var filtered_rows: Array[Dictionary] = []

	for cat_index in entries.size():
		var entry: Dictionary = entries[cat_index]
		if not query_terms.is_empty() and not panel._catalog_entry_matches_search(entry, query_terms):
			continue
		var info := Assets.classify_browser_entry(entry, converter_available)
		var category := str(info.get("category", "miniature"))
		if category == "bundle_needs_converter":
			visible_bundle_count += 1
			if hide_bundles:
				hidden_bundles += 1
				continue
		elif bool(info.get("is_bundle", false)):
			visible_bundle_count += 1
		if not bool(info.get("usable", false)) and category != "bundle_needs_converter":
			if not show_raw:
				hidden_raw += 1
				continue
		if not selected_collection.is_empty() and str(info.get("family_label", "")).strip_edges() != selected_collection:
			continue
		if not active_def.is_empty() and not _entry_matches_definition(entry, active_def):
			continue
		var is_ready := _entry_files_ready_quick(entry, download_dir)
		if ready_only and not is_ready:
			continue
		var froot := str(entry.get("family_root_path", ""))
		if not froot.is_empty():
			family_sibling_counts[froot] = int(family_sibling_counts.get(froot, 0)) + 1
		filtered_rows.append({"cat_index": cat_index, "entry": entry, "info": info, "category": category, "is_ready": is_ready, "family_root": froot, "state_key": str(entry.get("state_key", "base"))})

	# Group TTS States siblings adjacently before truncating to max_visible.
	filtered_rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := str(a.get("family_root", ""))
		var rb := str(b.get("family_root", ""))
		if ra != rb:
			return int(a.cat_index) < int(b.cat_index)
		var sa := str(a.get("state_key", "base"))
		var sb := str(b.get("state_key", "base"))
		if sa != sb:
			if sa == "base": return true
			if sb == "base": return false
			return sa < sb
		return int(a.cat_index) < int(b.cat_index)
	)

	var list_ref: WeakRef = weakref(model_list)
	var ui_ref: Dictionary = ui
	for row: Dictionary in filtered_rows:
		if shown_indices.size() >= max_visible:
			break
		var cat_index: int = int(row.cat_index)
		var entry: Dictionary = row.entry
		var info: Dictionary = row.info
		var category: String = str(row.category)
		var is_ready: bool = bool(row.is_ready)
		var clean_name := str(info.get("clean_name", Assets.clean_display_name(str(entry.get("name", "")))))
		var family_label := str(info.get("family_label", ""))
		var badge := "[Ready]" if is_ready else ("[Needs Converter]" if category == "bundle_needs_converter" else ("[Bundle]" if bool(info.get("is_bundle", false)) else "[Online]"))
		var state_key := str(row.get("state_key", "base"))
		var froot := str(row.get("family_root", ""))
		var display := "%s  %s" % [badge, clean_name]
		if not froot.is_empty() and int(family_sibling_counts.get(froot, 1)) > 1:
			display += " [State %s]" % ("1/Base" if state_key == "base" else state_key)
		if not family_label.is_empty():
			display += " · %s" % family_label
		if category in ["base", "component", "utility"]:
			display += " (%s)" % category.capitalize()
		var item_idx := model_list.item_count
		model_list.add_item(display)
		var tip := clean_name
		if not family_label.is_empty():
			tip += "\n" + UiText.t("UI_MODEL_FAMILY_LABEL", "Paint / army family") + ": " + family_label
		if state_key != "base" or (not froot.is_empty() and int(family_sibling_counts.get(froot, 1)) > 1):
			tip += "\nTTS State: %s" % ("Base pose" if state_key == "base" else state_key)
		var ds_labels: Array[String] = panel._catalog_datasheet_labels(entry)
		if not ds_labels.is_empty():
			tip += "\nUnits: " + ", ".join(ds_labels)
		var wp_labels: Array[String] = panel._catalog_weapon_labels(entry)
		if not wp_labels.is_empty():
			tip += "\nWeapons: " + ", ".join(wp_labels)
		if not str(info.get("reason", "")).is_empty():
			tip += "\n" + str(info.get("reason", ""))
		model_list.set_item_tooltip(item_idx, tip)
		if is_ready and panel.has_method("request_thumbnail_for_entry"):
			var thumb: Variant = panel.request_thumbnail_for_entry(entry, func(tex: Texture2D):
				var ml: Variant = list_ref.get_ref()
				if ml == null or not is_instance_valid(ml): return
				if int(ui_ref.get("thumbnail_gen", 0)) != thumb_gen: return
				if item_idx >= 0 and item_idx < (ml as ItemList).item_count:
					(ml as ItemList).set_item_icon(item_idx, tex)
			)
			if thumb is Texture2D:
				model_list.set_item_icon(item_idx, thumb as Texture2D)
		shown_indices.append(cat_index)

	ui["model_catalog_indices"] = shown_indices
	ui["visible_bundle_count"] = visible_bundle_count
	if status_label != null:
		status_label.text = UiText.t(
			"UI_MODEL_LIST_COUNT",
			"Showing %d miniature(s) (%d bases/parts hidden · %d unconvertible bundles hidden)."
		) % [shown_indices.size(), hidden_raw, hidden_bundles]
	refresh_converter_status(panel)
	_sync_model_list_from_inventory(panel)


static func _entry_matches_definition(entry: Dictionary, definition: String) -> bool:
	for def_val: Variant in entry.get("visual_definitions", []):
		if str(def_val) == definition:
			return true
	var prof_name := Matcher._profile_name(definition).to_lower()
	if not prof_name.is_empty():
		var clean_lower := Assets.clean_display_name(str(entry.get("name", ""))).to_lower()
		if prof_name in clean_lower:
			return true
		for ds_val: Variant in entry.get("visual_datasheets", []):
			if ds_val is Dictionary and prof_name in str((ds_val as Dictionary).get("name", "")).to_lower():
				return true
	return false


static func _entry_files_ready_quick(entry: Dictionary, download_dir: String) -> bool:
	if download_dir.is_empty():
		return false
	var planned := Assets.component_plan(entry)
	if not str(planned.get("error", "")).is_empty():
		return false
	var components: Array = planned.get("components", [])
	if components.is_empty():
		return false
	for comp_val: Variant in components:
		if not comp_val is Dictionary:
			continue
		var comp: Dictionary = comp_val
		var refs: Variant = comp.get("references", {})
		var mesh_url := str((refs as Dictionary).get("MeshURL", "")).strip_edges().trim_prefix("{verifycache}") if refs is Dictionary else ""
		var bundle_url := str(comp.get("bundle_url", "")).strip_edges()
		var target_url := mesh_url if not mesh_url.is_empty() else bundle_url
		if target_url.is_empty():
			return false
		var mesh_file := download_dir.path_join(Assets.cache_key(target_url) + ".obj")
		if not FileAccess.file_exists(mesh_file):
			return false
	return true


static func _select_target_picker_definition(panel, def_id: String) -> void:
	if panel.target_picker == null:
		return
	for idx in range(1, panel.target_picker.item_count):
		if str(panel.target_picker.get_item_metadata(idx)) == def_id:
			panel.target_picker.select(idx)
			panel.target_picker.item_selected.emit(idx)
			return


static func _sync_unit_list_to_definition(panel, def_id: String) -> void:
	var ui: Dictionary = panel.browser_ui
	var unit_list: ItemList = ui.get("unit_list")
	if unit_list == null:
		return
	if def_id.is_empty():
		unit_list.deselect_all()
		return
	var defs: Array = ui.get("unit_definitions", [])
	for idx in defs.size():
		if str(defs[idx]) == def_id:
			unit_list.select(idx)
			unit_list.ensure_current_is_visible()
			return


static func _sync_inventory_to_catalog_index(panel, cat_index: int) -> void:
	var ui: Dictionary = panel.browser_ui
	ui["syncing_selection"] = true
	panel.selected_catalog_index_override = cat_index
	if panel.inventory != null:
		for inv_idx in panel.inventory.item_count:
			if str(panel.inventory.get_item_metadata(inv_idx)) == str(cat_index) or (panel.inventory.get_item_metadata(inv_idx) is int and int(panel.inventory.get_item_metadata(inv_idx)) == cat_index):
				panel.inventory.select(inv_idx)
				break
	panel._describe_entry()
	ui["syncing_selection"] = false


static func _sync_model_list_from_inventory(panel) -> void:
	var ui: Dictionary = panel.browser_ui
	if ui.is_empty() or bool(ui.get("syncing_selection", false)):
		return
	var model_list: ItemList = ui.get("model_list")
	if model_list == null or panel.inventory == null:
		return
	var target_cat_index := -1
	if panel.selected_catalog_index_override >= 0:
		target_cat_index = panel.selected_catalog_index_override
	elif panel.inventory.selected >= 0:
		var meta: Variant = panel.inventory.get_item_metadata(panel.inventory.selected)
		if meta is int:
			target_cat_index = int(meta)
	if target_cat_index < 0:
		model_list.deselect_all()
		return
	ui["syncing_selection"] = true
	var indices: Array = ui.get("model_catalog_indices", [])
	var matched := false
	for idx in indices.size():
		if int(indices[idx]) == target_cat_index:
			model_list.select(idx)
			model_list.ensure_current_is_visible()
			matched = true
			break
	if not matched:
		model_list.deselect_all()
	ui["syncing_selection"] = false


static func sync_preferences_ui(panel) -> void:
	var ui: Dictionary = panel.browser_ui
	if ui.is_empty():
		return
	var picker: OptionButton = ui.get("matching_mode_picker")
	if picker != null:
		var current_mode := str(panel.visual_matching_mode())
		for idx in picker.item_count:
			if str(picker.get_item_metadata(idx)) == current_mode:
				picker.select(idx)
				break
	var rims_toggle: CheckBox = ui.get("role_rims_toggle")
	if rims_toggle != null:
		rims_toggle.set_pressed_no_signal(bool(panel.show_role_base_rims()))


static func sync_process_state(panel) -> void:
	var ui: Dictionary = panel.browser_ui
	if ui.is_empty():
		return
	var busy := bool(panel.downloader.busy or panel.automatic_running or panel.variant_download_active)
	var model_list: ItemList = ui.get("model_list")
	if model_list != null:
		# Disable selection changes visually while transferring without removing tooltips
		if model_list.focus_mode != (Control.FOCUS_NONE if busy else Control.FOCUS_ALL):
			model_list.focus_mode = Control.FOCUS_NONE if busy else Control.FOCUS_ALL
	var has_target := not str(panel._definition()).is_empty()
	var follow_btn: Button = ui.get("follow_active_btn")
	if follow_btn != null:
		var following_active: bool = panel.target_picker != null and panel.target_picker.selected <= 0
		follow_btn.disabled = following_active and not has_target


static func apply_localization(panel) -> void:
	var ui: Dictionary = panel.browser_ui
	if ui.is_empty():
		return
	var tabs: TabContainer = ui.get("tabs")
	if tabs != null and tabs.get_tab_count() >= 2:
		tabs.set_tab_title(0, UiText.t("UI_MODEL_TAB_LIBRARY", "Miniature Library"))
		tabs.set_tab_title(1, UiText.t("UI_MODEL_TAB_SETUP", "Setup & Advanced"))
	ModelImportTooltips.apply_control_copy(ui.get("matching_label"), "UI_MODEL_MATCHING_LABEL", "Squad matching", "UI_MODEL_MATCHING_TIP", ModelImportTooltips.matching_mode_tooltip())
	var picker: OptionButton = ui.get("matching_mode_picker")
	if picker != null:
		var opts := ModelImportTooltips.matching_mode_options()
		for idx in mini(picker.item_count, opts.size()):
			picker.set_item_text(idx, str(opts[idx].get("label", "")))
		picker.tooltip_text = ModelImportTooltips.matching_mode_tooltip()
	ModelImportTooltips.apply_control_copy(ui.get("role_rims_toggle"), "UI_MODEL_BASE_RIMS", "Role base rims", "UI_MODEL_BASE_RIMS_TIP", ModelImportTooltips.base_rims_tooltip())
	ModelImportTooltips.apply_control_copy(ui.get("open_setup_btn"), "UI_MODEL_CONFIGURE_BTN", "Setup & Catalog…", "UI_MODEL_CONFIGURE_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("col_units_title"), "UI_MODEL_COL_UNIT", "1. CHOOSE BUILDABLE UNIT", "UI_MODEL_COL_UNIT_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("col_models_title"), "UI_MODEL_COL_MINIATURE", "2. CHOOSE 3D MINIATURE", "UI_MODEL_COL_MINIATURE_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("col_preview_title"), "UI_MODEL_COL_PREVIEW", "3. PREVIEW & LINK", "UI_MODEL_COL_PREVIEW_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("scope_my_armies"), "UI_MODEL_SCOPE_MY_ARMIES", "My Armies", "UI_MODEL_SCOPE_MY_ARMIES_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("scope_all_buildable"), "UI_MODEL_SCOPE_ALL", "All Buildable", "UI_MODEL_SCOPE_ALL_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("filter_matching_unit"), "UI_MODEL_FILTER_MATCHING", "Matching selected unit", "UI_MODEL_FILTER_MATCHING_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("filter_ready_only"), "UI_MODEL_FILTER_READY", "Ready locally", "UI_MODEL_FILTER_READY_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("filter_hide_bundles"), "UI_MODEL_FILTER_HIDE_BUNDLES", "Hide unconvertible bundles", "UI_MODEL_FILTER_HIDE_BUNDLES_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("filter_show_raw"), "UI_MODEL_FILTER_SHOW_RAW", "Show bases & parts", "UI_MODEL_FILTER_SHOW_RAW_TIP", "")
	ModelImportTooltips.apply_control_copy(ui.get("tech_details_toggle"), "UI_MODEL_TECH_DETAILS", "Technical details", "UI_MODEL_TECH_DETAILS_TIP", "")
