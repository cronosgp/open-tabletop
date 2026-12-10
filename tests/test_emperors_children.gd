extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_emperors_children_profiles.gd")
const Rules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const Equipment = preload("res://scripts/edition_11/emperors_children_saved_equipment.gd")
const ArmyCapabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const ImplementedCatalog = preload("res://scripts/implemented_army_catalog.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const AbilityCatalog = preload("res://scripts/edition_11/unit_ability_catalog.gd")
const RosterValidation = preload("res://scripts/edition_11/roster_validation.gd")
const Roster = preload("res://scripts/army_roster.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
const CombatDoctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	_test_profiles_and_csm_exclusion()
	_test_detachments_enhancements_and_pact_of_excess()
	_test_leader_links_and_legality()
	_test_saved_equipment_all_14_units()
	_test_prepared_training_match_and_attack_plan()
	if failures > 0:
		push_error("%d failure(s) in test_emperors_children.gd" % failures)
		quit(1)
		return
	print("test_emperors_children: PASS")
	quit(0)

func _can_attach(leader_slug: String, target_slug: String) -> bool:
	var targets: Array = LeaderCatalog.ATTACHMENTS.get(Equipment.PREFIX + leader_slug, [])
	return (Equipment.PREFIX + target_slug) in targets

func _test_profiles_and_csm_exclusion() -> void:
	check(Profiles.SOURCE_BOOK_ID == "000000280", "Book ID matches 000000280")
	check(Profiles.SOURCE_BOOK_VERSION == "1.2", "Book version matches 1.2")
	check(Profiles.SNAPSHOT_ID == "20261031T053336Z", "Snapshot matches 20261031T053336Z")
	check(Profiles.SLICE_MANIFEST_SHA256 == "2c13759cbbf08eecc6970e0b4d97c23328828d163bf82243869e9049fd663c98", "Exact EC slice manifest SHA-256")
	var cat := Profiles.catalog()
	check(cat.size() == 23, "All 23 Emperor's Children EC datasheets present (got %d)" % cat.size())
	check(not Profiles.digest().is_empty(), "Profile digest is non-empty")

	var seen_ids: Dictionary = {}
	for slug: String in Profiles.SOURCE_SHEETS:
		var rec: Dictionary = cat[slug]
		var did := str(rec.get("source_datasheet_id", ""))
		check(did != "000004099", "CSM Noise Marines 000004099 is strictly excluded from EC catalog")
		check(not did.is_empty() and not seen_ids.has(did), "Unique datasheet ID %s for %s" % [did, slug])
		seen_ids[did] = slug
		var def_id := Equipment.PREFIX + slug
		var resolved := ArmyCapabilities.resolve("Emperor's Children", def_id)
		check(str(resolved.get("error", "")) == "", "ArmyCapabilities resolves %s cleanly: %s" % [slug, str(resolved.get("error", ""))])
		var ab_rules: Variant = AbilityCatalog.RULES.get(slug, [])
		check(ab_rules is Array and not ab_rules.is_empty(), "AbilityCatalog registers rules for %s" % slug)

	var nm: Dictionary = Profiles.profile("noise-marines")
	check(nm.source_datasheet_id == "000004088" and nm.points_by_models == {6: 160} and nm.third_plus_points_by_models == {6: 175}, "EC Noise Marines resolves strictly to 000004088 (160/175)")

	var fulgrim := Profiles.profile("fulgrim")
	check(fulgrim.points == 340 and fulgrim.base_size_source_mm == 130.0 and int(fulgrim.get("max_supported_copies", 0)) == 1 and str(fulgrim.get("damaged_w", "")) == "1-6", "Fulgrim stats, base 130mm, damaged 1-6, and Epic Hero cap match")

	var terminators := Profiles.profile("chaos-terminators")
	var hf: Dictionary = terminators.additional_weapon_profiles.ranged["heavy-flamer"].profiles.standard
	check(int(hf.skill) == 0 and bool(hf.keywords.get("torrent", false)), "Chaos Terminators Heavy flamer uses skill=0 and torrent=true")

	var heldrake := Profiles.profile("heldrake")
	var bf: Dictionary = heldrake.additional_weapon_profiles.ranged["baleflamer"].profiles.standard
	check(int(bf.skill) == 0 and bool(bf.keywords.get("torrent", false)) and heldrake.base_size_source_mm == 120.0, "Heldrake Baleflamer uses skill=0 Torrent and 120mm flying proxy")

	var defiler := Profiles.profile("defiler")
	check(defiler.points_by_models == {1: 300} and defiler.second_plus_points_by_models == {1: 350} and defiler.wargear_costs == {"hades-lascannon": 15, "heavy-reaper-autocannon": 15}, "Defiler carries 1st 300, 2nd+ 350, and +15/+15 wargear costs")
	var hb_found := false
	for w: Dictionary in defiler.ranged:
		if w.id == "heavy-baleflamer":
			hb_found = int(w.profiles.standard.skill) == 0 and bool(w.profiles.standard.keywords.get("torrent", false))
	check(hb_found, "Defiler Heavy baleflamer uses skill=0 Torrent")

	var lr := Profiles.profile("chaos-land-raider")
	var rhino := Profiles.profile("chaos-rhino")
	check(int(lr.transport.capacity) == 14 and lr.third_plus_points_by_models == {1: 230} and lr.base_size_source_mm == 150.0, "Chaos Land Raider has transport capacity 14, 210/230 pricing, and 150mm proxy")
	check(int(rhino.transport.capacity) == 12 and rhino.fourth_plus_points_by_models == {1: 80} and rhino.base_size_source_mm == 120.0, "Chaos Rhino has transport capacity 12, 70/80 pricing, and 120mm proxy")

	var ic := ImplementedCatalog.new()
	root.add_child(ic)
	check(ic.select_edition("11e").is_empty(), "11e catalog selects cleanly")
	var ec_units: Array = ic.catalog.units.filter(func(u: Dictionary) -> bool: return str(u.get("faction", "")) == "Emperor's Children")
	check(ec_units.size() == 23, "All 23 Emperor's Children datasheets appear in consolidated catalog (got %d)" % ec_units.size())
	check(ic.catalog.units.size() >= 381, "Consolidated catalog size reaches at least 381 selectable units (got %d)" % ic.catalog.units.size())
	ic.queue_free()

func _test_detachments_enhancements_and_pact_of_excess() -> void:
	check(Capabilities.known("thrill-seekers") and Capabilities.supported("thrill-seekers"), "thrill-seekers capability is registered and supported")
	check(Capabilities.known("mercurial-host") and Capabilities.supported("mercurial-host"), "mercurial-host capability is registered and supported")

	var all_det := DetachmentCatalog.all_for_faction("Emperor's Children")
	check(all_det.size() == 10, "DetachmentCatalog exposes all 10 non-Boarding Emperor's Children detachments (got %d)" % all_det.size())
	var ids: Array[String] = []
	for det: Dictionary in all_det:
		ids.append(str(det.id))
	check("mercurial-host" in ids and "sublime-strike" not in ids, "Sublime Strike Boarding Actions stays outside muster detachments")
	var mh := DetachmentCatalog.detachment_for("Emperor's Children", "mercurial-host")
	check(str(mh.source_id) == "000001033" and int(mh.dp) == 2 and mh.force_dispositions == ["reconnaissance"] and bool(mh.get("supported", false)), "Mercurial Host matches CSV (000001033, 2 DP, reconnaissance)")

	check(Rules.ENHANCEMENTS.size() == 34 and Rules.ENHANCEMENTS.values().filter(func(e: Dictionary) -> bool: return str(e.get("detachment", "")) == "mercurial-host").size() == 4, "Mercurial Host defines 4 enhancements and the catalog now tracks 34 across 10 detachments")
	check(Roster.enhancement_cost("steeped-in-suffering") == 20 and Roster.enhancement_cost("intoxicating-musk") == 20 and Roster.enhancement_cost("tactical-perfection") == 15 and Roster.enhancement_cost("loathsome-dexterity") == 10, "Roster.enhancement_cost returns exact EC costs")
	check(Rules.enhancement_allowed_for_unit("steeped-in-suffering", Equipment.LORD_EXULTANT, ["EMPEROR'S CHILDREN", "CHARACTER", "INFANTRY"]), "Lord Exultant can take Steeped in Suffering")
	check(not Rules.enhancement_allowed_for_unit("steeped-in-suffering", Equipment.PREFIX + "fulgrim", ["EMPEROR'S CHILDREN", "EPIC HERO", "CHARACTER"]), "Epic Hero Fulgrim cannot take enhancements")
	check(not Rules.enhancement_allowed_for_unit("steeped-in-suffering", Equipment.KEEPER_OF_SECRETS, ["LEGIONS OF EXCESS", "CHARACTER", "MONSTER"]), "Legions of Excess Keeper of Secrets cannot take Emperor's Children enhancements")

	check(Rules.STRATAGEMS.size() == 51 and Rules.STRATAGEMS.values().filter(func(s: Dictionary) -> bool: return str(s.get("detachment", "")) == "mercurial-host").size() == 6, "Mercurial Host defines 6 stratagems and the catalog now tracks 51 across 10 detachments")
	var pact_standalone := Rules.mustering_errors("Legions of Excess", "", "incursion", [])
	check(not pact_standalone.is_empty(), "Pact of Excess blocks selecting Legions of Excess as standalone Army Faction")
	var mh_daemon := Rules.mustering_errors("Emperor's Children", "mercurial-host", "incursion", [{"slug": "daemonettes", "points": 100}])
	check(not mh_daemon.is_empty(), "Pact of Excess rejects Legions of Excess units outside Carnival of Excess")
	var carnival_ok := Rules.mustering_errors("Emperor's Children", "carnival-of-excess", "incursion", [{"slug": "daemonettes", "points": 100}, {"slug": "lord-exultant", "points": 95}], "lord-exultant")
	check(carnival_ok.is_empty(), "Carnival of Excess admits Legions of Excess allies within 500pt Incursion cap")
	var carnival_over := Rules.mustering_errors("Emperor's Children", "carnival-of-excess", "incursion", [{"slug": "shalaxi-helbane", "points": 315}, {"slug": "keeper-of-secrets", "points": 265}], "lord-exultant")
	check(not carnival_over.is_empty(), "Carnival of Excess rejects exceeding 500pt Incursion Legions of Excess cap")

func _test_leader_links_and_legality() -> void:
	check(_can_attach("lord-exultant", "tormentors"), "Lord Exultant attaches to Tormentors")
	check(_can_attach("lord-exultant", "infractors"), "Lord Exultant attaches to Infractors")
	check(not _can_attach("lord-exultant", "noise-marines"), "Lord Exultant cannot attach to Noise Marines")
	check(_can_attach("lucius-the-eternal", "flawless-blades"), "Lucius attaches to Flawless Blades")
	check(_can_attach("lord-kakophonist", "chaos-terminators"), "Lord Kakophonist attaches to Chaos Terminators")
	check(_can_attach("lord-kakophonist", "noise-marines"), "Lord Kakophonist attaches to Noise Marines")
	check(_can_attach("sorcerer", "tormentors") and _can_attach("sorcerer", "infractors") and _can_attach("sorcerer", "noise-marines"), "Sorcerer attaches to Tormentors, Infractors, and Noise Marines")

	check("fulgrim" in ArmyLegality.SUPREME_COMMANDER_SLUGS, "Fulgrim is registered in ArmyLegality.SUPREME_COMMANDER_SLUGS")
	check(RosterValidation.DETACHMENTS.has("Emperor's Children"), "RosterValidation registers Emperor's Children default detachment")

	var digest := Profiles.digest()
	var torm_equip: Dictionary = {}
	for m in range(5):
		torm_equip["torm-0:model:%d" % m] = Equipment.defaults_for_model(Equipment.TORMENTORS, 5, m)
	var inf_equip: Dictionary = {}
	for m in range(5):
		inf_equip["inf-0:model:%d" % m] = Equipment.defaults_for_model(Equipment.INFRACTORS, 5, m)
	var nm_equip: Dictionary = {}
	for m in range(6):
		nm_equip["nm-0:model:%d" % m] = Equipment.defaults_for_model(Equipment.NOISE_MARINES, 6, m)
	var defiler_eq := {
		Equipment.DEFILER_MAIN_FIELD: "hades-battle-cannon",
		Equipment.DEFILER_SPONSON_FIELD: "excruciator-cannons",
		Equipment.DEFILER_FLAMER_SLOT_FIELD: "hades-lascannon",
		Equipment.DEFILER_MISSILE_SLOT_FIELD: "heavy-reaper-autocannon",
	}
	var draft := Roster.new_list("11e", "Emperor's Children", "incursion", 1000)
	draft.name = "Mercurial Host Draft"
	draft.catalog_digest = digest
	draft.entries = [
		{"unit_id": Equipment.LORD_EXULTANT, "name": "Lord Exultant", "edition": "11e", "faction": "Emperor's Children", "role": "Characters", "models": 1, "copies": 1, "cost": 95, "copy_instance_ids": ["le-0"], "source_digest": digest, "enhancement_id": "steeped-in-suffering", "model_equipment_by_id": {"le-0:model:0": Equipment.defaults(Equipment.LORD_EXULTANT)}},
		{"unit_id": Equipment.TORMENTORS, "name": "Tormentors", "edition": "11e", "faction": "Emperor's Children", "role": "Battleline", "models": 5, "copies": 1, "cost": 85, "copy_instance_ids": ["torm-0"], "source_digest": digest, "model_equipment_by_id": torm_equip},
		{"unit_id": Equipment.INFRACTORS, "name": "Infractors", "edition": "11e", "faction": "Emperor's Children", "role": "Battleline", "models": 5, "copies": 1, "cost": 95, "copy_instance_ids": ["inf-0"], "source_digest": digest, "model_equipment_by_id": inf_equip},
		{"unit_id": Equipment.NOISE_MARINES, "name": "Noise Marines", "edition": "11e", "faction": "Emperor's Children", "role": "Other", "models": 6, "copies": 1, "cost": 160, "copy_instance_ids": ["nm-0"], "source_digest": digest, "model_equipment_by_id": nm_equip},
		{"unit_id": Equipment.CHAOS_RHINO, "name": "Chaos Rhino", "edition": "11e", "faction": "Emperor's Children", "role": "Dedicated Transports", "models": 1, "copies": 1, "cost": 70, "copy_instance_ids": ["rhino-0"], "source_digest": digest, "model_equipment_by_id": {"rhino-0:model:0": Equipment.defaults(Equipment.CHAOS_RHINO)}},
		{"unit_id": Equipment.DEFILER, "name": "Defiler", "edition": "11e", "faction": "Emperor's Children", "role": "Other", "models": 1, "copies": 1, "cost": 300, "copy_instance_ids": ["def-0"], "source_digest": digest, "model_equipment_by_id": {"def-0:model:0": defiler_eq}},
	]
	var legal_draft := ArmyLegality.evaluate_draft(draft, {"detachment_id": "mercurial-host"})
	check(bool(legal_draft.get("valid", false)), "Valid EC Mercurial Host Incursion draft passes ArmyLegality: %s" % str(legal_draft.get("errors", [])))
	var admitted := ArmyCapabilities.admit({
		"schema_version": 2,
		"faction": "Emperor's Children",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.LORD_EXULTANT, "models": 1, "copies": 1, "enhancement_id": "steeped-in-suffering", "saved_model_loadouts": [Equipment.defaults(Equipment.LORD_EXULTANT)]},
			{"definition_id": Equipment.TORMENTORS, "models": 5, "copies": 1, "saved_model_loadouts": [[Equipment.defaults_for_model(Equipment.TORMENTORS, 5, 0), Equipment.defaults_for_model(Equipment.TORMENTORS, 5, 1), Equipment.defaults_for_model(Equipment.TORMENTORS, 5, 2), Equipment.defaults_for_model(Equipment.TORMENTORS, 5, 3), Equipment.defaults_for_model(Equipment.TORMENTORS, 5, 4)]]},
			{"definition_id": Equipment.INFRACTORS, "models": 5, "copies": 1, "saved_model_loadouts": [[Equipment.defaults_for_model(Equipment.INFRACTORS, 5, 0), Equipment.defaults_for_model(Equipment.INFRACTORS, 5, 1), Equipment.defaults_for_model(Equipment.INFRACTORS, 5, 2), Equipment.defaults_for_model(Equipment.INFRACTORS, 5, 3), Equipment.defaults_for_model(Equipment.INFRACTORS, 5, 4)]]},
			{"definition_id": Equipment.NOISE_MARINES, "models": 6, "copies": 1, "saved_model_loadouts": [[Equipment.defaults_for_model(Equipment.NOISE_MARINES, 6, 0), Equipment.defaults_for_model(Equipment.NOISE_MARINES, 6, 1), Equipment.defaults_for_model(Equipment.NOISE_MARINES, 6, 2), Equipment.defaults_for_model(Equipment.NOISE_MARINES, 6, 3), Equipment.defaults_for_model(Equipment.NOISE_MARINES, 6, 4), Equipment.defaults_for_model(Equipment.NOISE_MARINES, 6, 5)]]},
			{"definition_id": Equipment.CHAOS_RHINO, "models": 1, "copies": 1, "saved_model_loadouts": [Equipment.defaults(Equipment.CHAOS_RHINO)]},
			{"definition_id": Equipment.DEFILER, "models": 1, "copies": 1, "saved_model_loadouts": [defiler_eq]},
		],
	}, 12)
	# 95 + 20 + 85 + 95 + 160 + 70 + 300 + 30 = 855 pts
	check(str(admitted.get("error", "")) == "" and int(admitted.get("total", 0)) == 855, "Admit prices EC roster with Defiler +30 wargear + 20 enhancement = 855 (err=%s, got %d)" % [str(admitted.get("error", "")), int(admitted.get("total", 0))])

	var fulgrim_seal_bad := {
		"points_limit": 1000,
		"unit_abilities": {"warlords": {1: 100}, "reserves": {}},
		"squads": {1: {"owner": 1}, 2: {"owner": 1}},
		"units": {
			100: {"owner": 1, "squad": 1, "definition_id": Equipment.LORD_EXULTANT, "keywords": ["EMPEROR'S CHILDREN", "CHARACTER", "INFANTRY"], "name": "Lord Exultant"},
			101: {"owner": 1, "squad": 2, "definition_id": Equipment.PREFIX + "fulgrim", "keywords": ["EMPEROR'S CHILDREN", "CHARACTER", "EPIC HERO", "MONSTER"], "name": "Fulgrim"},
		},
	}
	check(not bool(ArmyLegality.seal_formations(fulgrim_seal_bad, 1, {"require_occupied_dedicated_transports": false}).get("ok", false)), "Fulgrim SUPREME COMMANDER blocks non-Fulgrim Warlord")

	var fulgrim_seal_ok := fulgrim_seal_bad.duplicate(true)
	fulgrim_seal_ok.unit_abilities.warlords[1] = 101
	check(bool(ArmyLegality.seal_formations(fulgrim_seal_ok, 1, {"require_occupied_dedicated_transports": false}).get("ok", false)), "Fulgrim accepted as Warlord: %s" % str(ArmyLegality.seal_formations(fulgrim_seal_ok, 1, {"require_occupied_dedicated_transports": false}).get("errors", [])))

	var fulgrim_sel := ArmyLegality.evaluate_selection({
		"schema_version": 2,
		"faction": "Emperor's Children",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "fulgrim", "models": 1, "copies": 1},
			{"definition_id": Equipment.TORMENTORS, "models": 5, "copies": 1},
		],
	}, {"detachment_id": "mercurial-host"})
	check(bool(fulgrim_sel.get("valid", false)), "ArmyLegality admits EC list with Fulgrim + Tormentors: %s" % str(fulgrim_sel.get("errors", [])))

	# Tiered copy costs check (Strike Force allows 3 non-Battleline copies and 4+ Dedicated Transports)
	var tiered := ArmyCapabilities.admit({
		"schema_version": 2,
		"faction": "Emperor's Children",
		"category": "strike_force",
		"points_limit": 2000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "daemon-prince-of-slaanesh", "models": 1, "copies": 2},
			{"definition_id": Equipment.LORD_EXULTANT, "models": 1, "copies": 3},
			{"definition_id": Equipment.CHAOS_RHINO, "models": 1, "copies": 4},
		],
	}, 12)
	# DP: 165 + 180 = 345; LE: 95 + 95 + 105 = 295; Rhino: 70*3 + 80 = 290 -> 930
	check(str(tiered.get("error", "")) == "" and int(tiered.get("total", 0)) == 930, "Tiered 2nd+ (DP 165/180), 3rd+ (LE 95/95/105), and 4th+ (Rhino 70*3+80) sum to 930 (got %d, err=%s)" % [int(tiered.get("total", 0)), str(tiered.get("error", ""))])

func _test_saved_equipment_all_14_units() -> void:
	check(Equipment.ALL_SUPPORTED.size() == 14, "Exactly 14 option-bearing EC datasheets registered")
	for fixed_slug: String in ["fulgrim", "lucius-the-eternal", "sorcerer", "daemon-prince-of-slaanesh", "daemon-prince-of-slaanesh-with-wings", "flawless-blades", "chaos-spawn", "shalaxi-helbane", "fiends"]:
		check(not SavedEquipment.supports(Equipment.PREFIX + fixed_slug), "Option-free %s remains fixed" % fixed_slug)

	for def_id: String in Equipment.ALL_SUPPORTED:
		check(SavedEquipment.supports(def_id), "SavedEquipment dispatches %s" % def_id)
		var slug := def_id.get_slice(":", 3)
		var rec := Profiles.profile(slug)
		var sz := int(rec.models)
		if SavedEquipment.is_model_scoped(def_id):
			var arr: Array = []
			for idx in range(sz):
				arr.append(SavedEquipment.defaults_for_model(def_id, sz, idx))
				check(not SavedEquipment.visual_model_role(def_id, sz, idx).is_empty(), "Role assigned for %s[%d]" % [slug, idx])
				check(not SavedEquipment.model_label(def_id, sz, idx).is_empty(), "Label assigned for %s[%d]" % [slug, idx])
			check(SavedEquipment.valid_saved_loadout(def_id, arr, sz), "Default saved array valid for %s" % slug)
			var u := {}
			SavedEquipment.prepare(u, def_id, arr[0], sz, 0)
			check(bool(u.get("emperors_children_saved_equipment_locked", false)), "prepare sets lock flag for %s" % slug)
		else:
			var eq := SavedEquipment.defaults(def_id)
			check(SavedEquipment.valid_saved_loadout(def_id, eq, sz), "Default saved dict valid for %s" % slug)
			var u := {}
			SavedEquipment.prepare(u, def_id, eq, sz, 0)
			check(bool(u.get("emperors_children_saved_equipment_locked", false)), "prepare sets lock flag for %s" % slug)

	var t_bad_2melta: Array = [
		SavedEquipment.defaults_for_model(Equipment.TORMENTORS, 5, 0),
		{Equipment.TORMENTOR_RANGED_FIELD: "meltagun", Equipment.TORMENTOR_ICON_FIELD: false},
		{Equipment.TORMENTOR_RANGED_FIELD: "meltagun", Equipment.TORMENTOR_ICON_FIELD: false},
		SavedEquipment.defaults_for_model(Equipment.TORMENTORS, 5, 3),
		SavedEquipment.defaults_for_model(Equipment.TORMENTORS, 5, 4),
	]
	check(not Equipment.valid_saved(Equipment.TORMENTORS, t_bad_2melta, 5), "5-model Tormentors blocks 2 meltaguns")

	var nm_ok: Array = [
		{Equipment.NOISE_DISHARMONIST_FIELD: "screamer-pistol-power-sword"},
		{Equipment.NOISE_MARINE_RANGED_FIELD: "blastmaster"},
		{Equipment.NOISE_MARINE_RANGED_FIELD: "blastmaster"},
		SavedEquipment.defaults_for_model(Equipment.NOISE_MARINES, 6, 3),
		SavedEquipment.defaults_for_model(Equipment.NOISE_MARINES, 6, 4),
		SavedEquipment.defaults_for_model(Equipment.NOISE_MARINES, 6, 5),
	]
	check(Equipment.valid_saved(Equipment.NOISE_MARINES, nm_ok, 6), "Noise Marines admits Disharmonist swap + 2 Blastmasters")
	var nm_bad := nm_ok.duplicate(true)
	nm_bad[3][Equipment.NOISE_MARINE_RANGED_FIELD] = "blastmaster"
	check(not Equipment.valid_saved(Equipment.NOISE_MARINES, nm_bad, 6), "Noise Marines blocks 3 Blastmasters")

	var def_two_scourge := {
		Equipment.DEFILER_MAIN_FIELD: "ectoplasma-destructor",
		Equipment.DEFILER_SPONSON_FIELD: "magma-cutters",
		Equipment.DEFILER_FLAMER_SLOT_FIELD: "electroscourge",
		Equipment.DEFILER_MISSILE_SLOT_FIELD: "electroscourge",
	}
	check(not Equipment.valid_saved(Equipment.DEFILER, def_two_scourge, 1), "Defiler blocks 2 electroscourges")
	var def_lascannon := {
		Equipment.DEFILER_MAIN_FIELD: "hades-battle-cannon",
		Equipment.DEFILER_SPONSON_FIELD: "excruciator-cannons",
		Equipment.DEFILER_FLAMER_SLOT_FIELD: "hades-lascannon",
		Equipment.DEFILER_MISSILE_SLOT_FIELD: "heavy-reaper-autocannon",
	}
	check(SavedEquipment.points_for_loadout(Equipment.DEFILER, def_lascannon, 1) == 30, "Defiler surcharge +15 + +15 = 30 pts")

	var kos_u := {}
	SavedEquipment.prepare(kos_u, Equipment.KEEPER_OF_SECRETS, {Equipment.KEEPER_OPTION_FIELD: "shining-aegis"}, 1, 0)
	check(int(kos_u.defense.save_target) == 3 and bool(kos_u.get("ec_shining_aegis", false)), "Keeper Shining Aegis sets save to 3+")

	var mf_u := {}
	SavedEquipment.prepare(mf_u, Equipment.MAULERFIEND, {Equipment.MAULERFIEND_SECONDARY_FIELD: "magma-cutters"}, 1, 0)
	check(mf_u.ranged_weapons.size() == 2 and mf_u.melee_weapons.size() == 1, "Maulerfiend magma cutters replace lasher tendrils with 2 ranged cutters")

	var d_arr: Array = [{}]
	for idx in range(1, 10):
		d_arr.append(SavedEquipment.defaults_for_model(Equipment.DAEMONETTES, 10, idx))
	d_arr[1][Equipment.DAEMONETTE_WARGEAR_FIELD] = "instrument-of-chaos"
	d_arr[2][Equipment.DAEMONETTE_WARGEAR_FIELD] = "daemonic-icon"
	check(Equipment.valid_saved(Equipment.DAEMONETTES, d_arr, 10), "Daemonettes admit 1 Instrument and 1 Daemonic Icon on distinct models")
	d_arr[3][Equipment.DAEMONETTE_WARGEAR_FIELD] = "daemonic-icon"
	check(not Equipment.valid_saved(Equipment.DAEMONETTES, d_arr, 10), "Daemonettes block 2 Daemonic Icons")

func _test_prepared_training_match_and_attack_plan() -> void:
	var selections := {
		1: {
			"schema_version": 2,
			"faction": "Emperor's Children",
			"category": "incursion",
			"points_limit": 1000,
			"entries": [
				{"definition_id": Equipment.LORD_EXULTANT, "models": 1, "copies": 1, "enhancement_id": "steeped-in-suffering"},
				{"definition_id": Equipment.TORMENTORS, "models": 5, "copies": 1},
				{"definition_id": Equipment.NOISE_MARINES, "models": 6, "copies": 1},
			],
		},
		2: {
			"schema_version": 2,
			"faction": "Drukhari",
			"category": "incursion",
			"points_limit": 1000,
			"entries": [
				{"definition_id": "40kdc:11e:drukhari:archon", "models": 1, "copies": 1},
				{"definition_id": "40kdc:11e:drukhari:kabalite-warriors", "models": 10, "copies": 1},
			],
		},
	}
	var state := PreparedTraining.initial_state({
		"manual_allocation": false,
		"varied_equipment": false,
		"core_stratagems": true,
		"movement_rerolls": true,
		"attack_rerolls": true,
		"unit_abilities": true,
		"emperors_children_detachment": "mercurial-host",
		"drukhari_detachment": "skysplinter-assault",
	}, selections, true)
	check(str(state.get("error", "")) == "", "PreparedTraining builds EC vs Drukhari match cleanly: %s" % str(state.get("error", "")))
	if not str(state.get("error", "")).is_empty():
		return
	check(Rules.enabled(state) and Rules.detachment_for(state, 1) == "mercurial-host", "Emperor's Children Mercurial Host rules enabled on player 1")

	var le_sq := -1
	var le_model := -1
	var torm_sq := -1
	var torm_model := -1
	var nm_sq := -1
	var nm_model := -1
	var kab_sq := -1
	var kab_models: Array[int] = []
	var locked_count := 0
	for uid: int in state.units:
		var unit: Dictionary = state.units[uid]
		var slug := str(unit.get("definition_id", "")).get_slice(":", 3)
		if int(unit.get("owner", -1)) == 1:
			check(bool(unit.get("emperors_children_saved_equipment_locked", false)), "EC unit %s is equipment-locked" % slug)
			locked_count += 1
		if slug == "lord-exultant":
			le_sq = int(unit.squad)
			le_model = uid
		elif slug == "tormentors":
			torm_sq = int(unit.squad)
			if int(uid % 100) == 1:
				torm_model = uid
		elif slug == "noise-marines":
			nm_sq = int(unit.squad)
			if int(uid % 100) == 1:
				nm_model = uid
		elif slug == "kabalite-warriors":
			kab_sq = int(unit.squad)
			kab_models.append(uid)
	kab_models.sort()
	check(locked_count == 12, "All 12 EC models initialized cleanly (got %d)" % locked_count)

	check(Rules.can_reroll_advance(state, torm_sq), "Quicksilver Grace allows Advance re-roll for EC Tormentors")
	check(Rules.shoot_after_fallback(state, torm_sq) and Rules.charge_after_advance(state, torm_sq) and Rules.charge_after_fallback(state, torm_sq), "Thrill Seekers unlocks Fallback/Advance eligibility")
	check(CombatDoctrines.shoot_after_fallback(state, torm_sq) and CombatDoctrines.charge_error(state, torm_sq) == "", "CombatDoctrines respects Thrill Seekers")

	state.phase = "shooting"
	state.active = 1
	state.units[le_model].on_battlefield = true
	state.units[le_model].position = Vector2(-10.0, -15.0)
	state.units[torm_model].on_battlefield = true
	state.units[torm_model].position = Vector2(-9.0, -15.0)
	state.units[nm_model].on_battlefield = true
	state.units[nm_model].position = Vector2(-8.0, -15.0)
	for i in range(kab_models.size()):
		var km := kab_models[i]
		state.units[km].on_battlefield = true
		state.units[km].position = Vector2(2.0 + float(i % 5) * 0.5, -15.0 + float(int(i / 5)) * 0.5)
	# Kill 1 Kabalite to put Kabalites below Starting Strength -> triggers Steeped in Suffering (+1 Hit)
	state.units[kab_models[1]].wounds = 0
	state.squads[nm_sq].advanced = true
	var armed_sonic := UnitAbilities.weapon(state, nm_model, kab_sq, Profiles.profile("noise-marines").ranged[0].profiles.standard, false)
	check(bool(armed_sonic.get("keywords", {}).get("assault", false)), "Thrill Seekers sets assault on UnitAbilities.weapon for EC units")
	var shot_plan := AttackPlan.prepare(state, nm_sq, false, [{"model": nm_model, "target": kab_sq, "weapon": "sonic-blaster", "profile": "standard", "amount": 1}], true, -1, false)
	check(str(shot_plan.get("error", "")) == "", "Advanced Noise Marines shoot via Thrill Seekers cleanly: %s" % str(shot_plan.get("error", "")))

	var le_plan := AttackPlan.prepare(state, le_sq, false, [{"model": le_model, "target": kab_sq, "weapon": "bolt-pistol", "profile": "standard", "amount": 1}], true, -1, false)
	check(str(le_plan.get("error", "")) == "" and not le_plan.get("batches", []).is_empty() and int(le_plan.batches[0].context.hit_modifier) == 1, "Steeped in Suffering adds +1 to Hit vs below-starting-strength unit (got %s)" % str(le_plan))

	Rules.record_phase_target(state, "shooting", nm_sq, kab_sq)
	state.squads[torm_sq].advanced = true
	var blocked_plan := AttackPlan.prepare(state, torm_sq, false, [{"model": torm_model, "target": kab_sq, "weapon": "boltgun", "profile": "standard", "amount": 1}], true, -1, false)
	check(not str(blocked_plan.get("error", "")).is_empty(), "Thrill Seekers blocks Advanced Tormentors from shooting enemy squad already targeted by Noise Marines this phase")

	state.cp[1] = 3
	state.phase = "fight"
	state.squads[nm_sq].advanced = false
	state.units[nm_model].position = Vector2(0.4, -15.0)
	check(Rules.activate_euphoric_strikes(state, le_model) == "", "Euphoric Strikes activates cleanly in Fight phase")
	check(UnitAbilities.melee_attack_count(state, le_model, {"name": "Phoenix power spear", "attacks": 5}) == 8, "Euphoric Strikes adds +3 melee Attacks (5 -> 8)")
	check(Rules.use_stratagem(state, 1, nm_sq, "violent-excess") == "", "Violent Excess stratagem activates for 1 CP")
	var melee_plan := AttackPlan.prepare(state, nm_sq, true, [{"model": nm_model, "target": kab_sq, "weapon": "close-combat-weapon", "profile": "standard", "amount": 3}], true, -1, false)
	check(str(melee_plan.get("error", "")) == "" and not melee_plan.get("batches", []).is_empty(), "Fight AttackPlan prepares cleanly: %s" % str(melee_plan))
	if str(melee_plan.get("error", "")) == "" and not melee_plan.get("batches", []).is_empty():
		check(int(melee_plan.batches[0].weapon.keywords.get("sustained-hits", 0)) >= 1, "Violent Excess grants [SUSTAINED HITS 1] in Fight phase (got %s)" % str(melee_plan.batches[0].weapon))
