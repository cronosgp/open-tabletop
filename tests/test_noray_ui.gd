extends SceneTree
## Headless checks for the Online (Room Code) panel: mode switch, validation,
## room-code copy feedback, transport badge, and en/pt_BR localization.

const LanPanelScript = preload("res://scripts/ui/lan_connection_panel.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")
const MatchSave = preload("res://scripts/match_save.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("NORAY UI: " + message)
		failures += 1

func run() -> void:
	MatchSave.set_storage_dir_override("user://test-isolated/noray-ui-%d" % OS.get_process_id())
	UiText.set_locale("en")
	var panel: Control = LanPanelScript.new()
	var settings_path := "user://test-isolated/noray-ui-settings-%d.cfg" % OS.get_process_id()
	panel.settings_path = settings_path
	root.add_child(panel)
	await process_frame
	check(panel.selected_mode() == "direct", "Direct LAN is the default connection mode")
	check(panel.direct_content.visible and not panel.online_content.visible, "Direct LAN controls are shown by default")
	check(panel.host_button != null and panel.join_button != null and panel.address_input != null, "Existing direct LAN controls preserved")
	var mode_events: Array[String] = []
	panel.mode_changed.connect(func(next_mode: String): mode_events.append(next_mode))
	panel.mode_picker.select(1)
	panel.mode_picker.item_selected.emit(1)
	await process_frame
	check(panel.selected_mode() == "online" and panel.online_content.visible and not panel.direct_content.visible, "Mode selector switches to Online (Room Code)")
	check(mode_events == ["online"], "Mode switch emits mode_changed")

	var host_events := [0]
	panel.online_host_requested.connect(func(): host_events[0] += 1)
	panel.set_online_server("")
	panel.online_host_button.pressed.emit()
	check(host_events[0] == 0 and panel.online_status_label.visible, "Empty server address is rejected inline")
	panel.set_online_server("relay.example.com:bad")
	panel.online_host_button.pressed.emit()
	check(host_events[0] == 0, "Invalid server port is rejected inline")
	panel.set_online_server("relay.example.com:8890")
	panel.online_host_button.pressed.emit()
	check(host_events[0] == 1, "Valid server address emits online host request")
	var cfg := ConfigFile.new()
	check(cfg.load(settings_path) == OK and str(cfg.get_value("online", "noray_server", "")) == "relay.example.com:8890", "Relay server address persists in ui settings")

	var join_events := [0]
	panel.online_join_requested.connect(func(): join_events[0] += 1)
	panel.set_online_room_code("")
	panel.online_join_button.pressed.emit()
	check(join_events[0] == 0 and "room code" in panel.online_status_label.text.to_lower(), "Room code is required before joining")
	panel.set_online_room_code("OT-ABCD-1234")
	panel.online_join_button.pressed.emit()
	check(join_events[0] == 1, "Join Online emits with a room code")

	panel.apply_online_room("OT-ABCD-1234")
	check(panel.online_room_label.visible and "OT-ABCD-1234" in panel.online_room_label.text, "Room code label displays copyable code")
	check(panel.online_copy_code_button.visible, "Copy Code button is visible for a hosted room")
	panel.online_copy_code_button.pressed.emit()
	check("OT-ABCD-1234" in panel.online_status_label.text, "Copy Code gives feedback")

	panel.set_online_transport_mode("direct")
	check(panel.online_transport_label.visible and panel.online_transport_label.text == "Direct P2P", "Direct P2P transport badge shown")
	panel.set_online_transport_mode("relay")
	check(panel.online_transport_label.text == "UDP Relay", "UDP Relay transport badge shown")

	panel.set_online_connecting(true)
	check(panel.online_cancel_button.visible and panel.online_host_button.disabled, "Connecting state shows Cancel and disables actions")
	var cancel_events := [0]
	panel.online_cancel_requested.connect(func(): cancel_events[0] += 1)
	panel.online_cancel_button.pressed.emit()
	check(cancel_events[0] == 1, "Cancel button emits cancel request")
	panel.apply_online_status("retrying_relay", "NAT punch failed â€” retrying via UDP Relayâ€¦")
	check("retrying" in panel.online_status_label.text.to_lower() and panel.online_status_label.visible, "Relay fallback notice is visible")
	panel.apply_online_status("failed", "Could not reach Noray server at relay.example.com:8890.")
	check(panel.online_status_label.visible and "reach" in panel.online_status_label.text.to_lower(), "Explicit failure banner is visible")
	panel.set_online_connecting(false)

	UiText.set_locale("pt_BR")
	panel.apply_localization()
	await process_frame
	check(panel.mode_picker.get_item_text(0) == UiText.t("UI_NETWORK_MODE_DIRECT"), "pt_BR translates Direct LAN mode label")
	check(panel.online_host_button.text == "Hospedar Online", "pt_BR translates Host Online")
	check(panel.online_join_button.text == "Entrar Online", "pt_BR translates Join Online")
	check(panel.online_copy_code_button.text == "Copiar Codigo", "pt_BR translates Copy Code")
	check(panel.online_room_label.text == "Codigo da Sala: OT-ABCD-1234", "pt_BR translates room code label")
	check(panel.online_transport_label.text == "Relay UDP", "pt_BR translates transport badge")
	UiText.set_locale("en")
	panel.queue_free()
	await process_frame
	print("Noray UI checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)

