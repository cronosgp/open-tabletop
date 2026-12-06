extends RefCounted
## Portable .otlist roster export/import, printable text export, and fail-closed
## importer for common 40k list-builder JSON/text formats against the local catalog.

const Roster = preload("res://scripts/army_roster.gd")

const OTLIST_FORMAT_ID := "open-tabletop-list-v1"
const OTLIST_VERSION := 1
const DEFAULT_ROSTER_DIR := "user://rosters"
const IGNORED_SECTION_HEADERS := [
	"characters", "character", "battleline", "dedicated transports", "dedicated transport",
	"other datasheets", "other", "allied units", "allies", "epic hero", "epic heroes",
	"configuration", "detachment", "army rule", "warlord", "enhancements",
]

static func sanitize_filename(raw_name: String) -> String:
	var lowered := raw_name.strip_edges().to_lower()
	var out := ""
	var prev_dash := false
	for i in range(lowered.length()):
		var ch := lowered[i]
		var is_alnum := (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9")
		if is_alnum:
			out += ch
			prev_dash = false
		elif not prev_dash and not out.is_empty():
			out += "-"
			prev_dash = true
	out = out.trim_suffix("-")
	return "roster" if out.is_empty() else out.substr(0, 64)

static func _canonicalize(val: Variant) -> Variant:
	if val is float and is_finite(val) and val == floor(val):
		return int(val)
	if val is Array:
		var out_arr: Array = []
		for item: Variant in val:
			out_arr.append(_canonicalize(item))
		return out_arr
	if val is Dictionary:
		var out_dict: Dictionary = {}
		var keys: Array = (val as Dictionary).keys()
		keys.sort()
		for k: Variant in keys:
			out_dict[str(k)] = _canonicalize(val[k])
		return out_dict
	return val

static func checksum(list: Dictionary) -> String:
	var canonical := list.duplicate(true)
	canonical["id"] = ""
	return JSON.stringify(_canonicalize(canonical)).sha256_text()

static func export_otlist(list: Dictionary, catalog: Dictionary = {}) -> Dictionary:
	var err := Roster.validate(list)
	if not err.is_empty():
		return {"ok": false, "error": err}
	var exported_list := list.duplicate(true)
	exported_list["id"] = ""
	var digest := str(exported_list.get("catalog_digest", ""))
	if digest.is_empty():
		digest = str(catalog.get("digest", ""))
		exported_list["catalog_digest"] = digest
	var envelope := {
		"format_id": OTLIST_FORMAT_ID,
		"schema_version": OTLIST_VERSION,
		"edition": str(exported_list.get("edition", "11e")),
		"catalog_digest": digest,
		"sha256": checksum(exported_list),
		"list": exported_list,
	}
	return {"ok": true, "error": "", "envelope": envelope, "json": JSON.stringify(envelope, "\t")}

static func export_printable_text(list: Dictionary) -> String:
	var summary := Roster.summary(list)
	var lines: Array[String] = []
	var name := str(list.get("name", "My Army"))
	var faction := str(list.get("faction", "Unknown"))
	var category := str(list.get("category", "incursion")).replace("_", " ").capitalize()
	var limit := int(list.get("points_limit", 1000))
	lines.append("%s (%s • %d / %d pts • %s)" % [name, faction, int(summary.points), limit, category])
	var warlord_id := str(list.get("warlord_model_id", ""))
	var entries: Array = list.get("entries", [])
	for index in range(entries.size()):
		var item: Dictionary = entries[index]
		var cost: Variant = Roster.entry_cost(entries, index)
		var cost_text := "%d pts" % int(cost) if cost != null else "cost pending"
		var enhancements := ""
		var enh_id := str(item.get("enhancement_id", ""))
		if not enh_id.is_empty():
			enhancements = " [Enhancement: %s +%d pts]" % [enh_id, Roster.enhancement_cost(enh_id)]
		var warlord_tag := " [Warlord]" if (not warlord_id.is_empty() and str(item.get("unit_id", "")) in warlord_id or warlord_id.begins_with("%s:" % str(item.get("copy_instance_ids", [""])[0] if item.get("copy_instance_ids", []) is Array and not item.get("copy_instance_ids", []).is_empty() else ""))) else ""
		var equip := _saved_equipment_summary(item)
		var equip_suffix := " • " + equip if not equip.is_empty() else ""
		lines.append("%dx %s (%d models) — %s%s%s%s" % [
			int(item.get("copies", 1)),
			str(item.get("name", "Unit")),
			int(item.get("models", 0)),
			cost_text,
			warlord_tag,
			enhancements,
			equip_suffix,
		])
	if not str(list.get("notes", "")).strip_edges().is_empty():
		lines.append("")
		lines.append("Notes: " + str(list.get("notes", "")).strip_edges())
	lines.append("")
	lines.append("Exported via OpenTabletop (.otlist / printable sheet). Local planning only; full legality checks run at match admission.")
	return "\n".join(lines)

static func save_otlist_file(list: Dictionary, path: String = "", catalog: Dictionary = {}) -> Dictionary:
	var exported := export_otlist(list, catalog)
	if not bool(exported.get("ok", false)):
		return exported
	var target_path := path.strip_edges()
	if target_path.is_empty():
		target_path = "%s/%s.otlist" % [DEFAULT_ROSTER_DIR, sanitize_filename(str(list.get("name", "roster")))]
	var base_dir := target_path.get_base_dir()
	if not base_dir.is_empty():
		var mk_err := DirAccess.make_dir_recursive_absolute(base_dir)
		if mk_err != OK:
			return {"ok": false, "error": "Could not create roster export directory."}
	var tmp := target_path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "Could not write roster file at " + target_path}
	file.store_string(str(exported.json))
	file.flush()
	var write_err := file.get_error()
	file.close()
	if write_err != OK:
		return {"ok": false, "error": "Failed while saving roster export."}
	if DirAccess.rename_absolute(tmp, target_path) != OK:
		return {"ok": false, "error": "Could not finalize exported .otlist file."}
	exported["path"] = target_path
	return exported

static func load_otlist_file(path: String, catalog_units: Array, options: Dictionary = {}) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "Roster file not found: " + path}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "Could not open roster file: " + path}
	var raw := file.get_as_text()
	file.close()
	return import_auto(raw, catalog_units, options)

static func import_auto(raw_text: String, catalog_units: Array, options: Dictionary = {}) -> Dictionary:
	var trimmed := raw_text.strip_edges()
	if trimmed.is_empty():
		return {"ok": false, "error": "Paste an .otlist JSON, 40k list-builder JSON, or text army list first."}
	if trimmed.begins_with("{") or trimmed.begins_with("["):
		var json := JSON.new()
		if json.parse(trimmed) != OK:
			return {"ok": false, "error": "Malformed JSON in roster input (line %d)." % json.get_error_line()}
		var doc: Variant = json.data
		if doc is Dictionary and str((doc as Dictionary).get("format_id", "")) == OTLIST_FORMAT_ID:
			return import_otlist(trimmed, catalog_units, options)
		if doc is Dictionary and (doc as Dictionary).has("roster"):
			return import_list_builder_json(doc as Dictionary, catalog_units, options)
		if doc is Dictionary and (doc as Dictionary).has("entries") and (doc as Dictionary).has("faction"):
			var wrap := {"format_id": OTLIST_FORMAT_ID, "schema_version": OTLIST_VERSION, "list": doc}
			return import_otlist(JSON.stringify(wrap), catalog_units, options)
		return {"ok": false, "error": "Unrecognized JSON roster format; expected .otlist v1 or New Recruit / BattleScribe JSON."}
	return import_roster_text(trimmed, catalog_units, options)

static func import_otlist(raw_text: String, catalog_units: Array, options: Dictionary = {}) -> Dictionary:
	var json := JSON.new()
	if json.parse(raw_text) != OK or not json.data is Dictionary:
		return {"ok": false, "error": "Invalid .otlist JSON document."}
	var doc: Dictionary = json.data
	if str(doc.get("format_id", "")) != OTLIST_FORMAT_ID:
		return {"ok": false, "error": "Unsupported .otlist format_id."}
	if int(doc.get("schema_version", 0)) != OTLIST_VERSION:
		return {"ok": false, "error": "Unsupported .otlist schema_version."}
	var raw_list: Variant = doc.get("list", null)
	if not raw_list is Dictionary:
		return {"ok": false, "error": "The .otlist file is missing its list object."}
	var list: Dictionary = (raw_list as Dictionary).duplicate(true)
	var recorded_sha := str(doc.get("sha256", ""))
	if not recorded_sha.is_empty():
		var check_copy := list.duplicate(true)
		# Accept checksum computed either on normalized list or exported list with blank id.
		if checksum(check_copy) != recorded_sha:
			var alt := check_copy.duplicate(true)
			alt["id"] = str(list.get("id", ""))
			if JSON.stringify(alt).sha256_text() != recorded_sha:
				return {"ok": false, "error": ".otlist integrity check failed (sha256 mismatch)."}
	list["id"] = ""
	var val_err := Roster.validate(list)
	if not val_err.is_empty():
		return {"ok": false, "error": "Invalid .otlist roster: " + val_err}
	if str(list.get("edition", "")) != "11e":
		return {"ok": false, "error": "Only 11th-edition consolidated local rosters are admitted."}
	# Verify every entry against the consolidated local runtime catalog (fail-closed).
	var by_id := _catalog_by_id(catalog_units)
	var warnings: Array[String] = []
	var seen_copy_ids: Dictionary = {}
	var normalized_entries: Array = []
	for raw_entry: Variant in list.get("entries", []):
		if not raw_entry is Dictionary:
			return {"ok": false, "error": "Malformed entry in .otlist roster."}
		var entry_dict: Dictionary = (raw_entry as Dictionary).duplicate(true)
		var uid := str(entry_dict.get("unit_id", ""))
		if not by_id.has(uid):
			return {"ok": false, "error": "Unadmitted or unknown unit in local 11e catalog: %s" % str(entry_dict.get("name", uid))}
		var cat_unit: Dictionary = by_id[uid]
		var models := int(entry_dict.get("models", 0))
		if not _unit_supports_models(cat_unit, models):
			return {"ok": false, "error": "Unsupported model count (%d) for %s in consolidated local catalog." % [models, str(cat_unit.get("name", uid))]}
		Roster.normalize_copy_instance_ids_with_seen(entry_dict, seen_copy_ids)
		Roster.normalize_model_visual_overrides(entry_dict)
		Roster.normalize_model_visual_selection_modes(entry_dict)
		Roster.normalize_model_equipment(entry_dict)
		normalized_entries.append(entry_dict)
	list["entries"] = normalized_entries
	if options.has("catalog_digest") and not str(options.get("catalog_digest", "")).is_empty():
		list["catalog_digest"] = str(options.catalog_digest)
	return {"ok": true, "error": "", "list": list, "warnings": warnings}

static func import_list_builder_json(doc: Dictionary, catalog_units: Array, options: Dictionary = {}) -> Dictionary:
	var roster: Variant = doc.get("roster", {})
	if not roster is Dictionary:
		return {"ok": false, "error": "Missing 'roster' block in list-builder JSON."}
	var roster_dict: Dictionary = roster
	var army_name := str(roster_dict.get("name", "Imported Roster")).strip_edges()
	if army_name.is_empty():
		army_name = "Imported Roster"
	var forces: Variant = roster_dict.get("forces", [])
	if not forces is Array or (forces as Array).is_empty():
		return {"ok": false, "error": "No forces found in list-builder JSON."}
	var faction := ""
	var raw_units: Array[Dictionary] = []
	for force_var: Variant in forces:
		if not force_var is Dictionary:
			continue
		var force: Dictionary = force_var
		if faction.is_empty():
			faction = _resolve_faction(str(force.get("catalogueName", "")), catalog_units)
		var sels: Variant = force.get("selections", [])
		if sels is Array:
			for sel_var: Variant in sels:
				if not sel_var is Dictionary:
					continue
				var sel: Dictionary = sel_var
				var sel_type := str(sel.get("type", "")).to_lower()
				if sel_type in ["unit", "model", ""]:
					var s_name := str(sel.get("name", "")).strip_edges()
					if s_name.is_empty() or _normalize_key(s_name) in ["configuration", "detachment", "battle size", "show/hide options"]:
						continue
					var qty := maxi(1, int(sel.get("number", 1)))
					raw_units.append({"name": s_name, "copies": 1, "models": _extract_bs_models(sel, qty), "warlord": _has_warlord_child(sel)})
	if faction.is_empty():
		return {"ok": false, "error": "Could not match list-builder JSON faction against local 11e catalog."}
	var limit := _extract_bs_limit(roster_dict)
	return _assemble_imported_list(army_name, faction, limit, raw_units, catalog_units, options)

static func import_roster_text(raw_text: String, catalog_units: Array, options: Dictionary = {}) -> Dictionary:
	var lines := raw_text.replace("\r\n", "\n").split("\n")
	var army_name := "Imported List"
	var faction := ""
	var limit := 1000
	var parsed_units: Array[Dictionary] = []
	var regex_item := RegEx.new()
	regex_item.compile("^(\\d+)\\s*[xX×]\\s+(.+)$")
	var regex_models := RegEx.new()
	regex_models.compile("\\((\\d+)\\s*models?\\)")
	var regex_pts := RegEx.new()
	regex_pts.compile("\\((\\d+)\\s*(?:pts|points)\\)")

	for line_raw in lines:
		var line := line_raw.strip_edges()
		if line.is_empty():
			continue
		var lower := line.to_lower()
		if lower in IGNORED_SECTION_HEADERS or line.begins_with("++") or line.begins_with("=="):
			continue
		if lower.begins_with("faction:"):
			var f_val := line.substr(line.find(":") + 1).strip_edges()
			var matched_f := _resolve_faction(f_val, catalog_units)
			if not matched_f.is_empty():
				faction = matched_f
			continue
		if lower.begins_with("name:") or lower.begins_with("army:"):
			army_name = line.substr(line.find(":") + 1).strip_edges().substr(0, 120)
			continue
		if "incursion" in lower:
			limit = 1000
			if faction.is_empty():
				faction = _find_faction_in_line(line, catalog_units)
			continue
		if "strike force" in lower:
			limit = 2000
			if faction.is_empty():
				faction = _find_faction_in_line(line, catalog_units)
			continue
		if "onslaught" in lower:
			limit = 3000
			if faction.is_empty():
				faction = _find_faction_in_line(line, catalog_units)
			continue
		if faction.is_empty():
			var header_faction := _resolve_faction(line.split("(")[0].strip_edges(), catalog_units)
			if not header_faction.is_empty():
				faction = header_faction
				var hm := regex_pts.search(line)
				if hm != null:
					var pts_val := int(hm.get_string(1))
					if pts_val >= 100:
						limit = pts_val
				continue
		# Bullet sub-lines (e.g. "• Warlord" or "• 5x Model")
		if line.begins_with("•") or line.begins_with("-") or line.begins_with("*"):
			var sub := line.substr(1).strip_edges()
			var sub_lower := sub.to_lower()
			if sub_lower == "warlord" and not parsed_units.is_empty():
				parsed_units[-1]["warlord"] = true
			continue
		var copies := 1
		var unit_part := line
		var is_warlord := "[warlord]" in lower
		unit_part = unit_part.replacen("[Warlord]", "").replacen("[warlord]", "").strip_edges()
		var explicit_models := 0
		var m_match := regex_models.search(unit_part)
		if m_match != null:
			explicit_models = int(m_match.get_string(1))
			unit_part = unit_part.replace(m_match.get_string(0), "").strip_edges()
		var p_match := regex_pts.search(unit_part)
		var explicit_cost := -1
		if p_match != null:
			explicit_cost = int(p_match.get_string(1))
			unit_part = unit_part.replace(p_match.get_string(0), "").strip_edges()
		if "—" in unit_part:
			unit_part = unit_part.split("—")[0].strip_edges()
		var im := regex_item.search(unit_part)
		if im != null:
			var lead_num := int(im.get_string(1))
			unit_part = im.get_string(2).strip_edges()
			# Distinguish "10x Intercessor Squad" (model count) vs "1x Captain" (copies) when matching catalog options
			parsed_units.append({"name": unit_part, "lead_count": lead_num, "copies": 1, "models": explicit_models, "cost": explicit_cost, "warlord": is_warlord})
		else:
			parsed_units.append({"name": unit_part, "lead_count": 0, "copies": 1, "models": explicit_models, "cost": explicit_cost, "warlord": is_warlord})

	if faction.is_empty() and not parsed_units.is_empty():
		faction = _infer_faction_from_units(parsed_units, catalog_units)
	if faction.is_empty():
		return {"ok": false, "error": "Could not identify the army's 11th-edition faction in the imported text."}
	if parsed_units.is_empty():
		return {"ok": false, "error": "No unit entries found in the imported roster text."}
	return _assemble_imported_list(army_name, faction, limit, parsed_units, catalog_units, options)

static func _assemble_imported_list(army_name: String, faction: String, limit: int, parsed_units: Array[Dictionary], catalog_units: Array, options: Dictionary) -> Dictionary:
	var category := "custom"
	for cat: String in ["incursion", "strike_force", "onslaught", "training"]:
		if int(Roster.LIMITS[cat]) == limit:
			category = cat
			break
	var list := Roster.new_list("11e", faction, category, clampi(limit, 100, 100000))
	list["name"] = army_name.substr(0, 120)
	if options.has("catalog_digest"):
		list["catalog_digest"] = str(options.get("catalog_digest", ""))
	var allow_allies := bool(options.get("allow_allies", false))
	list["allow_allies"] = allow_allies
	var unresolved: Array[String] = []
	var seen_copy_ids: Dictionary = {}
	for raw: Dictionary in parsed_units:
		var unit_name := str(raw.get("name", ""))
		var matched := _match_catalog_unit(unit_name, faction, allow_allies, catalog_units)
		if matched.is_empty():
			unresolved.append(unit_name)
			continue
		var opts: Array = matched.get("options", [])
		var opt_idx := _pick_catalog_option(opts, int(raw.get("models", 0)), int(raw.get("lead_count", 0)), int(raw.get("cost", -1)))
		if opt_idx < 0:
			unresolved.append("%s (unsupported size/cost in local 11e catalog)" % unit_name)
			continue
		var copies := maxi(1, int(raw.get("copies", 1)))
		if int(raw.get("lead_count", 0)) > 1 and int(opts[opt_idx].get("models", 0)) == 1 and int(raw.get("models", 0)) == 0:
			copies = clampi(int(raw.get("lead_count", 1)), 1, 20)
		var item := Roster.entry(matched, opt_idx, copies)
		Roster.normalize_copy_instance_ids_with_seen(item, seen_copy_ids)
		list.entries.append(item)
		if bool(raw.get("warlord", false)) and str(list.get("warlord_model_id", "")).is_empty():
			var cids: Array = item.get("copy_instance_ids", [])
			if not cids.is_empty():
				list["warlord_model_id"] = Roster.model_instance_id(item, 0, 0)
	if not unresolved.is_empty():
		return {
			"ok": false,
			"error": "Import rejected (fail-closed): unresolved or excluded 11e entries: " + ", ".join(unresolved),
			"unresolved": unresolved,
		}
	var val_err := Roster.validate(list)
	if not val_err.is_empty():
		return {"ok": false, "error": "Imported roster failed validation: " + val_err}
	return {"ok": true, "error": "", "list": list, "warnings": []}

static func _catalog_by_id(catalog_units: Array) -> Dictionary:
	var out: Dictionary = {}
	for u_var: Variant in catalog_units:
		if u_var is Dictionary:
			var u: Dictionary = u_var
			out[str(u.get("id", ""))] = u
	return out

static func _unit_supports_models(unit: Dictionary, models: int) -> bool:
	for opt_var: Variant in unit.get("options", []):
		if opt_var is Dictionary and int((opt_var as Dictionary).get("models", -1)) == models:
			return true
	return false

static func _normalize_key(text: String) -> String:
	var lowered := text.strip_edges().to_lower()
	var out := ""
	var space := false
	for i in range(lowered.length()):
		var ch := lowered[i]
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			out += ch
			space = false
		elif not space and not out.is_empty():
			out += " "
			space = true
	return out.strip_edges()

static func _resolve_faction(candidate: String, catalog_units: Array) -> String:
	var key := _normalize_key(candidate)
	if key.is_empty():
		return ""
	var factions: Array[String] = []
	for u_var: Variant in catalog_units:
		if u_var is Dictionary:
			var f := str((u_var as Dictionary).get("faction", ""))
			if not f.is_empty() and f not in factions:
				factions.append(f)
	for f: String in Roster.CHAPTERS:
		if _normalize_key(f) == key:
			return f
	for f: String in factions:
		if _normalize_key(f) == key:
			return f
	for f: String in factions:
		var fn := _normalize_key(f)
		if key in fn or fn in key:
			return f
	return ""

static func _find_faction_in_line(line: String, catalog_units: Array) -> String:
	var norm := _normalize_key(line)
	for u_var: Variant in catalog_units:
		if u_var is Dictionary:
			var f := str((u_var as Dictionary).get("faction", ""))
			if not f.is_empty() and _normalize_key(f) in norm:
				return f
	return ""

static func _infer_faction_from_units(parsed_units: Array[Dictionary], catalog_units: Array) -> String:
	for raw: Dictionary in parsed_units:
		var matched := _match_catalog_unit(str(raw.get("name", "")), "", true, catalog_units)
		if not matched.is_empty():
			return str(matched.get("faction", ""))
	return ""

static func _match_catalog_unit(unit_name: String, faction: String, allow_allies: bool, catalog_units: Array) -> Dictionary:
	var target := _normalize_key(unit_name)
	if target.is_empty():
		return {}
	for u_var: Variant in catalog_units:
		if not u_var is Dictionary:
			continue
		var u: Dictionary = u_var
		if not allow_allies and not faction.is_empty() and not Roster.faction_allowed(faction, str(u.get("faction", "")), false):
			continue
		if _normalize_key(str(u.get("name", ""))) == target or _normalize_key(str(u.get("source_id", ""))) == target:
			return u
	return {}

static func _pick_catalog_option(options: Array, explicit_models: int, lead_count: int, explicit_cost: int) -> int:
	if options.is_empty():
		return -1
	if explicit_models > 0:
		for i in range(options.size()):
			if int(options[i].get("models", -1)) == explicit_models:
				return i
		return -1
	if lead_count > 1:
		for i in range(options.size()):
			if int(options[i].get("models", -1)) == lead_count:
				return i
	if explicit_cost > 0:
		for i in range(options.size()):
			if options[i].get("cost") != null and int(options[i].get("cost")) == explicit_cost:
				return i
	return 0 if options[0].get("cost") != null else -1

static func _extract_bs_models(sel: Dictionary, fallback: int) -> int:
	var subs: Variant = sel.get("selections", [])
	if subs is Array and not (subs as Array).is_empty():
		var count := 0
		for s_var: Variant in subs:
			if s_var is Dictionary and str((s_var as Dictionary).get("type", "")).to_lower() == "model":
				count += maxi(1, int((s_var as Dictionary).get("number", 1)))
		if count > 0:
			return count
	return fallback

static func _has_warlord_child(sel: Dictionary) -> bool:
	for s_var: Variant in sel.get("selections", []):
		if s_var is Dictionary and "warlord" in str((s_var as Dictionary).get("name", "")).to_lower():
			return true
	return false

static func _saved_equipment_summary(item: Dictionary) -> String:
	var parts: Array[String] = []
	var unit_eq: Variant = item.get("unit_equipment_by_copy_id", {})
	if unit_eq is Dictionary and not (unit_eq as Dictionary).is_empty():
		var first_copy: Variant = (unit_eq as Dictionary).values()[0]
		if first_copy is Dictionary:
			for k: Variant in first_copy:
				parts.append("%s=%s" % [str(k), str(first_copy[k])])
	var sgt_eq: Variant = item.get("intercessor_sergeant_loadouts", [])
	if sgt_eq is Array and not (sgt_eq as Array).is_empty():
		var first_sgt: Variant = sgt_eq[0]
		if first_sgt is Dictionary:
			parts.append("%s/%s" % [str(first_sgt.get("rifle_choice", "bolt-rifle")), str(first_sgt.get("melee_choice", "knives-and-fists"))])
	return ", ".join(parts)

static func _extract_bs_limit(roster: Dictionary) -> int:
	for c_var: Variant in roster.get("costLimits", []):
		if c_var is Dictionary and str((c_var as Dictionary).get("name", "")).to_lower() == "pts":
			return maxi(100, int((c_var as Dictionary).get("value", 1000)))
	return 1000
