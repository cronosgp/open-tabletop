extends VBoxContainer
## Explainable combat preview (industry item #5).
## Pre-commit odds + modifier attribution chips driven by
## AttackPlan.preview_breakdown(...) / context["modifier_breakdown"].
## Presentation only: never submits commands or changes match state.

const ScopeBadgeScript = preload("res://scripts/ui/components/scope_badge.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")

var odds_label: Label
var chips_row: HFlowContainer
var _last_breakdown: Dictionary = {}


func _ready() -> void:
	add_theme_constant_override("separation", 4)
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_PASS
	var title := Label.new()
	title.text = UiText.t("UI_PREVIEW_TITLE", "Combat preview")
	UiTheme.apply_text_style(title, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_SECONDARY)
	add_child(title)
	odds_label = Label.new()
	odds_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	odds_label.max_lines_visible = -1
	odds_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	odds_label.add_theme_font_size_override("font_size", 14)
	odds_label.add_theme_color_override("font_color", UiTokens.INK_PRIMARY)
	odds_label.visible = false
	add_child(odds_label)
	chips_row = HFlowContainer.new()
	chips_row.add_theme_constant_override("h_separation", 5)
	chips_row.add_theme_constant_override("v_separation", 4)
	chips_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(chips_row)
	visible = false


func _threshold_percent(threshold: int) -> int:
	if threshold <= 0:
		return 100
	if threshold >= 7:
		return 0
	return int(round(float(7 - threshold) / 6.0 * 100.0))


func _format_threshold(threshold: int) -> String:
	if threshold <= 0:
		return UiText.t("UI_PREVIEW_AUTO", "Auto")
	if threshold >= 7:
		return "—"
	return "%d+" % threshold


## previews: Array of AttackPlan.preview_breakdown(...) dictionaries.
func show_previews(previews: Array) -> void:
	var usable: Array = []
	for entry: Variant in previews:
		if entry is Dictionary and str(entry.get("error", "missing")).is_empty():
			usable.append(entry)
	if usable.is_empty():
		hide_preview()
		return
	var first: Dictionary = usable[0]
	var hit_target := int(first.get("hit_target", 0))
	var wound_target := int(first.get("wound_target", 0))
	var save_target := int(first.get("save_target", 7))
	var invuln := int(first.get("invulnerable_target", 0))
	var save_needed := save_target
	if invuln > 0:
		save_needed = mini(save_needed, invuln)
	var total_damage := 0.0
	var total_wounds := 0.0
	for entry2: Variant in usable:
		total_damage += float(entry2.get("expected_damage", 0.0))
		total_wounds += float(entry2.get("expected_wounds", 0.0))
	var parts: Array[String] = [
		"%s %s (%d%%)" % [UiText.t("UI_PREVIEW_HIT", "Hit"), _format_threshold(hit_target), _threshold_percent(hit_target)],
		"%s %s (%d%%)" % [UiText.t("UI_PREVIEW_WOUND", "Wound"), _format_threshold(wound_target), _threshold_percent(wound_target)],
		"%s %s" % [UiText.t("UI_PREVIEW_SAVE", "Save"), _format_threshold(save_needed)],
		"%s %.1f" % [UiText.t("UI_PREVIEW_EXPECTED", "Exp. dmg"), total_damage],
	]
	var keywords: Array = first.get("modifier_breakdown", {}).get("keywords", []) if first.get("modifier_breakdown", null) is Dictionary else []
	var callouts: Array[String] = []
	for key: Variant in keywords:
		match str(key):
			"lethal-hits":
				callouts.append(UiText.t("UI_PREVIEW_LETHAL", "Lethal"))
			"devastating-wounds":
				callouts.append(UiText.t("UI_PREVIEW_DEVASTATING", "Devastating"))
			"sustained-hits":
				callouts.append(UiText.t("UI_PREVIEW_SUSTAINED", "Sustained"))
			"twin-linked":
				callouts.append(UiText.t("UI_PREVIEW_TWINLINKED", "Twin-linked"))
	if not callouts.is_empty():
		parts.append("Crit · " + " / ".join(callouts))
	if usable.size() > 1:
		parts.append("+%d %s" % [usable.size() - 1, UiText.t("UI_PREVIEW_MORE_POOLS", "more pools")])
	odds_label.text = " · ".join(parts)
	odds_label.visible = true
	visible = true
	show_breakdown(first.get("modifier_breakdown", {}))


## Post-roll receipt: attribution chips only (odds line hidden).
func show_breakdown(breakdown: Dictionary) -> void:
	if breakdown.is_empty():
		return
	_last_breakdown = breakdown.duplicate(true)
	for child: Node in chips_row.get_children():
		child.queue_free()
	_add_pipe_chips(breakdown.get("hit", {}), UiText.t("UI_PREVIEW_HIT", "Hit"))
	_add_pipe_chips(breakdown.get("wound", {}), UiText.t("UI_PREVIEW_WOUND", "Wound"))
	var ap_result: Variant = breakdown.get("ap", {})
	if ap_result is Dictionary and int(ap_result.get("clamped_delta", 0)) != 0:
		_add_chip("%+d AP" % int(ap_result["clamped_delta"]), "warn", "AP %s (pipeline final %s)" % [str(ap_result.get("clamped_delta", "")), str(ap_result.get("final", ""))])
	var save_info: Variant = breakdown.get("save", {})
	if save_info is Dictionary and bool(save_info.get("cover", false)):
		_add_chip(UiText.t("UI_PREVIEW_COVER", "Cover"), "info", UiText.t("UI_PREVIEW_COVER_TIP", "Target benefits from cover in this preview."))
	var rerolls: Variant = breakdown.get("rerolls", {})
	if rerolls is Dictionary:
		if str(rerolls.get("hit_reroll", "none")) not in ["", "none"]:
			_add_chip("%s: %s" % [UiText.t("UI_PREVIEW_HIT", "Hit"), str(rerolls["hit_reroll"])], "gold", UiText.t("UI_PREVIEW_REROLL_TIP", "Hit reroll granted before rolling."))
		if str(rerolls.get("wound_reroll", "none")) not in ["", "none"]:
			_add_chip("%s: %s" % [UiText.t("UI_PREVIEW_WOUND", "Wound"), str(rerolls["wound_reroll"])], "gold", UiText.t("UI_PREVIEW_REROLL_TIP", "Hit reroll granted before rolling."))
	for outcome: Variant in breakdown.get("declarative_effects", []):
		if outcome is Dictionary:
			_add_chip(str(outcome.get("label", outcome.get("source_id", ""))), "gold", str(outcome.get("source_id", "")))
	visible = true


func _add_pipe_chips(pipe: Variant, stat_label: String) -> void:
	if not pipe is Dictionary:
		return
	var final_delta := int(pipe.get("clamped_delta", 0))
	var entries: Array = pipe.get("entries", []) if pipe.get("entries", null) is Array else []
	for entry: Variant in entries:
		if not entry is Dictionary:
			continue
		var value: Variant = entry.get("value", 0)
		if not (value is int or value is float):
			continue
		var iv := int(value)
		if iv == 0:
			continue
		var tone := "ok" if iv > 0 else "warn"
		var text := "%s %+d · %s" % [stat_label, iv, str(entry.get("label", entry.get("source_id", "")))]
		_add_chip(text, tone, "%s · %s" % [stat_label, str(entry.get("source_id", ""))])
	if bool(pipe.get("clamped", false)) and int(pipe.get("raw_delta", 0)) != final_delta:
		_add_chip(UiText.t("UI_PREVIEW_CAP", "Cap ±1 applied"), "muted", UiText.t("UI_PREVIEW_CAP_TIP", "Hit/wound modifiers are capped at ±1 in 11e."))
	if bool(pipe.get("ignored", false)):
		_add_chip(UiText.t("UI_PREVIEW_IGNORED", "Modifiers ignored"), "muted", UiText.t("UI_PREVIEW_IGNORED_TIP", "This attack ignores hit/wound modifiers."))


func _add_chip(text: String, tone: String, tip: String) -> void:
	var badge = ScopeBadgeScript.new(text, tone, tip)
	badge.focus_mode = Control.FOCUS_ALL
	chips_row.add_child(badge)


func hide_preview() -> void:
	visible = false
	if odds_label != null:
		odds_label.visible = false
	for child: Node in chips_row.get_children():
		child.queue_free()
	_last_breakdown = {}


func chip_count() -> int:
	return chips_row.get_child_count() if chips_row != null else 0


func last_breakdown() -> Dictionary:
	return _last_breakdown.duplicate(true)
