extends VBoxContainer
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
signal page_requested(start: int)
signal export_replay_requested
signal watch_replay_requested
var first := 0
var total := 0
var items: Array = []
var summary: Label
var list: ItemList
var detail: TextEdit
var previous: Button
var next: Button
var export_replay_button: Button
var watch_replay_button: Button
var replay_status: Label
var technical := CheckButton.new()
var event_scroll := ScrollContainer.new()
var event_cards := VBoxContainer.new()
var current_selection := -1
var checkpoint_note := ""

func _ready() -> void:
	var help := Label.new()
	help.text = "Events and D6 rolls in the order they occurred.\nViewing history does not change the match."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.max_lines_visible = -1
	help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	add_child(help)
	var row := HBoxContainer.new()
	add_child(row)
	previous = Button.new()
	previous.text = "Previous"
	previous.pressed.connect(func(): page_requested.emit(maxi(0, first - 20)))
	row.add_child(previous)
	next = Button.new()
	next.text = "Next"
	next.pressed.connect(func(): page_requested.emit(first + 20))
	row.add_child(next)
	var refresh := Button.new()
	refresh.text = "Latest"
	refresh.pressed.connect(func(): page_requested.emit(-1))
	row.add_child(refresh)
	export_replay_button = Button.new()
	export_replay_button.text = "Export replay"
	export_replay_button.tooltip_text = "Save a verified, read-only .otreplay bundle of this match's journal."
	export_replay_button.pressed.connect(func(): export_replay_requested.emit())
	row.add_child(export_replay_button)
	watch_replay_button = Button.new()
	watch_replay_button.text = "Watch replay"
	watch_replay_button.tooltip_text = "Open read-only 3D board playback for this match."
	watch_replay_button.pressed.connect(func(): watch_replay_requested.emit())
	row.add_child(watch_replay_button)
	replay_status = Label.new()
	replay_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	replay_status.max_lines_visible = -1
	replay_status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	replay_status.add_theme_color_override("font_color", Color("9cc8a8"))
	replay_status.visible = false
	add_child(replay_status)
	summary = Label.new()
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.max_lines_visible = -1
	summary.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	add_child(summary)
	technical.text = "Show technical record"
	technical.toggled.connect(func(expanded: bool):
		detail.visible = expanded
		event_scroll.visible = not expanded
		_select(current_selection)
	)
	add_child(technical)
	list = ItemList.new()
	list.custom_minimum_size = Vector2(0, 120)
	list.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.size_flags_vertical = Control.SIZE_FILL
	list.item_selected.connect(_select)
	add_child(list)
	event_scroll.custom_minimum_size = Vector2(0, 180)
	event_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	event_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(event_scroll)
	event_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_cards.add_theme_constant_override("separation", 10)
	event_scroll.add_child(event_cards)
	detail = TextEdit.new()
	detail.editable = false
	detail.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	detail.custom_minimum_size = Vector2(0, 180)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_theme_color_override("font_readonly_color", Color("e3e5e8"))
	add_child(detail)
	detail.visible = false
	show_page({"items": [], "start": 0, "total": 0})

func show_page(page: Dictionary) -> void:
	items = page.items
	first = page.start
	total = page.total
	summary.text = "Records %d–%d of %d" % [first + 1 if total > 0 else 0, first + items.size(), total]
	var compacted_entries := int(page.get("compacted_entries", 0))
	if compacted_entries > 0:
		summary.text += "\nEarlier history was compacted after %d records." % compacted_entries
	summary.tooltip_text = ""
	var checkpoint: Dictionary = page.get("checkpoint", {})
	checkpoint_note = ""
	if not checkpoint.is_empty():
		var tip := str(checkpoint.get("hash", ""))
		var short_tip := tip.substr(0, 12) if tip.length() >= 12 else tip
		checkpoint_note = "Journal chain tip #%d • %s" % [int(checkpoint.get("count", 0)), short_tip]
		summary.tooltip_text = "Current journal chain tip. The matching saved checkpoint verifies the recorded prefix when the save is resumed. Full tip: %s" % tip
	if not page.get("notice", "").is_empty(): summary.text += "\n" + page.notice
	previous.disabled = first <= 0
	next.disabled = first + items.size() >= total
	if export_replay_button != null:
		export_replay_button.disabled = total <= 0
	if watch_replay_button != null:
		watch_replay_button.disabled = total <= 0
	list.clear()
	for entry: Dictionary in items:
		var phase_name := str(entry.get("phase", "Match")).replace("_", " ").capitalize()
		var preview := _entry_preview(entry)
		var row := list.add_item("R%d · P%d turn · %s · %s" % [int(entry.get("round", 0)), int(entry.get("active", 0)), phase_name, preview])
		list.set_item_tooltip(row, _entry_tooltip(entry))
	if items.is_empty():
		current_selection = -1
		for card: Node in event_cards.get_children(): card.free()
		detail.text = "No records available. History begins when the match is saved or the first action is taken."
		_event_card("No recorded events", detail.text)
	else:
		list.select(items.size() - 1)
		list.ensure_current_is_visible()
		_select(items.size() - 1)

func _select(index: int) -> void:
	if index < 0 or index >= items.size(): return
	current_selection = index
	var entry: Dictionary = items[index]
	var messages: Array = entry.get("messages", [])
	for card: Node in event_cards.get_children(): card.free()
	var attack_record: Dictionary = entry.get("attack_summary", entry.get("patch", {}).get("last_attack", {}))
	var roll_text := _roll_summary(entry.get("roll_summary", {}))
	if not roll_text.is_empty():
		_event_card("Recorded dice decision", roll_text)
	var allocation_lines: Array[String] = []
	if not attack_record.is_empty():
		for pool: Dictionary in attack_record.get("pools", []):
			var pool_heading := "%s → %s" % [str(pool.get("weapon_name", "Weapon")), str(pool.get("target_name", _squad_name(entry.get("patch", {}).get("squads", {}), int(pool.get("target_squad", -1)))))]
			var pool_text := "Hits %d · Wounds %d\n%d damage applied · %d models destroyed\n%d wounds prevented · %d excess damage discarded" % [int(pool.get("hits", 0)), int(pool.get("wounds", 0)), int(pool.get("damage_applied", 0)), int(pool.get("models_destroyed", 0)), int(pool.get("prevented_wounds", 0)), int(pool.get("excess_damage_discarded", 0))]
			var allocations: Array = pool.get("allocations", [])
			if not allocations.is_empty() and entry.has("attack_summary"):
				var packets: Array[String] = []
				for packet in range(allocations.size()):
					var allocation: Dictionary = allocations[packet]
					packets.append("%d. Model %d · %d applied · %d prevented · %d discarded" % [packet + 1, allocation.model, allocation.damage, allocation.prevented, allocation.discarded])
				var allocation_text := "Damage allocation\n" + "\n".join(packets)
				pool_text += "\n\n" + allocation_text
				allocation_lines.append(pool_heading + "\n" + allocation_text)
			_event_card(pool_heading, pool_text)
		var hazard: Dictionary = attack_record.get("hazardous", {})
		if int(hazard.get("total", 0)) > 0: _event_card("Hazardous · attacking unit", "%d mortal wounds generated before prevention" % int(hazard.total))
	elif roll_text.is_empty():
		var event_context := "Round %s · %s · Player %s active" % [str(entry.get("round", "—")), str(entry.get("phase", "Match")).replace("_", " ").capitalize(), str(entry.get("active", "—"))]
		_event_card(event_context, "Shared context for the events below." if not messages.is_empty() else "Match state recorded.")
	for message: Variant in messages:
		var text := str(message).strip_edges()
		if text.is_empty(): continue
		var heading := _event_heading(text)
		_event_card(heading, "" if heading == text else text)
	var lines: Array[String] = ["RECORD #%d  •  %s UTC" % [entry.sequence, entry.utc], "Round %s  ·  Player %s active  ·  %s  ·  revision %s" % [str(entry.get("round", "—")), str(entry.get("active", "—")), str(entry.get("phase", "—")).replace("_", " ").capitalize(), str(entry.get("revision", "—"))]]
	if entry.kind == "start": lines.append("Match history begins here.")
	elif entry.kind == "checkpoint": lines.append("History checkpoint. %d earlier records were compacted to keep the journal bounded." % int(entry.get("compacted_entries", 0)))
	if not messages.is_empty():
		lines.append("\nEVENTS")
		for message in messages: lines.append("• " + str(message))
	var changes: Array = entry.get("changes", [])
	if not changes.is_empty():
		lines.append("\nMODEL / STATE CHANGES")
		for change in changes: lines.append("• " + str(change))
	if not roll_text.is_empty(): lines.append("\nDICE DECISION\n" + roll_text)
	if not allocation_lines.is_empty(): lines.append("\n" + "\n\n".join(allocation_lines))
	var patch: Dictionary = entry.get("patch", {})
	var attack: Dictionary = patch.get("last_attack", {})
	if not attack.is_empty(): _append_attack_details(lines, attack, patch.get("squads", {}))
	var results: Array = entry.get("results", [])
	if not results.is_empty() and attack.is_empty():
		lines.append("\nRESULT DETAILS")
		for result in results: lines.append("• " + str(result))
	if not entry.get("dice", []).is_empty():
		lines.append("\nD6 ROLL ORDER  •  recorded values only")
		for index_d6 in range(entry.dice.size()):
			var die: Dictionary = entry.dice[index_d6]
			lines.append("%d. D%d → %d  ·  %s  ·  Player %s  ·  revision %s" % [index_d6 + 1, int(die.get("sides", 6)), int(die.get("value", 0)), str(die.get("phase", "—")).replace("_", " ").capitalize(), str(die.get("active", "—")), str(die.get("revision", "—"))])
	detail.text = "\n".join(lines)
	if technical.button_pressed and not checkpoint_note.is_empty(): detail.text += "\n\n" + checkpoint_note

func _entry_preview(entry: Dictionary) -> String:
	var roll: Dictionary = entry.get("roll_summary", {})
	if roll.get("rerolled", false): return _roll_summary(roll).get_slice("\n", 0)
	var attack_record: Dictionary = entry.get("attack_summary", entry.get("patch", {}).get("last_attack", {}))
	if not attack_record.is_empty():
		var pools: Array = attack_record.get("pools", [])
		if not pools.is_empty():
			var pool: Dictionary = pools[0]
			return "%s → %s" % [str(pool.get("weapon_name", "Weapon")), str(pool.get("target_name", "Target"))]
		return "Attack recorded"
	for message: Variant in entry.get("messages", []):
		var text := str(message).strip_edges()
		if not text.is_empty(): return _event_heading(text)
	var kind := str(entry.get("kind", "")).capitalize()
	return kind if not kind.is_empty() else "Recorded state"

func _entry_tooltip(entry: Dictionary) -> String:
	var messages: Array = entry.get("messages", [])
	var lines: Array[String] = []
	for message: Variant in messages:
		var text := str(message).strip_edges()
		if not text.is_empty(): lines.append(text)
	if lines.is_empty(): lines.append(_entry_preview(entry))
	var dice_count: int = int(entry.get("dice", []).size())
	if dice_count > 0: lines.append("%d recorded dice. Open the technical record for the D6 order." % dice_count)
	return "\n".join(lines)

func _event_heading(message: String) -> String:
	var trimmed := message.strip_edges()
	var sentence := trimmed.find(". ")
	if sentence > 12 and sentence <= 88: return trimmed.substr(0, sentence + 1)
	return trimmed

func _roll_summary(roll: Dictionary) -> String:
	if roll.is_empty(): return ""
	var stage := str(roll.get("kind", "")).trim_prefix("after_").trim_suffix("_roll").replace("_", " ").replace("-", " ").capitalize()
	var player := int(roll.get("player", 0))
	if player in [1, 2]: stage = "Player %d · %s" % [player, stage]
	var original: Array = roll.get("original_rolls", [])
	var final: Array = roll.get("rolls", [])
	if not bool(roll.get("rerolled", false)):
		return "%s · Recorded dice %s" % [stage, str(final)]
	var die := int(roll.get("die", -1))
	var selection := " · Die %d" % (die + 1) if die >= 0 else ""
	return "%s · Re-roll%s\nOriginal %s → Final %s" % [stage, selection, str(original), str(final)]

func _event_card(title: String, body: String) -> void:
	var panel := PanelContainer.new()
	var style := UiTheme.make_box(UiTokens.SURFACE_CARD, UiTokens.border_default(), UiTokens.RADIUS_MD, 1, 12, 10)
	panel.add_theme_stylebox_override("panel", style)
	event_cards.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 4)
	panel.add_child(column)
	for text: String in [title, body]:
		if text.is_empty(): continue
		var label := Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.max_lines_visible = -1
		label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiTheme.apply_text_style(
			label,
			UiTokens.TEXT_H3 if text == title else UiTokens.TEXT_BODY,
			"semibold" if text == title else "regular",
			UiTokens.GOLD_BRIGHT if text == title else UiTokens.INK_PRIMARY
		)
		label.text = text
		column.add_child(label)

func _append_attack_details(lines: Array[String], attack: Dictionary, squads: Dictionary) -> void:
	lines.append("\nATTACK RESOLUTION")
	lines.append(str(attack.get("message", "Attack recorded.")))
	var assignments: Array = attack.get("assignments", [])
	if not assignments.is_empty():
		lines.append("Models that attacked / target assignments:")
		for assignment: Dictionary in assignments:
			var model := int(assignment.get("model", -1))
			var target := int(assignment.get("target", -1))
			var target_name := _squad_name(squads, target)
			var weapon := str(assignment.get("weapon", assignment.get("weapon_name", "")))
			var profile := str(assignment.get("profile", ""))
			var label := "Model %d → %s" % [model, target_name]
			if not weapon.is_empty(): label += " · " + weapon
			if not profile.is_empty(): label += " / " + profile
			if assignment.has("amount"): label += " · %s assigned" % str(assignment.amount)
			lines.append("• " + label)
	var pools: Array = attack.get("pools", [])
	for pool_index in range(pools.size()):
		var pool: Dictionary = pools[pool_index]
		lines.append("Pool %d · %s → %s" % [pool_index + 1, str(pool.get("weapon_name", "Weapon")), _squad_name(squads, int(pool.get("target_squad", -1)))])
		var totals: Array[String] = []
		for key: String in ["attacks", "hits", "wounds", "unsaved", "save_count", "damage_applied", "models_destroyed", "prevented_wounds", "excess_damage_discarded"]:
			if pool.has(key): totals.append("%s %s" % [key.replace("_", " ").capitalize(), str(pool[key])])
		if not totals.is_empty(): lines.append("  " + "  ·  ".join(totals))
		for key: String in ["attack_count_rolls", "hit_rolls", "wound_rolls", "save_rolls", "final_hit_rolls", "final_wound_rolls"]:
			if pool.has(key): lines.append("  %s: %s" % [key.replace("_", " ").capitalize(), str(pool[key])])
		for damage: Dictionary in pool.get("damage_rolls", []):
			lines.append("  Damage %s: D6 %s → %s" % [str(damage.get("expression", "")), str(damage.get("rolls", [])), str(damage.get("value", "—"))])
		for prevention: Dictionary in pool.get("prevention_rolls", []):
			if prevention.get("rolls", []).is_empty(): continue
			lines.append("  " + _prevention_summary(prevention))
	var hazardous: Dictionary = attack.get("hazardous", {})
	if not hazardous.is_empty() and not hazardous.get("rolls", []).is_empty():
		lines.append("Hazardous: D6 %s → %s wounds" % [str(hazardous.rolls), str(hazardous.get("total", 0))])
	for prevention: Dictionary in hazardous.get("prevention", []):
		if not prevention.get("rolls", []).is_empty(): lines.append("  " + _prevention_summary(prevention))

func _prevention_summary(prevention: Dictionary) -> String:
	var rolls: Array = prevention.get("rolls", [])
	var outcomes: Array = prevention.get("roll_outcomes", [])
	var faces: Array[String] = []
	var classified := 0
	for index in range(rolls.size()):
		var value := int(rolls[index])
		var face := str(value)
		if index < outcomes.size() and outcomes[index] is Dictionary:
			var outcome: Dictionary = outcomes[index]
			if int(outcome.get("roll", -1)) == value:
				face += "✓" if outcome.get("success", false) else "×"
				classified += 1
		faces.append(face)
	var note := "Feel No Pain %d+: D6 %s · %d wounds prevented" % [int(prevention.get("target", 0)), ", ".join(faces), int(prevention.get("prevented", 0))]
	var missing_outcomes := rolls.size() - classified
	if missing_outcomes == 1: note += " · 1 per-die outcome unavailable"
	elif missing_outcomes > 1: note += " · %d per-die outcomes unavailable" % missing_outcomes
	return note

func show_replay_status(message: String, is_error: bool = false) -> void:
	if replay_status == null:
		return
	replay_status.text = message
	replay_status.visible = not message.is_empty()
	replay_status.add_theme_color_override("font_color", Color("e5a394") if is_error else Color("9cc8a8"))

func set_replay_actions_enabled(can_export: bool, can_watch: bool) -> void:
	if export_replay_button != null:
		export_replay_button.visible = can_export
	if watch_replay_button != null:
		watch_replay_button.visible = can_watch

func _squad_name(squads: Dictionary, squad_id: int) -> String:
	var squad: Dictionary = squads.get(squad_id, squads.get(str(squad_id), {}))
	return str(squad.get("name", "Unit %d" % squad_id))
