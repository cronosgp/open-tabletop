extends SceneTree

const UiText = preload("res://scripts/ui/ui_text.gd")
const MainMenu = preload("res://scripts/ui/main_menu.gd")
const CombatHud = preload("res://scripts/ui/combat_hud.gd")
const MissionOverview = preload("res://scripts/ui/mission_overview.gd")
const WeaponKeywordHelp = preload("res://scripts/ui/weapon_keyword_help.gd")
const CombatTray = preload("res://scripts/ui/combat_tray.gd")
const MatchResultPanel = preload("res://scripts/ui/match_result_panel.gd")
const RoundReceipt = preload("res://scripts/ui/round_receipt.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _run() -> void:
	UiText.set_locale("en")
	check(UiText.current_locale() == "en", "Default locale is en")
	check(UiText.t("UI_MENU_NEW_MATCH", "fallback") == "New match", "en resolves UI_MENU_NEW_MATCH")

	var menu := MainMenu.new()
	var hud := CombatHud.new()
	var overview := MissionOverview.new()
	var glossary := WeaponKeywordHelp.new()
	var tray := CombatTray.new()
	var result_panel := MatchResultPanel.new()
	var receipt := RoundReceipt.new()
	for node in [menu, hud, overview, glossary, tray, result_panel, receipt]:
		root.add_child(node)
	await process_frame

	check(menu.new_match_button.text == "New match", "MainMenu starts in English")
	check(hud.tools_button.text == "Tools", "CombatHud starts in English")
	check(glossary._toggle.text == "Show weapon ability glossary", "WeaponKeywordHelp starts in English")
	check(tray.skip.text == "Skip animation", "CombatTray starts in English")
	check(result_panel.rematch_button.text == "Rematch · same armies", "MatchResultPanel starts in English")
	check(receipt.details_button.text == "Mission details", "RoundReceipt starts in English")

	UiText.set_locale("pt_BR")
	check(UiText.current_locale() == "pt_BR", "Locale switches cleanly to pt_BR")
	for node in [menu, hud, overview, glossary, tray, result_panel, receipt]:
		node.apply_localization()
	await process_frame

	check(menu.new_match_button.text == "Nova partida", "MainMenu translates to pt_BR: %s" % menu.new_match_button.text)
	check(menu.guided_button.text == "Iniciar treinamento tático", "MainMenu training translates to pt_BR")
	check(hud.tools_button.text == "Ferramentas", "CombatHud Tools translates to pt_BR")
	check(hud.command_panel_button.text == "Mostrar painel", "CombatHud Show panel translates to pt_BR: %s" % hud.command_panel_button.text)
	hud.set_command_panel_open(true)
	check(hud.command_panel_button.text == "Ocultar painel", "CombatHud Hide panel translates to pt_BR: %s" % hud.command_panel_button.text)
	hud.set_command_panel_open(false)
	check(glossary._toggle.text == "Mostrar glossário de habilidades de armas", "WeaponKeywordHelp translates to pt_BR")
	check(tray.skip.text == "Pular animação" and tray.replay.text == "Rever dados", "CombatTray translates to pt_BR")
	check(result_panel.rematch_button.text == "Revanche · mesmos exércitos", "MatchResultPanel translates to pt_BR")
	check(receipt.details_button.text == "Detalhes da missão", "RoundReceipt translates to pt_BR")
	check("OC" in overview.timing_note.text and "Movement" in overview.timing_note.text, "pt_BR MissionOverview preserves rules terms OC and Movement in English")
	check("Combat Doctrine" in UiText.t("UI_DOCTRINE_NONE_BTN"), "pt_BR doctrine button preserves Combat Doctrine rules term")
	check("Warlord" in UiText.t("UI_DECISION_SETUP_PREP"), "pt_BR setup instruction preserves Warlord rules term")

	# Verify no raw UI_* key leaks in any updated label/button.
	for text_val: String in [
		menu.new_match_button.text, menu.guided_button.text, hud.tools_button.text,
		overview.timing_note.text, glossary._toggle.text, tray.skip.text,
		result_panel.rematch_button.text, receipt.details_button.text,
	]:
		check(not text_val.begins_with("UI_"), "No raw UI_* key leaked: %s" % text_val)

	# Verify live Settings apply + persist + revert in main scene.
	UiText.set_locale("en")
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._open_settings_screen()
	await process_frame
	check(game.language_picker != null and game.language_picker.item_count == 2, "Settings exposes Language picker with en and pt_BR")
	game.language_picker.select(1)
	game._apply_ui_preferences()
	await process_frame
	check(UiText.current_locale() == "pt_BR", "Applying Settings switches active locale to pt_BR")
	check(game.combat_hud.tools_button.text == "Ferramentas", "Applying Settings immediately updates CombatHud to pt_BR")
	check(game.tactical_overlay_close_button.text == "Fechar", "Applying Settings updates overlay Close button to pt_BR")

	# Revert back to English and clean up.
	UiText.set_locale("en")
	if game.model_imports != null:
		var pending_worker: Variant = game.model_imports.preview_worker
		if pending_worker != null and pending_worker.is_started(): pending_worker.wait_to_finish()
		game.model_imports.preview_worker = null
		game.model_imports.visual_preparation_busy = false
		await process_frame
	game.free()
	for node in [menu, hud, overview, glossary, tray, result_panel, receipt]:
		node.queue_free()
	await process_frame

	print("UI localization checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
