extends RefCounted
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const ClassicFormations = preload("res://scripts/edition_11/classic_formations.gd")
const SavedMatchLauncher = preload("res://scripts/ui/saved_match_launcher.gd")
const MatchResult = preload("res://scripts/match_result.gd")
const TerrainRenderer = preload("res://scripts/ui/terrain_renderer.gd")
const BoardSurfaceBuilder = preload("res://scripts/ui/board_surface_builder.gd")
const TerrainMaterials = preload("res://scripts/ui/terrain_materials.gd")
const TabletopLighting = preload("res://scripts/ui/tabletop_lighting.gd")
const BattlefieldEditor = preload("res://scripts/ui/battlefield_editor.gd")
const BattlefieldLibrary = preload("res://scripts/battlefield_library.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const ProceduralTokens = preload("res://scripts/ui/procedural_miniature_tokens.gd")
const BugReportBundler = preload("res://scripts/bug_report_bundler.gd")
const MatchReplay = preload("res://scripts/match_replay.gd")
const DeterminismChecker = preload("res://scripts/edition_11/determinism_checker.gd")
## `_show_first_run_model_prompt` extracted from main.gd; the host owns controls and state.

## Help/Tools -> Export Bug Report (F12): one-click diagnostics bundle.
## Strict allowlist; never reads Wahapedia/ForceOrg/baked-model content.
static func export_bug_report(host) -> Dictionary:
	var window: Window = host.get_window()
	var factions: Array = []
	var detachments: Array = []
	var state: Dictionary = host.get("state") if host.get("state") is Dictionary else {}
	var squads: Variant = state.get("squads", {})
	if squads is Dictionary:
		for squad_id: Variant in squads:
			var squad: Variant = squads[squad_id]
			if squad is Dictionary:
				for key: String in ["faction", "faction_id"]:
					var value := str(squad.get(key, ""))
					if not value.is_empty() and value not in factions:
						factions.append(value)
	var manifest := BugReportBundler.build_manifest({
		"window_size": "%dx%d" % [window.size.x, window.size.y],
		"ui_scale": window.content_scale_factor,
		"locale": "",
		"factions": factions,
		"detachments": detachments,
		"capability_summary": {"entries": 5},
	})
	var replay_bytes := PackedByteArray()
	var journal: Variant = host.get("journal")
	if journal != null:
		var tmp_path := "user://bug-reports/tmp-replay.otreplay"
		var exported: Dictionary = MatchReplay.export_from_journal(journal, tmp_path)
		if str(exported.get("error", "")).is_empty() and FileAccess.file_exists(tmp_path):
			replay_bytes = FileAccess.get_file_as_bytes(tmp_path)
	var telemetry_text := ""
	var telemetry: Variant = host.get("playtest_telemetry")
	if telemetry != null and bool(telemetry.get("enabled")):
		telemetry.flush()
		var session := str(telemetry.get("session_path"))
		if not session.is_empty() and FileAccess.file_exists(session):
			telemetry_text = FileAccess.get_file_as_string(session)
	var bundle := {
		"manifest": manifest,
		"replay_bytes": replay_bytes,
		"snapshot_text": DeterminismChecker.canonical_string(state) if not state.is_empty() else "",
		"log_text": BugReportBundler.read_log_tail(),
		"telemetry_text": telemetry_text,
	}
	var result: Dictionary = BugReportBundler.export_bundle(BugReportBundler.default_output_path(), bundle)
	if str(result.get("error", "")).is_empty():
		if host.has_method("_show_toast"):
			host._show_toast("Bug report saved: %s" % str(result.get("path", "")), "ok")
	else:
		if host.has_method("_show_toast"):
			host._show_toast("Bug report export failed: %s" % str(result.get("error", "")), "danger")
	return result


static func show_first_run_model_prompt(host) -> void:
	if host.first_run_model_prompt != null and is_instance_valid(host.first_run_model_prompt):
		host.first_run_model_prompt.visible = true
		return
	host.main_menu.show_first_run_model_setup(host._open_first_run_model_file_picker, host._skip_first_run_model_setup)
	host.first_run_model_prompt = host.main_menu.first_run_model_setup

static func open_first_run_model_file_picker(host) -> void:
	if host.main_menu != null: host.main_menu.hide_first_run_model_setup()
	host.first_run_model_prompt = null
	var dialog := FileDialog.new()
	host.first_run_model_file_dialog = dialog
	dialog.title = "Select ForceOrg.json"
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.filters = PackedStringArray(["*.json ; ForceOrg / Tabletop Simulator JSON"])
	dialog.file_selected.connect(func(path: String):
		dialog.queue_free()
		host.first_run_model_file_dialog = null
		host._accept_first_run_model_catalog(path)
	)
	dialog.canceled.connect(func():
		dialog.queue_free()
		host.first_run_model_file_dialog = null
		host.call_deferred("_show_first_run_model_prompt")
	)
	host.add_child(dialog)
	dialog.popup_centered_ratio(0.78)

static func save_first_run_model_setup(host, download_models: bool) -> String:
	var settings := ConfigFile.new()
	var error: Variant = settings.load(host.FIRST_RUN_SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND: return "Could not read startup settings: " + error_string(error)
	settings.set_value("startup", "forceorg_setup_complete", true)
	settings.set_value("startup", "download_models", download_models)
	error = settings.save(host.FIRST_RUN_SETTINGS_PATH)
	return "" if error == OK else "Could not write startup settings: " + error_string(error)

static func save_model_download_preference(host, enabled: bool) -> void:
	var settings := ConfigFile.new()
	var error: Variant = settings.load(host.FIRST_RUN_SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		if host.main_menu != null: host.main_menu.show_status("Could not read model-download settings: " + error_string(error))
		return
	settings.set_value("startup", "download_models", enabled)
	error = settings.save(host.FIRST_RUN_SETTINGS_PATH)
	if error != OK and host.main_menu != null: host.main_menu.show_status("Could not save model-download preference: " + error_string(error))
	host._refresh_model_download_status()

static func _resolved_board_theme(host: Node) -> String:
	var override_theme := str(host.get("board_theme_override") if host.get("board_theme_override") != null else "match_default")
	if not override_theme.is_empty() and override_theme != "match_default":
		return TerrainMaterials.normalize_board_theme(override_theme)
	var state_var: Variant = host.get("state")
	var state_dict: Dictionary = state_var if state_var is Dictionary else {}
	var raw_terrain: Variant = state_dict.get("terrain", {})
	var terrain_dict: Dictionary = raw_terrain if raw_terrain is Dictionary else {}
	var explicit_theme := str(terrain_dict.get("board_theme", ""))
	if not explicit_theme.is_empty():
		return TerrainMaterials.normalize_board_theme(explicit_theme)
	var bf_map: Variant = terrain_dict.get("battlefield_map", {})
	if bf_map is Dictionary:
		var bf_dict: Dictionary = bf_map
		if bf_dict.has("board_theme"):
			return TerrainMaterials.normalize_board_theme(str(bf_dict.get("board_theme", "")))
	var layout_id := str(terrain_dict.get("id", ""))
	var raw_mission: Variant = state_dict.get("mission", {})
	var mission_dict: Dictionary = raw_mission if raw_mission is Dictionary else {}
	var dep_id := str(mission_dict.get("deployment_map_id", ""))
	var cosmetics := TerrainMaterials.official_board_cosmetics(layout_id, dep_id)
	return str(cosmetics.get("board_theme", "ferrocrete_ruins"))

static func sync_board(host) -> void:
	var size: Vector2 = host.Rules.half_board(host.state) * 2.0
	var theme_id := _resolved_board_theme(host)
	var size_changed: bool = size != host.rendered_board_size
	if not size_changed and theme_id == str(host.get("rendered_board_theme")):
		return
	host.rendered_board_size = size
	host.rendered_board_theme = theme_id
	BoardSurfaceBuilder.build(host.board_root, size, theme_id, -1.0, 1)
	var rig_var: Variant = host.get("board_lighting_rig")
	if rig_var is Dictionary:
		var rig: Dictionary = rig_var
		TabletopLighting.apply_board_theme_lighting(rig, theme_id)
	if size_changed:
		host.zoom = maxf(18.0, maxf(size.x, size.y) * 0.82)
		if host.camera != null: host._update_camera()

## Pure metadata resolution for one local model visual. Never loads meshes,
## textures or scene nodes; AsyncBoardVisualLoader uses this to determine which
## raw assets to prepare off-thread, then sync_local_model_visual applies the
## exact same VisualResolver precedence on the main thread.
static func resolve_visual_request(host, model_id: int, appearance_index: int = -2) -> Dictionary:
	if host == null or host.model_imports == null or not host.state.units.has(model_id): return {}
	var unit: Dictionary = host.state.units[model_id]
	var definition := str(unit.get("definition_id", ""))
	if appearance_index == -2: appearance_index = host._local_unit_appearance_index(model_id)
	var loadout_signature: Variant = host._local_visual_loadout_signature(unit)
	var manual: Variant = host._local_model_visual_override(model_id, appearance_index)
	var shared: Variant = host._local_unit_visual_variant(model_id, appearance_index)
	var palette: Variant = host._local_palette_variant(model_id, appearance_index)
	var candidate_ids: Array[String] = []
	if not manual.is_empty(): candidate_ids.append(manual)
	var equipment_variants: Array[String] = host._local_equipment_visual_variants(model_id, appearance_index)
	for identity: String in equipment_variants:
		if identity not in candidate_ids: candidate_ids.append(identity)
	for identity: String in [shared, palette]:
		if not identity.is_empty() and identity not in candidate_ids: candidate_ids.append(identity)
	var family_identity: Variant = shared if not shared.is_empty() else palette
	var visual_family: String = host.model_imports.visual_family_for(family_identity, definition, maxi(0, appearance_index), family_identity.is_empty())
	var prefer_user_default := bool(host.model_imports.has_user_linked_mapping(definition)) if host.model_imports.has_method("has_user_linked_mapping") else false
	var suppress_automatic := bool(host.model_imports.prefers_builtin(definition)) if host.model_imports.has_method("prefers_builtin") else false
	var automatic_fallbacks: Array[String] = [] if suppress_automatic else host.model_imports.automatic_variants_for(definition, maxi(0, appearance_index), visual_family)
	for identity: String in automatic_fallbacks:
		if identity not in candidate_ids: candidate_ids.append(identity)
	var candidate_states: Array = []
	for identity: String in candidate_ids:
		var candidate_status: Dictionary = host.model_imports.visual_variant_status(identity, definition)
		candidate_states.append([identity, str(candidate_status.get("state", "missing")), str(candidate_status.get("reason", ""))])
	var default_variant: Variant = "" if suppress_automatic and not prefer_user_default else (definition if host.model_imports.mappings.has(definition) else "")
	if not default_variant.is_empty():
		var default_status: Dictionary = host.model_imports.visual_default_status(definition)
		candidate_states.append([default_variant, str(default_status.get("state", "missing")), str(default_status.get("reason", ""))])
	var matching_mode := str(host.model_imports.visual_matching_mode()) if host.model_imports.has_method("visual_matching_mode") else "cohesive_squad"
	var cache_identity := "%s|%s|%s|%s" % [str(candidate_states), str(prefer_user_default), str(suppress_automatic), matching_mode] if (not candidate_states.is_empty() or prefer_user_default or suppress_automatic or matching_mode != "cohesive_squad") else "default:" + definition
	var variant_fetch_ids: Array[String] = []
	if host.model_imports.get("variant_mappings") is Dictionary:
		for identity: String in candidate_ids:
			if host.model_imports.variant_mappings.has(identity) and identity not in variant_fetch_ids:
				variant_fetch_ids.append(identity)
	var default_fetch_definition := ""
	if not default_variant.is_empty() and host.model_imports.mappings.has(definition):
		default_fetch_definition = definition
	return {
		"model_id": model_id,
		"appearance_index": appearance_index,
		"definition": definition,
		"loadout_signature": loadout_signature,
		"manual": manual,
		"equipment_variants": equipment_variants,
		"shared": shared,
		"palette": palette,
		"family_identity": family_identity,
		"visual_family": visual_family,
		"prefer_user_default": prefer_user_default,
		"suppress_automatic": suppress_automatic,
		"automatic_fallbacks": automatic_fallbacks,
		"candidate_ids": candidate_ids,
		"candidate_states": candidate_states,
		"default_variant": default_variant,
		"matching_mode": matching_mode,
		"cache_identity": cache_identity,
		"variant_fetch_ids": variant_fetch_ids,
		"default_fetch_definition": default_fetch_definition,
	}

static func sync_local_model_visual(host, model_id: int, appearance_index: int = -2) -> void:
	if host.model_imports == null or not host.pieces.has(model_id) or not host.state.units.has(model_id): return
	var request := resolve_visual_request(host, model_id, appearance_index)
	if request.is_empty(): return
	var unit: Dictionary = host.state.units[model_id]
	var definition := str(request.definition)
	appearance_index = int(request.appearance_index)
	var loadout_signature: Variant = request.loadout_signature
	var manual: Variant = request.manual
	var shared: Variant = request.shared
	var palette: Variant = request.palette
	var candidate_ids: Array[String] = request.candidate_ids
	var automatic_fallbacks: Array[String] = request.automatic_fallbacks
	var prefer_user_default := bool(request.prefer_user_default)
	var suppress_automatic := bool(request.suppress_automatic)
	var default_variant: Variant = request.default_variant
	var cache_identity := str(request.cache_identity)
	var piece: MeshInstance3D = host.pieces[model_id]
	if str(piece.get_meta("local_visual_identity", "")) == cache_identity:
		if not bool(piece.get_meta("imported_visual", false)) and str(piece.get_meta("local_visual_loadout_signature", "")) != loadout_signature:
			_refresh_procedural_silhouette(piece, unit)
		_sync_role_base_rim(host, piece, unit)
		piece.set_meta("local_visual_loadout_signature", loadout_signature)
		piece.set_meta("local_visual_appearance_index", appearance_index)
		return
	var old_visual := piece.get_node_or_null("LocalModelVisual")
	if old_visual != null:
		piece.remove_child(old_visual)
		old_visual.queue_free()
	var placeholder_shape := str(piece.get_meta("placeholder_shape", "circle"))
	var radius_val := float(unit.get("radius", 0.32))
	if placeholder_shape == "oval":
		piece.mesh = host.BoardPrimitives.oval_base_mesh(float(piece.get_meta("base_half_length", radius_val)), float(piece.get_meta("base_half_width", radius_val)), float(piece.get_meta("placeholder_height", 1.2)))
	elif placeholder_shape == "hull":
		var hl := float(piece.get_meta("base_half_length", radius_val))
		var hw := float(piece.get_meta("base_half_width", radius_val))
		piece.mesh = host.BoardPrimitives.box_mesh(Vector3(hl * 2.0, float(piece.get_meta("placeholder_height", 1.2)), hw * 2.0))
		var prow := piece.get_node_or_null("HullFacingCue")
		if prow != null: prow.visible = true
	else:
		piece.mesh = host.BoardPrimitives.cylinder_mesh(float(piece.get_meta("placeholder_top_radius", radius_val)), radius_val, float(piece.get_meta("placeholder_height", 1.2)))
	var appearance_probe := func(identity: String) -> Dictionary:
		var candidate_visual: Node3D = host.model_imports.visual_variant_for(identity, float(unit.get("radius", 0.0)))
		if candidate_visual != null:
			return {"ready": true, "availability": "ready", "visual": candidate_visual}
		var status: Dictionary = host.model_imports.visual_variant_status(identity, definition)
		var availability := str(status.get("state", "missing"))
		var reason := str(status.get("reason", "This local appearance could not be rendered."))
		if availability == "ready":
			availability = "conversion_failed"
			reason = "The imported model could not be rendered with this miniature's base."
		return {"ready": false, "availability": availability, "reason": reason}
	var default_probe := func(_identity: String) -> Dictionary:
		var default_visual: Node3D = host.model_imports.visual_for(definition, float(unit.get("radius", 0.0)))
		if default_visual != null:
			return {"ready": true, "availability": "ready", "visual": default_visual}
		var default_status: Dictionary = host.model_imports.visual_default_status(definition)
		var default_availability := str(default_status.get("state", "missing"))
		var default_reason := str(default_status.get("reason", "The datasheet default miniature could not be rendered."))
		if default_availability == "ready":
			default_availability = "conversion_failed"
			default_reason = "The datasheet default miniature could not be rendered with this model's base."
		return {"ready": false, "availability": default_availability, "reason": default_reason}
	var resolution: Variant = host.VisualResolver.resolve(
		manual,
		host._local_equipment_visual_variants(model_id, appearance_index),
		shared,
		palette,
		automatic_fallbacks,
		appearance_probe,
		default_variant,
		default_probe,
		prefer_user_default,
		suppress_automatic
	)
	var visual: Node3D = resolution.get("visual")
	var resolved_identity := str(resolution.get("variant_id", ""))
	if visual != null:
		if placeholder_shape == "oval":
			piece.mesh = host.BoardPrimitives.oval_base_mesh(float(piece.get_meta("base_half_length", radius_val)), float(piece.get_meta("base_half_width", radius_val)), 0.08)
		elif placeholder_shape == "hull":
			var hl := float(piece.get_meta("base_half_length", radius_val))
			var hw := float(piece.get_meta("base_half_width", radius_val))
			piece.mesh = host.BoardPrimitives.box_mesh(Vector3(hl * 2.0, 0.08, hw * 2.0))
			var prow := piece.get_node_or_null("HullFacingCue")
			if prow != null: prow.visible = false
		else:
			piece.mesh = host.BoardPrimitives.cylinder_mesh(radius_val, radius_val, 0.08)
		var visual_root := Node3D.new()
		visual_root.name = "LocalModelVisual"
		visual_root.position.y = 0.04
		visual_root.rotation.y = PI * 0.5 if unit.has("facing") else host._miniature_facing_rotation(int(unit.get("owner", 1)))
		piece.add_child(visual_root)
		visual_root.add_child(visual)
		piece.set_meta("imported_visual", true)
		var sil := piece.get_node_or_null("ProceduralSilhouette")
		if sil != null: sil.visible = false
	else:
		piece.set_meta("imported_visual", false)
		_refresh_procedural_silhouette(piece, unit)
	_sync_role_base_rim(host, piece, unit)
	piece.set_meta("local_visual_identity", cache_identity)
	piece.set_meta("local_visual_resolved", resolved_identity)
	piece.set_meta("local_visual_source", str(resolution.get("source", "built_in")))
	piece.set_meta("local_visual_availability", str(resolution.get("availability", "placeholder")))
	piece.set_meta("local_visual_rationale", str(resolution.get("rationale", "")))
	piece.set_meta("local_visual_warnings", resolution.get("warnings", []))
	piece.set_meta("local_visual_attempts", resolution.get("attempts", []))
	piece.set_meta("local_visual_loadout_signature", loadout_signature)
	piece.set_meta("local_visual_appearance_index", appearance_index)

static func _sync_role_base_rim(host, piece: MeshInstance3D, unit: Dictionary) -> void:
	var old_rim := piece.get_node_or_null("RoleBaseRim")
	if old_rim != null:
		piece.remove_child(old_rim)
		old_rim.queue_free()
	var show_rims := true
	if host.model_imports != null and host.model_imports.has_method("show_role_base_rims"):
		show_rims = bool(host.model_imports.show_role_base_rims())
	if not show_rims or not bool(piece.get_meta("imported_visual", false)):
		piece.set_meta("local_visual_role_rim", "")
		return
	var squad_id := int(unit.get("squad", -1))
	var squad_units: Array = []
	if squad_id >= 0 and host.state.get("units") is Dictionary:
		for candidate_val: Variant in host.state.units.values():
			if candidate_val is Dictionary and int(candidate_val.get("squad", -1)) == squad_id:
				squad_units.append(candidate_val)
	var rim_spec := ProceduralTokens.role_rim_spec(unit, squad_units)
	if rim_spec.is_empty():
		piece.set_meta("local_visual_role_rim", "")
		return
	var shape_kind := str(piece.get_meta("placeholder_shape", "circle"))
	var radius_val := float(unit.get("radius", 0.32))
	var hl := float(piece.get_meta("base_half_length", radius_val))
	var hw := float(piece.get_meta("base_half_width", radius_val))
	var rim := MeshInstance3D.new()
	rim.name = "RoleBaseRim"
	rim.mesh = host.BoardPrimitives.role_rim_mesh(shape_kind, radius_val, hl, hw)
	rim.material_override = host.BoardPrimitives.material(rim_spec.get("color", Color("e8bc62")))
	rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rim.position.y = 0.012
	piece.add_child(rim)
	piece.set_meta("local_visual_role_rim", str(rim_spec.get("kind", "")))

static func _refresh_procedural_silhouette(piece: MeshInstance3D, unit: Dictionary) -> void:
	var old_sil := piece.get_node_or_null("ProceduralSilhouette")
	if old_sil != null:
		piece.remove_child(old_sil)
		old_sil.queue_free()
	var token_color := Color("4a90c4") if int(unit.get("owner", 1)) == 1 else Color("c45b4a")
	var height := float(piece.get_meta("placeholder_height", 1.2))
	var radius := float(unit.get("radius", 0.32))
	var hl := float(piece.get_meta("base_half_length", radius))
	var hw := float(piece.get_meta("base_half_width", radius))
	var sil := ProceduralTokens.build_silhouette(unit, token_color, height * 0.5, radius, hl, hw)
	piece.add_child(sil)

static func show_board_feedback(host, model_id: int, message: String, tint: Color, hold: float = 0.0) -> void:
	if not host.pieces.has(model_id): return
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.01
	label.font_size = 60
	label.outline_size = 10
	label.outline_modulate = Color("10161b")
	label.modulate = tint
	label.text = message
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = host.pieces[model_id].position + Vector3(0, 1.55, 0)
	host.add_child(label)
	var effect_id := label.get_instance_id()
	var tween: Tween = host.create_tween()
	host.board_feedback_effects[effect_id] = {"label": label, "tween": tween}
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if hold > 0.0: tween.tween_interval(hold)
	tween.tween_property(label, "position:y", label.position.y + 0.65, 0.72)
	var faded := tint
	faded.a = 0.0
	tween.parallel().tween_property(label, "modulate", faded, 0.72)
	tween.tween_callback(func():
		host.board_feedback_effects.erase(effect_id)
		if is_instance_valid(label): label.queue_free()
	)

static func setup_section(host, parent: VBoxContainer, title_text: String, description: String = "") -> VBoxContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card_style: StyleBoxFlat = host.UiTheme.make_box(host.UiTokens.SURFACE_RAISED, host.UiTokens.border_default(), host.UiTokens.RADIUS_MD, 1, 14.0, 12.0)
	card.add_theme_stylebox_override("panel", card_style)
	parent.add_child(card)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	card.add_child(content)
	var heading := Label.new()
	heading.text = title_text
	host.UiTheme.apply_display_font(heading, 17, true)
	heading.add_theme_color_override("font_color", host.UiTokens.INK_PRIMARY)
	content.add_child(heading)
	if not description.is_empty():
		var caption := Label.new()
		caption.text = description
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		host.UiTheme.apply_text_style(caption, host.UiTokens.TEXT_CAPTION, "regular", host.UiTokens.INK_SECONDARY)
		content.add_child(caption)
	return content

static func sync_army_models_button(host, models_hidden: bool) -> void:
	if host.army_models_button == null:
		return
	host.army_models_button.text = "Show" if models_hidden else "Models"
	host.army_models_button.tooltip_text = "Show the models listed under every unit." if models_hidden else "Hide the models listed under every unit."

static func show_army_panel(host) -> void:
	host.army_panel_open = true
	host.compact_army_override = true
	host._layout_ui()

static func show_tactical_screen(host, content: Control, title: String) -> void:
	var return_focus: Variant = host.tactical_overlay_return_focus
	if host.tactical_overlay_content != null:
		host._close_tactical_screen()
	else:
		var focus_owner: Control = host.get_viewport().gui_get_focus_owner()
		if focus_owner is Control: return_focus = focus_owner
	host.tactical_overlay_return_focus = return_focus
	host.tactical_overlay_content = content
	host.tactical_overlay_title.text = title
	if host.get("ui_router") != null:
		var overlay_id := title.to_lower().strip_edges()
		if host.combat_enabled and content in [host.datasheet_details, host.history_scroll, host.mission_overview_scroll, host.help_scroll, host.diagnostics_scroll]:
			host.ui_router.set_drawer(overlay_id, return_focus if return_focus is Control else null)
		else:
			host.ui_router.set_modal(overlay_id, return_focus if return_focus is Control else null)
	if content != host.settings_panel:
		host.tactical_overlay_parent = content.get_parent()
		host.tactical_overlay_index = content.get_index()
	if content.get_parent() == null: host.tactical_overlay_body.add_child(content)
	else: content.reparent(host.tactical_overlay_body)
	content.visible = true
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.tactical_overlay.visible = true
	host._layout_ui()
	host._layout_tactical_overlay()
	if content == host.history_scroll: host._history_page(-1)
	host.call_deferred("_focus_tactical_screen", content)

static func open_history_screen(host) -> void:
	if not host.combat_enabled or host.history_scroll == null: return
	if host.history_panel != null:
		var can_export: bool = host.mode != "client" and (host.replay_controller == null or not host.replay_controller.active)
		host.history_panel.set_replay_actions_enabled(can_export, can_export)
		host.history_panel.show_replay_status("", false)
	host._show_tactical_screen(host.history_scroll, "BATTLE LOG  /  EVENTS + D6")

static func open_help_screen(host) -> void:
	if host.help_scroll == null: return
	host._show_tactical_screen(host.help_scroll, "FIELD GUIDE  /  HELP")
	host._refresh_first_session_guide()
	for control: Control in [host.health_overlay_toggle, host.board_feedback_toggle, host.auto_frame_toggle, host.log_toggle, host.event_log]:
		control.visible = false

static func open_match_diagnostics(host) -> void:
	if host.diagnostics_scroll != null:
		host._show_tactical_screen(host.diagnostics_scroll, "MATCH DIAGNOSTICS")

static func open_title_field_guide(host) -> void:
	if host.title_guide_scroll == null: return
	host._show_tactical_screen(host.title_guide_scroll, "FIELD GUIDE  /  BEFORE YOU PLAY")

static func open_saved_results(host) -> void:
	if host.saved_results_browser == null: return
	host.saved_results_browser.refresh_records()
	host._show_tactical_screen(host.saved_results_browser, "SAVED RESULTS  /  LOCAL MATCHES")

static func open_saved_matches(host) -> void:
	if host.saved_matches_browser == null: return
	var local_match_can_save: bool = host.combat_enabled and host.mode != "client" and host.state.get("phase", "") != "army_selection"
	host.saved_matches_browser.set_context(not host.combat_enabled, local_match_can_save, host.active_save_slot)
	host._show_tactical_screen(host.saved_matches_browser, "SAVED MATCHES  /  LOCAL SLOTS")

static func open_mission_overview(host) -> void:
	if not host.combat_enabled or host.mission_overview_scroll == null: return
	host._refresh_mission_overview()
	host._show_tactical_screen(host.mission_overview_scroll, "MISSION  /  OBJECTIVES + CONTROL")

static func open_settings_screen(host) -> void:
	host._sync_settings_from_applied()
	host._show_tactical_screen(host.settings_panel, "SETTINGS  /  DISPLAY + CONTROLS")

static func save_from_match_menu(host) -> void:
	if host.mode == "client":
		host.main_menu.show_status("The host is responsible for saving the match.")
		return
	if host.state.get("phase", "") == "army_selection":
		host.main_menu.show_status("Complete both army selections before saving.")
		return
	host._open_saved_matches()

static func update_control_binding_buttons(host) -> void:
	for action: String in host.settings_binding_buttons:
		var button: Button = host.settings_binding_buttons[action]
		button.text = "Press a key…" if host.pending_binding_action == action else host._control_key_label(int(host.control_draft.get(action, host.DEFAULT_CONTROL_BINDINGS[action])))
		button.tooltip_text = "Press to change this binding. Unmodified keys swap with another listed action; menu controls stay reserved. Escape cancels."

static func start_binding_capture(host, action: String) -> void:
	if action not in host.REBINDABLE_ACTIONS:
		return
	host.pending_binding_action = action
	host._update_control_binding_buttons()
	host.settings_notice.text = "Press an unmodified key for %s. Escape cancels; keys used by reserved menu controls are unavailable." % str(host.CONTROL_BINDING_LABELS[action])
	if host.settings_binding_buttons.has(action):
		(host.settings_binding_buttons[action] as Button).grab_focus()

static func sync_settings_from_applied(host) -> void:
	host.SettingsController.sync_settings_from_applied(host)

static func save_ui_preferences(host) -> Error:
	return host.SettingsController.save_ui_preferences(host)

static func selected_movement_elevation(host) -> float:
	if host.movement_elevation_choice == null or host.movement_elevation_choice.selected < 0: return 0.0
	var value: Variant = host.movement_elevation_choice.get_item_metadata(host.movement_elevation_choice.selected)
	return float(value) if value is int or value is float else 0.0

static func selected_contact_elevation(host) -> float:
	if host.contact_elevation_choice != null and host.contact_elevation_choice.selected >= 0:
		var value: Variant = host.contact_elevation_choice.get_item_metadata(host.contact_elevation_choice.selected)
		if value is int or value is float: return float(value)
	return float(host.state.units[host.selected].get("elevation", 0.0)) if host.state.units.has(host.selected) else 0.0

static func selected_unit_action_elevation(host, model: int) -> float:
	if not host.state.get("units", {}).has(model): return 0.0
	if host.unit_action_surface_choice != null and host.unit_action_surface_model == model and host.unit_action_surface_choice.selected >= 0:
		var value: Variant = host.unit_action_surface_choice.get_item_metadata(host.unit_action_surface_choice.selected)
		if value is int or value is float: return float(value)
	return float(host.state.units[model].get("elevation", 0.0))

static func open_blockers_help(host) -> void:
	host._open_help_screen()
	var scroll: Variant = host.blockers_reference.get_parent().get_parent() as ScrollContainer
	if scroll != null: scroll.set_deferred("scroll_vertical", 0)

static func sync_gameplay_workspace(host) -> void:
	if host.gameplay_scroll == null or host.command_panel_body == null or host.match_tabs == null: return
	if host.combat_enabled:
		if host.gameplay_scroll.get_parent() != host.command_panel_body:
			host.LayoutController.sync_match_tabs_visibility(host, true)
			host.gameplay_scroll.reparent(host.command_panel_body, false)
		if host.tactical_opportunity_label != null and host.tactical_opportunity_label.get_parent() == host.command_panel_body:
			host.command_panel_body.move_child(host.tactical_opportunity_label, 0)
		if host.round_receipt_panel != null and host.round_receipt_panel.get_parent() == host.command_panel_body:
			host.command_panel_body.move_child(host.round_receipt_panel, 1 if host.tactical_opportunity_label != null and host.tactical_opportunity_label.get_parent() == host.command_panel_body else 0)
		host.gameplay_scroll.visible = true
		if host.action_groups.has("phase"):
			var phase_dest: Node = host.command_panel_phase_slot if host.command_panel_phase_slot != null else host.command_panel_body
			if host.action_groups.phase.container.get_parent() != phase_dest:
				host.action_groups.phase.container.reparent(phase_dest, false)
			if host.command_panel_phase_divider != null:
				host.command_panel_phase_divider.visible = host.action_groups.phase.container.visible
	else:
		if host.command_panel_phase_divider != null:
			host.command_panel_phase_divider.visible = false
		if host.gameplay_scroll.get_parent() != host.match_tabs:
			host.gameplay_scroll.reparent(host.match_tabs, false)
			host.match_tabs.move_child(host.gameplay_scroll, mini(1, host.match_tabs.get_child_count() - 1))
		var header: Variant = host.sidebar_panel.get_child(0).get_child(0)
		if host.action_groups.has("phase") and host.action_groups.phase.container.get_parent() != header:
			host.action_groups.phase.container.reparent(header, false)
	host.LayoutController.sync_match_tabs_visibility(host)

static func open_home(host) -> void:
	if host.main_menu == null: return
	if host.get("ui_router") != null:
		host.ui_router.replace_route(host.UIRouter.ROUTE_HOME)
	host.attack_feedback.clear()
	host._stop_camera_motion()
	host.menu_return_tab = host.match_tabs.current_tab if host.match_tabs != null else 1
	if host.combat_enabled:
		host.main_menu.set_resume_state(true, "Return to the current match.", true)
	else:
		host._update_main_menu_resume_state()
	host.main_menu.set_in_match_mode(host.combat_enabled)
	host.main_menu.show_status("")
	host.main_menu.visible = true
	host._refresh_local_handoff()
	host.main_menu.focus_primary_action()
	host.sidebar_panel.visible = false
	host.guide_panel.visible = false
	host.combat_hud.visible = false
	host._layout_ui()

static func open_new_match_workspace(host) -> void:
	if host.combat_enabled: return
	host._show_tactical_screen(host.new_match_scroll, "NEW MATCH  /  CHOOSE YOUR SIDES")

static func open_menu_section(host, tab_index: int) -> void:
	if host.combat_enabled: return
	if tab_index == 2 or tab_index == 3:
		host.workshop_tabs.current_tab = 1 if tab_index == 2 else 0
		host._show_tactical_screen(host.workshop_scroll, "MINIATURE LIBRARY" if tab_index == 2 else "ARMY WORKSHOP")
		return
	if tab_index == 5:
		host._show_tactical_screen(host.tools_scroll, "TRAINING TOOLS")
		return
	host._dismiss_home(tab_index, false)

static func start_model_showcase(host) -> void:
	if host.model_imports == null or host.showcase_requested: return
	var definitions: Array[String] = []
	for profile: Dictionary in host.ModelShowcase.standard_profiles(): definitions.append(str(profile.definition))
	host.showcase_requested = true
	host.showcase_button.disabled = true
	host.showcase_cancel_button.visible = true
	host.showcase_progress.visible = true
	host.showcase_progress.max_value = maxf(1.0, float(definitions.size()))
	host.showcase_progress.value = float(host.model_imports.automatic_ready)
	host.showcase_status.text = "Preparing %d datasheets. The ForceOrg catalog will be requested if no local catalog is configured." % definitions.size()
	if not host.model_imports.prepare_armies(definitions):
		host.showcase_requested = false
		host.showcase_button.disabled = false
		host.showcase_cancel_button.visible = false
		host.showcase_progress.visible = host.model_imports.automatic_ready > 0
		host.showcase_status.text = "A manual model download is already running. Wait for it to finish, then try again."

static func model_preparation_status(host, message: String) -> void:
	if host.army_builder != null: host.army_builder.set_visual_status(message)
	if host.model_imports != null and host.showcase_progress != null and host.model_imports.automatic_total > 0:
		host.showcase_progress.visible = host.showcase_requested or host.model_imports.automatic_ready > 0
		host.showcase_progress.max_value = float(host.model_imports.automatic_total)
		host.showcase_progress.value = float(host.model_imports.automatic_ready)
	var lines := message.split("\n", false)
	var latest := str(lines[lines.size() - 1]) if not lines.is_empty() else message
	if host.local_visual_preflight_pending:
		if host.local_match_status != null: host.local_match_status.text = latest
		host._refresh_local_match_preparation_progress(true, latest)
	if host.showcase_status != null and (host.showcase_requested or host.model_showcase == null): host.showcase_status.text = latest
	if host.model_showcase != null and host.model_showcase.has_method("set_preparation_status"): host.model_showcase.set_preparation_status(latest)

static func model_preparation_finished(host, ready: int, total: int, summary: String) -> void:
	if host.showcase_progress != null:
		host.showcase_progress.visible = ready > 0 or host.showcase_requested
		host.showcase_progress.max_value = maxf(1.0, float(total))
		host.showcase_progress.value = float(ready)
	if host.showcase_status != null: host.showcase_status.text = "Prepared %d/%d datasheets. %s" % [ready, total, "The table is opening." if host.showcase_requested else "Press the button to inspect the catalog."]
	if host.local_visual_preflight_pending:
		host._refresh_local_match_preparation_progress(true)
		host.local_visual_preflight_pending = false
		if host.local_visual_preflight_digest != host._selected_army_visual_digest():
			host._refresh_local_match_preparation_progress(false)
			host.local_visuals_ready_for_launch = false
			var launch_label: Variant = "Start tactical training" if host.local_visual_preflight_tactical else ("Quick Match" if host.local_visual_preflight_quick_match else "Start configured match")
			host._set_visual_preflight_button(launch_label, false)
			if host.main_menu != null and host.local_visual_preflight_tactical: host.main_menu.show_status("Army selections changed while models were preparing. Start Tactical Training again to prepare the new selections.")
			if host.local_match_status != null: host.local_match_status.text = "Selections changed. Prepare the new choices before starting."
			return
		host.local_visuals_ready_for_launch = true
		var unavailable_appearances: Variant = maxi(0, host.model_imports.automatic_appearance_total - host.model_imports.automatic_appearance_ready)
		host.local_visual_preflight_succeeded = ready >= total
		if host.local_visual_preflight_succeeded:
			var readiness_caption := "Selected miniatures are ready · starting match"
			if unavailable_appearances > 0: readiness_caption = "%d appearance variants unavailable · using available fallbacks" % unavailable_appearances
			host._refresh_local_match_preparation_progress(true, readiness_caption, false, true)
			host._set_visual_preflight_button("Starting…", true)
			var ready_message: Variant = "Selected miniatures are ready locally. Starting Tactical Training…" if host.local_visual_preflight_tactical else ("Selected miniatures are ready locally. Starting Quick Match…" if host.local_visual_preflight_quick_match else "Selected miniatures are ready locally. Starting the match…")
			if unavailable_appearances > 0:
				ready_message = "%d unavailable appearance variants will use available shared or built-in miniatures. Starting %s…" % [unavailable_appearances, "Tactical Training" if host.local_visual_preflight_tactical else ("Quick Match" if host.local_visual_preflight_quick_match else "the match")]
			if host.local_match_status != null: host.local_match_status.text = ready_message
			host.call_deferred("_start_saved_match", true, host.local_visual_preflight_tactical, host.local_visual_preflight_quick_match)
		else:
			var appearance_ready: int = int(host.model_imports.automatic_appearance_ready)
			var appearance_total: int = int(host.model_imports.automatic_appearance_total)
			var all_ready := ready + appearance_ready
			var all_total := total + appearance_total
			var unavailable_units := maxi(0, total - ready)
			var unavailable_variants := maxi(0, appearance_total - appearance_ready)
			var completion_caption := "Preparation complete · %d/%d visual tasks ready. %d appearance variants unavailable; unit defaults are ready." % [mini(all_ready, all_total), all_total, unavailable_variants]
			if unavailable_units > 0:
				completion_caption = "Preparation complete · %d/%d visual tasks ready. %d unit defaults and %d appearance variants unavailable." % [mini(all_ready, all_total), all_total, unavailable_units, unavailable_variants]
			host._refresh_local_match_preparation_progress(true, completion_caption, false, true)
			host._set_visual_preflight_button("Start with available models", false, "Continue with built-in miniatures wherever a local model is unavailable.")
			var partial_message := "Some selected models were unavailable. Retry in Models / Import, or continue with built-in fallbacks."
			if host.local_match_status != null: host.local_match_status.text = partial_message
		return
	host._refresh_local_match_preparation_progress(false)
	if host.showcase_requested:
		host.showcase_requested = false
		host.showcase_button.disabled = false
		host.showcase_cancel_button.visible = false
		host._open_model_showcase()
	elif host.model_showcase != null:
		host.model_showcase.set_preparation_status("Prepared %d/%d datasheets. Missing files remain marked on the table." % [ready, total])
	elif host.combat_enabled:
		var partial: bool = ready < total or host.model_imports.automatic_appearance_ready < host.model_imports.automatic_appearance_total
		host.combat_hud.set_asset_warning("Some miniatures use built-in models.\nSee Tools → Diagnostics." if partial else "")

static func model_preparation_cancelled(host) -> void:
	if host.local_visual_preflight_pending:
		host.local_visual_preflight_pending = false
		host.local_visuals_ready_for_launch = true
		host.local_visual_preflight_digest = host._selected_army_visual_digest()
		host.local_visual_preflight_succeeded = false
		host._refresh_local_match_preparation_progress(false)
		host._set_visual_preflight_button("Start with available models", false, "Continue now with built-in miniatures wherever a local model is not ready.")
		var cancelled_message := "Model preparation cancelled. Start with available models or retry from Models / Import."
		if host.main_menu != null and host.local_visual_preflight_tactical: host.main_menu.show_status(cancelled_message)
		if host.local_match_status != null: host.local_match_status.text = cancelled_message
		return
	if host.combat_enabled and not host.local_visual_preflight_pending and not host.showcase_requested and host.model_showcase == null:
		host.combat_hud.set_asset_warning("Model preparation cancelled.\nSee Tools → Diagnostics.")

static func open_model_showcase(host) -> void:
	if host.model_showcase != null: return
	if host.tactical_overlay != null: host.tactical_overlay.visible = false
	if host.main_menu != null: host.main_menu.visible = false
	var showcase: Variant = host.ModelShowcase.new()
	showcase.model_imports = host.model_imports
	showcase.motion_enabled = host._board_motion_enabled()
	host.model_showcase = showcase
	host.add_child(showcase)
	showcase.close_requested.connect(host._close_model_showcase)

static func open_battlefield_editor(host) -> void:
	if host.battlefield_editor != null: return
	if host.tactical_overlay != null: host.tactical_overlay.visible = false
	if host.main_menu != null: host.main_menu.visible = false
	var editor := BattlefieldEditor.new()
	editor.motion_enabled = host._board_motion_enabled()
	host.battlefield_editor = editor
	host.add_child(editor)
	editor.close_requested.connect(host._close_battlefield_editor)
	editor.maps_changed.connect(func(): refresh_official_terrain_choices(host))
	host._layout_ui()

static func close_battlefield_editor(host) -> void:
	if host.battlefield_editor == null: return
	host.battlefield_editor.queue_free()
	host.battlefield_editor = null
	if host.camera != null: host.camera.make_current()
	if host.tactical_overlay != null and host.tactical_overlay_content != null:
		host.tactical_overlay.visible = true
	if host.main_menu != null and not host.combat_enabled:
		host.main_menu.visible = true
	host._layout_ui()
	refresh_official_terrain_choices(host)
	if host.main_menu != null and host.main_menu.visible:
		host.main_menu.focus_primary_action()

static func _append_picker_group(picker: OptionButton, entries: Array[Dictionary], separator_title: String) -> void:
	if entries.is_empty():
		return
	if picker.item_count > 0:
		picker.add_separator(separator_title)
	for entry: Dictionary in entries:
		picker.add_item(str(entry.label))
		picker.set_item_metadata(picker.item_count - 1, str(entry.id))

static func _populate_official_terrain_picker(host, layouts: Array[Dictionary]) -> void:
	if host.official_layout_choice == null:
		return
	var picker: OptionButton = host.official_layout_choice
	var prior_id := selected_official_terrain_layout(host)
	var slot_by_board: Dictionary = {}
	for rec: Dictionary in layouts:
		var rec_id := str(rec.get("board_id", ""))
		if not rec_id.is_empty():
			slot_by_board[rec_id] = str(rec.get("slot", ""))

	var recommended_entries: Array[Dictionary] = []
	var mirror_entries: Array[Dictionary] = []
	var cross_entries: Array[Dictionary] = []
	var single_entries: Array[Dictionary] = []
	var custom_entries: Array[Dictionary] = []
	var legacy_entries: Array[Dictionary] = []

	var all_options: Array[Dictionary] = host.Combat.Terrain.all_event_layout_options()
	var option_by_id: Dictionary = {}
	for option: Dictionary in all_options:
		option_by_id[str(option.id)] = option

	var pinned_ids: Dictionary = {}
	for rec: Dictionary in layouts:
		var rec_id := str(rec.get("board_id", ""))
		if rec_id.is_empty() or pinned_ids.has(rec_id) or not option_by_id.has(rec_id):
			continue
		pinned_ids[rec_id] = true
		var opt: Dictionary = option_by_id[rec_id]
		recommended_entries.append({
			"id": rec_id,
			"label": "[Recommended · %s] %s" % [str(rec.get("slot", "")), str(opt.label)],
		})

	for option: Dictionary in all_options:
		var bid := str(option.id)
		if pinned_ids.has(bid):
			continue
		var entry := {"id": bid, "label": str(option.label)}
		if bool(option.get("legacy_proxy", false)):
			legacy_entries.append(entry)
		elif "-mirror-" in bid:
			mirror_entries.append(entry)
		elif "-vs-" in bid:
			cross_entries.append(entry)
		else:
			single_entries.append(entry)

	host.official_custom_maps.clear()
	for custom: Dictionary in BattlefieldLibrary.list_playable_maps():
		if str(custom.deployment_map_id) not in BattlefieldMap.ca_deployment_map_ids():
			continue
		var layout_id := str(custom.layout_id)
		host.official_custom_maps[layout_id] = custom.map.duplicate(true)
		var label := "[Custom] %s" % str(custom.name)
		if slot_by_board.has(layout_id):
			label = "[Recommended · %s] %s" % [str(slot_by_board[layout_id]), label]
		custom_entries.append({"id": layout_id, "label": label})

	var desired: Array[Dictionary] = []
	for group_spec: Array in [
		["Recommended for Matchup", recommended_entries],
		["Mirror Layouts (15)", mirror_entries],
		["Cross-Disposition Layouts (30)", cross_entries],
		["Single-Map & Skirmish (7)", single_entries],
		["Custom Battlefields", custom_entries],
		["Legacy Proxies", legacy_entries],
	]:
		var sep_title := str(group_spec[0])
		var items: Array[Dictionary] = group_spec[1]
		if items.is_empty():
			continue
		if not desired.is_empty():
			desired.append({"sep": true, "label": sep_title, "id": ""})
		for item: Dictionary in items:
			desired.append(item)

	var unchanged := desired.size() == picker.item_count
	if unchanged:
		for idx: int in range(desired.size()):
			var row: Dictionary = desired[idx]
			if bool(row.get("sep", false)) != picker.is_item_separator(idx):
				unchanged = false
				break
			if not bool(row.get("sep", false)) and (str(picker.get_item_metadata(idx)) != str(row.id) or picker.get_item_text(idx) != str(row.label)):
				unchanged = false
				break
	if unchanged:
		return

	picker.clear()
	for row: Dictionary in desired:
		if bool(row.get("sep", false)):
			picker.add_separator(str(row.label))
		else:
			picker.add_item(str(row.label))
			picker.set_item_metadata(picker.item_count - 1, str(row.id))

	var target_index := -1
	var first_selectable := -1
	for index: int in range(picker.item_count):
		if picker.is_item_separator(index):
			continue
		if first_selectable < 0:
			first_selectable = index
		if str(picker.get_item_metadata(index)) == prior_id:
			target_index = index
			break
	if target_index < 0:
		target_index = maxi(0, first_selectable)
	if picker.item_count > 0:
		picker.select(target_index)
	host.official_terrain_layout = selected_official_terrain_layout(host)

static func refresh_official_terrain_choices(host) -> void:
	if host.official_layout_choice == null: return
	var recommended: Array[Dictionary] = recommended_layouts_for_host(host)
	_populate_official_terrain_picker(host, recommended)
	host._refresh_official_layout_preview()

static func selected_official_custom_battlefield(host) -> Dictionary:
	var layout_id := str(host._match_terrain_layout())
	if not BattlefieldMap.is_custom_layout_id(layout_id):
		return {}
	if host.official_custom_maps.has(layout_id):
		return host.official_custom_maps[layout_id].duplicate(true)
	var loaded := BattlefieldLibrary.load_map(layout_id)
	if str(loaded.get("error", "")).is_empty() and bool(loaded.get("validation", {}).get("valid", false)):
		return loaded.map.duplicate(true)
	return {}

static func update_main_menu_resume_state(host) -> void:
	if host.main_menu == null or host.combat_enabled: return
	var slots: Variant = host.MatchSave.existing_slots()
	host.recovery_offer = {}
	host.main_menu.set_recovery_notice("")
	var candidate: Variant = host.MatchRecovery.find()
	if not candidate.is_empty():
		var previous_slot: Variant = host.active_save_slot
		var previous_message: Variant = host.status.text
		host._set_active_save_slot(int(candidate.slot))
		host._load_match(false, true, candidate.saved)
		host.status.text = previous_message
		if host.resume_compatible:
			host.recovery_offer = {"pid": candidate.pid, "slot": candidate.slot}
			var checkpoint: Dictionary = candidate.saved.state
			var phase := str(checkpoint.get("phase", "")).replace("_", " ").capitalize()
			var decision_player := int(candidate.saved.get("decision_player", checkpoint.get("active", 1)))
			var decision := " · Player %d decides" % decision_player
			var attack: Dictionary = checkpoint.get("pending_attack", {})
			if attack.get("current", {}).get("phase", "") == "damage":
				decision += " · Damage allocation pending"
			elif not attack.is_empty(): decision += " · Attack resolution pending"
			var summary := "MATCH RECOVERY\nThe previous match closed unexpectedly.\nLast safe checkpoint · Round %d · %s%s" % [int(checkpoint.get("round", 1)), phase, decision]
			var rollback := int(candidate.revision) - int(checkpoint.revision)
			if rollback > 0:
				var lost_revisions := "1 saved revision" if rollback == 1 else "%d saved revisions" % rollback
				summary += "\nEarlier checkpoint available. Resuming rolls back %s." % lost_revisions
			var diagnostic := "Slot %d · Revision %d · Journal %s" % [int(candidate.slot), int(checkpoint.revision), str(candidate.saved.journal.id)]
			host.main_menu.set_resume_state(true)
			host.main_menu.set_recovery_notice(summary, slots.size() > 1, diagnostic)
			return
		if previous_slot == 0: host._set_no_active_save_slot()
		else: host._set_active_save_slot(previous_slot)
	if slots.is_empty():
		host.main_menu.set_resume_state(false, "No compatible saved match found.")
		return
	if slots.size() > 1 or int(slots[0]) != 1:
		host.main_menu.set_resume_state(true, "Choose a local save slot; compatibility is checked before loading.", false, slots.size())
		return
	var previous_status: Variant = host.status.text if host.status != null else ""
	host._set_active_save_slot(1)
	host._load_match(false, true)
	var issue: Variant = host.status.text
	var recovery_notice: Variant = issue if issue.contains("previous backup") else ""
	if host.status != null: host.status.text = previous_status
	host.main_menu.set_resume_state(true, issue if not host.resume_compatible else recovery_notice, false, slots.size())

static func update_guides(host) -> void:
	if host.guides == null or host.guide_label == null: return
	if not host.guides.visible:
		host.guide_label.text = "Range guides hidden."
		return
	host.guides.rebuild(host.state, host.selected, host.combat_enabled, host._local_player(), host._normalized_selected_models())
	host._update_hover_guides()

static func update_hover_guides(host) -> void:
	if host.guides == null or host.guide_label == null: return
	var hit: Variant = null
	var preview_elevation := -1.0
	if host.combat_enabled:
		if not host.state.pending_contact.is_empty(): preview_elevation = host._selected_contact_elevation()
		elif host.state.phase == "movement": preview_elevation = host._selected_movement_elevation()
	if host.get_viewport().gui_get_hovered_control() == null:
		var mouse: Vector2 = host.get_viewport().get_mouse_position()
		var hover_plane_height := preview_elevation if preview_elevation >= 0.0 else 0.0
		var world: Variant = Plane(Vector3.UP, hover_plane_height).intersects_ray(host.camera.project_ray_origin(mouse), host.camera.project_ray_normal(mouse))
		if world != null: hit = Vector2(world.x, world.z)
	var batch_models: Array[int] = host._normalized_selected_models()
	var pending_faction_hover: Dictionary = host.BoardViewController.pending_placement()
	var batch_mode: bool = batch_models.size() > 1 and hit != null and (not host.combat_enabled or str(host.state.get("phase", "")) in ["movement", "deployment"]) and host.state.get("pending_contact", {}).is_empty()
	if host.combat_enabled and not pending_faction_hover.is_empty() and hit != null:
		host.guides.preview_faction_placement(host.state, pending_faction_hover, hit as Vector2, host._local_player())
	elif batch_mode:
		var placements: Array[Dictionary] = host.BoardViewController.formation_placements(host, hit as Vector2, preview_elevation, float(host.group_preview_rotation))
		host.guides.preview_batch(host.state, placements, host.combat_enabled, host._local_player())
	else:
		host.guides.preview(host.state, host.selected, host.combat_enabled, host._local_player(), hit, preview_elevation, host._current_preview_facing())
	host.guide_label.text = host.guides.caption + ("\n" + host.guides.hover_caption if not host.guides.hover_caption.is_empty() else "")
	if host.placement_feedback.pinned and host.placement_feedback.destination_marker: host.guide_label.text += "\nA blocked footprint marks the rejected destination; off-screen targets move to the nearest visible edge."
	if hit != null and host.state.units.has(host.selected):
		if not host.guides.hover_error.is_empty():
			if not host.placement_feedback.pinned:
				var marker_elevation: Variant = preview_elevation if preview_elevation >= 0.0 else float(host.state.units[host.selected].get("elevation", 0.0))
				host.placement_feedback.show_reason(host.selected, hit, host.guides.hover_error, false, true, marker_elevation, host.guides.hover_error_code, host.guides.hover_recovery)
		elif host.guides.hover_valid or not host.placement_feedback.pinned:
			host._clear_placement_feedback()
	elif not host.placement_feedback.pinned:
		host._clear_placement_feedback()

static func selected_marine_detachment(host) -> String:
	return host._selected_marine_detachment_for(host.marine_detachment_choice)

static func selected_marine_detachment_for(host, picker: OptionButton) -> String:
	if picker == null or picker.selected < 0: return "gladius"
	var value: Variant = picker.get_item_metadata(picker.selected)
	return str(value) if value is String else "gladius"

static func selected_marine_detachments(host) -> Dictionary:
	return {1: host._selected_marine_detachment(), 2: host._selected_marine_detachment_for(host.marine_detachment_choice_p2)}

static func selected_marine_chapter_for(host, picker: OptionButton) -> String:
	if picker == null or picker.selected < 0: return ""
	var value: Variant = picker.get_item_metadata(picker.selected)
	return str(value).strip_edges().to_upper() if value is String else ""

static func selected_marine_chapters(host) -> Dictionary:
	if host.unit_abilities_choice != null and not host.unit_abilities_choice.button_pressed: return {1: "", 2: ""}
	return {1: host._selected_marine_chapter_for(host.marine_chapter_choice_p1), 2: host._selected_marine_chapter_for(host.marine_chapter_choice_p2)}

static func selected_official_terrain_layout(host) -> String:
	if host.official_layout_choice == null or host.official_layout_choice.selected < 0 or host.official_layout_choice.is_item_separator(host.official_layout_choice.selected):
		return host.Combat.Mission.DEFAULT_TERRAIN_LAYOUT
	var meta := str(host.official_layout_choice.get_item_metadata(host.official_layout_choice.selected))
	return meta if not meta.is_empty() else host.Combat.Mission.DEFAULT_TERRAIN_LAYOUT

static func selected_official_primary_mission(host, player: int = 1) -> String:
	var picker: OptionButton = host.official_primary_choice if player == 1 else host.official_primary_choice_p2
	if picker == null or picker.selected < 0: return "battlefield-dominance"
	return str(picker.get_item_metadata(picker.selected))

static func selected_official_primary_missions(host) -> Dictionary:
	return {1: host._selected_official_primary_mission(1), 2: host._selected_official_primary_mission(2)}

static func selected_official_primary_overrides(host) -> Dictionary:
	if host.official_primary_matchup_default_p1 == null or host.official_primary_matchup_default_p2 == null: return {1: true, 2: true}
	return {1: not host.official_primary_matchup_default_p1.button_pressed, 2: not host.official_primary_matchup_default_p2.button_pressed}

static func selected_official_force_disposition(host, player: int = 1) -> String:
	var picker: OptionButton = host.official_force_disposition_choice_p1 if player == 1 else host.official_force_disposition_choice_p2
	if picker == null or picker.selected < 0: return "take-and-hold"
	return str(picker.get_item_metadata(picker.selected))

static func selected_official_force_dispositions(host) -> Dictionary:
	if host.checked_rosters_choice == null or not host.checked_rosters_choice.button_pressed: return {}
	if host.official_mission_choice == null or not host.official_mission_choice.button_pressed: return {}
	return {1: host._selected_official_force_disposition(1), 2: host._selected_official_force_disposition(2)}

static func selected_official_secondary_pair(host) -> String:
	var ui: Dictionary = host.official_mission_ui
	var mode_picker: OptionButton = ui.get("secondary_mode_choice", null)
	if mode_picker != null and mode_picker.selected >= 0 and str(mode_picker.get_item_metadata(mode_picker.selected)) == "tactical":
		return host.Combat.Mission.DEFAULT_SECONDARY_PAIR
	var custom_toggle: CheckBox = ui.get("custom_secondary_toggle", null)
	if custom_toggle != null and custom_toggle.button_pressed:
		var picker_a: OptionButton = ui.get("secondary_card_a", null)
		var picker_b: OptionButton = ui.get("secondary_card_b", null)
		if picker_a != null and picker_b != null and picker_a.selected >= 0 and picker_b.selected >= 0:
			return host.Combat.Mission.MissionDeck.canonical_pair_id(str(picker_a.get_item_metadata(picker_a.selected)), str(picker_b.get_item_metadata(picker_b.selected)), host.Combat.Mission.SECONDARY_PAIRS)
	if host.official_secondary_choice == null or host.official_secondary_choice.selected < 0: return host.Combat.Mission.DEFAULT_SECONDARY_PAIR
	return str(host.official_secondary_choice.get_item_metadata(host.official_secondary_choice.selected))

static func selected_official_m8_options(host) -> Dictionary:
	var extra: Dictionary = {}
	var ui: Dictionary = host.official_mission_ui
	var mode_picker: OptionButton = ui.get("secondary_mode_choice", null)
	var sec_mode := str(mode_picker.get_item_metadata(mode_picker.selected)) if mode_picker != null and mode_picker.selected >= 0 else "fixed"
	if sec_mode == "tactical":
		extra["secondary_mode"] = "tactical"
		var seed_input: SpinBox = ui.get("tactical_seed_input", null)
		extra["tactical_deck_seed"] = int(seed_input.value) if seed_input != null else 1
	else:
		var custom_toggle: CheckBox = ui.get("custom_secondary_toggle", null)
		if custom_toggle != null and custom_toggle.button_pressed:
			var picker_a: OptionButton = ui.get("secondary_card_a", null)
			var picker_b: OptionButton = ui.get("secondary_card_b", null)
			if picker_a != null and picker_b != null and picker_a.selected >= 0 and picker_b.selected >= 0:
				var cards := [str(picker_a.get_item_metadata(picker_a.selected)), str(picker_b.get_item_metadata(picker_b.selected))]
				extra["secondary_cards"] = cards
				extra["secondary_pair"] = host.Combat.Mission.MissionDeck.canonical_pair_id(cards[0], cards[1], host.Combat.Mission.SECONDARY_PAIRS)
	var twist_picker: OptionButton = ui.get("twist_choice", null)
	if twist_picker != null and twist_picker.selected >= 0:
		var twist_id := str(twist_picker.get_item_metadata(twist_picker.selected))
		if twist_id != "none" and not twist_id.is_empty():
			extra["mission_twist"] = twist_id
	var underdog_box: CheckBox = ui.get("underdog_choice", null)
	if underdog_box != null and underdog_box.button_pressed:
		extra["underdog_bonus"] = true
	var sealed_sim_box: CheckBox = ui.get("sealed_simultaneous_choice", null)
	var use_sealed: bool = bool(host._sealed_force_disposition_reveal_available())
	if use_sealed and ((sealed_sim_box != null and sealed_sim_box.button_pressed) or host.mode == "host"):
		extra["simultaneous_sealed_disposition"] = true
	return extra

static func apply_official_m8_options(host, options: Dictionary) -> void:
	var ui: Dictionary = host.official_mission_ui
	if ui.is_empty(): return
	var mode_picker: OptionButton = ui.get("secondary_mode_choice", null)
	var sec_mode := str(options.get("secondary_mode", "fixed"))
	if mode_picker != null:
		for i in range(mode_picker.item_count):
			if str(mode_picker.get_item_metadata(i)) == sec_mode:
				mode_picker.select(i)
				break
	var seed_input: SpinBox = ui.get("tactical_seed_input", null)
	if seed_input != null:
		seed_input.value = float(int(options.get("tactical_deck_seed", 1)))
	var custom_toggle: CheckBox = ui.get("custom_secondary_toggle", null)
	var raw_cards: Variant = options.get("secondary_cards", null)
	var cards_arr: Array = raw_cards if raw_cards is Array else (raw_cards.get(1, raw_cards.get("1", [])) if raw_cards is Dictionary else [])
	if custom_toggle != null:
		var has_custom := cards_arr.size() == 2 and sec_mode == "fixed"
		custom_toggle.set_pressed_no_signal(has_custom)
		if has_custom:
			var picker_a: OptionButton = ui.get("secondary_card_a", null)
			var picker_b: OptionButton = ui.get("secondary_card_b", null)
			for pair in [[picker_a, str(cards_arr[0])], [picker_b, str(cards_arr[1])]]:
				if pair[0] != null:
					for i in range(pair[0].item_count):
						if str(pair[0].get_item_metadata(i)) == pair[1]:
							pair[0].select(i)
							break
	var twist_picker: OptionButton = ui.get("twist_choice", null)
	var twist_id := str(options.get("mission_twist", "none"))
	if twist_picker != null:
		for i in range(twist_picker.item_count):
			if str(twist_picker.get_item_metadata(i)) == twist_id:
				twist_picker.select(i)
				break
	var underdog_box: CheckBox = ui.get("underdog_choice", null)
	if underdog_box != null:
		underdog_box.set_pressed_no_signal(bool(options.get("underdog_bonus", false)))
	var sealed_sim_box: CheckBox = ui.get("sealed_simultaneous_choice", null)
	if sealed_sim_box != null:
		sealed_sim_box.set_pressed_no_signal(bool(options.get("simultaneous_sealed_disposition", false)))

static func start_guided_first_session(host) -> void:
	if host.local_visual_preflight_pending:
		host._cancel_local_visual_preparation()
		return
	if host.mode != "local":
		host.status.text = "Start the guided sample locally before connecting to a LAN match."
		return
	# Respect the player's model-download choice (first-run prompt / settings):
	# tactical training prepares visuals that are already available locally
	# and otherwise starts immediately with built-in miniatures, instead of
	# silently re-enabling downloads the player declined.
	host.guided_first_session = false
	host.checked_rosters_choice.set_pressed_no_signal(false)
	host.official_mission_choice.set_pressed_no_signal(false)
	host._refresh_official_layout_controls()
	host.unit_abilities_choice.set_pressed_no_signal(true)
	host.combat_doctrines_choice.set_pressed_no_signal(true)
	host.awakened_dynasty_choice.set_pressed_no_signal(false)
	host.reanimation_protocols_choice.set_pressed_no_signal(false)
	host.marine_detachment_choice.select(0)
	host.marine_detachment_choice_p2.select(0)
	host.stratagem_choice.set_pressed_no_signal(true)
	host.reroll_choice.set_pressed_no_signal(true)
	host.attack_reroll_choice.set_pressed_no_signal(true)
	host.save_reroll_choice.set_pressed_no_signal(true)
	host.damage_reroll_choice.set_pressed_no_signal(true)
	host.hazard_reroll_choice.set_pressed_no_signal(true)
	host.count_reroll_choice.set_pressed_no_signal(true)
	host.escape_reroll_choice.set_pressed_no_signal(true)
	host.equipment_choice.set_pressed_no_signal(false)
	host.hail_of_bolts_choice.set_pressed_no_signal(false)
	host.oath_of_moment_choice.set_pressed_no_signal(false)
	host.objective_secured_choice.set_pressed_no_signal(false)
	host.implacable_eradication_choice.set_pressed_no_signal(false)
	host.defender_choice.set_pressed_no_signal(true)
	host._refresh_army_choices()
	for owner: int in [1, 2]:
		var assault: Variant = (owner == 2) != host.training_swap_sides
		var wanted: String = host.TrainingRoster.Tactical.ASSAULT_ID if assault else host.TrainingRoster.Tactical.FIRE_ID
		var picker: OptionButton = host.saved_army_pickers[owner]
		var found := false
		for index in range(picker.item_count):
			var list: Variant = picker.get_item_metadata(index)
			if list is Dictionary and str(list.get("id", "")) == wanted:
				picker.select(index)
				found = true
				break
		if not found:
			host.status.text = "The tactical training list is unavailable for Player %d. Prepare the current local catalog and try again; no historical data will be substituted." % owner
			return
	if host.model_imports != null and host.model_imports.catalog.get("entries", []).is_empty() and (host.auto_models == null or host.auto_models.button_pressed):
		host._set_tactical_launch_button("Matching training miniatures…", true)
		if host.main_menu != null: host.main_menu.show_status("Checking the local model catalog for a shared visual group for each force…")
		var catalog_issue: String = await host._load_tactical_visual_catalog()
		if not is_instance_valid(host): return
		if not catalog_issue.is_empty() and host.main_menu != null:
			host.main_menu.show_status("The local catalog could not be used for group matching. Tactical training will use normal miniature preparation.")
	host._apply_tactical_visual_palettes()
	host._start_saved_match(true, true)

static func save_selected_army(host, owner: int) -> void:
	var list: Variant = host._picked_army(owner)
	if list.is_empty(): return
	list.id = ""
	var result: Dictionary = host.army_builder.store.save_list(list)
	host.status.text = result.error if not result.error.is_empty() else "Copy saved to the active profile. Open Armies to edit it."
	host.army_builder._render_profiles()
	host._refresh_army_choices()

static func selected_army_declarations(host) -> Dictionary:
	var declarations := {}
	for owner in [1, 2]:
		var list: Variant = host._picked_army(owner)
		var model_id := str(list.get("warlord_model_id", ""))
		var assignments: Array = list.get("leader_assignments", []) if list.get("leader_assignments", []) is Array else []
		if model_id.is_empty() and assignments.is_empty(): continue
		var report: Variant = host._saved_army_report(owner)
		if not str(report.get("error", "")).is_empty(): return {"error": str(report.error)}
		var mapped: Variant = host.TrainingRoster.stable_formation_declaration(list, {"models": report.get("local_model_refs", {}), "copies": report.get("local_copy_refs", {})})
		if not str(mapped.get("error", "")).is_empty(): return {"error": "Player %d: %s" % [owner, str(mapped.error)]}
		if not mapped.declaration.is_empty(): declarations[owner] = mapped.declaration
	return {"error": "", "declarations": declarations}

static func open_saved_army_workshop(host) -> void:
	if host.combat_enabled or host.workshop_tabs == null or host.workshop_scroll == null: return
	host.workshop_tabs.current_tab = 0
	host._show_tactical_screen(host.workshop_scroll, "ARMY WORKSHOP")

static func selected_army_visual_digest(host) -> String:
	var selected_lists: Array = []
	for owner: int in [1, 2]: selected_lists.append(host._picked_army(owner))
	return JSON.stringify({"lists": selected_lists, "swapped": host.training_swap_sides}).sha256_text()

static func start_quick_match(host) -> void:
	host._start_saved_match(true, false, true)

static func start_saved_match(host, local_match: bool = true, tactical_training: bool = false, quick_match: bool = false) -> void:
	SavedMatchLauncher.start(host, local_match, tactical_training, quick_match)

static func open_classic_battles_dialog(host: Object, initial_tab: int = 0, faction_filter: String = "", context: String = "new_match") -> void:
	var dialog: Variant = host.get("classic_battles_dialog")
	if dialog is Control:
		var dialog_control: Control = dialog
		dialog_control.call("open_dialog", initial_tab, faction_filter, context)

static func _select_saved_army_list(host: Object, owner: int, list_id: String) -> bool:
	var pickers: Variant = host.get("saved_army_pickers")
	if not pickers is Dictionary:
		return false
	var pickers_dict: Dictionary = pickers
	var picker_var: Variant = pickers_dict.get(owner, null)
	if not picker_var is OptionButton:
		return false
	var picker: OptionButton = picker_var
	for index in range(picker.item_count):
		var meta: Variant = picker.get_item_metadata(index)
		if meta is Dictionary:
			var meta_dict: Dictionary = meta
			if str(meta_dict.get("id", "")) == list_id:
				picker.select(index)
				return true
	return false

static func _host_status(host: Object, message: String) -> void:
	var status: Variant = host.get("status")
	if status is Label:
		var status_label: Label = status
		status_label.text = message

static func _host_check_box(host: Object, property_name: String) -> CheckBox:
	var value: Variant = host.get(property_name)
	if value is CheckBox:
		var check_box: CheckBox = value
		return check_box
	return null

static func _host_option_button(host: Object, property_name: String) -> OptionButton:
	var value: Variant = host.get(property_name)
	if value is OptionButton:
		var option_button: OptionButton = value
		return option_button
	return null

static func _set_host_toggle(host: Object, property_name: String, pressed: bool) -> void:
	var value: Variant = host.get(property_name)
	if value is CheckBox:
		var box: CheckBox = value
		box.set_pressed_no_signal(pressed)

static func _prepare_classic_mission_controls(host: Object, options: Dictionary, official_mission: bool) -> void:
	var primary_id := str(options.get("primary_mission", "battlefield-dominance"))
	var secondary_pair := str(options.get("secondary_pair", "engage-assassination"))
	var ui_value: Variant = host.get("official_mission_ui")
	if ui_value is Dictionary:
		var ui: Dictionary = ui_value
		var mode_value: Variant = ui.get("secondary_mode_choice", null)
		if mode_value is OptionButton:
			var mode_picker: OptionButton = mode_value
			for index: int in range(mode_picker.item_count):
				if str(mode_picker.get_item_metadata(index)) == "fixed":
					mode_picker.select(index)
					break
		var custom_value: Variant = ui.get("custom_secondary_toggle", null)
		if custom_value is CheckBox:
			var custom_toggle: CheckBox = custom_value
			custom_toggle.set_pressed_no_signal(false)
		var twist_value: Variant = ui.get("twist_choice", null)
		if twist_value is OptionButton:
			var twist_picker: OptionButton = twist_value
			var none_index := 0
			for index: int in range(twist_picker.item_count):
				if str(twist_picker.get_item_metadata(index)) == "none":
					none_index = index
					break
			twist_picker.select(none_index)
		var underdog_value: Variant = ui.get("underdog_choice", null)
		if underdog_value is CheckBox:
			var underdog: CheckBox = underdog_value
			underdog.set_pressed_no_signal(false)
		var sealed_value: Variant = ui.get("sealed_simultaneous_choice", null)
		if sealed_value is CheckBox:
			var sealed: CheckBox = sealed_value
			sealed.set_pressed_no_signal(false)
	host.call("_select_official_primary_missions", {1: primary_id, 2: primary_id})
	host.call("_select_official_primary_overrides", {1: true, 2: true})
	host.call("_select_official_secondary_pair", secondary_pair)
	if not official_mission:
		host.call("_refresh_official_layout_preview")

static func apply_classic_battle_to_setup(host: Object, battle_id: String, swapped: bool = false, solo_ai: bool = false) -> Dictionary:
	var config: Dictionary = ClassicFormations.battle_launch_config(battle_id, swapped)
	if not str(config.get("error", "")).is_empty():
		_host_status(host, str(config.get("error", "Classic battle could not be loaded.")))
		return config
	var lists: Dictionary = config.get("lists", {}) if config.get("lists", {}) is Dictionary else {}
	var options: Dictionary = config.get("options", {}) if config.get("options", {}) is Dictionary else {}
	var marine_chapters: Dictionary = config.get("marine_chapters", {}) if config.get("marine_chapters", {}) is Dictionary else {}
	var marine_detachments: Dictionary = config.get("marine_detachments", {}) if config.get("marine_detachments", {}) is Dictionary else {}
	var terrain_layout := str(config.get("terrain_layout", "terrain-11e-v1"))
	var official_mission := bool(config.get("official_mission", false))
	var chapter_pickers: Array[OptionButton] = [_host_option_button(host, "marine_chapter_choice_p1"), _host_option_button(host, "marine_chapter_choice_p2")]
	var det_pickers: Array[OptionButton] = [_host_option_button(host, "marine_detachment_choice"), _host_option_button(host, "marine_detachment_choice_p2")]
	for owner: int in [1, 2]:
		var list: Dictionary = lists.get(owner, {}) if lists.get(owner, {}) is Dictionary else {}
		_select_saved_army_list(host, owner, str(list.get("id", "")))
		SavedMatchLauncher.sync_preset_detachment(host, owner)
		# A stale Chapter picker from a previous Marine selection is fatal for
		# a non-Marine roster, so always re-apply both owners' chapter context.
		var chapter_picker: OptionButton = chapter_pickers[owner - 1]
		if chapter_picker != null:
			var chapter_keyword := str(marine_chapters.get(owner, ""))
			if chapter_keyword.is_empty():
				chapter_picker.select(0)
			else:
				SavedMatchLauncher._select_picker_by_metadata(chapter_picker, chapter_keyword)
		# A stale Marine detachment picker (e.g. Vow-sworn Crusaders, which
		# requires a Black Templars context) also leaks into PreparedTraining
		# chapter resolution for a non-Marine owner, so re-apply both pickers.
		var marine_det_picker: OptionButton = det_pickers[owner - 1]
		if marine_det_picker != null:
			var det_value := str(marine_detachments.get(owner, "none"))
			if det_value == "none" or det_value.is_empty():
				marine_det_picker.select(0)
			else:
				SavedMatchLauncher._select_picker_by_metadata(marine_det_picker, det_value)
	host.set("terrain_layout", terrain_layout)
	host.call("_select_official_terrain_layout", terrain_layout)
	_prepare_classic_mission_controls(host, options, official_mission)
	# Mirror the authoritative PreparedTraining option dictionary into the
	# lobby controls so direct launch, review and load-into-setup all agree.
	var toggle_properties: Dictionary = {
		"manual_allocation": "defender_choice",
		"varied_equipment": "equipment_choice",
		"core_stratagems": "stratagem_choice",
		"movement_rerolls": "reroll_choice",
		"attack_rerolls": "attack_reroll_choice",
		"save_rerolls": "save_reroll_choice",
		"damage_rerolls": "damage_reroll_choice",
		"hazard_rerolls": "hazard_reroll_choice",
		"count_rerolls": "count_reroll_choice",
		"escape_rerolls": "escape_reroll_choice",
		"objective_secured": "objective_secured_choice",
		"implacable_eradication": "implacable_eradication_choice",
		"hail_of_bolts": "hail_of_bolts_choice",
		"oath_of_moment": "oath_of_moment_choice",
		"reanimation_protocols": "reanimation_protocols_choice",
		"combat_doctrines": "combat_doctrines_choice",
		"awakened_dynasty": "awakened_dynasty_choice",
		"unit_abilities": "unit_abilities_choice",
		"official_mission": "official_mission_choice",
		"checked_rosters": "checked_rosters_choice",
	}
	for option_key: String in toggle_properties:
		_set_host_toggle(host, str(toggle_properties[option_key]), bool(options.get(option_key, false)))
	var m11: Variant = host.get("m11_session")
	if m11 is Object:
		var m11_obj: Object = m11
		m11_obj.set("solo_ai_enabled", solo_ai)
		var ai_value: Variant = m11_obj.get("solo_ai_choice")
		if ai_value is CheckBox:
			var ai_choice: CheckBox = ai_value
			ai_choice.set_pressed_no_signal(solo_ai)
	host.call("_refresh_setup_option_controls")
	host.call("_refresh_official_layout_controls")
	host.call("_refresh_official_layout_preview")
	host.call("_review_saved_armies")
	open_new_match_workspace(host)
	var dialog: Variant = host.get("classic_battles_dialog")
	if dialog is Control:
		var dialog_control: Control = dialog
		dialog_control.call("close_dialog")
	return config

static func launch_classic_battle(host: Object, battle_id: String, swapped: bool = false, solo_ai: bool = false) -> void:
	var config: Dictionary = apply_classic_battle_to_setup(host, battle_id, swapped, solo_ai)
	if not str(config.get("error", "")).is_empty():
		return
	var dialog: Variant = host.get("classic_battles_dialog")
	if dialog is Control:
		var dialog_control: Control = dialog
		dialog_control.call("close_dialog")
	host.call("_start_saved_match", true, false, false)

static func assign_classic_formation(host: Object, owner: int, formation_id: String) -> void:
	var list: Dictionary = ClassicFormations.to_roster_list(formation_id)
	if not str(list.get("error", "")).is_empty():
		_host_status(host, str(list.get("error", "Formation could not be loaded.")))
		return
	if not _select_saved_army_list(host, owner, str(list.get("id", ""))):
		_host_status(host, "Formation %s is not available in the army picker." % formation_id)
		return
	SavedMatchLauncher.sync_preset_detachment(host, owner)
	if str(list.get("faction", "")) != "Space Marines":
		var stale_chapter_picker: OptionButton = _host_option_button(host, "marine_chapter_choice_p1" if owner == 1 else "marine_chapter_choice_p2")
		if stale_chapter_picker != null:
			stale_chapter_picker.select(0)
		var stale_det_picker: OptionButton = _host_option_button(host, "marine_detachment_choice" if owner == 1 else "marine_detachment_choice_p2")
		if stale_det_picker != null:
			stale_det_picker.select(0)
	if str(list.get("faction", "")) == "Space Marines":
		var doctrines_choice: CheckBox = _host_check_box(host, "combat_doctrines_choice")
		if doctrines_choice != null:
			doctrines_choice.button_pressed = true
	var abilities_choice: CheckBox = _host_check_box(host, "unit_abilities_choice")
	if abilities_choice != null:
		abilities_choice.button_pressed = true
	host.call("_review_saved_armies")

static func clone_classic_formation_to_builder(host: Object, formation_id: String) -> void:
	var builder: Variant = host.get("army_builder")
	if not builder is Object:
		return
	var builder_obj: Object = builder
	var dialog: Variant = host.get("classic_battles_dialog")
	if dialog is Control:
		var dialog_control: Control = dialog
		dialog_control.call("close_dialog")
	builder_obj.call("load_formation_template", formation_id)
	open_saved_army_workshop(host)

static func start_prepared_match(host, current_marine_templates: bool = false) -> void:
	if host.mode != "local": return
	host.local_visual_armies.clear()
	var use_sealed_reveal: Variant = host._sealed_force_disposition_reveal_available()
	var selected_force_dispositions: Variant = {} if use_sealed_reveal else host._selected_official_force_dispositions()
	var prepared_options := {
		"manual_allocation": host.defender_choice.button_pressed, "varied_equipment": host.equipment_choice.button_pressed,
		"core_stratagems": host.stratagem_choice.button_pressed, "movement_rerolls": host.reroll_choice.button_pressed,
		"attack_rerolls": host.attack_reroll_choice.button_pressed, "save_rerolls": host.save_reroll_choice.button_pressed,
		"damage_rerolls": host.damage_reroll_choice.button_pressed, "hazard_rerolls": host.hazard_reroll_choice.button_pressed,
		"escape_rerolls": host.escape_reroll_choice.button_pressed, "count_rerolls": host.count_reroll_choice.button_pressed,
		"objective_secured": host.objective_secured_choice.button_pressed, "implacable_eradication": host.implacable_eradication_choice.button_pressed,
		"hail_of_bolts": host.hail_of_bolts_choice.button_pressed, "oath_of_moment": host.oath_of_moment_choice.button_pressed,
		"reanimation_protocols": host.reanimation_protocols_choice.button_pressed, "combat_doctrines": host.combat_doctrines_choice.button_pressed,
		"marine_detachment": host._selected_marine_detachment() if host.combat_doctrines_choice.button_pressed else "none",
		"marine_detachments": host._selected_marine_detachments() if host.combat_doctrines_choice.button_pressed else {1: "none", 2: "none"},
		"marine_chapters": host._selected_marine_chapters(), "awakened_dynasty": host.awakened_dynasty_choice.button_pressed,
		"unit_abilities": host.unit_abilities_choice.button_pressed, "official_mission": host.official_mission_choice.button_pressed,
		"primary_mission": host._selected_official_primary_mission(), "primary_missions": host._selected_official_primary_missions(),
		"primary_overrides": host._selected_official_primary_overrides(), "force_dispositions": selected_force_dispositions,
		"secondary_pair": host._selected_official_secondary_pair(), "terrain_layout": host._match_terrain_layout(),
		"checked_rosters": host.checked_rosters_choice.button_pressed, "sealed_force_disposition_reveal": use_sealed_reveal
	}
	if host.official_mission_choice.button_pressed:
		prepared_options.merge(selected_official_m8_options(host), true)
	var custom_map := selected_official_custom_battlefield(host)
	if not custom_map.is_empty():
		prepared_options.custom_battlefield = custom_map
	if current_marine_templates:
		# Current-catalog templates use fixed sourced loadouts, and let the
		# prepared-match builder run without the legacy starter snapshot.
		prepared_options["varied_equipment"] = false
	var candidate: Variant = host.PreparedTraining.initial_state(prepared_options, {}, current_marine_templates)
	if candidate.has("error"):
		host.status.text = candidate.error
		return
	var save_target_notice: Variant = host._prepare_new_match_save_target()
	host.host_session = {}
	host.combat_enabled = true
	host.saved_army_mode = false
	host.prepared_match = true
	host.allocation_practice = false
	host.core_stratagems = host.stratagem_choice.button_pressed
	host.movement_rerolls = host.reroll_choice.button_pressed
	host.attack_rerolls = host.attack_reroll_choice.button_pressed
	host.save_rerolls = host.save_reroll_choice.button_pressed
	host.damage_rerolls = host.damage_reroll_choice.button_pressed
	host.hazard_rerolls = host.hazard_reroll_choice.button_pressed
	host.escape_rerolls = host.escape_reroll_choice.button_pressed
	host.count_rerolls = host.count_reroll_choice.button_pressed
	host.objective_secured = host.objective_secured_choice.button_pressed
	host.implacable_eradication = host.implacable_eradication_choice.button_pressed
	host.hail_of_bolts = host.hail_of_bolts_choice.button_pressed
	host.oath_of_moment = host.oath_of_moment_choice.button_pressed
	host.reanimation_protocols = host.reanimation_protocols_choice.button_pressed
	host.combat_doctrines = host.combat_doctrines_choice.button_pressed
	host.marine_detachment = host._selected_marine_detachment() if host.combat_doctrines else "none"
	host.marine_chapters = host._selected_marine_chapters()
	host.checked_rosters = host.checked_rosters_choice.button_pressed
	host.official_mission = host.official_mission_choice.button_pressed
	host.unit_abilities = host.unit_abilities_choice.button_pressed
	host.awakened_dynasty = host.awakened_dynasty_choice.button_pressed
	host.manual_allocation = host.defender_choice.button_pressed
	host.varied_equipment = bool(prepared_options.get("varied_equipment", false))
	host.state = candidate
	host.state.auto_advance_empty_phases = host.auto_advance_empty_phases_choice == null or host.auto_advance_empty_phases_choice.button_pressed
	host._reset_history()
	host.attack_draft = {}
	host.selected = host.Combat.living(host.state, host.Deployment.current(host.state))[0]
	host._spawn_pieces()
	host.status.text = "Selected CA mission ready. Resolve mission preparation before deployment; complete army legality remains unverified." if host.official_mission else "Custom prepared match. Deploy each unit, then play the five-round training mission. Complete army legality is not validated."
	if not save_target_notice.is_empty(): host.status.text += " " + save_target_notice
	host._refresh()

static func start_allocation_practice(host) -> void:
	host.local_visual_armies.clear()
	host.objective_secured = false
	host.implacable_eradication = false
	host.hail_of_bolts = false
	host.oath_of_moment = false
	host.reanimation_protocols = false
	host.combat_doctrines = false
	host.checked_rosters = false
	host.official_mission = false
	host.unit_abilities = false
	host.awakened_dynasty = false
	if host.mode != "local": return
	var candidate: Variant = host.TestBattlefield.apply(host.AllocationPractice.initial_state(host.damage_reroll_choice.button_pressed, host.count_reroll_choice.button_pressed))
	if candidate.has("error"):
		host.status.text = candidate.error
		return
	var save_target_notice: Variant = host._prepare_new_match_save_target()
	host.core_stratagems = host.damage_reroll_choice.button_pressed or host.count_reroll_choice.button_pressed
	host.movement_rerolls = false
	host.attack_rerolls = false
	host.save_rerolls = false
	host.damage_rerolls = host.damage_reroll_choice.button_pressed
	host.hazard_rerolls = false
	host.escape_rerolls = false
	host.count_rerolls = host.count_reroll_choice.button_pressed
	host.saved_army_mode = false
	host.prepared_match = false
	host.host_session = {}
	host.combat_enabled = true
	host.allocation_practice = true
	host.attack_draft = {}
	host.terrain_layout = host.Combat.Terrain.DEFAULT_LAYOUT
	host.mission_id = host.Combat.Objectives.TRAINING
	host.squads_per_side = 2
	host.manual_allocation = true
	host.varied_equipment = true
	host.defender_choice.button_pressed = true
	host.equipment_choice.button_pressed = true
	host.state = candidate
	host.state.auto_advance_empty_phases = host.auto_advance_empty_phases_choice == null or host.auto_advance_empty_phases_choice.button_pressed
	host._reset_history()
	host.selected = 100
	host._spawn_pieces()
	host.status.text = "Synthetic rules lab: select model 100 to attack mixed defenders. Precision, Feel No Pain and random A/D are practice profiles, not an army loadout."
	if host.damage_rerolls or host.count_rerolls: host.status.text += " Random-characteristic re-roll enabled; each player starts with 2 CP in this lab."
	if not save_target_notice.is_empty(): host.status.text += " " + save_target_notice
	host._dismiss_home(1)

static func start_objectives(host, unit_count: int = 1, layout_id: String = Combat.Terrain.DEFAULT_LAYOUT, current_marine_templates: bool = false) -> void:
	if host.mode != "local": return
	host.local_visual_armies.clear()
	# Current-catalog templates use fixed sourced loadouts (no varied
	# equipment) and need no legacy starter snapshot.
	var varied_equipment: bool = host.equipment_choice.button_pressed and not current_marine_templates
	var candidate: Variant = host.TestBattlefield.apply(host.Combat.initial_state(layout_id, host.Combat.Objectives.TRAINING, unit_count, host.defender_choice.button_pressed, varied_equipment, current_marine_templates))
	if candidate.has("error"):
		host.status.text = candidate.error
		return
	var save_target_notice: Variant = host._prepare_new_match_save_target()
	host.core_stratagems = false
	host.movement_rerolls = false
	host.attack_rerolls = false
	host.save_rerolls = false
	host.damage_rerolls = false
	host.hazard_rerolls = false
	host.escape_rerolls = false
	host.count_rerolls = false
	host.objective_secured = false
	host.implacable_eradication = false
	host.hail_of_bolts = false
	host.oath_of_moment = false
	host.reanimation_protocols = false
	host.combat_doctrines = false
	host.checked_rosters = false
	host.official_mission = false
	host.unit_abilities = false
	host.awakened_dynasty = false
	host.saved_army_mode = false
	host.prepared_match = false
	host.host_session = {}
	host.combat_enabled = true
	host.allocation_practice = false
	host.terrain_layout = layout_id
	host.mission_id = host.Combat.Objectives.TRAINING
	host.squads_per_side = unit_count
	host.manual_allocation = host.defender_choice.button_pressed
	host.varied_equipment = varied_equipment
	host.state = candidate
	host.state.auto_advance_empty_phases = host.auto_advance_empty_phases_choice == null or host.auto_advance_empty_phases_choice.button_pressed
	host._reset_history()
	host.selected = -1
	host._spawn_pieces()
	host.status.text = "Training · 1 VP per objective · 5 rounds."
	if layout_id == host.Combat.Terrain.MULTI_STOREY_PRACTICE_LAYOUT: host.status.text = "Training · 5 rounds · 3/6 in ruin. Vertical climb counts; high ground can use Plunging Fire."
	if not save_target_notice.is_empty(): host.status.text += " " + save_target_notice
	host._refresh()

static func unhandled_input(host, event: InputEvent) -> void:
	if host.get("confirm_modal") != null and host.confirm_modal.visible:
		if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed):
			host.confirm_modal.close_dialog()
			host.confirm_modal.cancelled.emit()
		host.get_viewport().set_input_as_handled()
		return
	if host.battlefield_editor != null:
		if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed):
			if host.battlefield_editor.placing_catalog_id.is_empty():
				host._close_battlefield_editor()
			else:
				host.battlefield_editor.cancel_placement()
		else:
			host.battlefield_editor.handle_input(event)
		host.get_viewport().set_input_as_handled()
		return
	if host.model_showcase != null:
		if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed):
			host._close_model_showcase()
		else:
			host.model_showcase.handle_input(event)
		host.get_viewport().set_input_as_handled()
		return
	if host.local_player_handoff != null and host.local_player_handoff.visible:
		host.get_viewport().set_input_as_handled()
		return
	if host._handle_pending_control_binding(event):
		host.get_viewport().set_input_as_handled()
		return
	if not host.BoardViewController.pending_placement().is_empty() and (event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed)):
		host.BoardViewController.clear_pending_placement(host)
		host.get_viewport().set_input_as_handled()
		return
	if host.tactical_overlay_content != null and event.is_action_pressed("ui_cancel"):
		host._close_tactical_screen()
		host.get_viewport().set_input_as_handled()
		return
	if host.tactical_overlay_content == host.datasheet_details and host._handle_datasheet_scroll_key(event):
		host.get_viewport().set_input_as_handled()
		return
	if host.tactical_overlay_content != null:
		host.get_viewport().set_input_as_handled()
		return
	if host.main_menu != null and host.main_menu.visible:
		if host.combat_enabled and event.is_action_pressed("ui_cancel"):
			host._dismiss_home(host.menu_return_tab if host.menu_return_tab > 0 else 1, false)
			host.get_viewport().set_input_as_handled()
		return
	if host.combat_enabled and event.is_action_pressed("ui_cancel"):
		if host.replay_controller != null and host.replay_controller.active:
			host.replay_controller.exit(host)
		else:
			host._open_home()
		host.get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(host.INPUT_INSPECT_DATASHEET, false):
		if not host._keyboard_choice_has_focus() and host.combat_enabled and host.state.units.has(host.selected):
			host._open_selected_datasheet()
			host.get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(host.INPUT_FOCUS_SELECTED_UNIT, false):
		if not host._keyboard_choice_has_focus():
			host._focus_selected_unit()
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and not key_event.ctrl_pressed and not key_event.alt_pressed and not key_event.meta_pressed and not host._keyboard_choice_has_focus():
			if key_event.shift_pressed and host._can_rotate_preview_facing():
				var step_deg := 15.0
				if key_event.keycode == KEY_Q or key_event.physical_keycode == KEY_Q:
					host._rotate_preview_facing(-step_deg)
					host.get_viewport().set_input_as_handled()
					return
				if key_event.keycode == KEY_E or key_event.physical_keycode == KEY_E:
					host._rotate_preview_facing(step_deg)
					host.get_viewport().set_input_as_handled()
					return
			if _handle_board_shortcut(host, key_event):
				host.get_viewport().set_input_as_handled()
				return
	if event is InputEventMouseMotion and host._marquee_pressing:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			host._marquee_pressing = false
			host._marquee_dragging = false
			host.BoardViewController.sync_marquee_overlay(host)
		else:
			host._marquee_current = event.position
			if not host._marquee_dragging and host._marquee_start.distance_to(host._marquee_current) > 6.0 and host.BoardViewController.marquee_allowed(host):
				host._marquee_dragging = true
			if host._marquee_dragging:
				host.BoardViewController.sync_marquee_overlay(host)
				host.get_viewport().set_input_as_handled()
				return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
		host._claim_manual_camera_control(false)
		if not host.orbit_angle_active:
			host.orbit_angle_target = host.angle
			host.orbit_angle_active = true
		host.orbit_angle_target -= event.relative.x * 0.006
		if not host._camera_smoothing_enabled():
			host.angle = wrapf(host.orbit_angle_target, -PI, PI)
			host.orbit_angle_active = false
			host._update_camera(true)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if host._marquee_pressing:
			var was_dragging: bool = host._marquee_dragging
			host._marquee_pressing = false
			host._marquee_dragging = false
			host.BoardViewController.sync_marquee_overlay(host)
			if was_dragging:
				var rect := Rect2(host._marquee_start, event.position - host._marquee_start).abs()
				var restricted: int = host.BoardViewController.marquee_restricted_squad(host)
				var picked: Dictionary = host.BoardViewController.models_in_screen_rect(host, rect, int(host._local_player()), restricted)
				var raw_models: Array = picked.get("models", [])
				if not raw_models.is_empty():
					var batch: Array[int] = []
					for m_val: Variant in raw_models: batch.append(int(m_val))
					host._clear_placement_feedback()
					host._set_batch_selection(batch, int(picked.get("primary", -1)))
					host._set_command_panel_open(true)
					host._refresh_for_selection()
				host.get_viewport().set_input_as_handled()
		return
	if not event is InputEventMouseButton or not event.pressed:
		return
	if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		var previous_target: Variant = host.wheel_zoom_target if host.wheel_zoom_target > 0.0 else host.zoom
		host._claim_manual_camera_control(false)
		var factor := 0.88 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 0.88
		host.wheel_zoom_target = clampf(previous_target * factor, host.CAMERA_MIN_ZOOM, host.DecisionCamera.max_zoom(host.state))
		if host._camera_board_area().has_point(event.position):
			var anchor: Variant = host.TableCameraMotion.ground_anchor(host.camera, event.position)
			var half: Vector2 = host.Rules.half_board(host.state)
			if anchor is Vector3 and absf(anchor.x) <= half.x and absf(anchor.z) <= half.y:
				host.wheel_zoom_anchor = anchor
		if not host._board_motion_enabled(): host._advance_wheel_zoom(0.0)
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		if host.m11_session != null and host.m11_session.handle_board_ping_click(host, event.position):
			return
		host._clear_placement_feedback()
		var picked_id: int = host._pick_model_from_screen(event.position)
		if event.double_click and picked_id >= 0 and host.BoardViewController.marquee_allowed(host):
			var picked_unit: Dictionary = host.state.units.get(picked_id, {})
			if not host.combat_enabled or int(picked_unit.get("owner", -1)) == int(host._local_player()):
				var whole: Array[int] = host.BoardViewController.eligible_squad_models(host, int(picked_unit.get("squad", -1)))
				host._set_batch_selection(whole, picked_id)
				host._marquee_pressing = false
				host._marquee_dragging = false
				host._set_command_panel_open(true)
				host._refresh_for_selection()
				return
		if event.shift_pressed and picked_id >= 0 and host.BoardViewController.marquee_allowed(host):
			var picked_unit: Dictionary = host.state.units.get(picked_id, {})
			var current_batch: Array[int] = host._normalized_selected_models()
			var current_sq: int = int(host.state.units[host.selected].get("squad", -1)) if host.state.units.has(host.selected) else -1
			if not current_batch.is_empty() and int(picked_unit.get("squad", -2)) == current_sq:
				if current_batch.has(picked_id):
					current_batch.erase(picked_id)
				else:
					current_batch.append(picked_id)
				var next_primary := picked_id if current_batch.has(picked_id) else (current_batch[0] if not current_batch.is_empty() else -1)
				host._set_batch_selection(current_batch, next_primary)
			else:
				host._set_single_selection(picked_id)
		else:
			host._set_single_selection(picked_id)
		if host.BoardViewController.marquee_allowed(host) and not event.shift_pressed:
			host._marquee_pressing = true
			host._marquee_dragging = false
			host._marquee_start = event.position
			host._marquee_current = event.position
		if host.selected >= 0: host._set_command_panel_open(true)
		host._refresh_for_selection()
		return
	if event.button_index != MOUSE_BUTTON_RIGHT: return
	if (host.replay_controller != null and host.replay_controller.active) or (host.network_extensions != null and host.network_extensions.spectator_mode): return
	if host.m11_session != null and host.m11_session.solo_ai_enabled and host._match_actor() == host.m11_session.solo_ai_player: return
	var target_elevation := 0.0
	var movement_placement: bool = host.combat_enabled and host.state.phase == "movement" and host.state.pending_contact.is_empty() and host.Combat.UnitActions.pending(host.state).is_empty() and host.Combat.Reanimation.pending(host.state).is_empty()
	var contact_placement: bool = host.combat_enabled and not host.state.pending_contact.is_empty()
	var surge_surface_model := -1
	if host.combat_enabled and host.Combat.UnitAbilities.enabled(host.state) and host.unit_action_picker.is_visible_in_tree() and host.selected >= 0:
		var pending_kind: Variant = str(host.Combat.UnitActions.pending(host.state).get("kind", ""))
		if pending_kind in [host.Combat.UnitActions.HeresyRetribution.WINDOW, host.Combat.UnitActions.CrusaderSurge.WINDOW, host.Combat.UnitActions.CrusaderSurge.TARGET_WINDOW, host.Combat.UnitActions.CrusaderSurge.PLACEMENT]:
			for placement_choice: Dictionary in host._available_unit_choices(host._local_player()):
				if placement_choice.get("action", "") in ["heresy-retribution-place", "crusader-surge-place"] and int(placement_choice.get("model", -1)) == host.selected:
					surge_surface_model = host.selected
					break
	if movement_placement: target_elevation = host._selected_movement_elevation()
	elif contact_placement: target_elevation = host._selected_contact_elevation()
	elif surge_surface_model >= 0: target_elevation = host._selected_unit_action_elevation(surge_surface_model)
	var hit: Variant = Plane(Vector3.UP, target_elevation).intersects_ray(host.camera.project_ray_origin(event.position), host.camera.project_ray_normal(event.position))
	if hit == null:
		return
	var target := Vector2(hit.x, hit.z)
	# Human faction-action placement takes precedence over every other
	# right-click meaning while pending; submitting clears it first so a
	# rejected command never leaves a stale placement armed.
	var pending_faction: Dictionary = host.BoardViewController.pending_placement()
	if host.combat_enabled and not pending_faction.is_empty():
		var placement_params := {}
		if str(pending_faction.get("placement_mode", "")) == "direction":
			var centroid := Vector2.ZERO
			var counted := 0
			for unit_id: Variant in host.state.get("units", {}):
				var unit_dict: Dictionary = host.state.units[unit_id]
				if int(unit_dict.get("squad", -1)) == int(pending_faction.get("squad", -2)) and int(unit_dict.get("wounds", 0)) > 0:
					centroid += unit_dict.get("position", Vector2.ZERO)
					counted += 1
			if counted > 0:
				centroid /= float(counted)
				var direction_vec := target - centroid
				if direction_vec.length() > 0.001:
					placement_params["direction"] = direction_vec.normalized()
		else:
			placement_params["position"] = target
		host.BoardViewController.clear_pending_placement(host)
		host.MainCommandActions.apply_faction_interactive_action(host, pending_faction, placement_params)
		return
	if event.button_index == MOUSE_BUTTON_RIGHT:
		if host.combat_enabled and host.Combat.UnitAbilities.enabled(host.state) and (host.unit_action_picker.is_visible_in_tree() or host.doctrine_action_panel.is_visible_in_tree()) and host.unit_action_picker.selected >= 0:
			var ability: Dictionary = host.unit_action_picker.get_selected_metadata()
			if host.Combat.UnitActions.pending(host.state).get("kind", "") == "ingress":
				for choice: Dictionary in host._available_unit_choices(host._local_player()):
					if choice.action == "ingress-place" and choice.model == host.selected: ability = choice
			if host.Combat.UnitActions.pending(host.state).get("kind", "") == host.Combat.UnitActions.HeresyRetribution.WINDOW:
				for choice: Dictionary in host._available_unit_choices(host._local_player()):
					if choice.action == "heresy-retribution-place" and choice.model == host.selected: ability = choice
			if host.Combat.UnitActions.pending(host.state).get("kind", "") in [host.Combat.UnitActions.CrusaderSurge.WINDOW, host.Combat.UnitActions.CrusaderSurge.TARGET_WINDOW, host.Combat.UnitActions.CrusaderSurge.PLACEMENT]:
				for choice: Dictionary in host._available_unit_choices(host._local_player()):
					if choice.action == "crusader-surge-place" and choice.model == host.selected: ability = choice
			if ability.action in ["ingress-place", "scout-place", "homer", "heal-revive", "heal-place", "purgation-place", "transport-disembark-place", "heresy-retribution-place", "crusader-surge-place"]:
				host.unit_action_x.value = target.x
				host.unit_action_z.value = target.y
				var destination_elevation: Variant = host._selected_unit_action_elevation(int(ability.get("model", -1))) if ability.action in ["heresy-retribution-place", "crusader-surge-place"] else -1.0
				if host.mode == "client": host.request_unit_action.rpc_id(1, ability, target, host.state.revision, destination_elevation)
				else: host._apply_unit_action(host._local_player(), ability, target, host.state.revision, destination_elevation)
				return
		if host.combat_enabled and not host.Combat.Reanimation.pending(host.state).is_empty():
			host.reanimation_x.value = target.x
			host.reanimation_z.value = target.y
			host._request_reanimation("place")
			return
		var preview_facing := float(host._current_preview_facing())
		if host.combat_enabled and not host.state.pending_contact.is_empty():
			if host.mode == "client": host.request_contact_move.rpc_id(1, host.selected, target, host.state.revision, target_elevation, preview_facing)
			else: host._apply_contact_move(host._local_player(), host.selected, target, host.state.revision, target_elevation, preview_facing)
			return
		if host.combat_enabled and host.state.phase in ["shooting", "charge", "fight"]:
			var target_id: Variant = host._pick_model_from_screen(event.position)
			if not host.attack_draft.is_empty():
				if host.state.units.has(target_id):
					var index: Variant = host.plan_target.get_item_index(host.state.units[target_id].squad)
					if index >= 0:
						host.plan_target.select(index)
						host._assign_attack()
				return
			if host.state.phase == "charge":
				if host.mode == "client": host.request_charge.rpc_id(1, target_id, host.state.revision)
				else: host._apply_charge(host._local_player(), target_id, host.state.revision)
			elif host.state.phase == "fight":
				if host.mode == "client": host.request_fight.rpc_id(1, host.selected, target_id, host.state.revision)
				else: host._apply_fight(host._local_player(), host.selected, target_id, host.state.revision)
			elif host.mode == "client": host.request_attack.rpc_id(1, host.selected, target_id, host.state.revision, host.lethal_choice.button_pressed)
			else: host._apply_attack(host._local_player(), host.selected, target_id, host.state.revision, host.lethal_choice.button_pressed)
			return
		if host.combat_enabled and host.state.phase == "movement" and host.state.pending_move.is_empty() and host.take_to_skies_choice.button_pressed:
			host._request_begin_movement()
			return
		if host._normalized_selected_models().size() > 1 and (not host.combat_enabled or str(host.state.get("phase", "")) in ["movement", "deployment"]):
			var placements: Array[Dictionary] = host.BoardViewController.formation_placements(host, target, target_elevation, float(host.group_preview_rotation))
			if host.mode == "client":
				host.request_move_batch.rpc_id(1, placements, int(host.state.get("revision", -1)))
			else:
				host._apply_move_batch(host._local_player(), placements, int(host.state.get("revision", -1)))
			return
		if host.mode == "client":
			host.request_move.rpc_id(1, host.selected, target, int(host.state.get("revision", -1)), target_elevation, preview_facing)
		else:
			host._apply_move(host._local_player(), host.selected, target, int(host.state.get("revision", -1)), target_elevation, preview_facing)

static func open_selected_datasheet(host) -> void:
	if not host.combat_enabled or not host.state.units.has(host.selected): return
	var unit: Dictionary = host.state.units[host.selected]
	host.datasheet_details.scroll_vertical = 0
	host.datasheet_details.scroll_horizontal = 0
	host.datasheet_presented_model_id = host.selected
	host.datasheet_view.present(host._selected_datasheet_model(unit, host.state.squads[unit.squad]))
	host._show_tactical_screen(host.datasheet_details, "UNIT DATASHEET / MATCH PROFILE")

static func open_local_ability_reference_folder(host) -> void:
	var folder: Variant = ProjectSettings.globalize_path(host.LocalAbilityReference.USER_ROOT)
	if not DirAccess.dir_exists_absolute(folder):
		var create_error := DirAccess.make_dir_recursive_absolute(folder)
		if create_error != OK and not DirAccess.dir_exists_absolute(folder):
			host.datasheet_view.set_reference_folder_status("Could not create the local reference folder (%s). Copy its path to open or create it manually." % error_string(create_error), true)
			return
	var open_error := OS.shell_open(folder)
	if open_error == OK:
		host.datasheet_view.set_reference_folder_status("Folder opened. Copy a verified snapshot there, then select Reload local reference. Cross-file gaps appear as an incomplete-export warning.")
	else:
		host.datasheet_view.set_reference_folder_status("Could not open the folder (%s). Copy its path, then open or create it manually: %s" % [error_string(open_error), folder], true)

static func selected_datasheet_model(host, unit: Dictionary, squad: Dictionary, with_weapons: bool = true) -> Dictionary:
	var stats: Dictionary = squad.get("stats", {})
	var defense: Variant = host.Combat.Allocation.Groups.profile(host.state, host.selected)
	var attributes: Array = [
		{"label": "M", "value": host._required_stat_text(unit.get("movement", stats.get("movement_inches", 0))) + "\"", "help": "Movement"},
		{"label": "T", "value": host._required_stat_text(defense.get("toughness", stats.get("toughness", 0))), "help": "Toughness"},
		{"label": "Sv", "value": host._required_stat_text(defense.get("save_target", stats.get("save_target", 0))) + "+", "help": "Armour save"},
		{"label": "W", "value": host._required_stat_text(unit.get("max_wounds", stats.get("wounds", 0))), "help": "Wounds characteristic"},
		{"label": "Ld", "value": host._required_stat_text(stats.get("leadership_target", 0)) + "+", "help": "Leadership"},
		{"label": "OC", "value": str(host.Combat.Morale.objective_control(host.state, host.selected)), "help": "Current Objective Control"}]
	var chapter_rule_keywords: Array[String] = []
	var chapter_contexts: Dictionary = host.state.get("marine_chapters", {})
	var owner := int(unit.get("owner", -1))
	if str(chapter_contexts.get(owner, chapter_contexts.get(str(owner), ""))) == "DARK ANGELS":
		for keyword: String in ["DEATHWING", "RAVENWING"]:
			if keyword in unit.get("keywords", []): chapter_rule_keywords.append(keyword)
	var model: Variant = {"name": str(squad.name), "identity": "%s · %d/%d wounds remaining" % [host.ArmyList.model_label(host.state, host.selected), unit.wounds, unit.max_wounds], "attributes": attributes, "invulnerable": host._invulnerable_text(defense), "keywords": unit.get("keywords", []).duplicate(), "conditional_chapter_keywords": chapter_rule_keywords, "ranged": [], "melee": [], "abilities": [], "conditions": ""}
	if not with_weapons: return model
	var conditions: Array[String] = []
	if model.invulnerable != "—": conditions.append("Invulnerable save " + model.invulnerable)
	if squad.battle_shocked: conditions.append("Battle-shocked")
	if not unit.get("on_battlefield", true): conditions.append("Strategic Reserves")
	if unit.wounds <= 0: conditions.append("Destroyed")
	var prevention_rules: Variant = host.Combat.UnitPrevention.rules(host.state, host.selected)
	if prevention_rules is Array and not prevention_rules.is_empty(): conditions.append("Feel No Pain " + host.Combat.Attacks.Prevention.describe(prevention_rules))
	elif not prevention_rules is Array: conditions.append("Feel No Pain rules unresolved")
	model.conditions = " · ".join(conditions)
	for melee: bool in [false, true]:
		for option: Dictionary in host.Combat.AttackPlan.Equipment.choices(host.state, host.selected, melee):
			var weapon: Dictionary = option.get("stats", {})
			var keywords: Array[String] = []
			for key: String in weapon.get("keywords", {}):
				var value: Variant = weapon.keywords[key]
				if (value is bool and not value) or (value is int and value == 0) or (value is String and value.is_empty()): continue
				var keyword: Variant = str(host.KeywordGlossary.DEFINITIONS.get(key, {}).get("name", key.replace("-", " ").capitalize()))
				if value is int: keyword += " %d" % value
				elif value is String: keyword += " " + value
				keywords.append(keyword)
			model["melee" if melee else "ranged"].append({"name": str(option.get("label", "Weapon")), "range": "Melee" if melee else host._stat_text(weapon.get("range_inches", 0)) + "\"", "attacks": host._stat_text(weapon.get("attacks", "—")), "skill": host._stat_text(weapon.get("skill", 0)) + "+", "strength": host._stat_text(weapon.get("strength", 0)), "ap": host._stat_text(weapon.get("ap", 0)), "damage": host._stat_text(weapon.get("damage", "—")), "keywords": " · ".join(keywords)})
	var identity: Variant = host.Combat.UnitAbilities.identity(unit)
	var reference: Variant = host.LocalAbilityReference.for_identity(identity)
	model["ability_source"] = reference.source
	model["ability_source_issue"] = reference.issue
	model["ability_source_warning"] = reference.warning
	model["ability_rules"] = reference.abilities
	for ability: String in host.Combat.UnitAbilities.RULES.get(identity, []):
		var capability: Dictionary = preload("res://scripts/edition_11/capabilities.gd").KNOWN.get(ability, {})
		model.abilities.append({"name": str(capability.get("name", ability.replace("-", " ").capitalize())), "text": str(capability.get("scope", "Implementation details unavailable for this ability."))})
	if host.Combat.MarineEnhancements.flesh_is_weak_bearer(host.state, host.selected):
		model.abilities.append({"name": "The Flesh is Weak", "text": "The bearer has +1 Toughness and Feel No Pain 5+ against any wound."})
	return model

static func open_waiting_history(host) -> void:
	host._open_history_screen()

static func save_final_result(host, directory: String = MatchResult.DIRECTORY) -> Dictionary:
	var record: Variant = host.MatchResult.build(host.state, host.journal.checkpoint())
	var result: Variant = host.MatchResult.save(record, directory)
	host.match_result_panel.show_saved(result.path if result.error.is_empty() else "")
	host.match_result_panel.show_notice(result.error if not result.error.is_empty() else "Result saved locally.")
	return result

static func open_result_folder(host, path: String) -> void:
	if path.is_empty() or not FileAccess.file_exists(path):
		host.match_result_panel.show_notice("The saved result file is no longer available.")
		return
	var error := OS.shell_open(path.get_base_dir())
	if error != OK: host.match_result_panel.show_notice("Could not open the result folder (%d)." % error)

static func model_role_label(host, model: int) -> String:
	var unit: Dictionary = host.state.units[model]
	var label: Variant = host.ArmyList.model_label(host.state, model)
	if host.Combat.Allocation.Groups.character(unit): label += " · Character"
	return label

static func model_choice_label(host, model: int) -> String:
	var unit: Dictionary = host.state.units[model]
	return "%s • %s • %d/%d wounds" % [host.state.squads[unit.squad].name, host._model_role_label(model), unit.wounds, unit.max_wounds]

static func model_equipment_labels(host, model_id: int) -> Array[String]:
	var labels: Array[String] = []
	for melee: bool in [false, true]:
		for option: Dictionary in host.Combat.AttackPlan.Equipment.choices(host.state, model_id, melee):
			var weapon_label := str(option.get("label", "")).strip_edges()
			var label := ("Melee: " if melee else "Ranged: ") + weapon_label
			if not weapon_label.is_empty() and label not in labels: labels.append(label)
	return labels

static func selected_shooting_complete(host) -> bool:
	if not host.combat_enabled or host.state.phase != "shooting" or not host.attack_draft.is_empty(): return false
	if not host.state.units.has(host.selected) or host.state.units[host.selected].owner != host._match_actor(): return false
	if host.state.units[host.selected].wounds <= 0: return false
	return bool(host.state.squads[host.state.units[host.selected].squad].get("shot", false))

static func _collect_mission_markers(state: Dictionary) -> Dictionary:
	var raw_mission: Variant = state.get("mission", {})
	var mission: Dictionary = raw_mission if raw_mission is Dictionary else {}
	var tempting_out: Dictionary = {}
	var raw_tempting: Variant = mission.get("tempting_targets", {})
	if raw_tempting is Dictionary:
		var tempting_dict: Dictionary = raw_tempting
		for owner_key: Variant in tempting_dict:
			var obj_name := str(tempting_dict[owner_key])
			if not obj_name.is_empty():
				tempting_out[obj_name] = int(owner_key)
	var obj_badges: Dictionary = {}
	var area_badges: Dictionary = {}
	var store_labels := {
		"trapped": "Trapped",
		"decoyed": "Decoy",
		"triangulated": "Triangulated",
		"intel_markers": "Intel",
		"link_markers": "Vital Link",
		"locate_markers": "Located",
		"consecrated": "Consecrated",
		"vanguard_completed": "Vanguard",
	}
	for store_key: String in store_labels:
		var raw_store: Variant = mission.get(store_key, {})
		if not raw_store is Dictionary:
			continue
		var store_dict: Dictionary = raw_store
		for owner_var: Variant in store_dict:
			var list_var: Variant = store_dict[owner_var]
			if not list_var is Array:
				continue
			var items_arr: Array = list_var
			for item: Variant in items_arr:
				var label := "%s P%d" % [str(store_labels[store_key]), int(owner_var)]
				if item is Dictionary:
					var d: Dictionary = item
					if d.has("terrain_area"):
						var a_idx := int(d.get("terrain_area", -1))
						if a_idx >= 0:
							if not area_badges.has(a_idx): area_badges[a_idx] = []
							var area_list: Array = area_badges[a_idx]
							if label not in area_list: area_list.append(label)
					elif d.has("objective"):
						var o_idx := int(d.get("objective", -1))
						if o_idx >= 0:
							if not obj_badges.has(o_idx): obj_badges[o_idx] = []
							var obj_list: Array = obj_badges[o_idx]
							if label not in obj_list: obj_list.append(label)
				elif typeof(item) in [TYPE_INT, TYPE_FLOAT]:
					var o_idx2 := int(item)
					if o_idx2 >= 0:
						if not obj_badges.has(o_idx2): obj_badges[o_idx2] = []
						var obj_list2: Array = obj_badges[o_idx2]
						if label not in obj_list2: obj_list2.append(label)
	var sab_committed: Variant = mission.get("sabotage_committed_units", {})
	if sab_committed is Dictionary:
		var sab_dict: Dictionary = sab_committed
		for owner_var: Variant in sab_dict:
			var list_var: Variant = sab_dict[owner_var]
			if not list_var is Array:
				continue
			var sab_arr: Array = list_var
			for item: Variant in sab_arr:
				if item is Dictionary:
					var sab_item: Dictionary = item
					if sab_item.has("objective"):
						var o_idx3 := int(sab_item.get("objective", -1))
						if o_idx3 >= 0:
							if not obj_badges.has(o_idx3): obj_badges[o_idx3] = []
							var sab_list: Array = obj_badges[o_idx3]
							var s_label := "Sabotaged P%d" % int(owner_var)
							if s_label not in sab_list: sab_list.append(s_label)
	return {
		"tempting_targets": tempting_out,
		"objectives": obj_badges,
		"areas": area_badges,
	}

static func sync_terrain(host) -> void:
	if host.terrain_root == null: return
	if host._selection_refresh and not host.terrain_signature.is_empty(): return
	var areas: Array = host.Combat.Terrain.areas(host.state)
	var surfaces: Array = host.Combat.Terrain.surfaces(host.state)
	var objectives: Array = host.state.get("mission", {}).get("objectives", [])
	var terrain_dict: Dictionary = host.state.get("terrain", {}) if host.state.get("terrain", {}) is Dictionary else {}
	var visual_props: Array = terrain_dict.get("visual_props", [])
	var area_styles: Dictionary = terrain_dict.get("area_styles", {}) if terrain_dict.get("area_styles", {}) is Dictionary else {}
	var show_decorations := bool(host.get("terrain_decorations_enabled")) if host.get("terrain_decorations_enabled") != null else true
	var active_theme := _resolved_board_theme(host)
	var default_style := str(TerrainMaterials.board_theme_spec(active_theme).get("default_visual_style", "imperial_stone"))
	var mission_markers := _collect_mission_markers(host.state)
	var show_zones: bool = host.state.get("phase", "") == "deployment"
	var zones: Dictionary = host.state.get("deployment", {}).get("zones", {})
	var deployment_map_id := str(host.state.get("mission", {}).get("deployment_map_id", ""))
	if deployment_map_id.is_empty():
		deployment_map_id = host.Combat.Terrain.deployment_map_for_layout(str(terrain_dict.get("id", host.Combat.Terrain.DEFAULT_LAYOUT)))
	var territory_line: Dictionary = host.Combat.Mission.deployment_map_spec(deployment_map_id).get("territory_line", {})
	var obj_key := ""
	for obj: Variant in objectives:
		if obj is Dictionary:
			obj_key += "%s:%d:%d;" % [str(obj.get("name", "")), int(obj.get("controller", 0)), int(obj.get("secured", 0))]
	var marker_key := var_to_str(mission_markers) + "|" + active_theme + "|" + str(show_decorations)
	obj_key += "|" + marker_key
	if not host.terrain_signature.is_empty() and is_same(host._terrain_areas_ref, areas) and is_same(host._terrain_surfaces_ref, surfaces) and is_same(host._terrain_props_ref, visual_props) and is_same(host._terrain_zones_ref, zones) and host._terrain_show_zones == show_zones and host._terrain_objectives_key == obj_key:
		return
	var signature: Variant = var_to_str(areas) + var_to_str(surfaces) + var_to_str(objectives) + var_to_str(visual_props) + str(show_zones) + var_to_str(zones) + var_to_str(territory_line) + "|" + marker_key
	host._terrain_areas_ref = areas
	host._terrain_surfaces_ref = surfaces
	host._terrain_props_ref = visual_props
	host._terrain_zones_ref = zones
	host._terrain_show_zones = show_zones
	host._terrain_objectives_key = obj_key
	if signature == host.terrain_signature: return
	host.terrain_signature = signature
	host.terrain_annotations.clear()
	var fallback_board_size: Vector2 = host.Rules.half_board(host.state) * 2.0
	var board_size_value: Variant = host.state.get("board_size", fallback_board_size)
	TerrainRenderer.sync(host.terrain_root, {
		"areas": areas,
		"area_styles": area_styles,
		"default_visual_style": default_style,
		"surfaces": surfaces,
		"objectives": objectives,
		"mission_markers": mission_markers,
		"deployment_zones": zones,
		"show_deployment_zones": show_zones,
		"territory_line": territory_line,
		"board_size": board_size_value if board_size_value is Vector2 else fallback_board_size,
		"visual_props": visual_props,
		"show_decorations": show_decorations,
		"show_geometry_overlay": false,
		"show_annotations": true,
		"annotations_out": host.terrain_annotations,
		"stat_formatter": Callable(host, "_stat_text"),
	})

static func save_config(host) -> Dictionary:
	var saved_event_layout: Variant = str(host.state.get("mission", {}).get("terrain_layout", host._selected_official_terrain_layout()))
	var saved_primary_missions: Dictionary = host._selected_official_primary_missions()
	if host.Combat.Mission.enabled(host.state): saved_primary_missions = host.Combat.Mission.primary_assignments(host.state)
	var saved_primary_mission: Variant = str(saved_primary_missions.get(1, host._selected_official_primary_mission()))
	var saved_primary_overrides: Dictionary = host._selected_official_primary_overrides()
	if host.Combat.Mission.enabled(host.state):
		var recorded_primary_overrides: Variant = host.state.mission.get("primary_overrides", {1: true, 2: true})
		if recorded_primary_overrides is Dictionary: saved_primary_overrides = recorded_primary_overrides.duplicate(true)
	var saved_force_dispositions: Dictionary = host._selected_official_force_dispositions()
	if host.Combat.Mission.enabled(host.state):
		var recorded_force_dispositions: Variant = host.Combat.Mission.force_disposition_assignments(host.state)
		if not recorded_force_dispositions.is_empty(): saved_force_dispositions = recorded_force_dispositions
		elif host._mission_force_disposition_reveal_pending(): saved_force_dispositions = {}
	var saved_secondary_pair: Variant = str(host.state.get("mission", {}).get("secondary_pair_id", host._selected_official_secondary_pair()))
	var selected_detachment: Variant = host.marine_detachment if host.combat_doctrines else "none"
	var selected_detachments: Dictionary = host._selected_marine_detachments() if host.combat_doctrines else {1: "none", 2: "none"}
	var selected_chapters: Dictionary = host._selected_marine_chapters()
	# The manifest preserves both declarations even when only one player is Marine.
	var match_manifest: Dictionary = host.state.get("match_manifest", {})
	var declared_detachments: Dictionary = match_manifest.get("marine_detachments", {})
	if not declared_detachments.is_empty(): selected_detachments = declared_detachments.duplicate(true)
	if match_manifest.has("marine_detachment"): selected_detachment = str(match_manifest.marine_detachment)
	var declared_chapters: Dictionary = match_manifest.get("marine_chapter_selections", match_manifest.get("marine_chapters", {}))
	if not declared_chapters.is_empty(): selected_chapters = declared_chapters.duplicate(true)
	return {"combat_enabled": host.combat_enabled, "saved_army_mode": host.saved_army_mode, "prepared_match": host.prepared_match, "terrain_layout": host.terrain_layout, "mission_id": host.mission_id, "squads_per_side": host.squads_per_side, "manual_allocation": host.manual_allocation, "varied_equipment": host.varied_equipment, "allocation_practice": host.allocation_practice, "core_stratagems": host.core_stratagems, "movement_rerolls": host.movement_rerolls, "attack_rerolls": host.attack_rerolls, "save_rerolls": host.save_rerolls, "damage_rerolls": host.damage_rerolls, "hazard_rerolls": host.hazard_rerolls, "escape_rerolls": host.escape_rerolls, "count_rerolls": host.count_rerolls, "objective_secured": host.objective_secured, "implacable_eradication": host.implacable_eradication, "hail_of_bolts": host.hail_of_bolts, "oath_of_moment": host.oath_of_moment, "reanimation_protocols": host.reanimation_protocols, "combat_doctrines": host.combat_doctrines, "marine_detachment": selected_detachment, "marine_detachments": selected_detachments, "marine_chapters": selected_chapters, "awakened_dynasty": host.awakened_dynasty, "unit_abilities": host.unit_abilities, "official_mission": host.official_mission, "official_terrain_layout": saved_event_layout, "official_primary_mission": saved_primary_mission, "official_primary_missions": saved_primary_missions, "official_primary_overrides": saved_primary_overrides, "official_force_dispositions": saved_force_dispositions, "official_secondary_pair": saved_secondary_pair, "checked_rosters": host.checked_rosters}

static func save_snapshot(host) -> String:
	if host.replay_controller != null and host.replay_controller.active: return "Exit replay mode before saving."
	if host.state.get("phase") == "army_selection": return "Complete both army selections before saving."
	if host.active_save_slot < 1:
		host.journal.storage_directory = host.match_journal_directory
		var history_error: String = host.journal.capture(host.state)
		if not history_error.is_empty(): return "History: " + history_error
		return host.SAVE_SLOTS_FULL_NOTICE
	return host._save_snapshot_to_slot(host.active_save_slot)

static func save_snapshot_to_slot(host, target_slot: int) -> String:
	if host.replay_controller != null and host.replay_controller.active: return "Exit replay mode before saving."
	var target_path: Variant = host.MatchSave.slot_path(target_slot)
	if target_path.is_empty(): return "Choose a valid local save slot."
	if host.state.get("phase") == "army_selection": return "Complete both army selections before saving."
	var presentation_result: Variant = host._local_visual_presentation()
	if not str(presentation_result.get("error", "")).is_empty(): return str(presentation_result.error)
	var presentation: Dictionary = presentation_result.get("snapshot", {})
	if not presentation.is_empty():
		for owner: int in presentation.visual_armies:
			if not host._visual_snapshot_matches_selection(presentation.visual_armies[owner], host.state.get("saved_army_setup", {}).get("armies", {}).get(owner, {})):
				return "The local miniature appearance does not match this match's frozen army selection."
	var pending_state_error: Variant = host.Combat.MatchActor.pending_state_error(host.state)
	if not pending_state_error.is_empty(): return pending_state_error
	host.journal.storage_directory = host.match_journal_directory
	var error: String = host.journal.capture(host.state)
	if not error.is_empty(): return "History: " + error
	var target_journal_directory: Variant = host.MatchSave.journal_directory(target_slot)
	var save_checkpoint: Variant = host.journal.checkpoint()
	var copied_journal_id := ""
	var source_journal_id: String = host.journal.id
	var copied_retired_ids: Array[String] = host.journal.retired_ids.duplicate()
	var previous_save: Dictionary = {}
	if host.MatchSave.slot_has_file(target_slot):
		previous_save = host.MatchSave.read(target_path)
	var previous_backup: Dictionary = host.MatchSave.read_backup(target_slot)
	for previous_slot_save: Dictionary in [previous_save, previous_backup]:
		if not previous_slot_save.is_empty() and not previous_slot_save.has("error"):
			var previous_reference: Variant = previous_slot_save.get("journal", {})
			if previous_reference is Dictionary:
				var previous_id := str(previous_reference.get("id", ""))
				if host.MatchJournal.valid_id(previous_id) and previous_id != source_journal_id and previous_id not in copied_retired_ids:
					copied_retired_ids.append(previous_id)
				var previous_retired: Variant = previous_reference.get("retired_ids", [])
				if previous_retired is Array:
					for previous_retired_id: Variant in previous_retired:
						if previous_retired_id is String and host.MatchJournal.valid_id(previous_retired_id) and previous_retired_id != source_journal_id and previous_retired_id not in copied_retired_ids:
							copied_retired_ids.append(previous_retired_id)
	if target_slot != host.active_save_slot:
		var copied: Dictionary = host.journal.copy_to_directory(target_journal_directory)
		if not str(copied.get("error", "")).is_empty(): return "History: " + str(copied.error)
		copied_journal_id = str(copied.get("id", ""))
		save_checkpoint = copied.get("checkpoint", {})
		if source_journal_id not in copied_retired_ids: copied_retired_ids.append(source_journal_id)
	if copied_retired_ids.is_empty(): save_checkpoint.erase("retired_ids")
	else: save_checkpoint.retired_ids = copied_retired_ids.duplicate()
	error = host.MatchSave.write(host.state, host._save_config(), host.rng.state, host.attack_draft, target_path, host.host_session, save_checkpoint, previous_save, host.Combat.MatchActor.player(host.state), presentation)
	if not error.is_empty():
		if not copied_journal_id.is_empty(): host.journal.remove_copy(copied_journal_id, target_journal_directory)
		return error
	if not copied_journal_id.is_empty():
		host.journal.id = copied_journal_id
		host.journal.storage_directory = target_journal_directory
	host.journal.retired_ids = copied_retired_ids
	if target_slot != host.active_save_slot: host.journal.cleanup_pending = true
	host._set_active_save_slot(target_slot)
	if host.mode == "local": host.MatchRecovery.mark(target_slot, host.journal.id, int(host.state.get("revision", 0)))
	host.journal.prune_retired_files()
	return ""

static func save_current_match_to_slot(host, slot: int) -> void:
	var error: Variant = host._save_snapshot_to_slot(slot)
	host.autosave_error = error
	host.status.text = "Match saved to Slot %d on this computer." % slot if error.is_empty() else "Could not save the match: " + error
	if host.saved_matches_browser != null:
		var local_match_can_save: bool = host.combat_enabled and host.mode != "client" and host.state.get("phase", "") != "army_selection"
		host.saved_matches_browser.set_context(not host.combat_enabled, local_match_can_save, host.active_save_slot)
		host.saved_matches_browser.refresh_slots()
		host.saved_matches_browser.show_feedback(host.status.text, not error.is_empty())
	if host.history_panel != null and host.history_panel.is_visible_in_tree(): host._history_page(-1)

static func save_match(host) -> void:
	if host.mode == "client":
		host.status.text = "The host is responsible for saving the match."
		return
	if host.state.get("phase", "") == "army_selection":
		host.status.text = "Complete both army selections before saving."
		return
	if host.active_save_slot < 1:
		host._open_saved_matches()
		if host.saved_matches_browser != null: host.saved_matches_browser.show_feedback(host.SAVE_SLOTS_FULL_NOTICE, true)
		return
	var error: Variant = host._save_snapshot()
	host.autosave_error = error
	host.status.text = "Match saved on this computer." if error.is_empty() else "Could not save the match: " + error
	if host.history_panel.is_visible_in_tree(): host._history_page(-1)

static func show_placement_feedback(host, model: int, destination: Vector2, error: String, destination_elevation: float = -1.0, error_code: String = "", recovery: String = "", details: Array = []) -> void:
	host._clear_placement_feedback()
	if error.is_empty() or not host.state.units.has(model): return
	var current_elevation: Variant = float(host.state.units[model].get("elevation", 0.0))
	var target_elevation: Variant = current_elevation if destination_elevation < 0.0 else destination_elevation
	var mark_destination: Variant = not destination.is_equal_approx(host.state.units[model].position) or absf(target_elevation - current_elevation) > 0.001
	var fallback_recovery := "Rejected destination marked. Choose another or cancel." if mark_destination else "Review the placement, then retry or reset."
	host.placement_feedback.show_reason(model, destination, error, true, mark_destination, target_elevation, error_code, recovery if not recovery.is_empty() else fallback_recovery)
	var squads: Dictionary = host.state.get("squads", {})
	var squad_name: Variant = str(squads.get(int(host.state.units[model].get("squad", -1)), {}).get("name", "Unit"))
	var model_label: Variant = "%s · %s" % [squad_name, host.ArmyList.model_label(host.state, model)]
	host.placement_reason.text = "%s · %s\n%s\n%s" % [model_label, host.placement_feedback.heading, error, host.placement_feedback.recovery]
	host.placement_reason.visible = true
	if host.placement_reason_row != null: host.placement_reason_row.visible = true
	for detail: Variant in details:
		var detail_text := ""
		if detail is Dictionary:
			var detail_model := int(detail.get("model", -1))
			var detail_unit: Dictionary = host.state.units.get(detail_model, {})
			if not detail_unit.is_empty():
				var detail_squad := int(detail_unit.get("squad", -1))
				var detail_squad_name := str(squads.get(detail_squad, {}).get("name", "Unit"))
				detail_text = "%s · %s: %s" % [detail_squad_name, host.ArmyList.model_label(host.state, detail_model), str(detail.get("reason", "Additional contact requirement not met."))]
		else:
			detail_text = str(detail).strip_edges()
		if not detail_text.is_empty(): host.placement_detail_entries.append(detail_text)
	if not host.placement_detail_entries.is_empty():
		host.placement_details_toggle.text = "Show other affected models"
		host.placement_details_toggle.visible = true
	host._set_command_panel_open(true)
	host.gameplay_scroll.set_deferred("scroll_vertical", 0)
	host.placement_feedback.place(host.camera, host._camera_board_area())

static func open_unit_choice_help(host) -> void:
	host._open_help_screen()
	var scroll: Variant = host.unit_choice_reference.get_parent().get_parent() as ScrollContainer
	if scroll != null: scroll.call_deferred("ensure_control_visible", host.unit_choice_reference)

static func setup_required_summary(host, owner: int) -> String:
	var finish_choice: Variant = host.MainScreenFlow.setup_finish_choice(host, owner)
	if not finish_choice.is_empty():
		var probe: Dictionary = host.Combat.UnitActions.apply(host.state.duplicate(true), owner, finish_choice, Vector2.ZERO, func() -> int: return 1)
		var validator_error := str(probe.get("error", ""))
		if not validator_error.is_empty(): return validator_error
	return "Required declarations are complete. Other changes are optional."

static func setup_finish_choice(host, owner: int) -> Dictionary:
	for choice: Dictionary in host._available_unit_choices(owner):
		if str(choice.get("action", "")) == "setup-done": return choice
	return {}

static func setup_clear_equipment_rows(host) -> void:
	if host.setup_equipment_list == null: return
	for child: Node in host.setup_equipment_list.get_children():
		host.setup_equipment_list.remove_child(child)
		child.queue_free()

static func setup_decision_short_label(host, choice: Dictionary) -> String:
	var full_label := str(choice.get("label", ""))
	if str(choice.get("action", "")) == "attach":
		var target_start := full_label.find(" to ")
		if target_start >= 0:
			return "Attach · " + full_label.substr(target_start + 4).strip_edges()
	return full_label

static func setup_equipment_choice_short_label(host, choice: Dictionary) -> String:
	var full_label := str(choice.get("label", "Alternative"))
	var separator := full_label.find(": ")
	return full_label.substr(separator + 2).strip_edges() if separator >= 0 else full_label

static func setup_equipment_model_name(host, model_id: int) -> String:
	if model_id < 0: return "Unit option"
	var unit: Dictionary = host.state.units.get(model_id, {})
	if host.Combat.UnitAbilities.identity(unit) == "eradicator-squad-with-melta-rifles": return host.Combat.UnitActions.eradicator_model_label(host.state, model_id)
	if host.Combat.UnitAbilities.identity(unit) == "eliminator-squad":
		if unit.get("sergeant", false): return "Eliminator Sergeant"
		var squad_id := int(unit.get("squad", -1))
		var eliminators: Array[int] = []
		for candidate: int in host.state.units:
			var member: Dictionary = host.state.units[candidate]
			if int(member.get("squad", -1)) == squad_id and int(member.get("wounds", 0)) > 0 and member.get("on_battlefield", true) and host.Combat.UnitAbilities.identity(member) == "eliminator-squad" and not member.get("sergeant", false):
				eliminators.append(candidate)
		eliminators.sort()
		return "Eliminator %d" % (eliminators.find(model_id) + 1)
	var name := str(unit.get("name", ""))
	if not name.is_empty(): return name
	var squad_id := int(unit.get("squad", -1))
	var models: Array[int] = []
	for candidate: int in host.state.units:
		if int(host.state.units[candidate].get("squad", -1)) == squad_id: models.append(candidate)
	models.sort()
	return "Model %d" % (models.find(model_id) + 1)

static func setup_equipment_slot(host, action: String) -> String:
	if action in ["terminator-melee", "intercessor-melee", "outrider-melee", "captain-melee-loadout", "terminator-captain-blade", "lieutenant-melee-loadout"]: return "Melee weapon"
	if action in ["terminator-special-weapon", "intercessor-rifle", "intercessor-grenade-launcher", "heavy-intercessor-bolter", "terminator-captain-gun", "captain-ranged-loadout", "lieutenant-ranged-loadout", "transport-weapon-loadout"]: return "Ranged weapon"
	if action in ["terminator-assault-loadout", "terminator-chaplain-shield", "lieutenant-storm-shield", "relic-shield"]: return "Wargear"
	if action in ["eliminator-troopers", "eliminator-sergeant"]: return "Weapon loadout"
	if action == "eradicator-melta": return "Ranged weapon"
	if action in ["jump-pack-captain-loadout", "gravis-captain-loadout", "captain-loadout", "lieutenant-loadout", "apothecary-loadout"]: return "Model loadout"
	return "Equipment"

static func setup_current_equipment(host, choice: Dictionary) -> String:
	var model_id := int(choice.get("model", -1))
	var action := str(choice.get("action", ""))
	var unit: Dictionary = host.state.units.get(model_id, {})
	if action in ["eliminator-troopers", "eliminator-sergeant"]:
		if unit.get("ranged_weapons", []).is_empty(): return "No ranged weapon"
		return str({"bolt-sniper-rifle": "Bolt Sniper Rifle", "las-fusil": "Las Fusil", "instigator-bolt-carbine": "Instigator Bolt Carbine"}.get(str(unit.ranged_weapons[0].get("id", "")), "Current datasheet loadout"))
	if action == "eradicator-melta":
		if unit.get("ranged_weapons", []).is_empty(): return "No ranged weapon"
		return "Multi-melta" if str(unit.ranged_weapons[0].get("id", "")) == "multi-melta" else "Melta Rifle"
	match action:
		"terminator-melee":
			return str(unit.get("terminator_melee_choice", "power-fist")).capitalize().replace("-", " ")
		"terminator-special-weapon":
			var weapon := str(unit.get("terminator_special_weapon", ""))
			return "Storm Bolter" if weapon.is_empty() else weapon.capitalize().replace("-", " ")
		"terminator-assault-loadout": return "Storm Shield + Thunder Hammer" if unit.get("terminator_assault_storm_shield", false) else "Twin Lightning Claws"
		"terminator-captain-gun": return "Storm Bolter" if unit.get("terminator_combi", false) else "Combi-weapon"
		"terminator-captain-blade": return "Relic Weapon" if unit.get("terminator_fist", false) else "Relic Fist"
		"terminator-chaplain-shield": return "Relic Shield" if unit.get("terminator_chaplain_shield", false) else "Storm Bolter"
		"aggressor-loadout": return "Boltstorm / Fragstorm" if bool(unit.get("aggressor_boltstorm_loadout", false)) else "Flamestorm Gauntlets"
		"inceptor-loadout": return "Plasma Exterminators" if unit.get("inceptor_plasma_exterminators", false) else "Assault Bolters"
		"land-speeder-cannon": return "Onslaught Gatling Cannon" if unit.get("land_speeder_pyrecannon", false) else "Pyrecannon"
		"land-speeder-vengeance-cannon": return "Assault Cannon" if unit.get("land_speeder_vengeance_assault_cannon", false) else "Heavy Bolter"
		"intercessor-melee": return str(unit.get("intercessor_melee_choice", "knives-and-fists")).capitalize().replace("-", " ")
		"intercessor-rifle": return str(unit.get("intercessor_rifle_choice", "bolt-rifle")).capitalize().replace("-", " ")
		"intercessor-grenade-launcher": return "Grenade Launcher" if unit.get("intercessor_grenade_launcher", false) else "No grenade launcher"
		"heavy-intercessor-bolter": return "Heavy Bolter" if unit.get("heavy_intercessor_heavy_bolter", false) else "Heavy Bolt Rifle"
		"outrider-plasma-pistol": return "Plasma Pistol" if unit.get("outrider_plasma_pistol", false) else "Heavy Bolt Pistol"
		"jump-pack-captain-loadout":
			var jump_options := {"default": "Heavy Bolt Pistol + Chainsword", "hand-flamer": "Hand Flamer + Chainsword", "plasma-pistol": "Plasma Pistol + Chainsword", "power-fist": "Heavy Bolt Pistol + Power Fist", "relic-weapon": "Heavy Bolt Pistol + Relic Weapon", "thunder-hammer-shield": "Thunder Hammer + Relic Shield", "chainsword-shield": "Chainsword + Relic Shield"}
			return str(jump_options.get(unit.get("jump_captain_loadout", "default"), "Datasheet loadout"))
		"gravis-captain-loadout":
			var gravis_options := {"rifle": "Heavy Bolt Rifle + Power Weapon", "blade": "Boltstorm Gauntlet + Relic Blade", "chainsword": "Boltstorm Gauntlet + Chainsword", "fist": "Boltstorm Gauntlet + Relic Fist"}
			return str(gravis_options.get(unit.get("gravis_loadout", "rifle"), "Datasheet loadout"))
		"captain-ranged-loadout":
			var captain_options := {"default": "Master-crafted Bolter + Heavy Bolt Pistol", "neo-volkite": "Neo-volkite Pistol", "plasma-pistol": "Plasma Pistol", "relic-shield": "Relic Shield + Heavy Bolt Pistol"}
			return str(captain_options.get(unit.get("captain_ranged_loadout", "default"), "Datasheet loadout"))
		"captain-melee-loadout": return "Power Fist" if unit.get("captain_power_fist", false) else "Master-crafted Power Weapon"
		"lieutenant-ranged-loadout":
			var lieutenant_options := {"default": "Bolt Pistol + Master-crafted Bolter", "heavy-bolt-pistol": "Heavy Bolt Pistol + Master-crafted Bolter", "power-weapon": "Bolt Pistol + Master-crafted Power Weapon", "heavy-pistol-power-weapon": "Heavy Bolt Pistol + Master-crafted Power Weapon", "plasma-pistol": "Bolt Pistol + Plasma Pistol", "heavy-pistol-plasma-pistol": "Heavy Bolt Pistol + Plasma Pistol", "power-fist": "Bolt Pistol + Power Fist", "heavy-pistol-power-fist": "Heavy Bolt Pistol + Power Fist", "neo-volkite": "Neo-volkite Pistol + Master-crafted Power Weapon"}
			return str(lieutenant_options.get(unit.get("lieutenant_weapon_package", "default"), "Datasheet loadout"))
		"lieutenant-melee-loadout": return str(unit.get("lieutenant_fists_replacement", "ceramite-fists")).capitalize().replace("-", " ")
		"lieutenant-storm-shield": return "Storm Shield" if unit.get("lieutenant_storm_shield", false) else "No Storm Shield"
		"ancient-loadout": return "Power Weapon" if unit.get("ancient_power", false) else "Bolt Rifle"
	return "Current datasheet loadout"

static func sync_ability_tokens(host) -> void:
	var tokens: Dictionary = host.state.get("unit_abilities", {}).get("homers", {}) if host.combat_enabled else {}
	for squad: int in host.ability_token_nodes.keys():
		if not tokens.has(squad):
			host.ability_token_nodes[squad].queue_free()
			host.ability_token_nodes.erase(squad)
	for squad: int in tokens:
		if not host.ability_token_nodes.has(squad):
			var marker := Label3D.new()
			marker.text = "Teleport Homer\n" + host.state.squads[squad].name
			marker.font_size = 40
			marker.pixel_size = 0.025
			marker.no_depth_test = true
			marker.outline_size = 6
			marker.modulate = Color("a88fea")
			marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			var token := MeshInstance3D.new()
			var shape := CylinderMesh.new()
			shape.top_radius = 0.45
			shape.bottom_radius = 0.45
			shape.height = 0.06
			token.mesh = shape
			var paint := StandardMaterial3D.new()
			paint.albedo_color = Color("a88fea")
			paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			token.material_override = paint
			token.position.y = -0.25
			marker.add_child(token)
			host.add_child(marker)
			host.ability_token_nodes[squad] = marker
		host.ability_token_nodes[squad].position = Vector3(tokens[squad].x, 0.3, tokens[squad].y)

const SETUP_EQUIPMENT_ACTIONS := [
	"aggressor-loadout", "inceptor-loadout", "land-speeder-cannon", "land-speeder-vengeance-cannon", "intercessor-melee", "intercessor-rifle",
	"intercessor-grenade-launcher", "heavy-intercessor-bolter", "terminator-melee", "terminator-special-weapon",
	"terminator-assault-loadout", "outrider-melee", "outrider-plasma-pistol", "eliminator-troopers", "eliminator-sergeant",
	"ravenwing-darkshroud-cannon",
	"ancient-loadout", "eradicator-melta", "jump-pack-captain-loadout", "gravis-captain-loadout", "terminator-captain-gun", "terminator-captain-blade",
	"captain-ranged-loadout", "captain-melee-loadout", "lieutenant-ranged-loadout", "lieutenant-melee-loadout",
	"lieutenant-storm-shield", "terminator-chaplain-shield", "captain-loadout", "lieutenant-loadout",
	"impulsor-loadout", "transport-weapon-loadout", "eliminator-loadout", "phobos-lieutenant-gun", "relic-shield",
	"apothecary-loadout", "redemptor-loadout", "dreadnought-loadout", "heavy-weapon-loadout"
]

static func is_setup_equipment_choice(choice: Dictionary) -> bool:
	return str(choice.get("action", "")) in SETUP_EQUIPMENT_ACTIONS

static func refresh_unit_decline_choice(host, choices: Array) -> void:
	host.unit_decline_choice = {}
	var decision: Dictionary = host._pending_ui_decision(["unit-actions"])
	var keep_actions := ["legion-keep", "damage-keep", "hit-finish", "machine-spirit-finish", "wound-finish"]
	if int(decision.get("priority_player_id", -1)) == host._local_player():
		for choice: Dictionary in choices:
			var action := str(choice.get("action", ""))
			var can_decline: bool = decision.get("pass_allowed", false) and (action == "pass" or action.ends_with("-pass") or str(choice.get("value", "")) == "pass" or action == "tactics-cancel")
			if can_decline or action in keep_actions:
				host.unit_decline_choice = choice.duplicate(true)
				break
	host.unit_decline_button.visible = not host.unit_decline_choice.is_empty()
	host.unit_decline_button.text = "Keep results · 0 CP" if str(host.unit_decline_choice.get("action", "")) in keep_actions else "Continue without this ability · 0 CP"
	host.unit_decline_button.disabled = host.mode == "host" and host.guest_id == 0
	host.unit_decline_button.tooltip_text = str(host.unit_decline_choice.get("label", ""))

static func update_unit_placement_controls(host) -> void:
	if host.unit_action_x == null or host.unit_action_z == null: return
	var placement := false
	var selected_action := ""
	if host.unit_action_picker.selected >= 0:
		var selected_option: Variant = host.unit_action_picker.get_selected_metadata()
		if selected_option is Dictionary:
			selected_action = str(selected_option.get("action", ""))
			placement = selected_action in ["homer", "ingress-place", "scout-place", "heal-revive", "heal-place", "evade-place", "fluidity-place", "heresy-retribution-place", "crusader-surge-place"]
	host.unit_action_x.visible = placement
	host.unit_action_z.visible = placement
	var homer_position := selected_action == "homer"
	host.unit_action_x.prefix = "Homer X: " if homer_position else "Ability X: "
	host.unit_action_z.prefix = "Homer Z: " if homer_position else "Ability Z: "
	host.unit_action_x.tooltip_text = "Set the Teleport Homer position across the battlefield." if homer_position else "Set the X coordinate for this placement choice."
	host.unit_action_z.tooltip_text = "Set the Teleport Homer position along the battlefield." if homer_position else "Set the Z coordinate for this placement choice."

static func request_begin_contact_with_stratagems(host, use_tactical_focus: bool, use_devout_push: bool) -> void:
	if not host.combat_enabled: return
	var kind: String = "charge" if host.state.phase == "charge" else "pile_in" if host.state.fight_step == "pile_in" else "consolidate" if host.state.fight_step == "consolidate" else "overrun"
	var objective: int = host.consolidation_objective.get_selected_id() if host.consolidation_objective.visible else -1
	var targets: Array[int] = []
	if host.contact_enemy.visible: targets.append(host.contact_enemy.get_selected_id())
	if host.mode == "client": host.request_begin_contact.rpc_id(1, host.selected, kind, host.state.revision, objective, targets, use_tactical_focus, use_devout_push)
	else: host._apply_begin_contact(host._local_player(), host.selected, kind, host.state.revision, objective, targets, use_tactical_focus, use_devout_push)

static func prepared_options_for_restore(host, config: Dictionary, saved_state: Dictionary) -> Dictionary:
	var legacy_primary := str(config.get("official_primary_mission", "battlefield-dominance"))
	var primary_ids: Dictionary = {1: legacy_primary, 2: legacy_primary}
	var configured_primary_ids: Variant = config.get("official_primary_missions", {})
	if configured_primary_ids is Dictionary: primary_ids = configured_primary_ids.duplicate(true)
	var configured_primary_overrides: Variant = config.get("official_primary_overrides", {1: true, 2: true})
	var primary_overrides: Dictionary = configured_primary_overrides.duplicate(true) if configured_primary_overrides is Dictionary else {1: true, 2: true}
	var configured_force_dispositions: Variant = config.get("official_force_dispositions", {})
	var force_dispositions: Dictionary = configured_force_dispositions.duplicate(true) if configured_force_dispositions is Dictionary else {}
	var saved_mission: Dictionary = saved_state.get("mission", {})
	var sealed_reveal_pending := bool(saved_mission.get("sealed_force_disposition_reveal", false)) and str(saved_mission.get("stage", "")) in ["force-disposition-p1", "force-disposition-p2"]
	if force_dispositions.is_empty() and config.get("checked_rosters", false) and config.get("official_mission", false) and not sealed_reveal_pending: force_dispositions = {1: "take-and-hold", 2: "take-and-hold"}
	var options := {"manual_allocation": config.manual_allocation, "varied_equipment": config.varied_equipment, "core_stratagems": config.core_stratagems, "movement_rerolls": config.movement_rerolls, "attack_rerolls": config.attack_rerolls, "save_rerolls": config.save_rerolls, "damage_rerolls": config.damage_rerolls, "hazard_rerolls": config.hazard_rerolls, "escape_rerolls": config.escape_rerolls, "count_rerolls": config.count_rerolls, "objective_secured": config.objective_secured, "implacable_eradication": config.implacable_eradication, "hail_of_bolts": config.hail_of_bolts, "oath_of_moment": config.oath_of_moment, "reanimation_protocols": config.reanimation_protocols, "combat_doctrines": config.combat_doctrines, "marine_detachment": config.marine_detachment, "marine_detachments": config.get("marine_detachments", {1: config.marine_detachment, 2: config.marine_detachment}), "awakened_dynasty": config.awakened_dynasty, "unit_abilities": config.unit_abilities, "official_mission": config.official_mission, "primary_mission": legacy_primary, "primary_missions": primary_ids, "primary_overrides": primary_overrides, "force_dispositions": force_dispositions, "secondary_pair": config.get("official_secondary_pair", host.Combat.Mission.DEFAULT_SECONDARY_PAIR), "terrain_layout": str(config.official_terrain_layout if config.official_mission else config.terrain_layout), "checked_rosters": config.checked_rosters}
	options.sealed_force_disposition_reveal = sealed_reveal_pending
	var manifest: Dictionary = saved_state.get("match_manifest", {})
	if manifest.get("marine_chapter_rules", "") == host.ChapterRules.ID:
		options.marine_chapters = config.get("marine_chapters", {1: "", 2: ""}).duplicate(true)
	var saved_custom_map: Variant = saved_state.get("terrain", {}).get("battlefield_map", {})
	if saved_custom_map is Dictionary and not saved_custom_map.is_empty():
		options.custom_battlefield = saved_custom_map.duplicate(true)
	return options

static func local_visual_presentation(host) -> Dictionary:
	if not host.saved_army_mode or host.local_visual_armies.is_empty(): return {"error": "", "snapshot": {}}
	var snapshots: Dictionary = {}
	for owner_value: Variant in host.local_visual_armies:
		if typeof(owner_value) != TYPE_INT or int(owner_value) not in [1, 2] or not host.local_visual_armies[owner_value] is Dictionary:
			return {"error": "The local miniature appearance snapshot is invalid."}
		if host.mode == "host" and int(owner_value) != 1: continue
		var snapshot: Dictionary = host.ArmyBuilder.Roster.visual_snapshot(host.local_visual_armies[owner_value])
		if snapshot.is_empty(): return {"error": "The local miniature appearance snapshot could not be saved."}
		snapshots[int(owner_value)] = snapshot
	if snapshots.is_empty(): return {"error": "", "snapshot": {}}
	return {"error": "", "snapshot": {"schema_version": 1, "visual_armies": snapshots}}

static func restore_local_visual_presentation(host, saved: Dictionary) -> String:
	host.local_visual_armies = {}
	if not saved.has("presentation"): return ""
	var presentation: Variant = saved.presentation
	if not host.MatchSave.valid_presentation(presentation): return "The saved local miniature appearance is invalid."
	var selections: Dictionary = saved.get("state", {}).get("saved_army_setup", {}).get("armies", {})
	for owner_value: Variant in presentation.visual_armies:
		var owner := int(owner_value)
		var snapshot: Dictionary = presentation.visual_armies[owner_value]
		if not host._visual_snapshot_matches_selection(snapshot, selections.get(owner, selections.get(str(owner), {}))): return "The saved local miniature appearance does not match this match's frozen army selection."
		var restored: Dictionary = host.ArmyBuilder.Roster.restore_visual_snapshot(snapshot)
		if restored.is_empty(): return "The saved local miniature appearance could not be restored."
		host.local_visual_armies[owner] = restored
	return ""

static func load_saved_match_slot(host, slot: int) -> void:
	if host.combat_enabled:
		host.saved_matches_browser.show_feedback("Return to the title screen before loading another match.", true)
		return
	var previous_slot: int = host.active_save_slot
	if not host._set_active_save_slot(slot):
		host.saved_matches_browser.show_feedback("Choose a valid local save slot.", true)
		return
	host._load_match()
	if host.resume_succeeded:
		host._dismiss_home(1, false)
		return
	if previous_slot == 0: host._set_no_active_save_slot()
	else: host._set_active_save_slot(previous_slot)
	host.saved_matches_browser.show_feedback(host.status.text, true)

static func load_backup_after_primary_failure(host, as_host: bool, validate_only: bool, primary_error: String) -> void:
	var backup: Dictionary = host.MatchSave.read_snapshot_file(host.match_save_path + ".bak")
	if backup.has("error"):
		host.status.text = "%s Previous backup could not be read: %s" % [primary_error, str(backup.error)]
		return
	backup.recovered_from_backup = true
	backup.primary_error = primary_error
	host._load_match(as_host, validate_only, backup)
	if not host.resume_compatible and not host.resume_succeeded:
		host.status.text += " The previous backup was selected after the primary failed validation: " + primary_error

static func report_structural_match_load_failure(host, saved: Dictionary, saved_override: Dictionary, as_host: bool, validate_only: bool, error: String) -> void:
	var recovered_from_backup := bool(saved.get("recovered_from_backup", false))
	if saved_override.is_empty() and not recovered_from_backup:
		load_backup_after_primary_failure(host, as_host, validate_only, error)
		return
	host.status.text = error
	if recovered_from_backup and saved_override.is_empty():
		host.status.text += " The previous backup also failed validation. Primary save error: " + str(saved.get("primary_error", "The primary save could not be used."))

static func populate_official_force_disposition_choice(host, picker: OptionButton, player: int) -> void:
	if picker == null: return
	picker.clear()
	var faction := "Space Marines" if player == 1 else "Necrons"
	var selected_detachment: String = host._selected_marine_detachment() if player == 1 else ""
	var detachment: Dictionary = host.Combat.RosterValidation.detachment_for(faction, selected_detachment)
	for disposition_id: String in detachment.get("force_dispositions", []):
		if not host.Combat.Mission.FORCE_DISPOSITIONS.has(disposition_id): continue
		picker.add_item(str(host.Combat.Mission.FORCE_DISPOSITIONS[disposition_id]))
		picker.set_item_metadata(picker.item_count - 1, disposition_id)
	var default_id := str(host.official_force_disposition_choices.get(player, "take-and-hold"))
	var selected_index := 0
	var found_default := false
	for index in picker.item_count:
		if str(picker.get_item_metadata(index)) == default_id:
			selected_index = index
			found_default = true
			break
	if picker.item_count > 0:
		picker.select(selected_index)
		if not found_default: default_id = str(picker.get_item_metadata(selected_index))
		host.official_force_disposition_choices[player] = default_id

static func select_official_force_dispositions(host, force_dispositions: Dictionary) -> void:
	for player in [1, 2]:
		var selected_id := str(force_dispositions.get(player, force_dispositions.get(str(player), "take-and-hold")))
		if not host.Combat.Mission.FORCE_DISPOSITIONS.has(selected_id): selected_id = "take-and-hold"
		var picker: OptionButton = host.official_force_disposition_choice_p1 if player == 1 else host.official_force_disposition_choice_p2
		if picker == null: continue
		var selected_index := -1
		for index in picker.item_count:
			if str(picker.get_item_metadata(index)) == selected_id:
				selected_index = index
				break
		if selected_index < 0 and picker.item_count > 0: selected_index = 0
		if selected_index >= 0:
			picker.select(selected_index)
			selected_id = str(picker.get_item_metadata(selected_index))
		host.official_force_disposition_choices[player] = selected_id
	host._refresh_force_disposition_help()
	host._refresh_primary_mission_help(1)
	host._refresh_primary_mission_help(2)

static func select_official_terrain_layout(host, layout_id: String) -> void:
	var valid_custom: bool = host.Combat.Terrain.is_custom_layout_id(layout_id)
	host.official_layout_manual_override = true
	host.official_terrain_layout = layout_id if (host.Combat.Terrain.is_event_layout(layout_id) or valid_custom) else host.Combat.Mission.DEFAULT_TERRAIN_LAYOUT
	if host.official_layout_choice == null: return
	var selected_index := -1
	for index in host.official_layout_choice.item_count:
		if str(host.official_layout_choice.get_item_metadata(index)) == layout_id:
			selected_index = index
			break
	if selected_index < 0 and valid_custom:
		host.official_layout_choice.add_item("[Saved Custom] %s" % layout_id)
		selected_index = host.official_layout_choice.item_count - 1
		host.official_layout_choice.set_item_metadata(selected_index, layout_id)
	host.official_layout_choice.select(maxi(0, selected_index))
	host._refresh_official_layout_preview()

static func known_force_dispositions(host: Object) -> Dictionary:
	var combat_enabled := bool(host.get("combat_enabled"))
	var state_value: Variant = host.get("state")
	if combat_enabled and state_value is Dictionary:
		var state_dict: Dictionary = state_value
		var combat_ref: Variant = host.get("Combat")
		if combat_ref is Object:
			var combat_obj: Object = combat_ref
			var mission_ref: Variant = combat_obj.get("Mission")
			if mission_ref is Object:
				var mission_obj: Object = mission_ref
				if bool(mission_obj.call("enabled", state_dict)):
					var assigned: Variant = mission_obj.call("force_disposition_assignments", state_dict)
					if assigned is Dictionary:
						var assigned_dict: Dictionary = assigned
						if assigned_dict.size() == 2:
							return assigned_dict.duplicate(true)
					return {}
	var checked_choice: Variant = host.get("checked_rosters_choice")
	var mission_choice: Variant = host.get("official_mission_choice")
	if checked_choice != null and bool(checked_choice.get("button_pressed")) and mission_choice != null and bool(mission_choice.get("button_pressed")):
		return {1: str(host.call("_selected_official_force_disposition", 1)), 2: str(host.call("_selected_official_force_disposition", 2))}
	return {}

static func recommended_layouts_for_host(host: Object) -> Array[Dictionary]:
	var dispositions: Dictionary = known_force_dispositions(host)
	var empty: Array[Dictionary] = []
	if dispositions.size() != 2:
		return empty
	var fd1 := str(dispositions.get(1, dispositions.get("1", "")))
	var fd2 := str(dispositions.get(2, dispositions.get("2", "")))
	return BattlefieldMap.recommended_layouts_for_dispositions(fd1, fd2)

static func recommended_layouts_text(layouts: Array[Dictionary]) -> String:
	var parts: Array[String] = []
	for entry: Dictionary in layouts:
		var slot := str(entry.get("slot", "?"))
		var board_id := str(entry.get("board_id", ""))
		var board_name := str(BattlefieldMap.official_board(board_id).get("name", board_id))
		var provenance := "exact Event Companion" if str(entry.get("provenance", "")) == "event_companion_exact" else "pair-matched"
		parts.append("Layout %s: %s (%s)" % [slot, board_name, provenance])
	return "Recommended Event Companion boards — %s. Use Layout A or Random A/B/C, or keep an explicit battlefield choice." % "; ".join(parts)

static func update_recommended_layout_labels(host: Object, layouts: Array[Dictionary]) -> void:
	var choice_value: Variant = host.get("official_layout_choice")
	if not choice_value is OptionButton:
		return
	_populate_official_terrain_picker(host, layouts)

static func update_recommended_layout_actions(host: Object, layouts: Array[Dictionary]) -> void:
	var row_value: Variant = host.get("official_recommended_layout_row")
	if not row_value is HBoxContainer:
		return
	var row: HBoxContainer = row_value
	var combat_enabled := bool(host.get("combat_enabled"))
	var mission_value: Variant = host.get("official_mission_choice")
	var mission_pressed := mission_value != null and bool(mission_value.get("button_pressed"))
	var can_use: bool = not layouts.is_empty() and not combat_enabled and mission_pressed
	row.visible = can_use
	var use_a_value: Variant = host.get("official_use_layout_a_button")
	if use_a_value is Button:
		var use_a: Button = use_a_value
		use_a.disabled = not can_use or str(host.get("mode")) != "local"
	var random_value: Variant = host.get("official_random_layout_button")
	if random_value is Button:
		var random_button: Button = random_value
		random_button.disabled = not can_use or str(host.get("mode")) != "local"

static func auto_select_recommended_layout(host: Object, layouts: Array[Dictionary]) -> void:
	if bool(host.get("combat_enabled")) or bool(host.get("official_layout_manual_override")) or layouts.is_empty():
		return
	var choice_value: Variant = host.get("official_layout_choice")
	if not choice_value is OptionButton:
		return
	var layout_choice: OptionButton = choice_value
	var target := str(layouts[0].get("board_id", ""))
	if target.is_empty() or str(host.call("_selected_official_terrain_layout")) == target:
		return
	for index in range(layout_choice.item_count):
		if str(layout_choice.get_item_metadata(index)) == target:
			layout_choice.select(index)
			host.set("official_terrain_layout", target)
			host.call("_refresh_official_layout_preview")
			return

static func use_recommended_layout_a(host: Object) -> void:
	if bool(host.get("combat_enabled")):
		return
	var layouts: Array[Dictionary] = recommended_layouts_for_host(host)
	if layouts.is_empty():
		return
	select_official_terrain_layout(host, str(layouts[0].get("board_id", "")))
	host.call("_refresh_force_disposition_help")

static func random_recommended_layout(host: Object) -> void:
	if bool(host.get("combat_enabled")):
		return
	var layouts: Array[Dictionary] = recommended_layouts_for_host(host)
	if layouts.is_empty():
		return
	var choice_index := randi_range(0, layouts.size() - 1)
	select_official_terrain_layout(host, str(layouts[choice_index].get("board_id", "")))
	host.call("_refresh_force_disposition_help")

static func saved_army_report(host, owner: int) -> Dictionary:
	var list: Dictionary = host._picked_army(owner)
	if list.is_empty(): return {"error": "Choose a list for player %d." % owner}
	if host.checked_rosters_choice.button_pressed:
		return {"error": "The saved MFM 1.6 roster check is historical and cannot create a new current-catalog match."}
	var report: Dictionary = host.TrainingRoster.admit_current_catalog(list)
	if report.error.is_empty():
		var refs: Dictionary = host.TrainingRoster.stable_model_refs(list, report.selection)
		if not str(refs.get("error", "")).is_empty(): return {"error": str(refs.error)}
		report.local_model_refs = refs.models
		report.local_copy_refs = refs.copies
		# Keep the normalized source list beside these references so the local
		# presentation snapshot uses the same stable copy IDs as the admission map.
		report.local_visual_source = list
	return report

static func bind_local_visual_army(host, list: Dictionary, copy_refs: Dictionary) -> Dictionary:
	var army := list.duplicate(true)
	var appearance_ordinals: Dictionary = {}
	for entry: Dictionary in army.get("entries", []):
		var identity: String = host._canonical_visual_definition(str(army.get("faction", "")), str(entry.get("unit_id", "")))
		if identity.is_empty(): return {"error": "A saved miniature could not be matched to its canonical datasheet."}
		var copy_ids: Array = host.ArmyBuilder.Roster.normalize_copy_instance_ids(entry)
		var unit_indices: Array[int] = []
		var appearance_indices: Array[int] = []
		for copy_id_value: Variant in copy_ids:
			var copy_id := str(copy_id_value)
			if not copy_refs.has(copy_id): return {"error": "A saved miniature copy could not be bound to the frozen match roster."}
			var unit_index := int(copy_refs[copy_id].get("unit_index", -1))
			if unit_index < 0: return {"error": "A saved miniature copy has an invalid frozen match reference."}
			unit_indices.append(unit_index)
			appearance_indices.append(int(appearance_ordinals.get(identity, 0)))
			appearance_ordinals[identity] = int(appearance_ordinals.get(identity, 0)) + 1
		entry.match_unit_indices = unit_indices
		entry.match_appearance_indices = appearance_indices
	return {"error": "", "army": army}


static func _handle_board_shortcut(host, key_event: InputEventKey) -> bool:
	if not host.combat_enabled:
		return false
	var code := key_event.keycode
	var pcode := key_event.physical_keycode
	var has_focus := host.get_viewport().gui_get_focus_owner() != null
	if code == KEY_1 or pcode == KEY_1:
		host._focus_board_overview()
		return true
	if code == KEY_2 or pcode == KEY_2:
		host._look_from_player_side(1)
		return true
	if code == KEY_3 or pcode == KEY_3:
		host._look_from_player_side(2)
		return true
	if (code == KEY_Y or pcode == KEY_Y) and not key_event.shift_pressed and host.combat_hud != null and host.combat_hud.visible:
		host._cycle_yield_mode()
		return true
	if (code == KEY_G or pcode == KEY_G) and not key_event.shift_pressed and host.BoardViewController.marquee_allowed(host) and host.state.get("units", {}).has(host.selected):
		host._toggle_select_whole_squad()
		return true
	if (code == KEY_M or pcode == KEY_M) and host.combat_hud != null and host.combat_hud.visible:
		host.combat_hud.tape_active = not bool(host.combat_hud.tape_active)
		host.combat_hud.tape_toggled.emit()
		host.combat_hud._sync_quick_buttons()
		return true
	if code == KEY_L or pcode == KEY_L:
		host._open_history_screen()
		return true
	if code == KEY_BRACKETLEFT or pcode == KEY_BRACKETLEFT:
		return _cycle_friendly_unit(host, -1)
	if code == KEY_BRACKETRIGHT or pcode == KEY_BRACKETRIGHT:
		return _cycle_friendly_unit(host, 1)
	if (code == KEY_TAB or pcode == KEY_TAB) and not has_focus:
		return _cycle_friendly_unit(host, -1 if key_event.shift_pressed else 1)
	if (code == KEY_SPACE or pcode == KEY_SPACE) and not has_focus:
		var footer: Control = host.get("decision_footer") as Control
		if footer != null and footer.visible and footer.primary_slot.get_child_count() > 0:
			var primary: Button = footer.primary_slot.get_child(0) as Button
			if primary != null and primary.visible and not primary.disabled:
				primary.pressed.emit()
				return true
	return false


static func _cycle_friendly_unit(host, step: int) -> bool:
	if host.state.is_empty():
		return false
	var units: Dictionary = host.state.get("units", {})
	var squads: Dictionary = host.state.get("squads", {})
	var owner: int = int(host._local_player())
	if owner <= 0:
		owner = int(host.state.get("active", 1))
	var rep_by_squad: Dictionary = {}
	for mid_val: Variant in units:
		var mid := int(mid_val)
		var u: Dictionary = units[mid_val]
		if int(u.get("owner", 0)) != owner or int(u.get("wounds", 0)) <= 0 or not bool(u.get("on_battlefield", true)):
			continue
		var sq_id := int(u.get("squad", -1))
		if not rep_by_squad.has(sq_id) or mid < int(rep_by_squad[sq_id]):
			rep_by_squad[sq_id] = mid
	if rep_by_squad.is_empty():
		return false
	var squad_ids: Array[int] = []
	for sq_val: Variant in rep_by_squad:
		squad_ids.append(int(sq_val))
	squad_ids.sort_custom(func(a: int, b: int) -> bool:
		var an := str(squads.get(a, {}).get("name", ""))
		var bn := str(squads.get(b, {}).get("name", ""))
		return a < b if an == bn else an < bn
	)
	var current_sq := -1
	if units.has(host.selected):
		current_sq = int(units[host.selected].get("squad", -1))
	var idx := squad_ids.find(current_sq)
	var next_idx := 0 if idx < 0 else posmod(idx + step, squad_ids.size())
	var next_id := int(rep_by_squad[squad_ids[next_idx]])
	host._set_single_selection(next_id)
	host._set_command_panel_open(true)
	host._refresh_for_selection()
	host._focus_selected_unit()
	return true


static func make_setup_foldout(host, parent: VBoxContainer, title_text: String, description: String = "") -> VBoxContainer:
	var header := Button.new()
	header.text = "＋  " + title_text
	header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	header.toggle_mode = true
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.custom_minimum_size.y = 38
	parent.add_child(header)
	var body := setup_section(host, parent, title_text, description)
	var card := body.get_parent() as PanelContainer
	card.visible = false
	body.get_child(0).queue_free()
	header.toggled.connect(func(open: bool):
		card.visible = open
		header.text = ("－  " if open else "＋  ") + title_text
	)
	return body


static func unit_choice_error(host, model: int) -> String:
	if host.state.phase == "charge": return host.Combat.charge_declaration_error(host.state, host._local_player(), model, host.state.revision)
	if host.state.phase == "fight":
		if not host.state.units.has(model): return "Select a living model in your unit."
		if int(host.state.units[model].squad) not in host.Combat.FightQueue.choices(host.state, host._local_player()): return "Select a unit in the current fight priority or reaction queue."
		if host.state.fight_step in ["attacks", "consolidation_reaction"]: return host.Combat.attack_window_error(host.state, host._local_player(), model, host.state.revision, true)
		return ""
	if host.state.phase == "movement":
		var first_error := ""
		for move_type: String in host.MOVE_TYPES:
			var error: String = host.Combat.movement_choice_error_after_command(host.state, host._local_player(), model, move_type, host._ui_command_error(host._local_player()))
			if error.is_empty(): return ""
			if first_error.is_empty(): first_error = error
		return first_error
	return host.Combat.attack_window_error(host.state, host._local_player(), model, host.state.revision, false)


static func awakened_attachment_identity(host, bodyguard: int) -> Dictionary:
	var decision: Dictionary = host._pending_ui_decision(["awakened-attachment"])
	for option: Dictionary in decision.get("legal_options", []):
		if str(option.get("action", "")) == "awakened-attachment" and int(option.get("target", -2)) == bodyguard:
			return {"decision_id": str(decision.get("decision_id", "")), "option_id": str(option.get("id", ""))}
	return {"decision_id": "", "option_id": ""}


static func unit_choice_payload(host, choice: Dictionary) -> Dictionary:
	var decision: Dictionary = host._pending_ui_decision(["mission-preparation", "unit-actions"])
	if decision.is_empty(): return choice
	var option_id := ""
	for option: Dictionary in decision.legal_options:
		if str(choice.get("action", "")) != str(option.get("action", "")): continue
		if int(choice.get("model", -1)) != int(option.get("model", -1)): continue
		if int(choice.get("target", -1)) != int(option.get("target", -1)): continue
		if str(choice.get("value", "")) != str(option.get("value", "")): continue
		if int(choice.get("enemy_target", -1)) != int(option.get("enemy_target", -1)): continue
		option_id = str(option.get("id", ""))
		break
	return {"_decision_type": host.MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": str(decision.decision_id), "option_id": option_id, "choice": choice.duplicate(true)}


static func request_setup_finish(host) -> void:
	if not host.combat_enabled:
		host._feedback(host._local_player(), "Army preparation is unavailable outside a match.")
		return
	var choice := setup_finish_choice(host, host.Combat.UnitActions.setup_actor(host.state))
	if choice.is_empty():
		host._feedback(host._local_player(), "Army preparation is not available right now. Refresh the current match state and try again.")
		return
	var submitted: Dictionary = host.MainScreenFlow.unit_choice_payload(host, choice)
	if host.mode == "client": host.request_unit_action.rpc_id(1, submitted, Vector2.ZERO, host.state.revision)
	else: host._apply_unit_action(host._local_player(), submitted, Vector2.ZERO, host.state.revision)


static func close_model_showcase(host: Node) -> void:
	var showcase: Variant = host.get("model_showcase")
	if showcase == null: return
	(showcase as Node).queue_free()
	host.set("model_showcase", null)
	var imports: Variant = host.get("model_imports")
	if imports != null: (imports as Node).call("clear_cached_visuals")
	var cam: Variant = host.get("camera")
	if cam != null: (cam as Camera3D).make_current()
	var overlay: Variant = host.get("tactical_overlay")
	if overlay != null: (overlay as Control).visible = true
	var menu: Variant = host.get("main_menu")
	if menu != null: (menu as Control).visible = true
	var showcase_btn: Variant = host.get("showcase_button")
	if showcase_btn != null and (showcase_btn as Button).is_visible_in_tree(): (showcase_btn as Button).grab_focus()


static func populate_marine_chapter_choice(host: Node, picker: OptionButton) -> void:
	picker.add_item("Infer from roster / detachment")
	picker.set_item_metadata(0, "")
	var profiles: Variant = host.get("CurrentMarineProfiles")
	var chapter_dict: Dictionary = profiles.get("CHAPTER_KEYWORD_NAMES")
	var chapter_keywords: Array = chapter_dict.keys()
	chapter_keywords.sort()
	for keyword: Variant in chapter_keywords:
		picker.add_item(str(profiles.call("chapter_name", str(keyword))))
		picker.set_item_metadata(picker.item_count - 1, str(keyword))


static func marine_chapter_assignments_equal(left: Dictionary, right: Dictionary) -> bool:
	for owner: int in [1, 2]:
		var left_value := str(left.get(owner, left.get(str(owner), ""))).strip_edges().to_upper()
		var right_value := str(right.get(owner, right.get(str(owner), ""))).strip_edges().to_upper()
		if left_value != right_value: return false
	return true


static func select_marine_chapter(picker: OptionButton, chapter: String) -> void:
	if picker == null: return
	var normalized := chapter.strip_edges().to_upper()
	for index: int in range(picker.item_count):
		if str(picker.get_item_metadata(index)).to_upper() == normalized:
			picker.select(index)
			return
	picker.select(0)


static func marine_detachment_assignments_equal(left: Dictionary, right: Dictionary) -> bool:
	for owner: int in [1, 2]:
		var left_value := str(left.get(owner, left.get(str(owner), "none")))
		var right_value := str(right.get(owner, right.get(str(owner), "none")))
		if left_value != right_value: return false
	return true


static func select_marine_detachment(picker: OptionButton, detachment: String) -> void:
	if picker == null: return
	for index: int in range(picker.item_count):
		if str(picker.get_item_metadata(index)) == detachment:
			picker.select(index)
			return


static func select_official_primary_overrides(host: Node, primary_overrides: Dictionary) -> void:
	var defaults: Dictionary = host.get("official_primary_matchup_defaults")
	for player: int in [1, 2]:
		var raw_override: Variant = primary_overrides.get(player, primary_overrides.get(str(player), true))
		var use_matchup_default := not bool(raw_override)
		defaults[player] = use_matchup_default
		var choice: Variant = host.get("official_primary_matchup_default_p1" if player == 1 else "official_primary_matchup_default_p2")
		if choice != null: (choice as CheckBox).set_pressed_no_signal(use_matchup_default)
	host.call("_refresh_primary_mission_help", 1)
	host.call("_refresh_primary_mission_help", 2)


static func select_official_secondary_pair(host: Node, pair_id: String) -> void:
	var picker: Variant = host.get("official_secondary_choice")
	if picker == null: return
	var option_btn: OptionButton = picker
	var selected_index := 0
	for index: int in range(option_btn.item_count):
		if str(option_btn.get_item_metadata(index)) == pair_id:
			selected_index = index
			break
	option_btn.select(selected_index)
	host.call("_refresh_secondary_mission_help")


static func select_official_primary_mission(host: Node, primary_id: String, player: int = 1) -> void:
	var picker_var: Variant = host.get("official_primary_choice" if player == 1 else "official_primary_choice_p2")
	if picker_var == null: return
	var picker: OptionButton = picker_var
	var selected_index := 0
	for index: int in range(picker.item_count):
		if str(picker.get_item_metadata(index)) == primary_id:
			selected_index = index
			break
	picker.select(selected_index)
	host.call("_refresh_primary_mission_help", player)
	var missions: Dictionary = host.get("official_primary_missions")
	missions[player] = host.call("_selected_official_primary_mission", player)


static func select_official_primary_missions(host: Node, primary_ids: Dictionary) -> void:
	var fallback := str(primary_ids.get(1, primary_ids.get("1", "battlefield-dominance")))
	select_official_primary_mission(host, fallback, 1)
	select_official_primary_mission(host, str(primary_ids.get(2, primary_ids.get("2", fallback))), 2)
	host.set("official_primary_missions", host.call("_selected_official_primary_missions"))


static func load_tactical_visual_catalog(host: Node) -> String:
	var imports_var: Variant = host.get("model_imports")
	if imports_var == null or (imports_var as Node).get("source_path") == null: return "Model preparation is unavailable."
	var imports: Node = imports_var
	var source_path_edit: LineEdit = imports.get("source_path")
	var path: String = source_path_edit.text.strip_edges()
	if path.is_empty():
		var candidates: Array[String] = ["user://ForceOrg.json", "res://ForceOrg.json", OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS).path_join("My Games/Tabletop Simulator/Saves/ForceOrg.json")]
		for candidate: String in candidates:
			if FileAccess.file_exists(candidate):
				path = candidate
				break
	if path.is_empty() or not FileAccess.file_exists(path): return "No local ForceOrg catalog is available."
	return await imports.call("load_catalog_file_async", path)


static func mark_tactical_training_started(host: Node) -> void:
	var st: Dictionary = host.get("state")
	var setup: Variant = st.get("saved_army_setup", {})
	if not bool(host.get("saved_army_mode")) or not st.has("saved_army_setup") or not (setup is Dictionary) or (setup as Dictionary).get("armies", {}).size() != 2: return
	host.set("guided_first_session", true)
	var tabs: TabContainer = host.get("match_tabs")
	tabs.current_tab = 1
	host.call("_refresh")
	var status_lbl: Label = host.get("status")
	status_lbl.text = "Tactical training ready: Fire and Manoeuvre vs Close Assault. Declare the Captain and Chaplain as Warlords and attach each to its Intercessor unit. You control both sides; abilities and stratagems are optional."
	host.set("local_visual_preflight_succeeded", false)
	host.set("local_visual_preflight_tactical", false)
	var menu_var: Variant = host.get("main_menu")
	if menu_var != null:
		host.call("_set_tactical_launch_button", "Start tactical training", false, "Free play with contextual tips, current unit abilities and Core/Gladius stratagems. Selected ForceOrg visuals, including matched Intercessor Sergeant loadouts, prepare locally before play. You control both players locally. Review list points below; full army legality and competitive balance are not certified.")
		(menu_var as Control).call("show_status", "")


static func cancel_local_visual_preparation(host: Node) -> void:
	host.set("local_visual_preflight_pending", false)
	var imports_var: Variant = host.get("model_imports")
	if imports_var != null and bool((imports_var as Node).get("automatic_running")): (imports_var as Node).call("cancel_automatic")
	host.call("_refresh_local_match_preparation_progress", false)
	host.set("local_visuals_ready_for_launch", true)
	host.set("local_visual_preflight_digest", host.call("_selected_army_visual_digest"))
	host.set("local_visual_preflight_succeeded", false)
	host.call("_set_visual_preflight_button", "Start with available models", false, "Continue now with built-in miniatures wherever a local model is not ready.")
	var menu_var: Variant = host.get("main_menu")
	if menu_var != null and bool(host.get("local_visual_preflight_tactical")):
		(menu_var as Control).call("show_status", "Model preparation cancelled. Start with available models or retry from Models / Import.")
	var local_status_var: Variant = host.get("local_match_status")
	if local_status_var != null: (local_status_var as Label).text = "Model preparation cancelled. Start with available models or retry from Models / Import."
