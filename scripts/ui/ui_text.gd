class_name UiText
extends RefCounted
## Lightweight localization helper backed by data/locales/ui_strings.csv.
## Preserves English as default unless the user selects another supported locale.

const CATALOG_PATH := "res://data/locales/ui_strings.csv"
const DEFAULT_LOCALE := "en"
const SUPPORTED_LOCALES := [
	{"id": "en", "label": "English (en)"},
	{"id": "pt_BR", "label": "Português (Brasil) (pt_BR)"},
]

static var _loaded := false
static var _active_locale := DEFAULT_LOCALE
static var _discovered_locale_ids: Array[String] = []

static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	if TranslationServer.get_locale().is_empty():
		TranslationServer.set_locale(DEFAULT_LOCALE)
	# If Godot already imported .translation resources and resolved a known key, keep them;
	# otherwise parse the CSV directly so headless scripts and clean runs work identically.
	var probe := str(TranslationServer.translate(&"UI_COMMON_CLOSE"))
	if probe != "UI_COMMON_CLOSE" and not probe.is_empty():
		return
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return
	var header := file.get_csv_line()
	if header.size() < 2:
		file.close()
		return
	var translations: Dictionary = {}
	for col in range(1, header.size()):
		var locale_id := str(header[col]).strip_edges()
		if locale_id.is_empty():
			continue
		if locale_id not in _discovered_locale_ids:
			_discovered_locale_ids.append(locale_id)
		var tr_obj := Translation.new()
		tr_obj.locale = locale_id
		translations[col] = tr_obj
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() == 0:
			continue
		var key := str(row[0]).strip_edges()
		if key.is_empty():
			continue
		for col_value: Variant in translations:
			var col := int(col_value)
			if col < row.size():
				var value := str(row[col]).replace("\\n", "\n")
				if not value.is_empty():
					var translation_value: Variant = translations[col]
					if translation_value is Translation:
						var translation: Translation = translation_value
						translation.add_message(StringName(key), value)
	file.close()
	for tr_obj: Translation in translations.values():
		TranslationServer.add_translation(tr_obj)
	TranslationServer.set_locale(_active_locale)

static func supported_locale_ids() -> Array[String]:
	var ids: Array[String] = []
	for entry: Dictionary in SUPPORTED_LOCALES:
		ids.append(str(entry.id))
	for extra: String in _discovered_locale_ids:
		if extra not in ids:
			ids.append(extra)
	return ids

static func discovered_locale_ids() -> Array[String]:
	ensure_loaded()
	return _discovered_locale_ids.duplicate()

static func normalize_locale(locale: String) -> String:
	var trimmed := locale.strip_edges()
	if trimmed in supported_locale_ids():
		return trimmed
	if trimmed.to_lower().begins_with("pt"):
		return "pt_BR"
	return DEFAULT_LOCALE

static func set_locale(locale: String) -> String:
	ensure_loaded()
	_active_locale = normalize_locale(locale)
	TranslationServer.set_locale(_active_locale)
	return _active_locale

static func current_locale() -> String:
	ensure_loaded()
	return _active_locale

static func t(key: String, fallback: String = "", args: Array = []) -> String:
	ensure_loaded()
	var translated := str(TranslationServer.translate(StringName(key)))
	var text: String = fallback if (translated == key or translated.is_empty()) and not fallback.is_empty() else translated
	return text % args if not args.is_empty() else text
