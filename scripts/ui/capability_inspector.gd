extends VBoxContainer
## Interactive in-game Capability Provenance Inspector (M12-B).
## Reads directly from `capability_registry.json` via Capabilities.KNOWN and exposes
## pure filterable row queries for headless verification.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")

var match_state: Dictionary = {}
var search_input: LineEdit
var category_picker: OptionButton
var status_picker: OptionButton
var summary_label: Label
var rows_list: ItemList
var detail_view: RichTextLabel
var _current_rows: Array[Dictionary] = []

static func registry_summary() -> Dictionary:
	var total := Capabilities.KNOWN.size()
	var supported := 0
	var blocked := 0
	var categories: Array[String] = []
	for cap_id: String in Capabilities.KNOWN:
		var entry: Dictionary = Capabilities.KNOWN[cap_id]
		if bool(entry.get("supported", false)):
			supported += 1
		else:
			blocked += 1
		var cat := str(entry.get("category", ""))
		if not cat.is_empty() and cat not in categories:
			categories.append(cat)
	categories.sort()
	return {"total": total, "supported": supported, "blocked": blocked, "categories": categories}

static func build_rows(filter_text: String = "", category_filter: String = "all", status_filter: String = "all", state: Dictionary = {}) -> Array[Dictionary]:
	var q := filter_text.strip_edges().to_lower()
	var cat_norm := category_filter.strip_edges().to_lower()
	var stat_norm := status_filter.strip_edges().to_lower()
	var out: Array[Dictionary] = []
	var ids: Array = Capabilities.KNOWN.keys()
	ids.sort()
	for id_var: Variant in ids:
		var cap_id := str(id_var)
		var meta := Capabilities.validation_metadata(cap_id)
		var supported := bool(meta.get("supported", false))
		var category := str(meta.get("category", ""))
		var cap_name := str(meta.get("name", cap_id))
		if cat_norm != "all" and not cat_norm.is_empty() and category.to_lower() != cat_norm:
			continue
		if stat_norm == "supported" and not supported:
			continue
		if stat_norm == "blocked" and supported:
			continue
		var source_status := str(meta.get("source_status", "not_recorded"))
		var net_status := str(meta.get("network_validation_status", "not_mapped"))
		var cert_status := str(meta.get("certification_status", "not_certified"))
		if not q.is_empty():
			var hay := "%s %s %s %s %s" % [cap_id, cap_name, category, source_status, net_status]
			if q not in hay.to_lower():
				continue
		out.append({
			"id": cap_id,
			"name": cap_name,
			"category": category,
			"supported": supported,
			"source_status": source_status,
			"network_validation_status": net_status,
			"certification_status": cert_status,
			"scope_note": str(meta.get("scope", meta.get("reason", ""))),
			"match_enabled": Capabilities.enabled(state, cap_id) if not state.is_empty() else false,
		})
	return out

func _ready() -> void:
	theme = WorkspaceTheme.create()
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 8)

	var counts := registry_summary()
	summary_label = Label.new()
	summary_label.text = "11e Capability Registry · %d tracked · %d supported · %d blocked" % [int(counts.total), int(counts.supported), int(counts.blocked)]
	summary_label.add_theme_color_override("font_color", Color("e8bc62"))
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(summary_label)

	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 6)
	add_child(filters)

	search_input = LineEdit.new()
	search_input.placeholder_text = "Filter capability slug, name, or source status"
	search_input.clear_button_enabled = true
	search_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search_input.text_changed.connect(func(_t: String): refresh())
	filters.add_child(search_input)

	category_picker = OptionButton.new()
	category_picker.add_item("All categories")
	category_picker.set_item_metadata(0, "all")
	for cat: String in counts.categories:
		category_picker.add_item(cat)
		category_picker.set_item_metadata(category_picker.item_count - 1, cat)
	category_picker.item_selected.connect(func(_i: int): refresh())
	filters.add_child(category_picker)

	status_picker = OptionButton.new()
	status_picker.add_item("All statuses")
	status_picker.set_item_metadata(0, "all")
	status_picker.add_item("Supported only")
	status_picker.set_item_metadata(1, "supported")
	status_picker.add_item("Blocked / unsupported")
	status_picker.set_item_metadata(2, "blocked")
	status_picker.item_selected.connect(func(_i: int): refresh())
	filters.add_child(status_picker)

	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 8)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(split)

	rows_list = ItemList.new()
	rows_list.custom_minimum_size = Vector2(360, 260)
	rows_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows_list.item_selected.connect(_select_row)
	split.add_child(rows_list)

	detail_view = RichTextLabel.new()
	detail_view.bbcode_enabled = true
	detail_view.selection_enabled = true
	detail_view.custom_minimum_size = Vector2(320, 260)
	detail_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(detail_view)

	refresh()

func refresh(state: Dictionary = {}) -> void:
	if not state.is_empty():
		match_state = state
	if rows_list == null:
		return
	var q := search_input.text if search_input != null else ""
	var cat := str(category_picker.get_item_metadata(category_picker.selected)) if category_picker != null and category_picker.selected >= 0 else "all"
	var st := str(status_picker.get_item_metadata(status_picker.selected)) if status_picker != null and status_picker.selected >= 0 else "all"
	_current_rows = build_rows(q, cat, st, match_state)
	rows_list.clear()
	for row: Dictionary in _current_rows:
		var badge := "✓" if bool(row.supported) else "✕"
		rows_list.add_item("%s %s (%s)" % [badge, str(row.name), str(row.category)])
	if not _current_rows.is_empty():
		rows_list.select(0)
		_select_row(0)
	else:
		detail_view.text = "No matching capabilities for the active filter."

func _select_row(index: int) -> void:
	if index < 0 or index >= _current_rows.size():
		return
	var row: Dictionary = _current_rows[index]
	var status_color := "#82d49c" if bool(row.supported) else "#f07868"
	var status_label := "Supported" if bool(row.supported) else "Blocked / Unsupported"
	var match_line := "\n[b]Active Match State:[/b] " + ("Enabled" if bool(row.match_enabled) else "Inactive") if not match_state.is_empty() else ""
	var scope_line := ("\n[b]Scope / Note:[/b] " + str(row.scope_note)) if not str(row.scope_note).is_empty() else ""
	detail_view.text = "[color=%s][b]%s[/b][/color]\n[b]Key:[/b] %s\n[b]Category:[/b] %s\n[b]Status:[/b] %s\n[b]Source Provenance:[/b] %s\n[b]Network Evidence:[/b] %s\n[b]Certification:[/b] %s%s%s" % [
		status_color, str(row.name), str(row.id), str(row.category), status_label,
		str(row.source_status), str(row.network_validation_status), str(row.certification_status),
		match_line, scope_line,
	]
