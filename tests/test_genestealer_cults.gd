extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_genestealer_cults_profiles.gd")
const Rules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const Equipment = preload("res://scripts/edition_11/genestealer_cults_saved_equipment.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyCapabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const Roster = preload("res://scripts/army_roster.gd")
const RosterValidation = preload("res://scripts/edition_11/roster_validation.gd")
const ImplementedCatalog = preload("res://scripts/implemented_army_catalog.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const Supports = preload("res://scripts/edition_11/support_attachments.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const UnitActions = preload("res://scripts/edition_11/unit_actions.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
const CombatDoctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const FightQueue = preload("res://scripts/edition_11/fight_queue.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	_test_catalog_provenance_and_profiles()
	_test_cult_ambush_and_host_of_ascension_metadata()
	_test_36_leader_and_support_links()
	_test_saved_equipment_all_8_units()
	_test_legality_pricing_and_patriarch_supreme_commander()
	_test_prepared_training_match_cult_ambush_and_attack_plan()
	print("Genestealer Cults checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _test_catalog_provenance_and_profiles() -> void:
	check(Profiles.SOURCE_BOOK_ID == "000000053" and Profiles.SOURCE_BOOK_VERSION == "1.1", "Provenance records Genestealer Cults book 000000053 App v1.1")
	check(Profiles.SLICE_MANIFEST_SHA256 == "8d1e5cbdec7db26c9822b8a341bbf0a3ee205e338d08906700bf51c427fc8b07", "Provenance records exact slice manifest SHA-256")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Wahapedia slice CSV SHA-256 hashes recorded")

	var cat := Profiles.catalog()
	check(cat.size() == 24, "All 24 Genestealer Cults datasheets present (got %d)" % cat.size())
	for slug: String in Profiles.SOURCE_SHEETS:
		var rec: Dictionary = cat.get(slug, {})
		check(not rec.is_empty(), "Profile %s exists" % slug)
		check(str(rec.get("source_datasheet_id", "")) == str(Profiles.SOURCE_SHEETS[slug].id), "Profile %s datasheet id matches CSV" % slug)
		check(not rec.get("source_ability_bindings", []).is_empty(), "Profile %s includes ability bindings" % slug)
		var def_id := Equipment.PREFIX + slug
		check(ArmyCapabilities.SPECS.has(slug), "ArmyCapabilities.SPECS registers %s" % slug)
		var resolved := ArmyCapabilities.resolve("Genestealer Cults", def_id)
		check(str(resolved.get("error", "")) == "" and bool(resolved.get("uses_current_reference", false)), "ArmyCapabilities.resolve admits %s: %s" % [slug, str(resolved.get("error", ""))])

	# Torrent weapons use skill=0
	var acolyte_flamers := Profiles.profile("acolyte-hybrids-with-hand-flamers")
	var hf_skill: Variant = acolyte_flamers.ranged[0].profiles.standard.skill
	check(hf_skill is int and int(hf_skill) == 0, "Acolyte Hand flamer Torrent uses skill=0")
	var rockgrinder := Profiles.profile("goliath-rockgrinder")
	var inc_skill: Variant = rockgrinder.additional_weapon_profiles.ranged["clearance-incinerator"].profiles.standard.skill
	check(inc_skill is int and int(inc_skill) == 0, "Goliath Rockgrinder Clearance incinerator Torrent uses skill=0")
	check(str(rockgrinder.get("damaged_w", "")) == "1-3" and int(rockgrinder.transport.capacity) == 6 and int(rockgrinder.transport.firing_deck) == 6, "Goliath Rockgrinder has damaged_w=1-3, capacity 6, Firing Deck 6")
	var truck := Profiles.profile("goliath-truck")
	check(int(truck.transport.capacity) == 12 and int(truck.transport.firing_deck) == 6 and truck.fourth_plus_points_by_models == {1: 85}, "Goliath Truck has capacity 12, Firing Deck 6, and 4th+ 85 pricing")

	# Tiered copy costs & wargear surcharges
	var ridgerunner := Profiles.profile("achilles-ridgerunners")
	check(ridgerunner.points_by_models == {1: 95, 2: 160} and ridgerunner.third_plus_points_by_models == {1: 105, 2: 170} and int(ridgerunner.wargear_costs.get("heavy-mining-laser", 0)) == 10, "Achilles Ridgerunners has 95/160 + 3rd+ 105/170 pricing and +10 Heavy mining laser surcharge")
	var jackals := Profiles.profile("atalan-jackals")
	check(jackals.points_by_models == {5: 85, 9: 150, 10: 150} and jackals.model_loadouts.size() == 2, "Atalan Jackals keeps 5/9/10 model sizes and mixed Jackal/Wolfquad model_loadouts")

	# Consolidated catalog checks (no upper-bound equality so later factions don't break it)
	var ic := ImplementedCatalog.new()
	root.add_child(ic)
	check(ic.select_edition("11e").is_empty(), "11e catalog selects cleanly")
	var gsc_units: Array = ic.catalog.units.filter(func(u: Dictionary) -> bool: return str(u.get("faction", "")) == "Genestealer Cults")
	check(gsc_units.size() == 24, "All 24 Genestealer Cults datasheets appear in consolidated catalog (got %d)" % gsc_units.size())
	check(ic.catalog.units.size() >= 405, "Consolidated catalog size reaches at least 405 selectable units (got %d)" % ic.catalog.units.size())
	ic.queue_free()

func _test_cult_ambush_and_host_of_ascension_metadata() -> void:
	check(Capabilities.known("cult-ambush") and Capabilities.supported("cult-ambush"), "cult-ambush capability is registered and supported")
	check(Capabilities.known("host-of-ascension") and Capabilities.supported("host-of-ascension"), "host-of-ascension capability is registered and supported")

	var all_det := DetachmentCatalog.all_for_faction("Genestealer Cults")
	check(all_det.size() == 9, "DetachmentCatalog exposes all 9 non-Boarding Genestealer Cults detachments (got %d)" % all_det.size())
	var ids: Array[String] = []
	for det: Dictionary in all_det:
		ids.append(str(det.id))
	check("host-of-ascension" in ids and "xenocreed-congregation" in ids and "cult-unveiled" not in ids, "Host of Ascension and Xenocreed Congregation present; Boarding Actions excluded")
	var hoa := DetachmentCatalog.detachment_for("Genestealer Cults", "host-of-ascension")
	check(str(hoa.source_id) == "000000884" and int(hoa.dp) == 3 and hoa.force_dispositions == ["take-and-hold", "reconnaissance"] and bool(hoa.get("supported", false)), "Host of Ascension matches CSV (000000884, 3 DP, take-and-hold & reconnaissance)")

	check(Rules.starting_resurgence_points("incursion") == 6 and Rules.starting_resurgence_points("strike_force") == 10 and Rules.starting_resurgence_points("onslaught") == 14, "Cult Ambush starting Resurgence points match 6/10/14")
	check(Rules.resurgence_cost("aberrants", 5) == 4 and Rules.resurgence_cost("aberrants", 10) == 8, "Aberrants Resurgence cost 4/8")
	check(Rules.resurgence_cost("neophyte-hybrids", 10) == 3 and Rules.resurgence_cost("neophyte-hybrids", 20) == 6, "Neophyte Hybrids Resurgence cost 3/6")
	check(Rules.resurgence_cost("purestrain-genestealers", 5) == 2 and Rules.resurgence_cost("purestrain-genestealers", 10) == 6, "Purestrain Genestealers Resurgence cost 2/6")
	check(Rules.resurgence_cost("acolyte-hybrids-with-hand-flamers", 5) == 2 and Rules.resurgence_cost("acolyte-hybrids-with-hand-flamers", 10) == 4, "Acolyte Hybrids Resurgence cost 2/4")

	check(Rules.ENHANCEMENTS.size() == 28 and Rules.ENHANCEMENTS.values().filter(func(e: Dictionary) -> bool: return str(e.get("detachment", "")) == "host-of-ascension").size() == 4, "Host of Ascension defines 4 enhancements and the catalog now tracks 28 across 9 detachments")
	check(Roster.enhancement_cost("prowling-agitant") == 15 and Roster.enhancement_cost("a-chink-in-their-armour") == 20 and Roster.enhancement_cost("our-time-is-nigh") == 20 and Roster.enhancement_cost("assassination-edict") == 15, "Roster.enhancement_cost returns exact Host of Ascension costs")
	check(Rules.enhancement_allowed_for_unit("a-chink-in-their-armour", Equipment.PREFIX + "primus", ["GENESTEALER CULTS", "CHARACTER", "INFANTRY"]), "Primus can take A Chink in Their Armour")
	check(not Rules.enhancement_allowed_for_unit("a-chink-in-their-armour", "40kdc:11e:emperors-children:lord-exultant", ["EMPEROR'S CHILDREN", "CHARACTER", "INFANTRY"]), "Non-GSC Character rejected for Host of Ascension enhancement")

	check(Rules.STRATAGEMS.size() == 38 and Rules.STRATAGEMS.values().filter(func(s: Dictionary) -> bool: return str(s.get("detachment", "")) == "host-of-ascension").size() == 6, "Host of Ascension defines 6 stratagems and the catalog now tracks 38 across 9 detachments")
	for sid: String in ["coordinated-trap", "primed-and-readied", "tunnel-crawlers", "lying-in-wait", "return-to-the-shadows", "a-deadly-snare"]:
		check(Rules.STRATAGEMS.has(sid), "Host of Ascension registers stratagem %s" % sid)

func _attachment_fixture(leader_slug: String, bodyguard_slug: String) -> Dictionary:
	var state := {
		"squads": {
			1: {"owner": 1, "name": leader_slug, "starting_strength": 1, "disabled_abilities": [], "stats": {"toughness": 4, "save_target": 5, "invulnerable_target": 0, "melee_invulnerable_target": 0, "leadership_target": 7, "objective_control": 1}},
			2: {"owner": 1, "name": bodyguard_slug, "starting_strength": 5, "disabled_abilities": [], "stats": {"toughness": 4, "save_target": 5, "invulnerable_target": 0, "melee_invulnerable_target": 0, "leadership_target": 7, "objective_control": 2}},
		},
		"units": {
			100: {"definition_id": Equipment.PREFIX + leader_slug, "owner": 1, "squad": 1, "wounds": 3, "max_wounds": 3, "on_battlefield": true},
			200: {"definition_id": Equipment.PREFIX + bodyguard_slug, "owner": 1, "squad": 2, "wounds": 1, "max_wounds": 1, "on_battlefield": true},
		},
	}
	UnitAbilities.enable(state)
	return state

func _test_36_leader_and_support_links() -> void:
	var leader_pairs := 0
	var leader_slugs := ["patriarch", "magus", "primus", "acolyte-iconward", "abominant", "jackal-alphus", "benefictus"]
	for lslug: String in leader_slugs:
		var def := Equipment.PREFIX + lslug
		var targets: Array = LeaderCatalog.ATTACHMENTS.get(def, [])
		leader_pairs += targets.size()
		for tdef: String in targets:
			var tslug := tdef.get_slice(":", 3)
			var st := _attachment_fixture(lslug, tslug)
			check(UnitActions.attachment_allowed(st, 100, 2), "Leader %s attaches to %s" % [lslug, tslug])
			check(UnitActions._attachment_role_for_target(st, st.units[100], 2) == "leader", "Leader %s receives leader role on %s" % [lslug, tslug])
	check(leader_pairs == 19, "Exactly 19 GSC Leader links registered in LeaderCatalog (got %d)" % leader_pairs)

	var support_pairs := 0
	for sslug: String in ["clamavus", "locus", "nexos", "biophagus"]:
		var targets: Array = Supports.BODYGUARDS.get(sslug, [])
		support_pairs += targets.size()
		for tslug: String in targets:
			var st := _attachment_fixture(sslug, tslug)
			check(UnitActions.attachment_allowed(st, 100, 2), "Support %s attaches to %s" % [sslug, tslug])
			check(UnitActions._attachment_role_for_target(st, st.units[100], 2) == "support", "Support %s receives support role on %s" % [sslug, tslug])
	check(support_pairs == 17, "Exactly 17 GSC Support links registered in SupportAttachments (got %d)" % support_pairs)
	check(leader_pairs + support_pairs == 36, "Total GSC Leader + Support links equal 36 (got %d)" % (leader_pairs + support_pairs))
	check(not UnitActions.attachment_allowed(_attachment_fixture("patriarch", "neophyte-hybrids"), 100, 2), "Patriarch cannot attach to Neophyte Hybrids")

func _test_saved_equipment_all_8_units() -> void:
	check(Equipment.ALL_SUPPORTED.size() == 8, "Exactly 8 option-bearing GSC datasheets registered")
	for fixed_slug: String in ["patriarch", "magus", "primus", "acolyte-iconward", "aberrants", "purestrain-genestealers", "goliath-truck", "abominant", "jackal-alphus", "clamavus", "locus", "kelermorph", "nexos", "biophagus", "reductus-saboteur", "benefictus"]:
		check(not SavedEquipment.supports(Equipment.PREFIX + fixed_slug), "Option-free %s remains fixed" % fixed_slug)

	for def_id: String in Equipment.ALL_SUPPORTED:
		check(SavedEquipment.supports(def_id), "SavedEquipment dispatches %s" % def_id)
		var slug := def_id.get_slice(":", 3)
		var rec := Profiles.profile(slug)
		var sz := int(rec.models)
		if SavedEquipment.is_model_scoped(def_id):
			var arr: Array = []
			for idx: int in range(sz):
				arr.append(SavedEquipment.defaults_for_model(def_id, sz, idx))
				check(not SavedEquipment.visual_model_role(def_id, sz, idx).is_empty(), "Role assigned for %s[%d]" % [slug, idx])
				check(not SavedEquipment.model_label(def_id, sz, idx).is_empty(), "Label assigned for %s[%d]" % [slug, idx])
			check(SavedEquipment.valid_saved_loadout(def_id, arr, sz), "Default saved array valid for %s" % slug)
			var u := {"wounds": 1, "max_wounds": 1, "defense": {}}
			SavedEquipment.prepare(u, def_id, arr[0], sz, 0)
			check(bool(u.get("genestealer_cults_saved_equipment_locked", false)), "prepare locks genestealer_cults_saved_equipment_locked for %s" % slug)
		else:
			var eq := SavedEquipment.defaults(def_id)
			check(SavedEquipment.valid_saved_loadout(def_id, eq, sz), "Default saved dict valid for %s" % slug)
			var u := {"wounds": 1, "max_wounds": 1, "defense": {}}
			SavedEquipment.prepare(u, def_id, eq, sz, 0)
			check(bool(u.get("genestealer_cults_saved_equipment_locked", false)), "prepare locks genestealer_cults_saved_equipment_locked for %s" % slug)

	# Specific option constraint checks:
	# 1. Acolyte Autopistols: max 1 cult-icon and max 3 mining tools per 5
	var ac_bad_mining := [
		{Equipment.ACOLYTE_LEADER_MELEE_FIELD: "leaders-bio-weapons"},
		{Equipment.ACOLYTE_AUTO_LOADOUT_FIELD: "heavy-mining-tool"},
		{Equipment.ACOLYTE_AUTO_LOADOUT_FIELD: "heavy-mining-tool"},
		{Equipment.ACOLYTE_AUTO_LOADOUT_FIELD: "heavy-mining-tool"},
		{Equipment.ACOLYTE_AUTO_LOADOUT_FIELD: "heavy-mining-tool"},
	]
	check(not Equipment.valid_saved(Equipment.ACOLYTE_AUTOPISTOLS, ac_bad_mining, 5), "Rejects 4 heavy mining tools in 5-model Acolyte Autopistols")

	# 2. Neophyte Hybrids: max 1 each heavy/special per 10, cult-icon only with hybrid-firearm, heavy mining 32mm base
	var neo_arr: Array = [Equipment.defaults_for_model(Equipment.NEOPHYTE_HYBRIDS, 10, 0)]
	for i: int in range(1, 10):
		neo_arr.append(Equipment.defaults_for_model(Equipment.NEOPHYTE_HYBRIDS, 10, i))
	neo_arr[1][Equipment.NEOPHYTE_FIREARM_FIELD] = "mining-laser"
	neo_arr[2][Equipment.NEOPHYTE_FIREARM_FIELD] = "seismic-cannon"
	neo_arr[3][Equipment.NEOPHYTE_FIREARM_FIELD] = "flamer"
	neo_arr[4][Equipment.NEOPHYTE_FIREARM_FIELD] = "webber"
	neo_arr[5][Equipment.NEOPHYTE_ICON_FIELD] = true
	check(Equipment.valid_saved(Equipment.NEOPHYTE_HYBRIDS, neo_arr, 10), "Neophyte Hybrids allows 2 distinct heavy + 2 distinct special + 1 icon on hybrid firearm")
	var neo_unit := {"wounds": 1, "max_wounds": 1, "defense": {}, "radius": 25.0 / 50.8}
	Equipment.prepare(neo_unit, Equipment.NEOPHYTE_HYBRIDS, neo_arr[1], 10, 1)
	check(absf(float(neo_unit.radius) - 32.0 / 50.8) < 0.001, "Neophyte Hybrid with Mining laser switches base radius to 32mm")
	neo_arr[1][Equipment.NEOPHYTE_ICON_FIELD] = true
	check(not Equipment.valid_saved(Equipment.NEOPHYTE_HYBRIDS, neo_arr, 10), "Neophyte Hybrid without Hybrid firearm cannot take Cult Icon")

	# 3. Atalan Jackals: 5 models = 4 Jackals + 1 Wolfquad (4W)
	var jack_arr: Array = []
	for idx: int in range(5):
		jack_arr.append(Equipment.defaults_for_model(Equipment.ATALAN_JACKALS, 5, idx))
	jack_arr[0][Equipment.JACKAL_RANGED_FIELD] = "grenade-launcher"
	jack_arr[0][Equipment.JACKAL_MELEE_FIELD] = "atalan-power-weapon"
	jack_arr[1][Equipment.JACKAL_MELEE_FIELD] = "atalan-power-weapon"
	jack_arr[4][Equipment.WOLFQUAD_HEAVY_FIELD] = "mining-laser"
	check(Equipment.valid_saved(Equipment.ATALAN_JACKALS, jack_arr, 5), "Atalan Jackals 5-model allows 1 grenade launcher, 2 power weapons, and Wolfquad mining laser")
	var wq_unit := {"wounds": 2, "max_wounds": 2, "defense": {}}
	Equipment.prepare(wq_unit, Equipment.ATALAN_JACKALS, jack_arr[4], 5, 4)
	check(int(wq_unit.max_wounds) == 4 and int(wq_unit.wounds) == 4, "Atalan Wolfquad model index 4 receives 4 wounds in prepare")

	# 4. Achilles Ridgerunners: +10 per heavy-mining-laser
	var rr_2 := [
		{Equipment.RIDGERUNNER_GUN_FIELD: "heavy-mining-laser", Equipment.RIDGERUNNER_SUPPORT_FIELD: "spotter"},
		{Equipment.RIDGERUNNER_GUN_FIELD: "heavy-mortar", Equipment.RIDGERUNNER_SUPPORT_FIELD: "survey-augur"},
	]
	check(Equipment.points(Equipment.ACHILLES_RIDGERUNNERS, rr_2, 2) == 10, "2-model Ridgerunners with 1 heavy-mining-laser adds +10 pts")

func _test_legality_pricing_and_patriarch_supreme_commander() -> void:
	check("patriarch" in ArmyLegality.SUPREME_COMMANDER_SLUGS, "Patriarch is registered in ArmyLegality.SUPREME_COMMANDER_SLUGS")
	check(RosterValidation.DETACHMENTS.has("Genestealer Cults"), "RosterValidation registers Genestealer Cults default detachment")

	var digest := Profiles.digest()
	var neo_equip: Dictionary = {}
	for m: int in range(10):
		neo_equip["neo-0:model:%d" % m] = Equipment.defaults_for_model(Equipment.NEOPHYTE_HYBRIDS, 10, m)
	var hf_equip: Dictionary = {}
	for m: int in range(5):
		hf_equip["hf-0:model:%d" % m] = Equipment.defaults_for_model(Equipment.ACOLYTE_HAND_FLAMERS, 5, m)
	var rr_eq := Equipment.defaults_for_model(Equipment.ACHILLES_RIDGERUNNERS, 1, 0)

	var draft := Roster.new_list("11e", "Genestealer Cults", "incursion", 1000)
	draft.name = "Host of Ascension Draft"
	draft.catalog_digest = digest
	draft.entries = [
		{"unit_id": Equipment.PREFIX + "patriarch", "name": "Patriarch", "edition": "11e", "faction": "Genestealer Cults", "role": "Characters", "models": 1, "copies": 1, "cost": 80, "copy_instance_ids": ["pat-0"], "source_digest": digest},
		{"unit_id": Equipment.PREFIX + "primus", "name": "Primus", "edition": "11e", "faction": "Genestealer Cults", "role": "Characters", "models": 1, "copies": 1, "cost": 60, "copy_instance_ids": ["pri-0"], "source_digest": digest, "enhancement_id": "a-chink-in-their-armour"},
		{"unit_id": Equipment.PREFIX + "clamavus", "name": "Clamavus", "edition": "11e", "faction": "Genestealer Cults", "role": "Characters", "models": 1, "copies": 1, "cost": 50, "copy_instance_ids": ["cla-0"], "source_digest": digest},
		{"unit_id": Equipment.NEOPHYTE_HYBRIDS, "name": "Neophyte Hybrids", "edition": "11e", "faction": "Genestealer Cults", "role": "Battleline", "models": 10, "copies": 1, "cost": 70, "copy_instance_ids": ["neo-0"], "source_digest": digest, "model_equipment_by_id": neo_equip},
		{"unit_id": Equipment.ACOLYTE_HAND_FLAMERS, "name": "Acolyte Hybrids With Hand Flamers", "edition": "11e", "faction": "Genestealer Cults", "role": "Battleline", "models": 5, "copies": 1, "cost": 75, "copy_instance_ids": ["hf-0"], "source_digest": digest, "model_equipment_by_id": hf_equip},
		{"unit_id": Equipment.ACHILLES_RIDGERUNNERS, "name": "Achilles Ridgerunners", "edition": "11e", "faction": "Genestealer Cults", "role": "Other", "models": 1, "copies": 1, "cost": 95, "copy_instance_ids": ["rr-0"], "source_digest": digest, "model_equipment_by_id": {"rr-0:model:0": rr_eq}},
	]
	var legal_draft := ArmyLegality.evaluate_draft(draft, {"detachment_id": "host-of-ascension"})
	check(bool(legal_draft.get("valid", false)), "Valid GSC Host of Ascension Incursion draft passes ArmyLegality: %s" % str(legal_draft.get("errors", [])))

	var admitted := ArmyCapabilities.admit({
		"schema_version": 2,
		"faction": "Genestealer Cults",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "patriarch", "models": 1, "copies": 1},
			{"definition_id": Equipment.PREFIX + "primus", "models": 1, "copies": 1, "enhancement_id": "a-chink-in-their-armour"},
			{"definition_id": Equipment.PREFIX + "clamavus", "models": 1, "copies": 1},
			{"definition_id": Equipment.NEOPHYTE_HYBRIDS, "models": 10, "copies": 1},
			{"definition_id": Equipment.ACHILLES_RIDGERUNNERS, "models": 1, "copies": 1},
		],
	}, 12)
	# 80 + (60+20) + 50 + 70 + (95+10 default HML) = 385 pts
	check(str(admitted.get("error", "")) == "" and int(admitted.get("total", 0)) == 385, "Admit prices GSC roster with default Ridgerunner +10 HML +20 enhancement = 385 (err=%s, got %d)" % [str(admitted.get("error", "")), int(admitted.get("total", 0))])

	var pat_seal_bad := {
		"points_limit": 1000,
		"unit_abilities": {"warlords": {1: 100}, "reserves": {}},
		"squads": {1: {"owner": 1}, 2: {"owner": 1}},
		"units": {
			100: {"owner": 1, "squad": 1, "definition_id": Equipment.PREFIX + "primus", "keywords": ["GENESTEALER CULTS", "CHARACTER", "INFANTRY"], "name": "Primus"},
			101: {"owner": 1, "squad": 2, "definition_id": Equipment.PREFIX + "patriarch", "keywords": ["GENESTEALER CULTS", "CHARACTER", "INFANTRY"], "name": "Patriarch"},
		},
	}
	check(not bool(ArmyLegality.seal_formations(pat_seal_bad, 1, {"require_occupied_dedicated_transports": false}).get("ok", false)), "Patriarch SUPREME COMMANDER blocks non-Patriarch Warlord")

func _test_prepared_training_match_cult_ambush_and_attack_plan() -> void:
	var selections := {
		1: {
			"schema_version": 2,
			"faction": "Genestealer Cults",
			"category": "incursion",
			"points_limit": 1000,
			"entries": [
				{"definition_id": Equipment.PREFIX + "primus", "models": 1, "copies": 1, "enhancement_id": "a-chink-in-their-armour"},
				{"definition_id": Equipment.NEOPHYTE_HYBRIDS, "models": 10, "copies": 1},
				{"definition_id": Equipment.ACOLYTE_HAND_FLAMERS, "models": 5, "copies": 1},
				{"definition_id": Equipment.PREFIX + "purestrain-genestealers", "models": 5, "copies": 1},
				{"definition_id": Equipment.ACHILLES_RIDGERUNNERS, "models": 1, "copies": 1},
			],
		},
		2: {
			"schema_version": 2,
			"faction": "Emperor's Children",
			"category": "incursion",
			"points_limit": 1000,
			"entries": [
				{"definition_id": "40kdc:11e:emperors-children:lord-exultant", "models": 1, "copies": 1},
				{"definition_id": "40kdc:11e:emperors-children:tormentors", "models": 5, "copies": 1},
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
		"genestealer_cults_detachment": "host-of-ascension",
		"emperors_children_detachment": "mercurial-host",
	}, selections, true)
	check(str(state.get("error", "")) == "", "PreparedTraining builds Genestealer Cults vs Emperor's Children cleanly: %s" % str(state.get("error", "")))
	if not str(state.get("error", "")).is_empty():
		return
	check(Rules.enabled(state) and Rules.detachment_for(state, 1) == "host-of-ascension", "Genestealer Cults Host of Ascension rules enabled on player 1")
	check(Rules.resurgence_points(state, 1) == 6, "Incursion Genestealer Cults starts with 6 Resurgence points (got %d)" % Rules.resurgence_points(state, 1))

	var pri_sq := -1
	var pri_model := -1
	var neo_sq := -1
	var neo_model := -1
	var pur_sq := -1
	var torm_sq := -1
	var torm_models: Array[int] = []
	for uid: int in state.units:
		var unit: Dictionary = state.units[uid]
		var slug := str(unit.get("definition_id", "")).get_slice(":", 3)
		if int(unit.get("owner", -1)) == 1 and Equipment.PREFIX + slug in Equipment.ALL_SUPPORTED:
			check(bool(unit.get("genestealer_cults_saved_equipment_locked", false)), "GSC option-bearing unit %s is equipment-locked" % slug)
		if slug == "primus":
			pri_sq = int(unit.squad)
			pri_model = uid
		elif slug == "neophyte-hybrids":
			neo_sq = int(unit.squad)
			if int(uid % 100) == 1:
				neo_model = uid
		elif slug == "purestrain-genestealers":
			pur_sq = int(unit.squad)
		elif slug == "tormentors":
			torm_sq = int(unit.squad)
			torm_models.append(uid)
	torm_models.sort()

	# Purestrain Genestealers Swift and Deadly: eligible to charge after Advancing
	state.squads[pur_sq].advanced = true
	check(CombatDoctrines.charge_error(state, pur_sq) == "", "Purestrain Genestealers Swift and Deadly allows charge after Advance")
	state.squads[pur_sq].advanced = false

	# Cult Ambush flow: destroy Purestrain Genestealers (5 models -> spend 2 Resurgence pts -> 4 left)
	for uid: int in state.units:
		if int(state.units[uid].get("squad", -1)) == pur_sq:
			state.units[uid].wounds = 0
	var spend := Rules.spend_resurgence_for_destroyed_squad(state, pur_sq, Vector2(-12.0, 0.0), false)
	check(bool(spend.get("ok", false)) and int(spend.get("spent_points", 0)) == 2 and Rules.resurgence_points(state, 1) == 4, "Cult Ambush spends 2 Resurgence points for 5 Purestrains (4 remaining)")
	var rep_sq := int(spend.get("replacement_squad_id", -1))
	check(rep_sq >= 0 and not Rules.rapid_ingress_allowed(state, rep_sq) and not Rules.cult_ambush_destroyed_at_round_three(state, rep_sq), "Cult Ambush unit blocks Rapid Ingress and survives Battle Round 3")

	# Place positions on open firing lane (y = -15.0) for marker and AttackPlan tests
	for i: int in range(torm_models.size()):
		var tm := torm_models[i]
		state.units[tm].on_battlefield = true
		state.units[tm].position = Vector2(2.0 + float(i) * 0.8, -15.0)
	var marker_res := Rules.place_cult_ambush_marker(state, 1, Vector2(-12.0, -15.0))
	check(bool(marker_res.get("ok", false)), "Cult Ambush marker places cleanly > 8\" from enemies")

	# Attach Primus to Neophyte Hybrids (moves Primus into neo_sq with A Chink in Their Armour + Cult Demagogue)
	state.units[pri_model].squad = neo_sq
	state.squads[neo_sq].enhancement_id = "a-chink-in-their-armour"
	state.squads[neo_sq].starting_strength = 11
	Rules.record_reinforcements_setup(state, neo_sq)

	state.phase = "shooting"
	state.active = 1
	state.units[pri_model].on_battlefield = true
	state.units[pri_model].position = Vector2(-9.0, -15.0)
	state.units[neo_model].on_battlefield = true
	state.units[neo_model].position = Vector2(-8.0, -15.0)

	check(Rules.activate_stratagem(state, 1, "primed-and-readied", neo_sq).get("ok", false), "Primed and Readied stratagem activates cleanly")
	var neo_plan := AttackPlan.prepare(state, neo_sq, false, [{"model": neo_model, "target": torm_sq, "weapon": "hybrid-firearm", "profile": "standard", "amount": 1}], true, -1, false)
	check(str(neo_plan.get("error", "")) == "" and not neo_plan.get("batches", []).is_empty(), "GSC Neophyte AttackPlan prepares cleanly: %s" % str(neo_plan.get("error", "")))
	if str(neo_plan.get("error", "")) == "" and not neo_plan.get("batches", []).is_empty():
		var batch: Dictionary = neo_plan.batches[0]
		check(int(batch.context.hit_modifier) == 1, "Primus Cult Demagogue grants +1 to Hit (got %d)" % int(batch.context.hit_modifier))
		check(int(batch.context.critical_hit_threshold) == 5, "Primed and Readied sets critical hit threshold to 5+ (got %d)" % int(batch.context.critical_hit_threshold))
		check(int(batch.weapon.keywords.get("sustained-hits", 0)) >= 1, "A Perfect Ambush grants [SUSTAINED HITS 1] on Reinforcements")
		check(bool(batch.weapon.keywords.get("lethal-hits", false)), "A Chink in Their Armour grants [LETHAL HITS] on ranged Reinforcements")
		check(not bool(batch.context.benefit_of_cover), "A Perfect Ambush grants [IGNORES COVER]")
