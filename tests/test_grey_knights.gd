extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_grey_knights_profiles.gd")
const Rules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const Equipment = preload("res://scripts/edition_11/grey_knights_saved_equipment.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyCapabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const Roster = preload("res://scripts/army_roster.gd")
const RosterValidation = preload("res://scripts/edition_11/roster_validation.gd")
const ImplementedCatalog = preload("res://scripts/implemented_army_catalog.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const AbilityCatalog = preload("res://scripts/edition_11/unit_ability_catalog.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const Supports = preload("res://scripts/edition_11/support_attachments.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const UnitActions = preload("res://scripts/edition_11/unit_actions.gd")
const UnitPrevention = preload("res://scripts/edition_11/unit_prevention.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
const CombatDoctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const CoreReactions = preload("res://scripts/edition_11/core_reactions.gd")
const Stratagems = preload("res://scripts/edition_11/stratagems.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")
const Detection = preload("res://scripts/edition_11/detection_rules.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	_test_catalog_provenance_profiles_and_legends_exclusion()
	_test_gate_of_infinity_and_detachments()
	_test_16_leader_links_and_no_support()
	_test_saved_equipment_all_20_units()
	_test_legality_pricing_and_no_supreme_commander()
	_test_prepared_training_match_rules_and_attack_plan()
	print("Grey Knights checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _test_catalog_provenance_profiles_and_legends_exclusion() -> void:
	check(Profiles.SOURCE_BOOK_ID == "000000013" and Profiles.SOURCE_BOOK_VERSION == "1.1", "Provenance records Grey Knights book 000000013 App v1.1")
	check(Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records snapshot 20261031T053336Z")
	check(Profiles.SLICE_MANIFEST_SHA256 == "442b1a0753bf76fbdb2dcd8edad30431249bb9234024f473c8ce5f7998467fca", "Provenance records exact GK slice manifest SHA-256")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Wahapedia GK slice CSV SHA-256 hashes recorded")

	var cat := Profiles.catalog()
	check(cat.size() == 25, "All 25 standard Grey Knights datasheets present (got %d)" % cat.size())
	for excluded_legend: String in ["kaldor-draigo", "brother-captain-stern"]:
		check(not Profiles.SOURCE_SHEETS.has(excluded_legend) and not cat.has(excluded_legend), "Legends sheet %s is excluded from GK catalog" % excluded_legend)
		check(not ArmyCapabilities.SPECS.has(excluded_legend), "Legends sheet %s is excluded from SPECS" % excluded_legend)
		check(not LeaderCatalog.ATTACHMENTS.has(Equipment.PREFIX + excluded_legend), "Legends sheet %s is excluded from LeaderCatalog" % excluded_legend)

	var seen_ids: Dictionary = {}
	for slug: String in Profiles.SOURCE_SHEETS:
		var rec: Dictionary = cat.get(slug, {})
		check(not rec.is_empty(), "Profile %s exists" % slug)
		var did := str(rec.get("source_datasheet_id", ""))
		check(did == str(Profiles.SOURCE_SHEETS[slug].id) and not seen_ids.has(did), "Profile %s unique datasheet id %s matches CSV" % [slug, did])
		seen_ids[did] = slug
		check(did not in ["000000373", "000000377"], "Legends ID %s cannot appear" % did)
		check(not rec.get("source_ability_bindings", []).is_empty(), "Profile %s includes ability bindings" % slug)
		check(ArmyCapabilities.SPECS.has(slug), "ArmyCapabilities.SPECS registers %s" % slug)
		check(AbilityCatalog.RULES.has(slug), "AbilityCatalog.RULES registers %s" % slug)
		var def_id := Equipment.PREFIX + slug
		var resolved := ArmyCapabilities.resolve("Grey Knights", def_id)
		check(str(resolved.get("error", "")) == "" and bool(resolved.get("uses_current_reference", false)), "ArmyCapabilities.resolve admits %s: %s" % [slug, str(resolved.get("error", ""))])

	# Torrent weapons use skill=0
	var strike := Profiles.profile("strike-squad")
	var inc_skill: Variant = strike.additional_weapon_profiles.ranged["incinerator"].profiles.standard.skill
	check(inc_skill is int and int(inc_skill) == 0, "Strike Squad Incinerator Torrent uses skill=0")
	var ndk := Profiles.profile("nemesis-dreadknight")
	var hi_skill: Variant = ndk.additional_weapon_profiles.ranged["heavy-incinerator"].profiles.standard.skill
	check(hi_skill is int and int(hi_skill) == 0 and ndk.third_plus_points_by_models == {1: 220} and int(ndk.wargear_costs.get("heavy-psycannon", 0)) == 15, "NDK Torrent skill=0, 205/220 tiered cost, and +15 heavy-psycannon surcharge")
	var redeemer := Profiles.profile("grey-knights-land-raider-redeemer")
	var fsc_skill: Variant = redeemer.ranged[0].profiles.standard.skill
	check(fsc_skill is int and int(fsc_skill) == 0, "Land Raider Redeemer Flamestorm cannon uses skill=0")
	var vendread := Profiles.profile("grey-knights-venerable-dreadnought")
	var hf_skill: Variant = vendread.additional_weapon_profiles.ranged["heavy-flamer"].profiles.standard.skill
	check(hf_skill is int and int(hf_skill) == 0, "Venerable Dreadnought Heavy flamer uses skill=0")

	# Tiered copy costs & transport attributes
	var pal := Profiles.profile("paladin-squad")
	check(pal.points_by_models == {4: 185, 5: 230, 8: 385, 10: 490} and pal.third_plus_points_by_models == {4: 225, 5: 270, 8: 425, 10: 530} and int(pal.wargear_costs.get("psycannon", 0)) == 5, "Paladin Squad tiered pricing & +5 psycannon surcharge match CSV")
	var stormraven := Profiles.profile("stormraven-gunship")
	check(stormraven.points_by_models == {1: 280} and stormraven.second_plus_points_by_models == {1: 300} and int(stormraven.wargear_costs.get("hurricane-bolter", 0)) == 10, "Stormraven Gunship 280 / 2nd+ 300 and +10/hurricane-bolter match CSV")
	var rhino := Profiles.profile("grey-knights-rhino")
	check(rhino.points_by_models == {1: 70} and rhino.fourth_plus_points_by_models == {1: 80} and int(rhino.transport.capacity) == 12 and int(rhino.transport.firing_deck) == 2, "GK Rhino 70 / 4th+ 80, capacity 12, Firing Deck 2")
	var raz := Profiles.profile("grey-knights-razorback")
	check(raz.points_by_models == {1: 75} and raz.fourth_plus_points_by_models == {1: 85} and str(raz.get("source_scope", "")) == "Grey Knights App v1.1", "GK Razorback preserves GK 75/85 pricing and non-Legends scope")

	# Collision disambiguation
	check(ArmyCapabilities.canonical_id("Grey Knights", Equipment.PREFIX + "razorback") == Equipment.RAZORBACK, "canonical_id maps unprefixed GK Razorback alias to prefixed GK profile")
	check(ArmyCapabilities.SPECS["razorback"].faction == "Space Marines" and ArmyCapabilities.SPECS["stormtalon-gunship"].faction == "Space Marines", "Space Marines colliding sheets remain intact")

	# Consolidated ImplementedCatalog
	var ic := ImplementedCatalog.new()
	root.add_child(ic)
	check(ic.select_edition("11e").is_empty(), "11e catalog selects cleanly")
	var gk_units: Array = ic.catalog.units.filter(func(u: Dictionary) -> bool: return str(u.get("faction", "")) == "Grey Knights")
	check(gk_units.size() == 25, "All 25 Grey Knights datasheets appear in consolidated catalog (got %d)" % gk_units.size())
	check(ic.catalog.units.size() >= 430, "Consolidated catalog size reaches at least 430 selectable units (got %d)" % ic.catalog.units.size())
	ic.queue_free()

func _test_gate_of_infinity_and_detachments() -> void:
	check(Capabilities.known("gate-of-infinity") and Capabilities.supported("gate-of-infinity"), "gate-of-infinity registered and supported")
	check(Capabilities.known("brotherhood-strike") and Capabilities.supported("brotherhood-strike"), "brotherhood-strike registered and supported")

	var all_det := DetachmentCatalog.all_for_faction("Grey Knights")
	check(all_det.size() == 9, "DetachmentCatalog exposes all 9 non-Boarding Grey Knights detachments (got %d)" % all_det.size())
	var ids: Array[String] = []
	for det: Dictionary in all_det:
		ids.append(str(det.id))
	check("brotherhood-strike" in ids and "warpbane-task-force" in ids and "hallowed-conclave" in ids and "banishers" in ids, "Expected GK detachments present")
	check("void-purge-force" not in ids and "baneslayer-strike" not in ids, "Boarding Actions GK detachments excluded")

	var bs := DetachmentCatalog.detachment_for("Grey Knights", "brotherhood-strike")
	check(str(bs.source_id) == "000001081" and int(bs.dp) == 2 and bs.force_dispositions == ["purge-the-foe"] and str(bs.get("ability_id", "")) == "000010347" and bool(bs.get("supported", false)), "Brotherhood Strike matches CSV (000001081, 2 DP, purge-the-foe, 000010347 Fury of Titan)")

	check(Rules.ENHANCEMENTS.size() == 30 and Rules.ENHANCEMENTS.values().filter(func(e: Dictionary) -> bool: return str(e.get("detachment", "")) == "brotherhood-strike").size() == 4, "Brotherhood Strike defines 4 Enhancements and the catalog now tracks 30 across 9 detachments")
	check(Roster.enhancement_cost("banishing-wave") == 20 and Roster.enhancement_cost("blinding-aura") == 10 and Roster.enhancement_cost("purity-of-purpose") == 15 and Roster.enhancement_cost("tome-of-forbidden-ways") == 25, "Brotherhood Strike Enhancement costs match CSV")
	check(Rules.enhancement_allowed_for_unit("banishing-wave", Equipment.VENERABLE_DREADNOUGHT, ["GREY KNIGHTS", "VEHICLE", "WALKER", "PSYKER", "CHARACTER"]), "GK Venerable Dreadnought Character is eligible for Enhancements")
	check(not Rules.enhancement_allowed_for_unit("banishing-wave", Equipment.PREFIX + "grand-master-voldus", ["GREY KNIGHTS", "EPIC HERO", "CHARACTER"]), "Epic Hero Voldus cannot take Enhancements")
	check(Rules.STRATAGEMS.size() == 45 and Rules.STRATAGEMS.values().filter(func(s: Dictionary) -> bool: return str(s.get("detachment", "")) == "brotherhood-strike").size() == 6, "Brotherhood Strike defines 6 Stratagems and the catalog now tracks 45 across 9 detachments")

func _attachment_fixture(leader_slug: String, bodyguard_slug: String) -> Dictionary:
	var state := {
		"squads": {
			1: {"owner": 1, "name": leader_slug, "starting_strength": 1, "disabled_abilities": [], "stats": {"toughness": 5, "save_target": 2, "invulnerable_target": 4, "melee_invulnerable_target": 0, "leadership_target": 6, "objective_control": 1}},
			2: {"owner": 1, "name": bodyguard_slug, "starting_strength": 5, "disabled_abilities": [], "stats": {"toughness": 4, "save_target": 2, "invulnerable_target": 0, "melee_invulnerable_target": 0, "leadership_target": 6, "objective_control": 2}},
		},
		"units": {
			100: {"definition_id": Equipment.PREFIX + leader_slug, "owner": 1, "squad": 1, "wounds": 5, "max_wounds": 5, "on_battlefield": true},
			200: {"definition_id": Equipment.PREFIX + bodyguard_slug, "owner": 1, "squad": 2, "wounds": 2, "max_wounds": 2, "on_battlefield": true},
		},
	}
	UnitAbilities.enable(state)
	return state

func _test_16_leader_links_and_no_support() -> void:
	var leader_pairs := 0
	var leader_slugs := ["grand-master-voldus", "grand-master", "brother-captain", "brotherhood-champion", "castellan-crowe", "brotherhood-techmarine", "brotherhood-librarian", "brotherhood-chaplain"]
	for lslug: String in leader_slugs:
		var def := Equipment.PREFIX + lslug
		var targets: Array = LeaderCatalog.ATTACHMENTS.get(def, [])
		leader_pairs += targets.size()
		for tdef: String in targets:
			var tslug := tdef.get_slice(":", 3)
			var st := _attachment_fixture(lslug, tslug)
			check(UnitActions.attachment_allowed(st, 100, 2), "GK Leader %s attaches to %s" % [lslug, tslug])
			check(UnitActions._attachment_role_for_target(st, st.units[100], 2) == "leader", "GK Leader %s receives leader role on %s" % [lslug, tslug])
	check(leader_pairs == 16, "Exactly 16 standard GK Leader links registered in LeaderCatalog (got %d)" % leader_pairs)
	check(not UnitActions.attachment_allowed(_attachment_fixture("castellan-crowe", "brotherhood-terminator-squad"), 100, 2), "Castellan Crowe cannot attach to Brotherhood Terminator Squad")
	for slug: String in Profiles.SOURCE_SHEETS:
		check(not Supports.BODYGUARDS.has(slug), "Standard GK catalog has no Support attachment %s" % slug)

func _test_saved_equipment_all_20_units() -> void:
	check(Equipment.ALL_SUPPORTED.size() == 20, "Exactly 20 option-bearing GK datasheets registered (got %d)" % Equipment.ALL_SUPPORTED.size())
	for fixed_slug: String in ["grand-master-voldus", "brotherhood-champion", "castellan-crowe", "brotherhood-techmarine", "brotherhood-chaplain"]:
		check(not SavedEquipment.supports(Equipment.PREFIX + fixed_slug), "Option-free %s stays fixed" % fixed_slug)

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
			check(bool(u.get("grey_knights_saved_equipment_locked", false)), "prepare locks grey_knights_saved_equipment_locked for %s" % slug)
		else:
			var eq := SavedEquipment.defaults(def_id)
			check(SavedEquipment.valid_saved_loadout(def_id, eq, sz), "Default saved dict valid for %s" % slug)
			var u := {"wounds": 1, "max_wounds": 1, "defense": {}}
			SavedEquipment.prepare(u, def_id, eq, sz, 0)
			check(bool(u.get("grey_knights_saved_equipment_locked", false)), "prepare locks grey_knights_saved_equipment_locked for %s" % slug)

	# 4-model Terminators allow narthecium + banner-psycannon (+5) but reject non-banner heavy
	var term4 := [
		{},
		{Equipment.TERMINATOR_LOADOUT_FIELD: "narthecium"},
		{Equipment.TERMINATOR_LOADOUT_FIELD: "banner-psycannon"},
		{Equipment.TERMINATOR_LOADOUT_FIELD: "storm-bolter"},
	]
	check(Equipment.valid_saved(Equipment.BROTHERHOOD_TERMINATORS, term4, 4) and Equipment.points(Equipment.BROTHERHOOD_TERMINATORS, term4, 4) == 5, "4-model Terminators allow narthecium + banner-psycannon (+5 pts)")
	term4[3][Equipment.TERMINATOR_LOADOUT_FIELD] = "psycannon"
	check(not Equipment.valid_saved(Equipment.BROTHERHOOD_TERMINATORS, term4, 4), "4-model Terminators reject non-banner heavy weapon")

	# 5-model Paladins allow 2 non-banner heavies + banner-psycannon (+15)
	var pal5 := [
		{},
		{Equipment.PALADIN_LOADOUT_FIELD: "psycannon"},
		{Equipment.PALADIN_LOADOUT_FIELD: "psycannon"},
		{Equipment.PALADIN_LOADOUT_FIELD: "banner-psycannon"},
		{Equipment.PALADIN_LOADOUT_FIELD: "narthecium"},
	]
	check(Equipment.valid_saved(Equipment.PALADIN_SQUAD, pal5, 5) and Equipment.points(Equipment.PALADIN_SQUAD, pal5, 5) == 15, "5-model Paladins allow 2 heavies + banner-psycannon (+15 pts)")
	pal5[4][Equipment.PALADIN_LOADOUT_FIELD] = "incinerator"
	check(not Equipment.valid_saved(Equipment.PALADIN_SQUAD, pal5, 5), "5-model Paladins reject 3rd non-banner heavy")

	# Purgation flat cap 4
	var purg10: Array = [{}]
	for i: int in range(1, 10):
		purg10.append({Equipment.PURGATION_LOADOUT_FIELD: "psycannon" if i <= 4 else "standard"})
	check(Equipment.valid_saved(Equipment.PURGATION_SQUAD, purg10, 10) and Equipment.points(Equipment.PURGATION_SQUAD, purg10, 10) == 20, "10-model Purgation accepts 4 Psycannons (+20 pts)")
	purg10[5][Equipment.PURGATION_LOADOUT_FIELD] = "incinerator"
	check(not Equipment.valid_saved(Equipment.PURGATION_SQUAD, purg10, 10), "10-model Purgation rejects 5th heavy weapon")

	# Stormraven +20 for 2 hurricane bolters, GMNDK +30 for heavy-psycannon + sublimator
	var sr_eq := {Equipment.STORMRAVEN_HB_FIELD: true, Equipment.STORMRAVEN_ASSAULT_FIELD: "twin-lascannon", Equipment.STORMRAVEN_TYPHOON_FIELD: "typhoon-missile-launcher"}
	check(Equipment.points(Equipment.STORMRAVEN_GUNSHIP, sr_eq, 1) == 20, "Stormraven +20 pts for 2 Hurricane bolters")
	var gmndk_eq := {Equipment.GMNDK_MELEE_FIELD: "nemesis-greatsword", Equipment.GMNDK_RANGED_FIELD: "heavy-psycannon+sublimator", Equipment.GMNDK_FRAGSTORM_FIELD: true}
	check(Equipment.points(Equipment.GM_DREADKNIGHT, gmndk_eq, 1) == 30, "GMNDK +30 pts for heavy-psycannon + sublimator")

func _test_legality_pricing_and_no_supreme_commander() -> void:
	for slug: String in Profiles.SOURCE_SHEETS:
		check(slug not in ArmyLegality.SUPREME_COMMANDER_SLUGS, "%s is not a Supreme Commander" % slug)

	var digest := Profiles.digest()
	var term5: Dictionary = {}
	for m: int in range(5):
		term5["term-0:model:%d" % m] = Equipment.defaults_for_model(Equipment.BROTHERHOOD_TERMINATORS, 5, m)
	term5["term-0:model:1"] = {Equipment.TERMINATOR_LOADOUT_FIELD: "psycannon"}
	var pal5: Dictionary = {}
	for m: int in range(5):
		pal5["pal-0:model:%d" % m] = Equipment.defaults_for_model(Equipment.PALADIN_SQUAD, 5, m)

	var gmndk_loadout := {Equipment.GMNDK_MELEE_FIELD: "nemesis-daemon-greathammer", Equipment.GMNDK_RANGED_FIELD: "heavy-psycannon+sublimator", Equipment.GMNDK_FRAGSTORM_FIELD: false}
	var strike_eq: Dictionary = {}
	for m: int in range(5):
		strike_eq["str-0:model:%d" % m] = Equipment.defaults_for_model(Equipment.STRIKE_SQUAD, 5, m)

	var draft := Roster.new_list("11e", "Grey Knights", "incursion", 1000)
	draft.name = "Brotherhood Strike Draft"
	draft.catalog_digest = digest
	draft.entries = [
		{"unit_id": Equipment.GM_DREADKNIGHT, "name": "Grand Master In Nemesis Dreadknight", "edition": "11e", "faction": "Grey Knights", "role": "Personagem", "models": 1, "copies": 1, "cost": 210, "copy_instance_ids": ["gmndk-0"], "source_digest": digest, "enhancement_id": "purity-of-purpose", "model_equipment_by_id": {"gmndk-0:model:0": gmndk_loadout}},
		{"unit_id": Equipment.PREFIX + "brotherhood-chaplain", "name": "Brotherhood Chaplain", "edition": "11e", "faction": "Grey Knights", "role": "Personagem", "models": 1, "copies": 1, "cost": 70, "copy_instance_ids": ["chap-0"], "source_digest": digest},
		{"unit_id": Equipment.BROTHERHOOD_TERMINATORS, "name": "Brotherhood Terminator Squad", "edition": "11e", "faction": "Grey Knights", "role": "Linha de batalha", "models": 5, "copies": 1, "cost": 185, "copy_instance_ids": ["term-0"], "source_digest": digest, "model_equipment_by_id": term5},
		{"unit_id": Equipment.PALADIN_SQUAD, "name": "Paladin Squad", "edition": "11e", "faction": "Grey Knights", "role": "Other units", "models": 5, "copies": 1, "cost": 230, "copy_instance_ids": ["pal-0"], "source_digest": digest, "model_equipment_by_id": pal5},
		{"unit_id": Equipment.STRIKE_SQUAD, "name": "Strike Squad", "edition": "11e", "faction": "Grey Knights", "role": "Linha de batalha", "models": 5, "copies": 1, "cost": 125, "copy_instance_ids": ["str-0"], "source_digest": digest, "model_equipment_by_id": strike_eq},
	]
	# GMNDK (210 + 30 + 15 = 255) + Chaplain (70) + Terminators (185 + 5 = 190) + Paladins (230) + Strike (125) = 870 pts
	check(int(Roster.summary(draft).points) == 870, "Roster.summary prices GMNDK+Enh+Surcharges+Squads = 870 (got %d)" % int(Roster.summary(draft).points))
	var legal_draft := ArmyLegality.evaluate_draft(draft, {"detachment_id": "brotherhood-strike"})
	check(bool(legal_draft.get("valid", false)) and int(legal_draft.report.get("total", 0)) == 870, "ArmyLegality validates GK draft at 870 pts: %s" % str(legal_draft.get("errors", [])))

	# Strike Force copy-tier test: 3 Paladins (230+230+270 = 730) + 4 Rhinos (70+70+70+80 = 290) + GM (100)
	var sf := ArmyCapabilities.admit({
		"schema_version": 2,
		"faction": "Grey Knights",
		"category": "strike_force",
		"points_limit": 2000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "grand-master", "models": 1, "copies": 1},
			{"definition_id": Equipment.PALADIN_SQUAD, "models": 5, "copies": 3},
			{"definition_id": Equipment.RHINO, "models": 1, "copies": 4},
		],
	}, 12)
	check(str(sf.get("error", "")) == "" and int(sf.get("total", 0)) == 1120, "3rd+ Paladins (730) + 4th+ Rhinos (290) + GM (100) = 1120 pts (got %d, err=%s)" % [int(sf.get("total", 0)), str(sf.get("error", ""))])

	# Reject Enhancement on Epic Hero
	var bad_enh := ArmyCapabilities.admit({
		"schema_version": 2,
		"faction": "Grey Knights",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [{"definition_id": Equipment.PREFIX + "castellan-crowe", "models": 1, "copies": 1, "enhancement_id": "blinding-aura"}],
	}, 12)
	check(not str(bad_enh.get("error", "")).is_empty(), "Enhancement rejected on Epic Hero Castellan Crowe")

func _test_prepared_training_match_rules_and_attack_plan() -> void:
	var gmndk_loadout := {Equipment.GMNDK_MELEE_FIELD: "nemesis-greatsword", Equipment.GMNDK_RANGED_FIELD: "heavy-psycannon+sublimator", Equipment.GMNDK_FRAGSTORM_FIELD: false}
	var selections := {
		1: {
			"schema_version": 2,
			"faction": "Grey Knights",
			"category": "strike_force",
			"points_limit": 2000,
			"entries": [
				{"definition_id": Equipment.PREFIX + "grand-master-voldus", "models": 1, "copies": 1},
				{"definition_id": Equipment.PREFIX + "castellan-crowe", "models": 1, "copies": 1},
				{"definition_id": Equipment.PREFIX + "brotherhood-librarian", "models": 1, "copies": 1, "enhancement_id": "tome-of-forbidden-ways"},
				{"definition_id": Equipment.PREFIX + "brotherhood-techmarine", "models": 1, "copies": 1, "enhancement_id": "blinding-aura"},
				{"definition_id": Equipment.PREFIX + "brotherhood-chaplain", "models": 1, "copies": 1, "enhancement_id": "purity-of-purpose"},
				{"definition_id": Equipment.GM_DREADKNIGHT, "models": 1, "copies": 1, "saved_model_loadouts": [gmndk_loadout]},
				{"definition_id": Equipment.NEMESIS_DREADKNIGHT, "models": 1, "copies": 1, "saved_model_loadouts": [{Equipment.NDK_MELEE_FIELD: "nemesis-greatsword", Equipment.NDK_RANGED_FIELD: "heavy-psycannon"}]},
				{"definition_id": Equipment.PURIFIER_SQUAD, "models": 5, "copies": 1},
				{"definition_id": Equipment.BROTHERHOOD_TERMINATORS, "models": 5, "copies": 1},
				{"definition_id": Equipment.PURGATION_SQUAD, "models": 5, "copies": 1},
				{"definition_id": Equipment.RHINO, "models": 1, "copies": 1},
			],
		},
		2: {
			"schema_version": 2,
			"faction": "Genestealer Cults",
			"category": "strike_force",
			"points_limit": 2000,
			"entries": [
				{"definition_id": "40kdc:11e:genestealer-cults:primus", "models": 1, "copies": 1},
				{"definition_id": "40kdc:11e:genestealer-cults:neophyte-hybrids", "models": 10, "copies": 1},
				{"definition_id": "40kdc:11e:genestealer-cults:goliath-rockgrinder", "models": 1, "copies": 1},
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
		"grey_knights_detachment": "brotherhood-strike",
		"genestealer_cults_detachment": "host-of-ascension",
	}, selections, true)
	check(str(state.get("error", "")) == "", "PreparedTraining builds Grey Knights vs Genestealer Cults cleanly: %s" % str(state.get("error", "")))
	if not str(state.get("error", "")).is_empty():
		return
	check(Rules.enabled(state) and Rules.detachment_for(state, 1) == "brotherhood-strike", "Brotherhood Strike enabled for player 1")

	var sq_by_slug: Dictionary = {}
	var model_by_slug: Dictionary = {}
	var enemy_neo_sq := -1
	var enemy_neo_model := -1
	var enemy_pri_sq := -1
	var enemy_rg_sq := -1
	for uid: int in state.units:
		var u: Dictionary = state.units[uid]
		var slug := str(u.get("definition_id", "")).get_slice(":", 3)
		if int(u.get("owner", -1)) == 1:
			if Equipment.PREFIX + slug in Equipment.ALL_SUPPORTED:
				check(bool(u.get("grey_knights_saved_equipment_locked", false)), "GK option-bearing %s is equipment-locked" % slug)
			sq_by_slug[slug] = int(u.squad)
			if not model_by_slug.has(slug) or int(uid % 100) < int(model_by_slug[slug] % 100):
				model_by_slug[slug] = uid
		else:
			if slug == "neophyte-hybrids":
				enemy_neo_sq = int(u.squad)
				enemy_neo_model = uid
			elif slug == "primus":
				enemy_pri_sq = int(u.squad)
			elif slug == "goliath-rockgrinder":
				enemy_rg_sq = int(u.squad)

	# 1. Gate of Infinity limit = 3 (Strike Force) + 1 (Tome of Forbidden Ways) = 4; Rhino excluded
	check(Rules.gate_of_infinity_limit(state, 1) == 4, "Strike Force + Tome gives Gate of Infinity limit 4 (got %d)" % Rules.gate_of_infinity_limit(state, 1))
	var eligible_goi := Rules.eligible_gate_of_infinity_squads(state, 1)
	check(sq_by_slug["grey-knights-rhino"] not in eligible_goi, "Rhino without Gate of Infinity is excluded from Gate of Infinity targets")
	var purg_sq := int(sq_by_slug["purgation-squad"])
	var goi_res := Rules.use_gate_of_infinity(state, 1, [purg_sq])
	check(bool(goi_res.get("ok", false)) and Rules.allows_first_turn_ingress(state, purg_sq), "Gate of Infinity places Purgation Squad into Reserves with first-turn ingress")

	# Move all relevant units onto clean lane y = -15.0 (x = -12..-8 for P1, x = 2..8 for P2)
	for uid: int in state.units:
		state.units[uid].on_battlefield = true
		state.units[uid].in_reserves = false
	state.squads[purg_sq].in_reserves = false

	# Position Voldus, Techmarine + Rhino (within 3" / 6"), Terminator, Purifier (+Crowe), GMNDK, NDK, Chaplain, Librarian
	state.units[model_by_slug["grand-master-voldus"]].position = Vector2(-10.0, -15.0)
	state.units[model_by_slug["brotherhood-techmarine"]].position = Vector2(-12.0, -15.0)
	state.units[model_by_slug["grey-knights-rhino"]].position = Vector2(-12.0, -13.0)
	state.units[model_by_slug["nemesis-dreadknight"]].position = Vector2(-8.0, -15.0)
	state.units[model_by_slug["grand-master-in-nemesis-dreadknight"]].position = Vector2(-8.0, -18.0)
	state.units[model_by_slug["purgation-squad"]].position = Vector2(-12.0, -18.0)

	# Place Terminator squad models cleanly inside 6" of Rhino for Truesilver Aegis
	var term_sq := int(sq_by_slug["brotherhood-terminator-squad"])
	var term_models: Array[int] = []
	for uid: int in state.units:
		if int(state.units[uid].squad) == term_sq:
			state.units[uid].position = Vector2(-12.0, -11.0 - float(uid % 100) * 0.5)
			term_models.append(uid)
	term_models.sort()
	state.units[term_models[1]].gk_ancients_banner = true
	check(Morale.objective_control(state, term_models[0]) == 3, "Terminator Ancient's Banner grants +1 OC to squad models (OC 3)")
	var term_fnp: Array = UnitPrevention.rules(state, term_models[0])
	check({"target": 6, "against": "mortal"} in term_fnp, "GK Rhino Truesilver Aegis grants 6+ mortal FNP within 6\"")

	# Techmarine Lone Op within 3" of Rhino (12") & Guardians of the Machine (0 CP Heroic)
	var tm_model := int(model_by_slug["brotherhood-techmarine"])
	check(UnitAbilities.lone_operative_active(state, tm_model) and absf(UnitAbilities.lone_operative_range(state, tm_model) - 12.0) < 0.01, "Techmarine near GK Rhino activates 12\" Lone Operative")

	# Librarian attached to Terminator squad -> Haloed in Soulfire 18" + Sanctic Hood 4+ psychic FNP
	var lib_model := int(model_by_slug["brotherhood-librarian"])
	state.units[lib_model].squad = term_sq
	state.units[lib_model].attachment_role = "leader"
	state.units[lib_model].position = Vector2(-12.0, -11.0)
	state.squads[term_sq].attached = true
	check(absf(UnitAbilities.lone_operative_range(state, term_models[0]) - 18.0) < 0.01, "Librarian Haloed in Soulfire restricts enemy targeting beyond 18\"")
	var lib_fnp: Array = UnitPrevention.rules(state, term_models[0])
	check({"target": 4, "against": "psychic"} in lib_fnp, "Librarian Sanctic Hood grants 4+ FNP vs Psychic")

	# Attach Castellan Crowe to Purifier Squad
	var crowe_model := int(model_by_slug["castellan-crowe"])
	var pur_sq := int(sq_by_slug["purifier-squad"])
	var pur_models: Array[int] = []
	for uid: int in state.units:
		if int(state.units[uid].squad) == pur_sq:
			state.units[uid].position = Vector2(-8.0, -15.0 + float(uid % 100) * 0.5)
			pur_models.append(uid)
	pur_models.sort()
	state.units[crowe_model].squad = pur_sq
	state.units[crowe_model].attachment_role = "leader"
	state.units[crowe_model].position = Vector2(-8.0, -15.0)
	state.squads[pur_sq].attached = true

	# Place enemy units on y = -15.0 within range
	for uid: int in state.units:
		if int(state.units[uid].squad) == enemy_neo_sq:
			state.units[uid].position = Vector2(2.0 + float(uid % 100) * 0.4, -15.0)
		elif int(state.units[uid].squad) == enemy_pri_sq:
			state.units[uid].position = Vector2(4.0, -15.0)
		elif int(state.units[uid].squad) == enemy_rg_sq:
			state.units[uid].position = Vector2(3.0, -18.0)

	# Test Fury of Titan (Deep Strike setup -> Hit 1s & Wound 1s) + Purgation Pattern (+SUSTAINED HITS 1) + Crowe Purifying Flame (+1 A)
	state.phase = "shooting"
	state.active = 1
	Rules.record_deep_strike_setup(state, pur_sq)
	check(Rules.activate_stratagem(state, 1, "purgation-pattern", pur_sq).get("ok", false), "Purgation Pattern stratagem activates after Deep Strike setup")
	var flame_plan := AttackPlan.prepare(state, pur_sq, false, [
		{"model": pur_models[0], "target": enemy_pri_sq, "weapon": "purifying-flame", "profile": "standard", "amount": 1},
		{"model": crowe_model, "target": enemy_neo_sq, "weapon": "purifying-flame", "profile": "standard", "amount": 1},
	], true, -1, false)
	check(str(flame_plan.get("error", "")) == "" and flame_plan.get("batches", []).size() == 2, "Purifying Flame AttackPlan prepares cleanly: %s" % str(flame_plan.get("error", "")))
	if flame_plan.get("batches", []).size() >= 2:
		var batch: Dictionary = flame_plan.batches[0]
		# Purifier Squad Purifying Flame has A=1 + 1 = 2; Crowe's Purifying Flame has A=3 + 1 = 4.
		check(int(batch.count) == 2, "Crowe Champion of the Order of Purifiers increases Purifier Purifying Flame from 1 to 2 attacks (got %d)" % int(batch.count))
		check(int(flame_plan.batches[1].count) == 4, "Crowe Champion of the Order of Purifiers increases Crowe Purifying Flame from 3 to 4 attacks (got %d)" % int(flame_plan.batches[1].count))
		check(str(batch.context.get("hit_reroll", "")) == "ones", "Fury of Titan grants hit rerolls of 1 after Deep Strike (got %s)" % str(batch.context.get("hit_reroll", "")))
		check(str(batch.context.get("wound_reroll", "")) == "ones", "Fury of Titan / Sanctity grants wound rerolls of 1 (got %s)" % str(batch.context.get("wound_reroll", "")))
		check(int(batch.weapon.keywords.get("sustained-hits", 0)) >= 1, "Purgation Pattern grants [SUSTAINED HITS 1]")

	# Test Nemesis Dreadknight: Assault after Advancing + shoot/charge after Fall Back
	var ndk_sq := int(sq_by_slug["nemesis-dreadknight"])
	var ndk_model := int(model_by_slug["nemesis-dreadknight"])
	var w_ndk := UnitAbilities.weapon(state, ndk_model, enemy_rg_sq, state.units[ndk_model].ranged_weapons[0].profiles.standard, false)
	check(bool(w_ndk.get("keywords", {}).get("assault", false)), "Nemesis Dreadknight Indomitable Spirit grants [ASSAULT] to ranged weapons")
	state.squads[ndk_sq].advanced = true
	check(CombatDoctrines.charge_error(state, ndk_sq) == "", "Nemesis Dreadknight eligible to charge after Advance")
	state.squads[ndk_sq].advanced = false
	state.squads[ndk_sq].fell_back = true
	check(CombatDoctrines.shoot_after_fallback(state, ndk_sq) and CombatDoctrines.charge_error(state, ndk_sq) == "", "Nemesis Dreadknight eligible to shoot & charge after Fall Back")
	state.squads[ndk_sq].fell_back = false

	# Test Blinding Aura Overwatch block
	var tech_sq := int(sq_by_slug["brotherhood-techmarine"])
	Rules.record_deep_strike_setup(state, tech_sq)
	state.phase = "movement"
	state.active = 1
	check(tech_sq not in CoreReactions.overwatch_targets(state, enemy_neo_sq), "Blinding Aura blocks enemy Fire Overwatch after Deep Strike")

	# Test Purity of Purpose / Zealous Path Charge Reroll window
	state.phase = "charge"
	# Attach chaplain briefly to term_sq to test Zealous Path
	state.units[model_by_slug["brotherhood-chaplain"]].squad = term_sq
	state.units[model_by_slug["brotherhood-chaplain"]].attachment_role = "leader"
	check(Stratagems.open_roll(state, 1, term_sq, "after_charge_roll", [2, 3]), "Chaplain Zealous Path opens GK Charge re-roll window")
	check(Stratagems.use_error(state, 1, term_sq, "grey-knights-reroll", int(state.revision)) == "", "grey-knights-reroll validated cleanly")

	# Test Purge Righteous Persecution pin (-2" Move & -2 Charge) & Voldus Sanctuary (Stealth + melee -1 Hit)
	check(Rules.mark_righteous_persecution_pinned(state, 1, enemy_neo_sq), "Righteous Persecution pins enemy Infantry squad")
	check(absf(CombatDoctrines.movement_bonus(state, enemy_neo_sq) - (-2.0)) < 0.01 and UnitAbilities.charge_modifier(state, enemy_neo_sq) == -2, "Pinned enemy receives -2\" Move and -2 Charge")
	var vold_sq := int(sq_by_slug["grand-master-voldus"])
	check(Detection.stealth(state, vold_sq) and Rules.defender_hit_modifier(state, vold_sq, true) == -1, "Voldus Sanctuary grants Stealth and melee -1 to Hit")

	# Test Stormraven Armoured Resilience (-1 Damage)
	var sr_dummy := 9999
	state.units[sr_dummy] = {"definition_id": Equipment.STORMRAVEN_GUNSHIP, "owner": 1, "squad": 999, "wounds": 16, "max_wounds": 16}
	check(UnitAbilities.damage(state, sr_dummy, 3, "normal") == 2 and UnitAbilities.damage(state, sr_dummy, 1, "normal") == 1, "Stormraven Armoured Resilience reduces damage by 1 (min 1)")

	# Test GMNDK Surge of Wrath melee vs Vehicle (Hit/Wound/Damage rerolls)
	var gmndk_sq := int(sq_by_slug["grand-master-in-nemesis-dreadknight"])
	var gmndk_model := int(model_by_slug["grand-master-in-nemesis-dreadknight"])
	state.units[gmndk_model].position = Vector2(2.0, -18.0)
	state.phase = "fight"
	var gmndk_plan := AttackPlan.prepare(state, gmndk_sq, true, [{"model": gmndk_model, "target": enemy_rg_sq, "weapon": "nemesis-greatsword", "profile": "strike", "amount": 5}], true, -1, false)
	check(str(gmndk_plan.get("error", "")) == "" and not gmndk_plan.get("batches", []).is_empty(), "GMNDK melee AttackPlan vs Vehicle prepares cleanly: %s" % str(gmndk_plan.get("error", "")))
	if not gmndk_plan.get("batches", []).is_empty():
		var gbatch: Dictionary = gmndk_plan.batches[0]
		check(str(gbatch.context.get("hit_reroll", "")) == "all" and str(gbatch.context.get("wound_reroll", "")) == "all" and bool(gbatch.context.get("free_damage_reroll", false)), "GMNDK Surge of Wrath grants full melee Hit, Wound, and Damage rerolls vs Vehicle")
