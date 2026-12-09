extends RefCounted
## UI helpers for Army Library .otlist export, printable sheet copy, and fail-closed import.

const RosterExchange = preload("res://scripts/roster_exchange.gd")
const CapabilityInspector = preload("res://scripts/ui/capability_inspector.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")

static func export_selected_otlist(host) -> void:
	var list := _target_list(host)
	if list.is_empty():
		host.library_notice.text = "Select a saved army or create a list before exporting .otlist."
		return
	var result := RosterExchange.save_otlist_file(list, "", host.source.catalog)
	if not bool(result.get("ok", false)):
		host.library_notice.text = "Export failed: " + str(result.get("error", ""))
		return
	if DisplayServer.get_name() != "headless":
		DisplayServer.clipboard_set(str(result.get("json", "")))
	host.library_notice.text = "Exported .otlist to %s (JSON copied to clipboard)." % str(result.get("path", ""))

static func copy_selected_text(host) -> void:
	var list := _target_list(host)
	if list.is_empty():
		host.library_notice.text = "Select a saved army first to copy a printable sheet."
		return
	var text := RosterExchange.export_printable_text(list)
	if DisplayServer.get_name() != "headless":
		DisplayServer.clipboard_set(text)
	host.library_notice.text = "Copied printable roster summary for \"%s\" to clipboard." % str(list.get("name", "Army"))

static func open_import_dialog(host) -> void:
	var existing: AcceptDialog = host.get_node_or_null("RosterImportDialog") as AcceptDialog
	if existing != null:
		existing.popup_centered(Vector2i(660, 500))
		return
	var dlg := AcceptDialog.new()
	dlg.name = "RosterImportDialog"
	dlg.title = "Import Roster (.otlist, New Recruit JSON, or 40k Text)"
	dlg.theme = WorkspaceTheme.create()
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	body.custom_minimum_size = Vector2(620, 420)
	dlg.add_child(body)

	var hint := Label.new()
	hint.text = "Import uses the consolidated local 11e catalog only. Unknown, pending, or excluded units are rejected (fail-closed)."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(hint)

	var file_row := HBoxContainer.new()
	file_row.add_theme_constant_override("separation", 6)
	body.add_child(file_row)
	var path_edit := LineEdit.new()
	path_edit.placeholder_text = "Optional .otlist / .txt / .json file path (e.g. user://rosters/my-list.otlist)"
	path_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	file_row.add_child(path_edit)
	var load_btn := Button.new()
	load_btn.text = "Load file"
	file_row.add_child(load_btn)

	var text_edit := TextEdit.new()
	text_edit.placeholder_text = "Paste .otlist JSON, New Recruit JSON, or text army list here..."
	text_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_edit.custom_minimum_size.y = 240
	body.add_child(text_edit)

	var status := Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_color_override("font_color", Color("e8bc62"))
	body.add_child(status)

	load_btn.pressed.connect(func():
		var p := path_edit.text.strip_edges()
		if p.is_empty() or not FileAccess.file_exists(p):
			status.text = "File not found: " + p
			return
		var f := FileAccess.open(p, FileAccess.READ)
		if f == null:
			status.text = "Could not open file: " + p
			return
		text_edit.text = f.get_as_text()
		f.close()
		status.text = "Loaded file into editor. Press OK to validate and import."
	)

	dlg.get_ok_button().text = "Import to Library"
	dlg.confirmed.connect(func():
		var res := RosterExchange.import_auto(text_edit.text, host.source.catalog.get("units", []), {"catalog_digest": str(host.source.catalog.get("digest", ""))})
		if not bool(res.get("ok", false)):
			status.text = str(res.get("error", "Import rejected."))
			dlg.call_deferred("popup_centered", Vector2i(660, 500))
			return
		var saved: Dictionary = host.store.save_list(res.list)
		if not str(saved.get("error", "")).is_empty():
			status.text = "Save failed: " + str(saved.error)
			dlg.call_deferred("popup_centered", Vector2i(660, 500))
			return
		host.selected_saved_id = str(saved.list.id)
		host._refresh_library()
		host.library_changed.emit()
		host.library_notice.text = "Imported \"%s\" into Army Library." % str(saved.list.name)
	)
	host.add_child(dlg)
	dlg.popup_centered(Vector2i(660, 500))

static func open_capability_inspector_dialog(host) -> void:
	var existing: AcceptDialog = host.get_node_or_null("CapabilityInspectorDialog") as AcceptDialog
	if existing != null:
		existing.popup_centered(Vector2i(860, 560))
		return
	var dlg := AcceptDialog.new()
	dlg.name = "CapabilityInspectorDialog"
	dlg.title = "11e Capability Provenance Inspector"
	dlg.theme = WorkspaceTheme.create()
	var panel := CapabilityInspector.new()
	panel.custom_minimum_size = Vector2(820, 480)
	dlg.add_child(panel)
	host.add_child(dlg)
	dlg.popup_centered(Vector2i(860, 560))

static func _target_list(host) -> Dictionary:
	if not host.selected_saved_id.is_empty():
		var found: Dictionary = host._find_saved_list(host.selected_saved_id)
		if not found.is_empty():
			return found
	return host.draft if not host.draft.get("entries", []).is_empty() else {}
