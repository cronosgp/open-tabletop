extends SceneTree
## Headless data-free checks for M12-A (RosterExchange .otlist + fail-closed text/JSON import),
## M12-B (Capability Provenance Inspector + ProceduralMiniatureTokens), and M12-C (UiText locales).

const Catalog = preload("res://scripts/implemented_army_catalog.gd")
const Roster = preload("res://scripts/army_roster.gd")
const RosterExchange = preload("res://scripts/roster_exchange.gd")
const CapabilityInspector = preload("res://scripts/ui/capability_inspector.gd")
const ProceduralTokens = preload("res://scripts/ui/procedural_miniature_tokens.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. Load consolidated local 11e catalog (data-free)
	var cat_node := Catalog.new()
	var cat_err := cat_node.select_edition("11e")
	var units: Array = cat_node.catalog.get("units", [])
	check(cat_err.is_empty() and not units.is_empty(), "ImplementedArmyCatalog loads consolidated local 11e units cleanly")

	# Build valid Space Marines sample list from admitted catalog profiles
	var captain_u := cat_node.lookup("40kdc:11e:adeptus-astartes:captain")
	var intercessor_u := cat_node.lookup("40kdc:11e:adeptus-astartes:intercessor-squad")
	check(not captain_u.is_empty() and not intercessor_u.is_empty(), "Catalog lookup resolves Captain and Intercessor Squad")

	var list := Roster.new_list("11e", "Space Marines", "incursion", 1000)
	list.name = "M12 Test Force"
	list.notes = "Portable exchange roundtrip"
	list.catalog_digest = str(cat_node.catalog.get("digest", ""))
	var cap_entry := Roster.entry(captain_u, 0, 1)
	var int_entry := Roster.entry(intercessor_u, 0, 1)
	list.entries.append(cap_entry)
	list.entries.append(int_entry)
	list.warlord_model_id = Roster.model_instance_id(cap_entry, 0, 0)

	# 2. M12-A .otlist export, sha256 integrity, file save/load, and tamper rejection
	var exp := RosterExchange.export_otlist(list, cat_node.catalog)
	check(bool(exp.get("ok", false)) and str(exp.get("envelope", {}).get("format_id", "")) == RosterExchange.OTLIST_FORMAT_ID, "RosterExchange exports valid .otlist v1 envelope")

	var imp := RosterExchange.import_otlist(str(exp.json), units, {"catalog_digest": cat_node.catalog.digest})
	check(bool(imp.get("ok", false)) and imp.list.entries.size() == 2 and str(imp.list.name) == "M12 Test Force", "RosterExchange imports .otlist v1 cleanly against consolidated local catalog: %s" % str(imp.get("error", "")))

	var tampered: Dictionary = (exp.envelope as Dictionary).duplicate(true)
	tampered.list.name = "Tampered Force"
	var tampered_res := RosterExchange.import_otlist(JSON.stringify(tampered), units)
	check(not bool(tampered_res.get("ok", false)) and "sha256" in str(tampered_res.get("error", "")), "RosterExchange rejects .otlist with sha256 tamper mismatch")

	var tmp_path := "user://rosters/test-m12-roundtrip.otlist"
	var save_res := RosterExchange.save_otlist_file(list, tmp_path, cat_node.catalog)
	check(bool(save_res.get("ok", false)) and FileAccess.file_exists(tmp_path), "RosterExchange saves .otlist file atomically to user://rosters")
	var load_res := RosterExchange.load_otlist_file(tmp_path, units)
	check(bool(load_res.get("ok", false)) and load_res.list.entries.size() == 2, "RosterExchange loads .otlist file roundtrip cleanly: %s" % str(load_res.get("error", "")))
	if FileAccess.file_exists(tmp_path):
		DirAccess.remove_absolute(tmp_path)

	# 3. M12-A Printable text sheet & fail-closed text / list-builder JSON importer
	var printable := RosterExchange.export_printable_text(list)
	check("M12 Test Force" in printable and "Intercessor Squad" in printable and "Warlord" in printable, "Printable roster export formats army name, units, and Warlord")

	var text_import := RosterExchange.import_roster_text("Faction: Space Marines\nStrike Force (2000 pts)\n1x Captain [Warlord]\n5x Intercessor Squad", units)
	check(bool(text_import.get("ok", false)) and text_import.list.entries.size() == 2 and int(text_import.list.points_limit) == 2000, "Text roster importer resolves known 11e units and points limit: %s" % str(text_import.get("error", "")))

	var fail_text := RosterExchange.import_roster_text("Faction: Space Marines\nIncursion\n1x Captain\n1x Nonexistent Legends Mega Tank", units)
	check(not bool(fail_text.get("ok", false)) and "Nonexistent Legends Mega Tank" in str(fail_text.get("error", "")), "Text roster importer fails closed on unknown/excluded units")

	var nr_json := {
		"roster": {
			"name": "NR Strike",
			"costLimits": [{"name": "pts", "value": 1000}],
			"forces": [{
				"catalogueName": "Space Marines",
				"selections": [
					{"name": "Captain", "type": "model", "number": 1, "selections": [{"name": "Warlord", "type": "upgrade"}]},
					{"name": "Intercessor Squad", "type": "unit", "number": 1, "selections": [{"name": "Intercessor", "type": "model", "number": 5}]}
				]
			}]
		}
	}
	var json_imp := RosterExchange.import_list_builder_json(nr_json, units)
	check(bool(json_imp.get("ok", false)) and json_imp.list.entries.size() == 2, "New Recruit / BattleScribe JSON importer maps admitted 11e forces cleanly: %s" % str(json_imp.get("error", "")))

	var excluded_json := {
		"roster": {
			"name": "Excluded Test",
			"forces": [{"catalogueName": "Imperial Knights", "selections": [{"name": "Sir Hekhtur", "type": "model", "number": 1}]}]
		}
	}
	var excluded_imp := RosterExchange.import_list_builder_json(excluded_json, units)
	check(not bool(excluded_imp.get("ok", false)), "List-builder JSON importer fails closed on excluded runtime companion Sir Hekhtur")

	# 4. M12-B Capability Provenance Inspector queries + live UI instantiation
	var cap_summary := CapabilityInspector.registry_summary()
	check(int(cap_summary.total) >= 600 and int(cap_summary.supported) >= 600 and int(cap_summary.blocked) == 6, "CapabilityInspector summarizes 11e capability registry counts cleanly (total=%d, supported=%d, blocked=%d)" % [int(cap_summary.total), int(cap_summary.supported), int(cap_summary.blocked)])
	var blocked_rows := CapabilityInspector.build_rows("", "all", "blocked")
	check(blocked_rows.size() == int(cap_summary.blocked), "CapabilityInspector blocked filter returns exact blocked capability rows")
	var ow_rows := CapabilityInspector.build_rows("overwatch", "all", "supported")
	check(not ow_rows.is_empty() and ow_rows[0].has("network_validation_status") and ow_rows[0].has("certification_status"), "CapabilityInspector attaches provenance and validation metadata")

	var inspector_ui := CapabilityInspector.new()
	root.add_child(inspector_ui)
	await process_frame
	check(inspector_ui.rows_list.item_count == int(cap_summary.total), "CapabilityInspector panel populates all registry rows on _ready")
	inspector_ui.queue_free()

	# 5. M12-B Procedural 3D Miniature Tokens for built-in role silhouettes
	check(ProceduralTokens.role_kind({"keywords": ["VEHICLE"]}) == "vehicle", "ProceduralTokens detects vehicle silhouette")
	check(ProceduralTokens.role_kind({"keywords": ["INFANTRY", "TERMINATOR"]}) == "terminator", "ProceduralTokens detects terminator silhouette")
	check(ProceduralTokens.role_kind({"keywords": ["INFANTRY", "CHARACTER"]}) == "character", "ProceduralTokens detects character silhouette")
	check(ProceduralTokens.role_kind({"keywords": ["INFANTRY", "BATTLELINE"]}) == "infantry", "ProceduralTokens detects infantry silhouette")

	var sil_v := ProceduralTokens.build_silhouette({"keywords": ["VEHICLE"], "base_geometry": "hull"}, Color("4a90c4"), 0.5, 1.0, 2.5, 1.5)
	var sil_c := ProceduralTokens.build_silhouette({"keywords": ["CHARACTER"], "sergeant": true}, Color("c45b4a"), 0.5, 0.4, 0.4, 0.4)
	check(sil_v.get_child_count() >= 3 and sil_c.get_child_count() >= 3, "ProceduralTokens builds multi-part role silhouettes cleanly")
	sil_v.free()
	sil_c.free()

	var sil_sgt := ProceduralTokens.build_silhouette({"keywords": ["INFANTRY"], "sergeant": true, "ranged_weapons": [{"name": "Plasma Pistol"}], "melee_weapons": [{"name": "Power Weapon"}]}, Color("4a90c4"), 0.5, 0.4, 0.4, 0.4)
	check(str(sil_sgt.get_meta("silhouette_role", "")) == "sergeant" and str(sil_sgt.get_meta("silhouette_ranged", "")) != "" and str(sil_sgt.get_meta("silhouette_melee", "")) != "", "ProceduralTokens reflects Sergeant role with Plasma Pistol and Power Weapon metadata")
	var sil_gl := ProceduralTokens.build_silhouette({"keywords": ["INFANTRY"], "ranged_weapons": [{"name": "Bolt Rifle"}, {"name": "Astartes Grenade Launcher"}], "melee_weapons": []}, Color("4a90c4"), 0.5, 0.4, 0.4, 0.4)
	var sil_sniper := ProceduralTokens.build_silhouette({"keywords": ["INFANTRY"], "ranged_weapons": [{"name": "Bolt Sniper Rifle"}], "melee_weapons": []}, Color("4a90c4"), 0.5, 0.4, 0.4, 0.4)
	check(str(sil_gl.get_meta("silhouette_ranged", "")) != str(sil_sniper.get_meta("silhouette_ranged", "")) and str(sil_gl.get_meta("silhouette_ranged", "")) != "", "ProceduralTokens distinguishes Grenade Launcher from Sniper ranged silhouettes")
	var sil_gauss := ProceduralTokens.build_silhouette({"keywords": ["INFANTRY"], "ranged_weapons": [{"name": "Gauss Reaper"}], "melee_weapons": []}, Color("4ac47a"), 0.5, 0.4, 0.4, 0.4)
	var sil_tesla := ProceduralTokens.build_silhouette({"keywords": ["INFANTRY"], "ranged_weapons": [{"name": "Tesla Carbine"}], "melee_weapons": []}, Color("4ac47a"), 0.5, 0.4, 0.4, 0.4)
	check(str(sil_gauss.get_meta("silhouette_ranged", "")) != "" and str(sil_tesla.get_meta("silhouette_ranged", "")) != "" and str(sil_gauss.get_meta("silhouette_ranged", "")) != str(sil_tesla.get_meta("silhouette_ranged", "")), "ProceduralTokens distinguishes Gauss from Tesla Necron silhouettes")
	var sil_thss := ProceduralTokens.build_silhouette({"keywords": ["INFANTRY", "TERMINATOR"], "ranged_weapons": [], "melee_weapons": [{"name": "Thunder Hammer"}], "wargear": [{"name": "Storm Shield"}]}, Color("4a90c4"), 0.5, 0.5, 0.5, 0.5)
	check(bool(sil_thss.get_meta("silhouette_shield", false)) and str(sil_thss.get_meta("silhouette_melee", "")) != "", "ProceduralTokens builds Storm Shield and Thunder Hammer melee geometry")
	var sil_ancient := ProceduralTokens.build_silhouette({"keywords": ["INFANTRY", "CHARACTER"], "model_role": "ancient", "ranged_weapons": [{"name": "Bolt Pistol"}], "melee_weapons": []}, Color("4a90c4"), 0.5, 0.4, 0.4, 0.4)
	check(str(sil_ancient.get_meta("silhouette_role", "")) == "ancient" and str(sil_ancient.get_meta("silhouette_role", "")) != str(sil_sgt.get_meta("silhouette_role", "")), "ProceduralTokens distinguishes Ancient banner bearer from Sergeant")
	for node in [sil_sgt, sil_gl, sil_sniper, sil_gauss, sil_tesla, sil_thss, sil_ancient]:
		node.free()

	# 6. M12-C Localization discovery & M12 keys
	var locales := UiText.discovered_locale_ids()
	check("en" in locales and "pt_BR" in locales, "UiText dynamically discovers catalog locales en and pt_BR")
	UiText.set_locale("pt_BR")
	check(UiText.t("UI_ROSTER_EXPORT_OTLIST") == "Exportar .otlist", "UiText resolves new M12 pt_BR localization key")
	UiText.set_locale("en")
	check(UiText.t("UI_ROSTER_EXPORT_OTLIST") == "Export .otlist", "UiText resolves new M12 en localization key")

	cat_node.free()
	await process_frame
	print("M12 roster exchange, inspector, procedural tokens & i18n checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
