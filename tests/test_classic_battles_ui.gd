extends SceneTree
## Headless UI coverage for Classic Battles & Starters: menu entry, dialog
## tabs/filters, load-into-setup detachment/chapter sync, formation clone
## into the Army Builder, localization, Esc dismissal and a real launch.

const UiText = preload("res://scripts/ui/ui_text.gd")
const MainScreenFlow = preload("res://scripts/ui/main_screen_flow.gd")
const SettingsController = preload("res://scripts/ui/settings_controller.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Launch = preload("res://tests/fixtures/controlled_model_preparer.gd")
const MatchSave = preload("res://scripts/match_save.gd")
const TEST_SAVE_ROOT := "user://test-isolated/classic-battles-ui"

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _remove_tree(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var full := path.path_join(entry)
		if dir.current_is_dir():
			_remove_tree(full)
		else:
			DirAccess.remove_absolute(full)
		entry = dir.get_next()
	dir.list_dir_end()
	DirAccess.remove_absolute(path)

func _initialize() -> void:
	call_deferred("run")

func _picker_selected_id(picker: OptionButton) -> String:
	if picker == null or picker.selected < 0:
		return ""
	var meta: Variant = picker.get_item_metadata(picker.selected)
	return str(meta.get("id", "")) if meta is Dictionary else ""

func _picker_selected_metadata(picker: OptionButton) -> String:
	if picker == null or picker.selected < 0:
		return ""
	return str(picker.get_item_metadata(picker.selected))

func run() -> void:
	MatchSave.set_storage_dir_override(TEST_SAVE_ROOT)
	UiText.set_locale("en")
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	UiText.set_locale("en")
	game.main_menu.apply_localization()
	var preparer = Launch.install(game)

	check(game.main_menu.classic_battles_button != null, "MainMenu exposes the Classic Battles button")
	check(game.main_menu.classic_battles_button.text == "Classic battles & starters", "Classic Battles button label (en): %s" % game.main_menu.classic_battles_button.text)
	check(game.main_menu.classic_battles_button.get_index() > game.main_menu.training_details.get_index(), "Swap training sides sits under Start tactical training and above Classic Battles")
	check(game.main_menu.compact_classic_battles_button != null, "Compact menu exposes the Classic Battles button")
	check(game.classic_battles_browse_button != null, "New Match lobby exposes the browse button")
	check(game.classic_battles_dialog != null, "Classic battles dialog is built")

	# Entry from the title screen opens the Battles tab.
	game.main_menu.classic_battles_button.pressed.emit()
	await process_frame
	var dialog = game.classic_battles_dialog
	check(dialog.visible and dialog.current_tab() == 0, "Menu entry opens dialog on Battles tab")
	check(dialog.theme != null, "Classic Battles dialog applies the shared UiTheme")
	check(dialog.battle_count() == 18, "Battles tab lists 18 battles (got %d)" % dialog.battle_count())
	check(dialog.select_battle("battle:skirmish-pariah-nexus"), "Select Pariah Nexus skirmish")
	check("410" in dialog.detail_text() and "390" in dialog.detail_text(), "Pariah detail shows live totals: %s" % dialog.detail_text().left(120))
	check("Streamlined 5-round mission" in dialog._focus_label.text, "Skirmish detail shows streamlined mission context")
	check(dialog._p1_card is PanelContainer and dialog._p2_card is PanelContainer, "Battle detail wraps P1/P2 in raised player cards")
	check(dialog._footer_spacer != null and dialog._footer_spacer.size_flags_horizontal == Control.SIZE_EXPAND_FILL, "Dialog footer keeps a spacer before Close")
	check(not dialog.launch_button.disabled, "Launch enabled for a legal battle")
	var focus_owner: Control = root.gui_get_focus_owner()
	check(focus_owner != null and dialog.is_ancestor_of(focus_owner) or focus_owner == dialog.item_list, "Focus lands inside the dialog on open")

	# Tier filter narrows battles.
	dialog._tier_control.set_selected("classic", true)
	await process_frame
	check(dialog.battle_count() == 8, "Classic tier filter shows 8 battles (got %d)" % dialog.battle_count())
	dialog._tier_control.set_selected("strike_force", true)
	await process_frame
	check(dialog.battle_count() == 5, "Strike Force tier filter shows 5 battles (got %d)" % dialog.battle_count())
	check(dialog.select_battle("battle:sf-crusade-indomitus"), "Select Strike Force battle")
	check("Strike Force · 2000 pts" in dialog._tier_badge._label.text, "Strike Force battle shows the 2000-pt tier badge: %s" % dialog._tier_badge._label.text)
	check("DP" in dialog._p1_tag_label.text and "Allies" in dialog._p1_tag_label.text, "Strike Force P1 card shows DP and allied contract: %s" % dialog._p1_tag_label.text)
	check("Battlefield:" in dialog._focus_label.text and "Chapter Approved 2026-27 mission" in dialog._focus_label.text, "Strike Force detail keeps official board + CA mission context")
	dialog._tier_control.set_selected("all", true)
	await process_frame
	check(dialog.battle_count() == 18, "All tier filter restores 18 battles")

	# Load into New Match setup with swapped sides + detachment/chapter/board sync.
	dialog.solo_choice.set_pressed_no_signal(true)
	dialog.swap_choice.set_pressed_no_signal(true)
	check(dialog.select_battle("battle:classic-armageddon"), "Select Armageddon")
	check("Battlefield:" in dialog._focus_label.text and "Chapter Approved 2026-27 mission" in dialog._focus_label.text, "Classic battle detail shows official board and CA mission context")
	check(dialog._p1_roster_label.text != "" and dialog._p2_roster_label.text != "", "Battle detail uses a two-column P1/P2 roster summary")
	dialog.load_button.pressed.emit()
	await process_frame
	check(not dialog.visible, "Load into setup closes the dialog")
	check(_picker_selected_id(game.saved_army_pickers[1]) == "classic:orks", "Swapped P1 is Orks (got %s)" % _picker_selected_id(game.saved_army_pickers[1]))
	check(_picker_selected_id(game.saved_army_pickers[2]) == "classic:black-templars", "Swapped P2 is Black Templars (got %s)" % _picker_selected_id(game.saved_army_pickers[2]))
	check(_picker_selected_metadata(game.faction_detachment_pickers[1]) == "war-horde", "P1 Orks detachment picker synced to War Horde (got %s)" % _picker_selected_metadata(game.faction_detachment_pickers[1]))
	check(_picker_selected_metadata(game.marine_detachment_choice_p2) == "vow-sworn-crusaders", "P2 Marine detachment synced to Vow-sworn Crusaders (got %s)" % _picker_selected_metadata(game.marine_detachment_choice_p2))
	check(_picker_selected_metadata(game.marine_chapter_choice_p2) == "BLACK TEMPLARS", "P2 Chapter synced to Black Templars (got %s)" % _picker_selected_metadata(game.marine_chapter_choice_p2))
	check(game.combat_doctrines_choice.button_pressed and game.unit_abilities_choice.button_pressed, "Battle load enables doctrines + unit abilities")
	check(game.official_mission_choice.button_pressed, "Classic battle load enables the CA 2026-27 mission")
	check(not game.checked_rosters_choice.button_pressed, "Classic battle load stays on current-catalog rosters")
	check(game._selected_official_terrain_layout() == "ca-2026-27-take-and-hold-mirror-b-v2", "Classic battle load selects its official v2 board (got %s)" % game._selected_official_terrain_layout())
	check(game._selected_official_primary_mission(1) == "battlefield-dominance" and game._selected_official_secondary_pair() == "engage-assassination", "Classic battle load selects deterministic CA primary/secondary")
	check(game.defender_choice.button_pressed and game.stratagem_choice.button_pressed and game.reroll_choice.button_pressed and game.attack_reroll_choice.button_pressed and game.save_reroll_choice.button_pressed and game.damage_reroll_choice.button_pressed and game.hazard_reroll_choice.button_pressed and game.count_reroll_choice.button_pressed and game.escape_reroll_choice.button_pressed, "Classic battle load enables manual allocation, Core Stratagems and all Command Re-rolls")
	check(game.reanimation_protocols_choice.button_pressed and game.awakened_dynasty_choice.button_pressed, "Classic battle load enables Necron toggles for the CA option profile")
	check("Configured match • locally ready" in game.saved_army_review.text, "Classic battle load previews as a ready configured match: %s" % game.saved_army_review.text)
	check(game.m11_session.solo_ai_choice.button_pressed, "Solo vs AI checkbox synced on")

	# Multi-detachment Strike Force lobby review line.
	game._open_classic_battles_dialog(0, "")
	await process_frame
	dialog._tier_control.set_selected("strike_force", true)
	await process_frame
	check(dialog.select_battle("battle:sf-crusade-indomitus"), "Select Strike Force Crusade Indomitus for lobby review check")
	dialog.load_button.pressed.emit()
	await process_frame
	check("active simultaneously" in game.saved_army_review.text and "4/4 DP" in game.saved_army_review.text, "Strike Force lobby review shows multi-detachment DP + simultaneous runtime: %s" % game.saved_army_review.text)

	# Force Disposition auto-matching: recommended layouts + quick actions.
	game.checked_rosters_choice.set_pressed_no_signal(true)
	game.official_mission_choice.set_pressed_no_signal(true)
	game.official_layout_manual_override = false
	game._populate_official_force_disposition_choice(game.official_force_disposition_choice_p1, 1)
	game._populate_official_force_disposition_choice(game.official_force_disposition_choice_p2, 2)
	game._refresh_official_layout_controls()
	game._refresh_force_disposition_help()
	await process_frame
	var rec_help: String = game.official_force_disposition_help.text
	check("Recommended Event Companion boards" in rec_help and "Layout A:" in rec_help and "Layout C:" in rec_help, "Force Disposition help lists recommended A/B/C layouts: %s" % rec_help.left(180))
	check(game._selected_official_terrain_layout() == "ca-2026-27-take-and-hold-mirror-a-v2", "Open setup auto-selects recommended Layout A (got %s)" % game._selected_official_terrain_layout())
	var selected_layout_text: String = game.official_layout_choice.get_item_text(game.official_layout_choice.selected)
	check("[Recommended · A]" in selected_layout_text, "Layout picker prefixes matching items with [Recommended · A]: %s" % selected_layout_text)
	check(game.official_layout_choice.item_count >= 52, "Layout picker exposes all Wave 3 official boards (got %d)" % game.official_layout_choice.item_count)
	check(not game.official_layout_choice.is_item_separator(0) and "[Recommended · A]" in game.official_layout_choice.get_item_text(0), "Layout picker pins Recommended · A at index 0 as selectable item")
	var separator_count: int = 0
	for item_index in range(game.official_layout_choice.item_count):
		if game.official_layout_choice.is_item_separator(item_index):
			separator_count += 1
	check(separator_count >= 1, "Layout picker includes grouped section separators (got %d)" % separator_count)
	check(game.official_recommended_layout_row.visible and game.official_use_layout_a_button.visible and game.official_random_layout_button.visible, "Recommended layout quick actions are visible")
	# Explicit choice is respected when dispositions change.
	game._select_official_terrain_layout("ca-2026-27-take-and-hold-mirror-b-v2")
	var p1_picker: OptionButton = game.official_force_disposition_choice_p1
	var alt_index := -1
	for i: int in range(p1_picker.item_count):
		if str(p1_picker.get_item_metadata(i)) == "priority-assets":
			alt_index = i
	if alt_index >= 0:
		p1_picker.select(alt_index)
		game.official_force_disposition_choices[1] = "priority-assets"
		game._refresh_force_disposition_help()
		check(game._selected_official_terrain_layout() == "ca-2026-27-take-and-hold-mirror-b-v2", "Manual battlefield choice is not overridden by disposition change")
	game.official_layout_manual_override = false
	game._refresh_force_disposition_help()
	var new_recommended: Array = MainScreenFlow.recommended_layouts_for_host(game)
	check(new_recommended.size() == 3, "Disposition pair resolves 3 recommended layouts")
	check(game._selected_official_terrain_layout() == str(new_recommended[0].get("board_id", "")), "Auto-select follows the new pairing's Layout A")
	game.official_use_layout_a_button.pressed.emit()
	await process_frame
	check(game._selected_official_terrain_layout() == str(new_recommended[0].get("board_id", "")), "Use Layout A selects the recommended A board")
	game.official_random_layout_button.pressed.emit()
	await process_frame
	var recommended_ids: Array[String] = []
	for entry: Dictionary in new_recommended:
		recommended_ids.append(str(entry.get("board_id", "")))
	check(game._selected_official_terrain_layout() in recommended_ids, "Random A/B/C selects one of the recommended boards")
	game.checked_rosters_choice.set_pressed_no_signal(false)
	game.official_mission_choice.set_pressed_no_signal(false)
	game._refresh_setup_option_controls()
	game._refresh_official_layout_controls()

	# Formations tab: army-builder entry context + faction filter + clone.
	game.army_builder.formation_templates_requested.emit("Orks")
	await process_frame
	check(dialog.visible and dialog._context == "army_builder", "Army Builder opens the dialog in clone context")
	check(dialog.current_tab() == 1, "Dialog opens on Formations tab")
	check(dialog.formation_count() == 3, "Orks filter shows starter + classic + Strike Force (got %d)" % dialog.formation_count())
	check(not dialog.assign_p1_button.visible and not dialog.assign_p2_button.visible and dialog.clone_button.visible, "Army Builder context offers Clone to Army Builder only")
	check(dialog.clone_button.theme_type_variation == &"PrimaryButton", "Clone to Army Builder is the primary CTA in Army Builder context")
	check(dialog.select_formation("classic:orks"), "Select classic Orks formation")
	check("980" in dialog.detail_text(), "Classic Orks detail shows 980 pts: %s" % dialog.detail_text().left(120))
	dialog._tier_control.set_selected("strike_force", true)
	dialog.faction_picker.select(0)
	dialog._on_faction_selected(0)
	await process_frame
	check(dialog.select_formation("sf:ultramarines-freeblade"), "Select a Strike Force formation")
	var strike_detail: String = dialog.detail_text()
	check("1970/2000 pts" in strike_detail and "4/4 DP" in strike_detail, "Strike Force formation detail lists DP budget and points: %s" % strike_detail.left(160))
	check("simultaneously" in strike_detail, "Strike Force formation detail states simultaneous multi-detachment execution: %s" % strike_detail.left(240))
	check("Allies: Freeblade · Imperial Knights" in strike_detail, "Strike Force formation detail shows allied contract: %s" % strike_detail.left(200))
	check("Strike Force · 2000 pts" in dialog._tier_badge._label.text, "Formation detail shows Strike Force tier badge")
	dialog._tier_control.set_selected("all", true)
	await process_frame
	check(dialog.select_formation("classic:orks"), "Reselect classic Orks formation for clone")
	dialog.clone_button.pressed.emit()
	await process_frame
	await process_frame
	check(not dialog.visible, "Clone closes the dialog")
	check(str(game.army_builder.draft.get("faction", "")) == "Orks", "Cloned draft faction is Orks")
	check(not game.army_builder.draft.get("entries", []).is_empty(), "Cloned draft has entries")
	check(game.army_builder.dirty, "Cloned draft is dirty/editable")
	check(not game.army_builder.draft.has("preset_formation_id"), "Editable clone strips preset stamps")
	check(game.army_builder.editor.visible, "Army Builder editor opens on clone")

	# Esc closes and restores focus to the opener (menu button).
	game.main_menu.classic_battles_button.grab_focus()
	game._open_classic_battles_dialog(0, "")
	await process_frame
	check(dialog.visible, "Dialog reopens for Esc check")
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	dialog._unhandled_input(esc)
	await process_frame
	check(not dialog.visible, "ui_cancel closes the dialog")
	check(root.gui_get_focus_owner() == game.main_menu.classic_battles_button, "Focus restored to opener after Esc")

	# Skirmish load clears CA mission while selecting the 43x43 dense board.
	dialog.open_dialog(0, "", "new_match")
	await process_frame
	dialog.solo_choice.set_pressed_no_signal(true)
	dialog.swap_choice.set_pressed_no_signal(false)
	check(dialog.select_battle("battle:skirmish-pariah-nexus"), "Select Pariah for skirmish setup load")
	dialog.load_button.pressed.emit()
	await process_frame
	check(not dialog.visible, "Skirmish load into setup closes the dialog")
	check(not game.official_mission_choice.button_pressed, "Skirmish load disables the CA mission")
	check(game._match_terrain_layout() == "skirmish-incursion-dense-v2", "Skirmish load selects the 43x43 dense board (got %s)" % game._match_terrain_layout())
	check("Configured match • locally ready" in game.saved_army_review.text, "Skirmish configured match preview is ready: %s" % game.saved_army_review.text)

	# Strike Force battle load syncs 2000-pt multi-detachment forces and official board.
	dialog.open_dialog(0, "", "new_match")
	await process_frame
	dialog.solo_choice.set_pressed_no_signal(true)
	dialog.swap_choice.set_pressed_no_signal(false)
	check(dialog.select_battle("battle:sf-crusade-indomitus"), "Select Strike Force battle for load")
	dialog.load_button.pressed.emit()
	await process_frame
	check(not dialog.visible, "Strike Force battle load closes the dialog")
	check(_picker_selected_id(game.saved_army_pickers[1]) == "sf:ultramarines-freeblade", "Strike Force P1 list synced (got %s)" % _picker_selected_id(game.saved_army_pickers[1]))
	check(_picker_selected_id(game.saved_army_pickers[2]) == "sf:necrons-szarekhan-phalanx", "Strike Force P2 list synced (got %s)" % _picker_selected_id(game.saved_army_pickers[2]))
	check(game._selected_official_terrain_layout() == "ca-2026-27-take-and-hold-mirror-a-v2", "Strike Force load selects its official board")
	check(game.official_mission_choice.button_pressed and game.unit_abilities_choice.button_pressed and game.combat_doctrines_choice.button_pressed, "Strike Force load enables CA mission and current rule toggles")
	check(_picker_selected_metadata(game.marine_detachment_choice) == "blade-of-ultramar", "Strike Force P1 primary detachment picker synced to Blade of Ultramar (got %s)" % _picker_selected_metadata(game.marine_detachment_choice))
	check(_picker_selected_metadata(game.faction_detachment_pickers[2]) == "awakened-dynasty", "Strike Force P2 primary detachment picker synced to Awakened Dynasty (got %s)" % _picker_selected_metadata(game.faction_detachment_pickers[2]))
	check("Configured match • locally ready" in game.saved_army_review.text, "Strike Force configured match preview is ready: %s" % game.saved_army_review.text)

	# Localization en -> pt_BR.
	UiText.set_locale("pt_BR")
	SettingsController._refresh_localized_surfaces(game)
	check(dialog.launch_button.text == "Iniciar Batalha", "Dialog launch button translates: %s" % dialog.launch_button.text)
	check(game.main_menu.classic_battles_button.text == "Batalhas clássicas e iniciais", "Menu classic button translates: %s" % game.main_menu.classic_battles_button.text)
	check(game.classic_battles_browse_button.text == "Procurar Batalhas Clássicas e Iniciais…", "Lobby browse button translates: %s" % game.classic_battles_browse_button.text)
	var battle_tab_button: Button = dialog._tab_control.button_for("battles")
	check(battle_tab_button != null and battle_tab_button.text == "Batalhas Clássicas e de Início", "Dialog tab translates")
	UiText.set_locale("en")
	SettingsController._refresh_localized_surfaces(game)
	dialog.apply_localization()
	game.main_menu.apply_localization()

	# Real launch into a live match (controlled visual preparation).
	dialog.open_dialog(0, "", "new_match")
	await process_frame
	dialog.solo_choice.set_pressed_no_signal(true)
	dialog.swap_choice.set_pressed_no_signal(false)
	check(dialog.select_battle("battle:skirmish-pariah-nexus"), "Select Pariah for launch")
	dialog.launch_button.pressed.emit()
	await process_frame
	check(game.local_visual_preflight_pending or game.combat_enabled, "Launch begins controlled visual preflight or starts synchronously (status: %s, pending=%s combat=%s)" % [game.status.text, str(game.local_visual_preflight_pending), str(game.combat_enabled)])
	if game.local_visual_preflight_pending:
		preparer.finish_preparation(true)
		await process_frame
		await process_frame
		await process_frame
	check(game.combat_enabled, "Launch creates a live match (status: %s)" % game.status.text)
	check(not game.state.is_empty() and not game.state.has("error"), "Launched state has no error: %s" % str(game.state.get("error", "")))
	check(str(game.state.terrain.id) == "skirmish-incursion-dense-v2" and (game.state.board_size as Vector2).is_equal_approx(Vector2(43, 43)), "Launched skirmish uses the dense 43x43 board")
	check(not Combat.Mission.enabled(game.state), "Launched skirmish uses the streamlined mission, not the CA deck")
	check(not game.official_mission, "Launched skirmish host flag mirrors the streamlined mission")
	check(str(game.marine_detachments.get(1, "")) == "gladius", "Launched P1 Marine detachment is Gladius")
	var warlords: Dictionary = game.state.get("unit_abilities", {}).get("warlords", {}) if game.state.get("unit_abilities", {}) is Dictionary else {}
	check(warlords.has(1) and warlords.has(2), "Launched match has both Warlords pre-bound")
	check(game.m11_session.solo_ai_enabled, "Solo AI enabled for launched battle")
	check(game.state.get("squads", {}).values().any(func(square: Variant) -> bool: return square is Dictionary and bool(square.get("attached", false))), "Launched match has Leader attachments pre-applied")

	MatchSave.clear_storage_dir_override()
	_remove_tree(ProjectSettings.globalize_path(TEST_SAVE_ROOT))
	if failures == 0:
		print("CLASSIC BATTLES UI: PASS")
	else:
		print("CLASSIC BATTLES UI: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
