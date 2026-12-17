extends Control
## Dataslate modal for curated classic battles and faction formations.
## Presentation only: all roster/legality facts come from ClassicFormations,
## TrainingRoster inspection and ArmyLegality.
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")
const ScopeBadgeScript = preload("res://scripts/ui/components/scope_badge.gd")
const SegmentedControlScript = preload("res://scripts/ui/components/segmented_control.gd")
const ClassicFormations = preload("res://scripts/edition_11/classic_formations.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const TrainingRoster = preload("res://scripts/edition_11/training_roster.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")

signal launch_battle_requested(battle_id: String, swapped: bool, solo_ai: bool)
signal load_battle_setup_requested(battle_id: String, swapped: bool, solo_ai: bool)
signal assign_formation_requested(owner: int, formation_id: String)
signal clone_formation_requested(formation_id: String)
signal closed

var item_list: ItemList
var faction_picker: OptionButton
var solo_choice: CheckBox
var swap_choice: CheckBox
var launch_button: Button
var load_button: Button
var assign_p1_button: Button
var assign_p2_button: Button
var clone_button: Button
var close_button: Button

var _card: PanelContainer
var _title_label: Label
var _scope_badge: ScopeBadge
var _tab_control: SegmentedControl
var _tier_control: SegmentedControl
var _faction_row: HBoxContainer
var _detail_title: Label
var _tier_badge: ScopeBadge
var _legality_badge: ScopeBadge
var _briefing_label: Label
var _focus_label: Label
var _roster_label: Label
var _versus_row: HBoxContainer
var _p1_roster_label: Label
var _p2_roster_label: Label
var _p1_card: PanelContainer
var _p2_card: PanelContainer
var _p1_tag_label: Label
var _p2_tag_label: Label
var _error_label: Label
var _options_row: HBoxContainer
var _footer_spacer: Control
var _tab := 0
var _tier_filter := ""
var _faction_filter := ""
var _context := "new_match"
var _return_focus: Control
var _config_cache: Dictionary = {}
var _validation_cache: Dictionary = {}

func _init() -> void:
	theme = UiTheme.build()
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 95
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = UiTokens.BACKDROP_DIM
	margin.add_child(backdrop)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_child(center)
	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(760, 520)
	_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card.add_theme_stylebox_override("panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_emphasis(), UiTokens.RADIUS_LG, 1, 18.0, 14.0, 14))
	center.add_child(_card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_card.add_child(column)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 10)
	column.add_child(title_row)
	_title_label = Label.new()
	_title_label.text = UiText.t("UI_CLASSIC_DIALOG_TITLE", "Classic Battles & Starters")
	UiTheme.apply_display_font(_title_label, 22, true)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(_title_label)
	_scope_badge = ScopeBadgeScript.new()
	_scope_badge.set_scope(UiText.t("UI_CLASSIC_SCOPE_LOCAL", "11e Local Catalog · Legality Checked"), "gold", UiText.t("UI_CLASSIC_SCOPE_LOCAL", "11e Local Catalog · Legality Checked"))
	title_row.add_child(_scope_badge)
	_tab_control = SegmentedControlScript.new()
	_rebuild_tab_items()
	_tab_control.selected_changed.connect(Callable(self, "_on_tab_changed"))
	column.add_child(_tab_control)
	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 8)
	column.add_child(filter_row)
	_tier_control = SegmentedControlScript.new()
	_tier_control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tier_control.selected_changed.connect(Callable(self, "_on_tier_changed"))
	filter_row.add_child(_tier_control)
	_faction_row = HBoxContainer.new()
	filter_row.add_child(_faction_row)
	faction_picker = OptionButton.new()
	faction_picker.custom_minimum_size = Vector2(190, UiTokens.CONTROL_HEIGHT)
	faction_picker.focus_mode = Control.FOCUS_ALL
	faction_picker.item_selected.connect(Callable(self, "_on_faction_selected"))
	_faction_row.add_child(faction_picker)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	item_list = ItemList.new()
	item_list.focus_mode = Control.FOCUS_ALL
	item_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	item_list.size_flags_stretch_ratio = 0.44
	item_list.item_selected.connect(Callable(self, "_on_item_selected"))
	body.add_child(item_list)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 0.56
	body.add_child(scroll)
	var detail := VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 8)
	scroll.add_child(detail)
	_detail_title = Label.new()
	UiTheme.apply_display_font(_detail_title, 18, true)
	_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(_detail_title)
	var badge_row := HBoxContainer.new()
	badge_row.add_theme_constant_override("separation", 8)
	detail.add_child(badge_row)
	_tier_badge = ScopeBadgeScript.new()
	badge_row.add_child(_tier_badge)
	_legality_badge = ScopeBadgeScript.new()
	badge_row.add_child(_legality_badge)
	_briefing_label = Label.new()
	_briefing_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(_briefing_label, UiTokens.TEXT_BODY, "regular", UiTokens.INK_SECONDARY)
	detail.add_child(_briefing_label)
	_focus_label = Label.new()
	_focus_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(_focus_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.GOLD_BRIGHT)
	detail.add_child(_focus_label)
	_roster_label = Label.new()
	_roster_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(_roster_label, UiTokens.TEXT_BODY, "regular", UiTokens.INK_PRIMARY)
	detail.add_child(_roster_label)
	_versus_row = HBoxContainer.new()
	_versus_row.add_theme_constant_override("separation", 14)
	_versus_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_versus_row.visible = false
	detail.add_child(_versus_row)
	var p1_parts: Dictionary = _add_player_card(_versus_row, 1)
	_p1_card = p1_parts.card
	_p1_tag_label = p1_parts.tag
	_p1_roster_label = p1_parts.body
	var p2_parts: Dictionary = _add_player_card(_versus_row, 2)
	_p2_card = p2_parts.card
	_p2_tag_label = p2_parts.tag
	_p2_roster_label = p2_parts.body
	_error_label = Label.new()
	_error_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(_error_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.WARN)
	_error_label.visible = false
	detail.add_child(_error_label)
	_options_row = HBoxContainer.new()
	_options_row.add_theme_constant_override("separation", 16)
	column.add_child(_options_row)
	solo_choice = CheckBox.new()
	solo_choice.text = UiText.t("UI_MATCH_SOLO_AI", "Solo vs AI (Player 2)")
	solo_choice.focus_mode = Control.FOCUS_ALL
	solo_choice.button_pressed = true
	solo_choice.toggled.connect(Callable(self, "_on_option_toggled"))
	_options_row.add_child(solo_choice)
	swap_choice = CheckBox.new()
	swap_choice.text = UiText.t("UI_CLASSIC_SWAP_SIDES", "Swap sides")
	swap_choice.focus_mode = Control.FOCUS_ALL
	swap_choice.toggled.connect(Callable(self, "_on_option_toggled"))
	_options_row.add_child(swap_choice)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	column.add_child(footer)
	launch_button = _make_button(footer, UiText.t("UI_CLASSIC_LAUNCH_BATTLE", "Launch Battle"), true, Callable(self, "_on_launch_pressed"))
	load_button = _make_button(footer, UiText.t("UI_CLASSIC_LOAD_SETUP", "Load into New Match Setup"), false, Callable(self, "_on_load_pressed"))
	assign_p1_button = _make_button(footer, UiText.t("UI_CLASSIC_ASSIGN_P1", "Assign to Player 1"), false, Callable(self, "_on_assign_p1_pressed"))
	assign_p2_button = _make_button(footer, UiText.t("UI_CLASSIC_ASSIGN_P2", "Assign to Player 2"), false, Callable(self, "_on_assign_p2_pressed"))
	clone_button = _make_button(footer, UiText.t("UI_CLASSIC_CLONE_BUILDER", "Clone to Army Builder"), false, Callable(self, "_on_clone_pressed"))
	_footer_spacer = Control.new()
	_footer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_footer_spacer)
	close_button = _make_button(footer, UiText.t("UI_COMMON_CLOSE", "Close"), false, Callable(self, "_on_close_pressed"))
	resized.connect(Callable(self, "_fit_card"))

func _add_player_card(parent: HBoxContainer, player: int) -> Dictionary:
	var palette: Dictionary = UiTokens.player_theme(player)
	var accent: Color = palette.get("bright", palette.get("primary", UiTokens.GOLD_BRIGHT))
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UiTheme.make_box(UiTokens.SURFACE_RAISED, accent.darkened(0.25), UiTokens.RADIUS_MD, 1, 10.0, 8.0))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	card.add_child(column)
	var strip := ColorRect.new()
	strip.color = accent
	strip.custom_minimum_size = Vector2(0, 3)
	strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(strip)
	var tag := Label.new()
	tag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(tag, UiTokens.TEXT_CAPTION, "semibold", accent)
	column.add_child(tag)
	var body := Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	UiTheme.apply_text_style(body, UiTokens.TEXT_BODY, "regular", UiTokens.INK_PRIMARY)
	column.add_child(body)
	parent.add_child(card)
	return {"card": card, "tag": tag, "body": body, "strip": strip}

func _make_button(parent: Container, text: String, primary: bool, handler: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, UiTokens.CONTROL_HEIGHT)
	button.focus_mode = Control.FOCUS_ALL
	if primary:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiTheme.apply_primary(button)
	else:
		UiTheme.apply_action(button)
	button.pressed.connect(handler)
	parent.add_child(button)
	return button

func _fit_card() -> void:
	if _card == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_card.custom_minimum_size = Vector2(minf(1180.0, maxf(300.0, vp.x - 48.0)), minf(680.0, maxf(260.0, vp.y - 48.0)))

func open_dialog(initial_tab: int = 0, faction_filter: String = "", context: String = "new_match") -> void:
	_context = context
	_tab = 1 if initial_tab == 1 else 0
	_tier_filter = ""
	_faction_filter = faction_filter
	_return_focus = get_viewport().gui_get_focus_owner()
	visible = true
	apply_localization()
	_tab_control.set_selected("formations" if _tab == 1 else "battles", false)
	_rebuild_tier_items()
	_rebuild_faction_picker()
	_refresh_list()
	_fit_card()
	if item_list.item_count > 0:
		item_list.grab_focus()
	else:
		close_button.grab_focus()

func close_dialog() -> void:
	if not visible:
		return
	visible = false
	closed.emit()
	if _return_focus != null and is_instance_valid(_return_focus):
		_return_focus.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		close_dialog()
		get_viewport().set_input_as_handled()

func apply_localization() -> void:
	if _title_label != null:
		_title_label.text = UiText.t("UI_CLASSIC_DIALOG_TITLE", "Classic Battles & Starters")
	if _scope_badge != null:
		_scope_badge.set_scope(UiText.t("UI_CLASSIC_SCOPE_LOCAL", "11e Local Catalog · Legality Checked"), "gold")
	_rebuild_tab_items()
	_rebuild_tier_items()
	_rebuild_faction_picker()
	if solo_choice != null:
		solo_choice.text = UiText.t("UI_MATCH_SOLO_AI", "Solo vs AI (Player 2)")
	if swap_choice != null:
		swap_choice.text = UiText.t("UI_CLASSIC_SWAP_SIDES", "Swap sides")
	if launch_button != null:
		launch_button.text = UiText.t("UI_CLASSIC_LAUNCH_BATTLE", "Launch Battle")
	if load_button != null:
		load_button.text = UiText.t("UI_CLASSIC_LOAD_SETUP", "Load into New Match Setup")
	if assign_p1_button != null:
		assign_p1_button.text = UiText.t("UI_CLASSIC_ASSIGN_P1", "Assign to Player 1")
	if assign_p2_button != null:
		assign_p2_button.text = UiText.t("UI_CLASSIC_ASSIGN_P2", "Assign to Player 2")
	if clone_button != null:
		clone_button.text = UiText.t("UI_CLASSIC_CLONE_BUILDER", "Clone to Army Builder")
	if close_button != null:
		close_button.text = UiText.t("UI_COMMON_CLOSE", "Close")
	if visible:
		_update_detail()

func _rebuild_tab_items() -> void:
	if _tab_control == null:
		return
	var items: Array[Dictionary] = [
		{"id": "battles", "label": UiText.t("UI_CLASSIC_TAB_BATTLES", "Classic & Starter Battles")},
		{"id": "formations", "label": UiText.t("UI_CLASSIC_TAB_FORMATIONS", "Faction Formations")},
	]
	_tab_control.set_items(items, "formations" if _tab == 1 else "battles")

func _rebuild_tier_items() -> void:
	if _tier_control == null:
		return
	var items: Array[Dictionary] = [
		{"id": "all", "label": UiText.t("UI_CLASSIC_TIER_ALL", "All")},
	]
	if _tab == 0:
		items.append({"id": "skirmish", "label": UiText.t("UI_CLASSIC_TIER_SKIRMISH", "Skirmish")})
	else:
		items.append({"id": "starter", "label": UiText.t("UI_CLASSIC_TIER_STARTER", "Starters")})
	items.append({"id": "classic", "label": UiText.t("UI_CLASSIC_TIER_CLASSIC", "Classic")})
	items.append({"id": "strike_force", "label": UiText.t("UI_CLASSIC_TIER_STRIKE_FORCE", "Strike Force")})
	_tier_control.set_items(items, _tier_filter if not _tier_filter.is_empty() else "all")

func _rebuild_faction_picker() -> void:
	if faction_picker == null:
		return
	var previous := _faction_filter
	faction_picker.clear()
	faction_picker.add_item(UiText.t("UI_CLASSIC_FACTION_ALL", "All factions"))
	faction_picker.set_item_metadata(0, "")
	var selected_index := 0
	for faction: String in FactionRegistry.faction_names():
		faction_picker.add_item(faction)
		var idx := faction_picker.item_count - 1
		faction_picker.set_item_metadata(idx, faction)
		if faction == previous:
			selected_index = idx
	faction_picker.select(selected_index)

func _on_tab_changed(id: String) -> void:
	_tab = 1 if id == "formations" else 0
	_tier_filter = ""
	_rebuild_tier_items()
	_refresh_list()

func _on_tier_changed(id: String) -> void:
	_tier_filter = "" if id == "all" else id
	_refresh_list()

func _on_faction_selected(index: int) -> void:
	_faction_filter = str(faction_picker.get_item_metadata(index))
	if _tab == 1:
		_refresh_list()

func _on_item_selected(_index: int) -> void:
	_update_detail()

func _on_option_toggled(_pressed: bool) -> void:
	_update_detail()

func _selected_id() -> String:
	if item_list == null or item_list.item_count == 0:
		return ""
	var selected: PackedInt32Array = item_list.get_selected_items()
	if selected.is_empty():
		return ""
	return str(item_list.get_item_metadata(selected[0]))

func is_dialog_open() -> bool:
	return visible

func current_tab() -> int:
	return _tab

func battle_count() -> int:
	return item_list.item_count if _tab == 0 else 0

func formation_count() -> int:
	return item_list.item_count if _tab == 1 else 0

func current_battle_id() -> String:
	return _selected_id() if _tab == 0 else ""

func current_formation_id() -> String:
	return _selected_id() if _tab == 1 else ""

func detail_text() -> String:
	if _tab == 0 and _p1_roster_label != null and _p2_roster_label != null and not _p1_roster_label.text.is_empty():
		return _p1_roster_label.text + "\n\n" + _p2_roster_label.text
	return _roster_label.text if _roster_label != null else ""

func show_battles() -> void:
	_tab_control.set_selected("battles", false)
	_on_tab_changed("battles")

func show_formations() -> void:
	_tab_control.set_selected("formations", false)
	_on_tab_changed("formations")

func select_battle(battle_id: String) -> bool:
	if _tab != 0:
		show_battles()
	return _select_by_id(battle_id)

func select_formation(formation_id: String) -> bool:
	if _tab != 1:
		show_formations()
	return _select_by_id(formation_id)

func _select_by_id(entry_id: String) -> bool:
	for index in range(item_list.item_count):
		if str(item_list.get_item_metadata(index)) == entry_id:
			item_list.select(index)
			_update_detail()
			return true
	return false

func _refresh_list() -> void:
	if item_list == null:
		return
	item_list.clear()
	if _tab == 0:
		for battle: Dictionary in ClassicFormations.all_battles(_tier_filter):
			var first: Dictionary = ClassicFormations.formation_by_id(str(battle.get("player1_formation_id", "")))
			var second: Dictionary = ClassicFormations.formation_by_id(str(battle.get("player2_formation_id", "")))
			item_list.add_item("%s — %s vs %s" % [str(battle.get("title", "")), str(first.get("faction", "")), str(second.get("faction", ""))])
			item_list.set_item_metadata(item_list.item_count - 1, str(battle.get("id", "")))
	else:
		for formation: Dictionary in ClassicFormations.all_formations(_tier_filter, _faction_filter):
			var fid := str(formation.get("id", ""))
			var total := ClassicFormations.formation_total(fid)
			var points_text := "%d pts" % total if total >= 0 else "pts unavailable"
			item_list.add_item("%s — %s · %s" % [str(formation.get("name", fid)), str(formation.get("faction", "")), points_text])
			item_list.set_item_metadata(item_list.item_count - 1, fid)
	if item_list.item_count > 0:
		item_list.select(0)
	_update_detail()

func _entries_text(list: Dictionary, formation: Dictionary) -> String:
	var lines: Array[String] = []
	var warlord_slug := str(formation.get("warlord_slug", ""))
	var entries: Array = list.get("entries", []) if list.get("entries", []) is Array else []
	for raw: Variant in entries:
		if not raw is Dictionary:
			continue
		var entry: Dictionary = raw
		var model_count := int(entry.get("models", 0))
		var model_label := "%d model" % model_count if model_count == 1 else "%d models" % model_count
		var line := "• %s ×%d — %s" % [str(entry.get("name", "")), int(entry.get("copies", 1)), model_label]
		if str(entry.get("unit_id", "")).get_slice(":", 3) == warlord_slug:
			line += " — %s: %s" % [UiText.t("UI_CLASSIC_WARLORD", "Warlord"), str(entry.get("name", ""))]
		lines.append(line)
	return "\n".join(lines)

func _detachment_name(faction: String, detachment_id: String) -> String:
	var record: Dictionary = DetachmentCatalog.detachment_for(faction, detachment_id)
	return str(record.get("name", detachment_id.replace("-", " ").capitalize()))

func _battle_config(battle_id: String, swapped: bool) -> Dictionary:
	var key := "%s|%s" % [battle_id, str(swapped)]
	if _config_cache.has(key):
		var cached_config: Variant = _config_cache[key]
		if cached_config is Dictionary:
			var config_dict: Dictionary = cached_config
			return config_dict.duplicate(true)
		return {}
	var config: Dictionary = ClassicFormations.battle_launch_config(battle_id, swapped)
	_config_cache[key] = config.duplicate(true)
	return config

func _formation_validation(formation: Dictionary, list: Dictionary) -> Dictionary:
	var fid := str(formation.get("id", ""))
	if _validation_cache.has(fid):
		var cached_validation: Variant = _validation_cache[fid]
		if cached_validation is Dictionary:
			var validation_dict: Dictionary = cached_validation
			return validation_dict.duplicate(true)
		return {}
	var result: Dictionary = {"ok": false, "error": "", "total": -1, "build_error": false}
	if not str(list.get("error", "")).is_empty():
		result["error"] = str(list.get("error", ""))
		result["build_error"] = true
		_validation_cache[fid] = result.duplicate(true)
		return result
	var report: Dictionary = TrainingRoster.inspect(list, {}, true)
	if not str(report.get("error", "")).is_empty():
		result["error"] = str(report.get("error", ""))
	else:
		result["total"] = int(report.get("total", -1))
		var legality_context: Dictionary = {"detachment_id": str(formation.get("detachment_id", "")), "legality_mode": "matched_play"}
		var selection_value: Variant = report.get("selection", {})
		var raw_detachments: Variant = []
		if selection_value is Dictionary:
			var selection_dict: Dictionary = selection_value
			raw_detachments = selection_dict.get("detachments", [])
		if raw_detachments is Array:
			var raw_detachment_list: Array = raw_detachments
			if not raw_detachment_list.is_empty():
				legality_context["detachments"] = raw_detachment_list.duplicate()
		var legality: Dictionary = ArmyLegality.evaluate_selection(report, legality_context)
		if bool(legality.get("valid", false)):
			result["ok"] = true
		else:
			var errors: Array = legality.get("errors", []) if legality.get("errors", []) is Array else []
			result["error"] = str(errors[0]) if not errors.is_empty() else UiText.t("UI_CLASSIC_LEGALITY_FAILED", "Legality check failed")
	_validation_cache[fid] = result.duplicate(true)
	return result

func _set_error(message: String) -> void:
	_error_label.visible = not message.is_empty()
	_error_label.text = message

func _update_footer_visibility() -> void:
	var battles_tab := _tab == 0
	launch_button.visible = battles_tab
	load_button.visible = battles_tab
	assign_p1_button.visible = not battles_tab and _context != "army_builder"
	assign_p2_button.visible = not battles_tab and _context != "army_builder"
	clone_button.visible = not battles_tab
	if not battles_tab and _context == "army_builder":
		UiTheme.apply_primary(clone_button)
		UiTheme.apply_action(assign_p1_button)
		UiTheme.apply_action(assign_p2_button)
	elif not battles_tab:
		UiTheme.apply_primary(assign_p1_button)
		UiTheme.apply_action(assign_p2_button)
		UiTheme.apply_action(clone_button)
	else:
		UiTheme.apply_primary(launch_button)
		UiTheme.apply_action(load_button)
		UiTheme.apply_action(clone_button)
		UiTheme.apply_action(assign_p1_button)
	_options_row.visible = battles_tab
	_faction_row.visible = not battles_tab

func _formation_detachment_summary(formation: Dictionary) -> Dictionary:
	var faction := str(formation.get("faction", ""))
	var ids: Array[String] = []
	var raw_ids: Variant = formation.get("detachment_ids", null)
	if raw_ids is Array:
		for item: Variant in raw_ids:
			var id := str(item)
			if not id.is_empty() and id not in ids:
				ids.append(id)
	if ids.is_empty():
		var primary := str(formation.get("detachment_id", ""))
		if not primary.is_empty():
			ids.append(primary)
	var names: Array[String] = []
	var dp_total := 0
	for id2: String in ids:
		var record: Dictionary = DetachmentCatalog.detachment_for(faction, id2)
		names.append(str(record.get("name", id2.replace("-", " ").capitalize())))
		dp_total += int(record.get("dp", 0))
	var category := str(formation.get("category", "incursion"))
	return {
		"ids": ids,
		"names": names,
		"text": " + ".join(names),
		"dp_total": dp_total,
		"dp_budget": DetachmentCatalog.dp_allowance(category),
	}

func _formation_ally_summary(formation: Dictionary) -> String:
	var labels: Array[String] = []
	var raw_contracts: Variant = formation.get("ally_contracts", [])
	if raw_contracts is Array:
		for item: Variant in raw_contracts:
			if not item is Dictionary:
				continue
			var contract: Dictionary = item
			var label := str(contract.get("label", contract.get("id", "")))
			var faction := str(contract.get("faction", ""))
			if label.is_empty():
				label = faction
			elif not faction.is_empty():
				label += " · " + faction
			if not label.is_empty() and label not in labels:
				labels.append(label)
	return ", ".join(labels)

func _formation_tag_text(formation: Dictionary, player: int = 0) -> String:
	var parts: Array[String] = []
	if player in [1, 2]:
		var player_label := UiText.t("UI_CLASSIC_PLAYER1", "Player 1") if player == 1 else UiText.t("UI_CLASSIC_PLAYER2", "Player 2")
		parts.append(player_label)
	var faction := str(formation.get("faction", ""))
	if not faction.is_empty():
		parts.append(faction)
	var summary: Dictionary = _formation_detachment_summary(formation)
	if not str(summary.text).is_empty():
		parts.append(str(summary.text))
	if int(summary.dp_total) > 0:
		parts.append("%d/%d DP" % [int(summary.dp_total), int(summary.dp_budget)])
	var chapter_slug := str(formation.get("chapter_id", ""))
	if not chapter_slug.is_empty():
		parts.append(chapter_slug.replace("-", " ").capitalize())
	var tag := " · ".join(parts)
	var ally_summary := _formation_ally_summary(formation)
	if not ally_summary.is_empty():
		tag += "\n%s: %s" % [UiText.t("UI_CLASSIC_ALLIES", "Allies"), ally_summary]
	return tag

func _set_tier_badge(tier: String) -> void:
	match tier:
		"skirmish":
			_tier_badge.set_scope(UiText.t("UI_CLASSIC_BADGE_STARTER", "Starter Skirmish"), "gold")
		"strike_force":
			_tier_badge.set_scope(UiText.t("UI_CLASSIC_BADGE_STRIKE_FORCE", "Strike Force · 2000 pts"), "gold")
		_:
			_tier_badge.set_scope(UiText.t("UI_CLASSIC_BADGE_CLASSIC", "Classic Incursion"), "info")

func _update_detail() -> void:
	if item_list == null:
		return
	_update_footer_visibility()
	var entry_id := _selected_id()
	if entry_id.is_empty():
		_detail_title.text = ""
		_briefing_label.text = ""
		_focus_label.text = ""
		_roster_label.text = ""
		_p1_roster_label.text = ""
		_p2_roster_label.text = ""
		_p1_tag_label.text = ""
		_p2_tag_label.text = ""
		_versus_row.visible = false
		_roster_label.visible = true
		_set_error("")
		launch_button.disabled = true
		load_button.disabled = true
		assign_p1_button.disabled = true
		assign_p2_button.disabled = true
		clone_button.disabled = true
		return
	if _tab == 0:
		_update_battle_detail(entry_id)
	else:
		_update_formation_detail(entry_id)

func _update_battle_detail(battle_id: String) -> void:
	var battle: Dictionary = ClassicFormations.battle_by_id(battle_id)
	if battle.is_empty():
		return
	_detail_title.text = str(battle.get("title", battle_id))
	var tier := str(battle.get("tier", ""))
	var is_skirmish := tier == "skirmish"
	_set_tier_badge(tier)
	_briefing_label.text = str(battle.get("briefing", ""))
	_focus_label.text = ""
	_focus_label.visible = false
	var config: Dictionary = _battle_config(battle_id, swap_choice.button_pressed)
	if not str(config.get("error", "")).is_empty():
		_legality_badge.set_scope(UiText.t("UI_CLASSIC_LEGALITY_FAILED", "Legality check failed"), "danger")
		_roster_label.text = ""
		_p1_roster_label.text = ""
		_p2_roster_label.text = ""
		_p1_tag_label.text = ""
		_p2_tag_label.text = ""
		_roster_label.visible = true
		_versus_row.visible = false
		_set_error(str(config.get("error", "")))
		launch_button.disabled = true
		load_button.disabled = true
		return
	_legality_badge.set_scope(UiText.t("UI_CLASSIC_LEGALITY_OK", "Legality checked · matched play"), "ok")
	_set_error("")
	launch_button.disabled = false
	load_button.disabled = false
	var terrain_layout := str(config.get("terrain_layout", ""))
	var deployment_id := str(config.get("deployment_map_id", ""))
	if deployment_id.is_empty() and not terrain_layout.is_empty():
		deployment_id = str(BattlefieldMap.official_board(terrain_layout).get("deployment_map_id", ""))
	var board_name := str(BattlefieldMap.official_board(terrain_layout).get("name", terrain_layout))
	var deployment_name := str(BattlefieldMap.deployment_spec(deployment_id).get("name", deployment_id)) if not deployment_id.is_empty() else ""
	if not board_name.is_empty():
		_focus_label.visible = true
		var board_line := "%s: %s" % [UiText.t("UI_CLASSIC_BATTLEFIELD", "Battlefield"), board_name]
		if not deployment_name.is_empty():
			board_line += " · %s: %s" % [UiText.t("UI_CLASSIC_DEPLOYMENT", "Deployment"), deployment_name]
		if is_skirmish:
			board_line += " · " + UiText.t("UI_CLASSIC_STREAMLINED_ROUNDS", "Streamlined 5-round mission")
		else:
			board_line += " · " + UiText.t("UI_CLASSIC_CA_MISSION", "Chapter Approved 2026-27 mission")
		_focus_label.text = board_line
	var columns: Array[String] = []
	var tags: Array[String] = []
	var formation_ids: Dictionary = config.get("formation_ids", {})
	var lists: Dictionary = config.get("lists", {})
	for owner: int in [1, 2]:
		var fid := str(formation_ids.get(owner, ""))
		var formation: Dictionary = ClassicFormations.formation_by_id(fid)
		var list: Dictionary = lists.get(owner, {}) if lists.get(owner, {}) is Dictionary else {}
		var total := ClassicFormations.formation_total(fid)
		var chapter_slug := str(formation.get("chapter_id", ""))
		var header_lines: Array[String] = [str(formation.get("name", fid))]
		if not chapter_slug.is_empty():
			header_lines.append(chapter_slug.replace("-", " ").capitalize())
		header_lines.append("%d/%d pts" % [total, int(formation.get("points_limit", 0))])
		tags.append(_formation_tag_text(formation, owner))
		columns.append("\n".join(header_lines) + "\n" + _entries_text(list, formation))
	var any_multi := false
	for owner: int in [1, 2]:
		var f_id := str(formation_ids.get(owner, ""))
		var f_dict: Dictionary = ClassicFormations.formation_by_id(f_id)
		var f_summary: Dictionary = _formation_detachment_summary(f_dict)
		var f_ids: Array = f_summary.get("ids", []) if f_summary.get("ids", []) is Array else []
		if f_ids.size() > 1:
			any_multi = true
			break
	if any_multi and _focus_label.visible:
		_focus_label.text += "\n" + UiText.t("UI_CLASSIC_MULTI_DETACHMENT_RUNTIME", "Runtime: all selected detachments active simultaneously (DP stacked per 11e rules).")
	_p1_tag_label.text = tags[0] if tags.size() > 0 else ""
	_p2_tag_label.text = tags[1] if tags.size() > 1 else ""
	_p1_roster_label.text = columns[0] if columns.size() > 0 else ""
	_p2_roster_label.text = columns[1] if columns.size() > 1 else ""
	_roster_label.text = ""
	_roster_label.visible = false
	_versus_row.visible = true

func _update_formation_detail(formation_id: String) -> void:
	var formation: Dictionary = ClassicFormations.formation_by_id(formation_id)
	if formation.is_empty():
		return
	_versus_row.visible = false
	_p1_roster_label.text = ""
	_p2_roster_label.text = ""
	_p1_tag_label.text = ""
	_p2_tag_label.text = ""
	_roster_label.visible = true
	_detail_title.text = str(formation.get("name", formation_id))
	_set_tier_badge(str(formation.get("tier", "")))
	_briefing_label.text = str(formation.get("briefing", ""))
	_focus_label.visible = true
	_focus_label.text = str(formation.get("focus", ""))
	var list: Dictionary = ClassicFormations.to_roster_list(formation_id)
	if not str(list.get("error", "")).is_empty():
		_legality_badge.set_scope(UiText.t("UI_CLASSIC_LEGALITY_FAILED", "Legality check failed"), "danger")
		_roster_label.text = ""
		_set_error(str(list.get("error", "")))
		assign_p1_button.disabled = true
		assign_p2_button.disabled = true
		clone_button.disabled = true
		return
	var validation: Dictionary = _formation_validation(formation, list)
	if bool(validation.get("ok", false)):
		_legality_badge.set_scope(UiText.t("UI_CLASSIC_LEGALITY_OK", "Legality checked · matched play"), "ok")
		_set_error("")
	else:
		_legality_badge.set_scope(UiText.t("UI_CLASSIC_LEGALITY_FAILED", "Legality check failed"), "warn")
		_set_error(str(validation.get("error", "")))
	assign_p1_button.disabled = not bool(validation.get("ok", false))
	assign_p2_button.disabled = not bool(validation.get("ok", false))
	clone_button.disabled = bool(validation.get("build_error", false))
	var total := int(validation.get("total", -1))
	if total < 0:
		total = ClassicFormations.formation_total(formation_id)
	var detachment_summary: Dictionary = _formation_detachment_summary(formation)
	var header := "%s · %s · %d/%d pts" % [str(formation.get("faction", "")), str(detachment_summary.text), total, int(formation.get("points_limit", 0))]
	if int(detachment_summary.dp_total) > 0:
		header += " · %d/%d DP" % [int(detachment_summary.dp_total), int(detachment_summary.dp_budget)]
	var ally_summary := _formation_ally_summary(formation)
	if not ally_summary.is_empty():
		header += "\n%s: %s" % [UiText.t("UI_CLASSIC_ALLIES", "Allies"), ally_summary]
	var chapter_slug := str(formation.get("chapter_id", ""))
	if not chapter_slug.is_empty():
		header += "\n" + chapter_slug.replace("-", " ").capitalize()
	var strike_detachments: Array = detachment_summary.get("ids", []) if detachment_summary.get("ids", []) is Array else []
	if strike_detachments.size() > 1:
		header += "\n" + UiText.t("UI_CLASSIC_MULTI_DETACHMENT_RUNTIME", "Runtime: all selected detachments active simultaneously (DP stacked per 11e rules).")
	if not ally_summary.is_empty():
		header += "\nAllies use their catalog unit profiles; allied army rules stay excluded per contract."
	_roster_label.text = header + "\n" + _entries_text(list, formation)

func _on_launch_pressed() -> void:
	if _tab != 0 or _selected_id().is_empty() or launch_button.disabled:
		return
	launch_battle_requested.emit(_selected_id(), swap_choice.button_pressed, solo_choice.button_pressed)

func _on_load_pressed() -> void:
	if _tab != 0 or _selected_id().is_empty() or load_button.disabled:
		return
	load_battle_setup_requested.emit(_selected_id(), swap_choice.button_pressed, solo_choice.button_pressed)

func _on_assign_p1_pressed() -> void:
	if _tab != 1 or _selected_id().is_empty() or assign_p1_button.disabled:
		return
	assign_formation_requested.emit(1, _selected_id())

func _on_assign_p2_pressed() -> void:
	if _tab != 1 or _selected_id().is_empty() or assign_p2_button.disabled:
		return
	assign_formation_requested.emit(2, _selected_id())

func _on_clone_pressed() -> void:
	if _tab != 1 or _selected_id().is_empty() or clone_button.disabled:
		return
	clone_formation_requested.emit(_selected_id())

func _on_close_pressed() -> void:
	close_dialog()
