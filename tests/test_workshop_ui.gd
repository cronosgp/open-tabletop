extends SceneTree
const Assets = preload("res://scripts/local_models.gd")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game._dismiss_home(3)
	check(game.match_tabs.is_tab_hidden(2) and game.workshop_tabs.is_ancestor_of(game.army_builder) and game.workshop_tabs.is_ancestor_of(game.model_imports), "Army and import share one workspace")
	check(game.sidebar_panel.size.x > 900 and not game.action_groups.phase.container.visible, "Workspace is wide and hides match phase actions")
	game.army_builder._new_empty()
	# This UI fixture uses current construction profiles and needs no historical pack.
	var current_unit: Dictionary = game.army_builder.source.lookup("40kdc:11e:adeptus-astartes:intercessor-squad")
	for copy in range(2): game.army_builder.draft.entries.append(game.army_builder.Roster.entry(current_unit, 0))
	game.army_builder._render_draft()
	game.army_builder._select_entry(0)
	var item: Dictionary = game.army_builder.draft.entries[0]
	check(game.model_imports._definition() == item.unit_id, "Import target follows the roster entry instead of a battlefield model")
	# Caption must honestly label whichever visual is shown: an imported local
	# model on machines that have one, otherwise the default placeholder.
	var preview_caption: String = str(game.army_builder.miniature_preview.caption.text)
	var expected_caption: String = "Imported local model" if bool(game.army_builder.miniature_preview.imported) else "Default placeholder"
	check(expected_caption in preview_caption, "Missing local model is labeled as placeholder")
	var path := "res://.tools/workshop-preview-fixture.obj"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("v -1 0 -1\nv 1 0 -1\nv 0 3 0\nv 0 0 1\nf 1 2 3\nf 2 4 3\nf 4 1 3\nf 1 4 2\n")
	file.close()
	var asset := Assets.obj_mesh(path)
	check(asset.error.is_empty(), "Local fixture mesh loads")
	game.model_imports.mappings[item.unit_id] = {"path": path, "fingerprint": asset.fingerprint, "texture_fingerprint": asset.texture_fingerprint, "scale": 1.0}
	var before := var_to_str(game.army_builder.draft)
	game.army_builder._preview_entry(item)
	check(game.army_builder.miniature_preview.imported and game.army_builder.miniature_preview.visual.get_child_count() > 0, "Preview instantiates the actual mapped local mesh")
	check(var_to_str(game.army_builder.draft) == before, "Preview leaves composition and points unchanged")
	var builder = game.army_builder
	builder.preview_model_input.value = 3
	var match_before := var_to_str(game.state)
	var roster_before := var_to_str(builder.draft)
	var link_dirty: bool = builder.dirty
	game.workshop_tabs.current_tab = 1
	game.model_imports.mesh_path.text = path
	game.model_imports.texture_path.text = ""
	game.model_imports.load_preview()
	game.model_imports.apply_mapping()
	check(game.model_imports.linked_unit_button.visible and builder.preview_slot == 2, "Successful local link offers return and preserves inspected miniature")
	check(var_to_str(game.state) == match_before and var_to_str(builder.draft) == roster_before and builder.dirty == link_dirty, "Linking appearance changes neither match nor roster composition")
	game.model_imports.linked_unit_button.pressed.emit()
	check(game.workshop_tabs.current_tab == 0 and builder.miniature_preview.imported, "Explicit return shows the linked roster model")
	game.workshop_tabs.current_tab = 1
	game.model_imports.mesh_path.text = path + ".changed"
	game.model_imports.apply_mapping()
	check(not game.model_imports.linked_unit_button.visible and game.model_imports.mappings.has(item.unit_id), "Rejected stale preview clears return feedback without deleting saved link")
	game.model_imports.mesh_path.text = path
	game.model_imports.apply_mapping()
	builder._preview_entry({})
	game.model_imports._process(0)
	check(not game.model_imports.linked_unit_button.visible, "Changing target clears linked-unit shortcut")
	builder._preview_entry(item)
	item.copies = 2
	builder._ensure_visual_slots(item)
	builder.Roster.set_model_visual_override(item, 0, 1, "preview-fixture-variant")
	game.model_imports.variant_mappings["preview-fixture-variant"] = {"definition": item.unit_id, "path": path, "fingerprint": asset.fingerprint, "texture_fingerprint": asset.texture_fingerprint, "scale": 2.0}
	game.model_imports.variant_cache["preview-fixture-variant"] = asset
	# Keep the unit choice explicit so automatic appearance recovery cannot select
	# the only prepared variant as the default for both compared models.
	game.model_imports.variant_mappings["preview-fixture-base"] = game.model_imports.variant_mappings["preview-fixture-variant"].duplicate(true)
	game.model_imports.variant_mappings["preview-fixture-base"].scale = 1.0
	game.model_imports.variant_cache["preview-fixture-base"] = asset
	builder.Roster.set_unit_visual_variant(item, 0, "preview-fixture-base")
	builder._select_entry(0)
	# Compare ordinary models; the Sergeant can legitimately prioritize a role sculpt.
	builder._preview_entry(item, 2)
	var first_scale: Vector3 = builder.miniature_preview.visual.get_child(0).scale
	before = var_to_str(builder.draft)
	var dirty_before: bool = builder.dirty
	builder.preview_model_input.value = 2
	check(builder.preview_slot == 1 and builder.miniature_preview.visual.get_child(0).scale.is_equal_approx(first_scale * 2), "Preview selector displays the distinct assigned local variant")
	builder.visual_copy_picker.select(1)
	builder.visual_copy_picker.item_selected.emit(1)
	builder.preview_model_input.value = 1
	check("Unit 2 · " + builder._visual_model_role_label(item, 0) in builder.miniature_preview.caption.text, "Preview identifies copy boundaries")
	builder.appearance_button.pressed.emit()
	check(builder.visual_copy_picker.selected == 1, "Appearance opens the copy being inspected")
	check(var_to_str(builder.draft) == before and builder.dirty == dirty_before, "Inspection changes neither assignments nor unsaved status")
	var unknown := item.duplicate(true)
	unknown.models = 0
	builder._preview_entry(unknown)
	check(not builder.preview_model_input.visible and "Composition pending" in builder.miniature_preview.caption.text, "Unknown composition does not invent model slots")
	game.match_tabs.current_tab = 2
	check(game.match_tabs.current_tab == 3 and game.workshop_tabs.current_tab == 1, "Legacy import shortcut redirects to unified window")
	game.army_builder._new_empty()
	check(game.army_builder.preview_entry.is_empty(), "Empty draft clears prior import context")
	check(not game.army_builder.appearance_button.visible, "Empty draft has no appearance action")
	var fixture := preload("res://tests/fixtures/army_catalog_fixture.gd").catalog()
	var panel = game.army_builder
	panel.source.catalog = fixture
	panel.draft = panel.Roster.new_list("11e", "Space Marines")
	panel.draft.entries.append(panel.Roster.entry(fixture.units[0], 0))
	panel._render_draft()
	panel.unit_picker.clear()
	panel.unit_picker.add_item(fixture.units[1].name)
	panel.unit_picker.set_item_metadata(0, fixture.units[1])
	panel._select_unit(0)
	check("90 pts added" in panel.addition_summary.text and "170 /" in panel.addition_summary.text, "Candidate summary adds existing roster points to the proposed unit")
	var addition_before := var_to_str(panel.draft)
	var context_before: String = game.model_imports._definition()
	panel.copies.value = 2
	check("180 pts added" in panel.addition_summary.text and "260 /" in panel.addition_summary.text, "Copy count updates projected total")
	check(var_to_str(panel.draft) == addition_before and game.model_imports._definition() == context_before, "Candidate preview changes neither roster nor import context")
	var cost: Variant = panel.selected_unit.options[0].cost
	panel.selected_unit.options[0].cost = null
	panel._refresh_addition_summary()
	check("cost unconfirmed" in panel.addition_summary.text and "partial" in panel.addition_summary.text, "Unknown candidate cost stays explicitly partial")
	panel.selected_unit.options[0].cost = cost
	panel.draft.points_limit = 100
	panel._refresh_addition_summary()
	check("over budget" in panel.addition_summary.text and not panel.add_button.disabled, "Over-budget addition remains a clearly labeled draft option")
	panel.draft.points_limit = 1000
	panel.query.text = "not-a-fixture-name"
	panel._filter_units()
	check(panel.selected_unit.is_empty() and panel.add_button.disabled and "Select a unit" in panel.addition_summary.text, "Filtering clears stale candidate totals and submission")
	panel.query.text = ""
	panel._filter_units()
	panel.unit_picker.clear()
	panel.unit_picker.add_item(fixture.units[1].name)
	panel.unit_picker.set_item_metadata(0, fixture.units[1])
	panel._select_unit(0)
	panel.copies.value = 1
	panel.editor_tabs.current_tab = 1
	panel._add()
	check(panel.selected_entry_index == 1 and panel.editor_tabs.current_tab == 0 and panel.preview_entry.unit_id == fixture.units[1].id, "Adding selects the new distinct unit and returns to roster")
	panel.appearance_button.pressed.emit()
	check(panel.editor_tabs.current_tab == 2 and panel.visual_copy_picker.item_count == 1, "Appearance shortcut opens controls for the selected new unit")
	var gallery_deadline := Time.get_ticks_msec() + 5000
	while panel.visual_gallery_grid == null and Time.get_ticks_msec() < gallery_deadline: await process_frame
	check(panel.visual_gallery_grid != null and not panel.visual_gallery_context.is_empty(), "Appearance gallery is ready for filter checks")
	if panel.visual_gallery_grid != null and not panel.visual_gallery_context.is_empty():
		var gallery_entry: int = panel.selected_entry_index
		var gallery_copy := int(panel.visual_gallery_context.get("copy_index", 0))
		var gallery_model := int(panel.visual_gallery_context.get("model_index", 0))
		panel.visual_gallery_variants = [
			{"variant_id": "synthetic-pending", "name": "Synthetic pending", "ready": false, "availability": "download_pending", "availability_reason": "Filter fixture"},
			{"variant_id": "synthetic-ready", "name": "Synthetic ready", "ready": true, "availability": "ready"},
		]
		panel.visual_gallery_search.text = ""
		panel.visual_gallery_ready_only.button_pressed = false
		panel._build_visual_gallery(gallery_entry, gallery_copy, gallery_model)
		var gallery_order: Array[String] = []
		for card: Button in panel.visual_gallery_buttons: gallery_order.append(str(card.get_meta("visual_variant_id", "")))
		check(gallery_order.size() == 3 and gallery_order[0] == "" and gallery_order[1] == "synthetic-ready" and gallery_order[2] == "synthetic-pending", "Gallery lists Automatic first, then ready looks before ones that need preparation")
		var filter_before := var_to_str(panel.draft)
		panel.visual_gallery_ready_only.button_pressed = true
		panel._build_visual_gallery(gallery_entry, gallery_copy, gallery_model)
		var filtered_ids: Array[String] = []
		for card: Button in panel.visual_gallery_buttons: filtered_ids.append(str(card.get_meta("visual_variant_id", "")))
		check(filtered_ids.size() == 2 and filtered_ids.has("synthetic-ready") and not filtered_ids.has("synthetic-pending"), "'Ready only' hides looks that need local preparation")
		check("1 of 2" in panel.visual_gallery_ready_only.text, "Ready-only filter reports how many local looks are ready")
		check(var_to_str(panel.draft) == filter_before, "Gallery filtering never changes appearance assignments")
		panel._render_visual_slots()
		var rerender_deadline := Time.get_ticks_msec() + 5000
		while (panel.visual_gallery_grid == null or panel.visual_gallery_context.is_empty() or not panel.visual_gallery_ready_only.button_pressed) and Time.get_ticks_msec() < rerender_deadline: await process_frame
		check(panel.visual_gallery_ready_only.button_pressed, "Ready-only preference survives a copy/model rerender")
		var rerender_entry: int = panel.selected_entry_index
		var rerender_copy := int(panel.visual_gallery_context.get("copy_index", 0))
		var rerender_model := int(panel.visual_gallery_context.get("model_index", 0))
		panel.visual_gallery_variants = [
			{"variant_id": "synthetic-pending", "name": "Synthetic pending", "ready": false, "availability": "download_pending", "availability_reason": "Filter fixture"},
			{"variant_id": "synthetic-ready", "name": "Synthetic ready", "ready": true, "availability": "ready"},
		]
		panel._build_visual_gallery(rerender_entry, rerender_copy, rerender_model)
		var rerendered_ids: Array[String] = []
		for card: Button in panel.visual_gallery_buttons: rerendered_ids.append(str(card.get_meta("visual_variant_id", "")))
		check(rerendered_ids.has("synthetic-ready") and not rerendered_ids.has("synthetic-pending"), "Ready-only preference still hides unready looks after a rerender")
		check(var_to_str(panel.draft) == filter_before, "Rerendering the filtered gallery leaves appearance assignments unchanged")
		var saved_item: Dictionary = panel.draft.entries[rerender_entry]
		panel.Roster.set_model_visual_override(saved_item, rerender_copy, rerender_model, "synthetic-pending")
		panel.visual_gallery_variants = [
			{"variant_id": "synthetic-pending", "name": "Synthetic pending", "ready": false, "availability": "download_pending", "availability_reason": "Filter fixture"},
			{"variant_id": "synthetic-pending-other", "name": "Synthetic other", "ready": false, "availability": "download_pending", "availability_reason": "Filter fixture"},
			{"variant_id": "synthetic-ready", "name": "Synthetic ready", "ready": true, "availability": "ready"},
		]
		var saved_choice_before := var_to_str(panel.draft)
		panel._build_visual_gallery(rerender_entry, rerender_copy, rerender_model)
		var saved_choice_ids: Array[String] = []
		for card: Button in panel.visual_gallery_buttons: saved_choice_ids.append(str(card.get_meta("visual_variant_id", "")))
		check(saved_choice_ids.has("synthetic-ready") and saved_choice_ids.has("synthetic-pending") and not saved_choice_ids.has("synthetic-pending-other"), "Ready-only keeps the saved unready choice visible while hiding other unready looks")
		check(var_to_str(panel.draft) == saved_choice_before, "Keeping a saved unready choice visible does not change the assignment")
		panel.Roster.set_model_visual_override(saved_item, rerender_copy, rerender_model, "")
		panel._build_visual_gallery(rerender_entry, rerender_copy, rerender_model)
		var cleared_choice_ids: Array[String] = []
		for card: Button in panel.visual_gallery_buttons: cleared_choice_ids.append(str(card.get_meta("visual_variant_id", "")))
		check(cleared_choice_ids.has("synthetic-ready") and not cleared_choice_ids.has("synthetic-pending") and not cleared_choice_ids.has("synthetic-pending-other"), "Clearing the saved unready choice lets the filter hide it again")
		panel.visual_gallery_ready_only.button_pressed = false
		panel._build_visual_gallery(rerender_entry, rerender_copy, rerender_model)
	check(panel._save(), "Save the two-entry fixture")
	check(panel.save_status.text == "✓ Saved locally" and panel.notice.text.is_empty(), "Successful save has a current status without duplicate prose")
	check(panel.selected_entry_index == 1 and panel.preview_entry.unit_id == fixture.units[1].id and game.model_imports._definition() == fixture.units[1].id, "Save preserves selected model and import target instead of switching to first unit")
	panel.name_input.text = ""
	panel._changed()
	check(panel.save_button.disabled and "Give the list a name" in panel.save_status.text, "Blocked save exposes the existing validator reason")
	panel.name_input.text = "Save recovery fixture"
	panel._changed()
	check(not panel.save_button.disabled and panel.save_status.text == "Unsaved changes", "Editing clears stale saved/blocked presentation")
	var original_path: String = panel.store.path
	var blocker_path := "res://.tools/workshop-save-blocker-%d" % OS.get_process_id()
	var blocker := FileAccess.open(blocker_path, FileAccess.WRITE)
	blocker.store_string("Intentional write-failure fixture")
	blocker.close()
	panel.store.path = blocker_path.path_join("list.json")
	var draft_before := var_to_str(panel.draft)
	var bank_before := var_to_str(panel.store.data)
	panel._save_copy()
	check(var_to_str(panel.draft) == draft_before and var_to_str(panel.store.data) == bank_before and panel.name_input.text == panel.draft.name, "Failed save-copy preserves draft and profile bank")
	check("Save failed" in panel.save_status.text and not panel.save_button.disabled, "Write failure stays distinguishable and retry remains available")
	panel.store.path = original_path
	check(panel._save() and panel.save_status.text == "✓ Saved locally", "Retry succeeds after storage is restored")
	panel._close_editor()
	check(not panel.appearance_button.visible, "Saved overview hides editing-only appearance action")
	var stored_before := var_to_str(panel.store.data)
	panel.preview_model_input.value = 2
	check(var_to_str(panel.store.data) == stored_before, "Saved overview preview never writes appearance assignments")
	game.match_tabs.current_tab = 1
	check(game.sidebar_panel.size.x < 500, "Play restores the compact sidebar")
	var Browser := preload("res://scripts/ui/model_import_browser.gd")
	var Thumb := preload("res://scripts/ui/thumbnail_renderer.gd")
	var Download := preload("res://scripts/model_download.gd")
	game.model_imports.catalog = {"entries": [
		{"id": "e1", "name": "Intercessor", "path": "ObjectStates/0/ContainedObjects/0", "family_root_path": "ObjectStates/0/ContainedObjects/0", "state_key": "base", "kind": "CustomMesh", "source_group_hint": "Ultramarines", "references": {"MeshURL": "https://example.invalid/i1.obj"}},
		{"id": "e2", "name": "Intercessor Flamer", "path": "ObjectStates/0/ContainedObjects/0/States/2", "family_root_path": "ObjectStates/0/ContainedObjects/0", "state_key": "2", "kind": "CustomMesh", "source_group_hint": "Ultramarines", "references": {"MeshURL": "https://example.invalid/i2.obj"}},
		{"id": "e3", "name": "Tomb Blade", "path": "ObjectStates/1/ContainedObjects/0", "family_root_path": "ObjectStates/1/ContainedObjects/0", "state_key": "base", "kind": "CustomAssetbundle", "source_group_hint": "Necrons", "references": {"AssetbundleURL": "https://example.invalid/tb.unity3d"}},
	]}
	game.model_imports._populate_inventory()
	var ui_dict: Dictionary = game.model_imports.browser_ui
	var col_picker: OptionButton = ui_dict.get("collection_filter")
	var ml: ItemList = ui_dict.get("model_list")
	var hide_b: CheckBox = ui_dict.get("filter_hide_bundles")
	check(hide_b != null and not hide_b.button_pressed, "Bundles stay visible by default with status badges")
	check(col_picker != null and col_picker.item_count == 3 and ml != null and ml.item_count == 3, "Collection filter lists all ForceOrg tile collections")
	check("[State " in ml.get_item_text(0) and "[State 2]" in ml.get_item_text(1), "States siblings stay grouped with explicit State badges")
	if not Download.has_bundle_converter():
		check("[Needs Converter]" in ml.get_item_text(2) and (ui_dict.get("converter_banner") as Control).visible, "Bundle entries display converter prompt banner when converter is absent")
	for c_idx in range(1, col_picker.item_count):
		if str(col_picker.get_item_metadata(c_idx)) == "Necrons":
			col_picker.select(c_idx)
			col_picker.item_selected.emit(c_idx)
			break
	check(ml.item_count == 1 and "Tomb Blade" in ml.get_item_text(0), "Collection filter narrows model list to chosen ForceOrg tile")
	var thumb_key := Thumb.cache_key("workshop-thumb-fixture")
	var thumb_path := Thumb.thumbnail_file_path(thumb_key)
	DirAccess.make_dir_recursive_absolute(thumb_path.get_base_dir())
	var thumb_img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	thumb_img.fill(Color.CRIMSON)
	thumb_img.save_png(thumb_path)
	check(Thumb.load_cached_thumbnail(thumb_key) != null, "Disk thumbnail cache loads ImageTexture cleanly")
	print("Army workshop UI checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
