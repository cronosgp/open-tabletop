extends SceneTree

const DrukhariProfiles = preload("res://scripts/edition_11/current_reference_drukhari_profiles.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const DrukhariEquipment = preload("res://scripts/edition_11/drukhari_saved_equipment.gd")
const Catalog = preload("res://scripts/implemented_army_catalog.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const ArmyCapabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const Roster = preload("res://scripts/army_roster.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
const DefenderGroups = preload("res://scripts/edition_11/defender_groups.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const Doctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const Detection = preload("res://scripts/edition_11/detection_rules.gd")
const FightQueue = preload("res://scripts/edition_11/fight_queue.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")
const Stratagems = preload("res://scripts/edition_11/stratagems.gd")
const CoreReactions = preload("res://scripts/edition_11/core_reactions.gd")
const UnitPrevention = preload("res://scripts/edition_11/unit_prevention.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const VotannEquipment = preload("res://scripts/edition_11/votann_saved_equipment.gd")

var failures := 0

func check(cond: bool, msg: String) -> void:
	if not cond:
		push_error("FAIL: " + msg)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _roller_seq(values: Array[int]) -> Callable:
	var idx := [0]
	return func() -> int:
		var out: int = int(values[idx[0] % values.size()])
		idx[0] += 1
		return out

func run() -> void:
	_test_profiles_catalog_and_pricing()
	_test_leader_links_and_detachments()
	_test_saved_equipment_schemas()
	_test_power_from_pain_and_datasheets()
	_test_skysplinter_assault()
	_test_army_legality()
	_test_prepared_training_and_attack_plan()
	if failures > 0:
		push_error("%d failure(s) in test_drukhari.gd" % failures)
		quit(1)
		return
	print("test_drukhari: PASS")
	quit(0)

func _scourges_hw_loadout(heavy_ids: Array[String], solarite: String = "shardcarbine") -> Array:
	var arr: Array = [{DrukhariEquipment.SCOURGES_HW_SOLARITE_FIELD: solarite}]
	for i in range(4):
		var w: String = heavy_ids[i] if i < heavy_ids.size() else "splinter-cannon"
		arr.append({DrukhariEquipment.SCOURGES_HW_WEAPON_FIELD: w})
	return arr

func _talos_loadout(count: int, ranged_id: String, arm1: String = "macro-scalpel", arm2: String = "macro-scalpel") -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({
			DrukhariEquipment.TALOS_RANGED_FIELD: ranged_id,
			DrukhariEquipment.TALOS_ARM_1_FIELD: arm1,
			DrukhariEquipment.TALOS_ARM_2_FIELD: arm2,
		})
	return arr

func _default_saved_loadout(def_id: String, models: int) -> Variant:
	if not SavedEquipment.is_model_scoped(def_id):
		return SavedEquipment.defaults(def_id)
	var arr: Array = []
	for i in range(models):
		arr.append(SavedEquipment.defaults_for_model(def_id, models, i))
	return arr

func _test_profiles_catalog_and_pricing() -> void:
	check(DrukhariProfiles.SOURCE_BOOK_ID == "000000031", "Book ID matches 000000031")
	check(DrukhariProfiles.SOURCE_BOOK_VERSION == "1.2", "Book version matches 1.2")
	check(DrukhariProfiles.SNAPSHOT_ID == "20261031T053336Z", "Snapshot matches 20261031T053336Z")
	check(DrukhariProfiles.SLICE_MANIFEST_SHA256 == "38f8abf4e699d3e8be1eb13446b36d1810ce9ab8ce179781e22380cc98878236", "Exact slice manifest SHA-256")
	var cat := DrukhariProfiles.catalog()
	check(cat.size() == 23, "All 23 Drukhari datasheets present (got %d)" % cat.size())
	check(not DrukhariProfiles.digest().is_empty(), "Digest is populated")

	for slug: String in DrukhariProfiles.SOURCE_SHEETS:
		var prof: Dictionary = cat[slug]
		check(not prof.is_empty(), "Profile non-empty: " + slug)
		check(prof.get("unsupported_abilities", []).is_empty(), "No unsupported abilities on " + slug)
		var def_id := "40kdc:11e:drukhari:" + slug
		var resolved := ArmyCapabilities.resolve("Drukhari", def_id)
		check(resolved.get("error", "").is_empty(), "ArmyCapabilities resolves %s (%s)" % [slug, str(resolved.get("error", ""))])

	var source := Catalog.new()
	check(source.select_edition("11e").is_empty(), "11e local catalog loads cleanly")
	check(source.catalog.units.size() >= 358 and source.excluded.size() == 3, "Catalog publishes at least 358 selectable units and 3 excluded (got %d / %d)" % [source.catalog.units.size(), source.excluded.size()])
	var published: Dictionary = {}
	for u: Dictionary in source.catalog.units:
		published[str(u.source_id)] = u
	for slug: String in DrukhariProfiles.SOURCE_SHEETS:
		check(published.has(slug) and not source.excluded.has(slug), "Catalog admits Drukhari datasheet " + slug)
	check(not published.has("urien-rakarth") and not DrukhariProfiles.SOURCE_SHEETS.has("urien-rakarth"), "Uncosted Legends Urien Rakarth stays outside selectable profiles")
	source.free()

	# Tiered copy pricing: Raider/Venom 4th+, Incubi/Mandrakes/Reavers/Hellions/Scourges(HW+SC)/Talos 3rd+
	var raider := DrukhariProfiles.profile("raider")
	check(raider.points_by_models[1] == 75 and raider.fourth_plus_points_by_models[1] == 85, "Raider 1st-3rd=75, 4th+=85")
	check(int(Roster.tiered_cost(75, null, 3, 0, 85, null)) == 225 and int(Roster.tiered_cost(75, null, 4, 0, 85, null)) == 310, "3 Raiders=225, 4 Raiders=310")

	var venom := DrukhariProfiles.profile("venom")
	check(venom.points_by_models[1] == 65 and venom.fourth_plus_points_by_models[1] == 75, "Venom 1st-3rd=65, 4th+=75")
	check(int(Roster.tiered_cost(65, null, 3, 0, 75, null)) == 195 and int(Roster.tiered_cost(65, null, 4, 0, 75, null)) == 270, "3 Venoms=195, 4 Venoms=270")

	var incubi := DrukhariProfiles.profile("incubi")
	check(incubi.points_by_models[5] == 90 and incubi.points_by_models[10] == 180 and incubi.third_plus_points_by_models[5] == 100 and incubi.third_plus_points_by_models[10] == 190, "Incubi 3rd+ tiered costs")
	check(int(Roster.tiered_cost(90, 100, 3, 0)) == 280, "3x5 Incubi = 280")

	var mandrakes := DrukhariProfiles.profile("mandrakes")
	check(mandrakes.points_by_models[5] == 80 and mandrakes.points_by_models[10] == 160 and mandrakes.third_plus_points_by_models[5] == 90 and mandrakes.third_plus_points_by_models[10] == 170, "Mandrakes 3rd+ tiered costs")

	var reavers := DrukhariProfiles.profile("reavers")
	check(reavers.points_by_models[3] == 75 and reavers.points_by_models[6] == 150 and reavers.third_plus_points_by_models[3] == 85 and reavers.third_plus_points_by_models[6] == 160, "Reavers 3rd+ tiered costs")

	var hellions := DrukhariProfiles.profile("hellions")
	check(hellions.points_by_models[5] == 90 and hellions.points_by_models[10] == 180 and hellions.third_plus_points_by_models[5] == 100 and hellions.third_plus_points_by_models[10] == 190, "Hellions 3rd+ tiered costs")

	var scourges_hw := DrukhariProfiles.profile("scourges-with-heavy-weapons")
	check(scourges_hw.points_by_models[5] == 110 and scourges_hw.third_plus_points_by_models[5] == 120, "Scourges Heavy Weapons 3rd+ tiered costs")

	var scourges_sc := DrukhariProfiles.profile("scourges-with-shardcarbines")
	check(scourges_sc.points_by_models[5] == 75 and scourges_sc.third_plus_points_by_models[5] == 85, "Scourges Shardcarbines 3rd+ tiered costs")

	var talos := DrukhariProfiles.profile("talos")
	check(talos.points_by_models[1] == 70 and talos.points_by_models[2] == 140 and talos.third_plus_points_by_models[1] == 80 and talos.third_plus_points_by_models[2] == 150, "Talos 3rd+ tiered costs")
	check(int(Roster.tiered_cost(70, 80, 3, 0)) == 220, "3x1 Talos = 220")

	# Wargear surcharges in ArmyCapabilities.admit
	var sel_scourge := {
		"schema_version": 2, "faction": "Drukhari", "category": "incursion", "points_limit": 1000,
		"entries": [
			{"definition_id": DrukhariEquipment.SCOURGES_HEAVY_WEAPONS, "models": 5, "copies": 1,
				"saved_model_loadouts": [_scourges_hw_loadout(["dark-lance", "dark-lance", "haywire-blaster", "haywire-blaster"])]},
			{"definition_id": DrukhariEquipment.TALOS, "models": 2, "copies": 1,
				"saved_model_loadouts": [_talos_loadout(2, "twin-haywire-blaster")]},
			{"definition_id": DrukhariEquipment.RAVAGER, "models": 1, "copies": 1,
				"saved_model_loadouts": [{DrukhariEquipment.RAVAGER_GUN_1_FIELD: "dark-lance", DrukhariEquipment.RAVAGER_GUN_2_FIELD: "dark-lance", DrukhariEquipment.RAVAGER_GUN_3_FIELD: "dark-lance"}]},
		],
	}
	var admit_surcharges := ArmyCapabilities.admit(sel_scourge)
	check(admit_surcharges.get("error", "").is_empty(), "Surcharge selection admits cleanly (%s)" % str(admit_surcharges.get("error", "")))
	# Scourges: 110 + 4*5 (130), Talos x2: 140 + 2*5 (150), Ravager: 110 + 3*5 (125) => 405
	check(int(admit_surcharges.get("total", -1)) == 405, "Wargear surcharges add to 405 pts (got %s)" % str(admit_surcharges.get("total", -1)))

	var sel_free := {
		"schema_version": 2, "faction": "Drukhari", "category": "incursion", "points_limit": 1000,
		"entries": [
			{"definition_id": DrukhariEquipment.SCOURGES_HEAVY_WEAPONS, "models": 5, "copies": 1,
				"saved_model_loadouts": [_scourges_hw_loadout(["splinter-cannon", "splinter-cannon", "heat-lance", "blaster"])]},
			{"definition_id": DrukhariEquipment.TALOS, "models": 2, "copies": 1,
				"saved_model_loadouts": [_talos_loadout(2, "twin-heat-lance")]},
			{"definition_id": DrukhariEquipment.RAVAGER, "models": 1, "copies": 1,
				"saved_model_loadouts": [{DrukhariEquipment.RAVAGER_GUN_1_FIELD: "dark-lance", DrukhariEquipment.RAVAGER_GUN_2_FIELD: "disintegrator-cannon", DrukhariEquipment.RAVAGER_GUN_3_FIELD: "disintegrator-cannon"}]},
		],
	}
	var admit_free := ArmyCapabilities.admit(sel_free)
	check(admit_free.get("error", "").is_empty() and int(admit_free.get("total", -1)) == 110 + 140 + 115, "Partial/zero surcharge variants total 365 pts (got %s)" % str(admit_free.get("total", -1)))

func _test_leader_links_and_detachments() -> void:
	var expected_links := {
		"archon": ["hand-of-the-archon", "incubi", "kabalite-warriors"],
		"succubus": ["wyches"],
		"lelith-hesperax": ["wyches"],
		"haemonculus": ["wracks"],
		"urien-rakarth": ["wracks"],
		"drazhar": ["incubi"],
		"lady-malys": ["hand-of-the-archon", "incubi", "kabalite-warriors"],
	}
	var link_count := 0
	for leader_slug: String in expected_links:
		var l_id := "40kdc:11e:drukhari:" + leader_slug
		var targets: Array = LeaderCatalog.ATTACHMENTS.get(l_id, [])
		var expected_targets: Array = expected_links[leader_slug]
		check(targets.size() == expected_targets.size(), "Exact target count for %s" % leader_slug)
		for body_slug: String in expected_targets:
			var b_id := "40kdc:11e:drukhari:" + body_slug
			check(b_id in targets, "Leader link %s -> %s present" % [leader_slug, body_slug])
			link_count += 1
	check(link_count == 11, "All 11 Drukhari leader links present (got %d)" % link_count)

	var all_det := DetachmentCatalog.all_for_faction("Drukhari")
	check(all_det.size() == 9, "All 9 Drukhari detachments catalogued (got %d)" % all_det.size())
	var skysplinter := DetachmentCatalog.detachment_for("Drukhari", "")
	check(str(skysplinter.get("id", "")) == "skysplinter-assault" and int(skysplinter.get("dp", 0)) == 2 and "reconnaissance" in skysplinter.get("force_dispositions", []) and bool(skysplinter.get("supported", false)), "Default Drukhari detachment is Skysplinter Assault (2 DP, Reconnaissance, supported)")

func _test_saved_equipment_schemas() -> void:
	var option_free := ["succubus", "lelith-hesperax", "haemonculus", "drazhar", "mandrakes", "lady-malys"]
	for slug: String in option_free:
		var def := "40kdc:11e:drukhari:" + slug
		check(not SavedEquipment.supports(def), "Option-free sheet stays fixed: " + slug)

	var option_bearing := [
		["archon", 1], ["kabalite-warriors", 10], ["wyches", 10], ["incubi", 5],
		["wracks", 5], ["raider", 1], ["venom", 1], ["reavers", 3],
		["hellions", 5], ["razorwing-jetfighter", 1], ["voidraven-bomber", 1],
		["scourges-with-heavy-weapons", 5], ["talos", 2], ["cronos", 2],
		["ravager", 1], ["hand-of-the-archon", 10], ["scourges-with-shardcarbines", 5],
	]
	check(option_bearing.size() == 17, "All 17 Drukhari saved-equipment schemas tested")
	for pair: Array in option_bearing:
		var slug := str(pair[0])
		var def := "40kdc:11e:drukhari:" + slug
		var n := int(pair[1])
		check(SavedEquipment.supports(def), "SavedEquipment supports " + def)
		check(not SavedEquipment.controls(def).is_empty(), "Controls non-empty for " + def)
		var loadout: Variant = _default_saved_loadout(def, n)
		if SavedEquipment.is_model_scoped(def):
			var arr: Array = loadout
			for i in range(n):
				check(SavedEquipment.valid_for_model(def, i, arr[i], n), "Valid model default %s#%d" % [slug, i])
				check(not SavedEquipment.model_label(def, n, i).is_empty(), "Model label non-empty for %s#%d" % [slug, i])
			check(SavedEquipment.valid_saved_loadout(def, arr, n), "Valid saved array loadout for " + slug)
		else:
			var d: Dictionary = loadout
			check(SavedEquipment.valid(def, d, n), "Valid default dict for " + slug)
			check(SavedEquipment.valid_saved_loadout(def, d, n), "Valid saved dict loadout for " + slug)
			check(not SavedEquipment.model_label(def, n, 0).is_empty(), "Model label non-empty for " + slug)
		check(SavedEquipment.points_for_loadout(def, loadout, n) >= 0, "Points lookup safe for " + slug)
		var probe := {"keywords": DrukhariProfiles.profile(slug).keywords.duplicate()}
		var model_eq: Dictionary = loadout[0] if loadout is Array else loadout
		SavedEquipment.prepare(probe, def, model_eq, n, 0)
		check(bool(probe.get("drukhari_saved_equipment_locked", false)), "prepare() locks drukhari_saved_equipment_locked for " + slug)

	# Surcharges check directly via points_for_loadout
	check(SavedEquipment.points_for_loadout(DrukhariEquipment.RAVAGER, {DrukhariEquipment.RAVAGER_GUN_1_FIELD: "dark-lance", DrukhariEquipment.RAVAGER_GUN_2_FIELD: "dark-lance", DrukhariEquipment.RAVAGER_GUN_3_FIELD: "dark-lance"}, 1) == 15, "Ravager 3 Dark lances = +15")
	check(SavedEquipment.points_for_loadout(DrukhariEquipment.SCOURGES_HEAVY_WEAPONS, _scourges_hw_loadout(["dark-lance", "haywire-blaster", "splinter-cannon", "heat-lance"]), 5) == 10, "Scourges 1 DL + 1 Haywire = +10")
	check(SavedEquipment.points_for_loadout(DrukhariEquipment.TALOS, _talos_loadout(2, "twin-haywire-blaster"), 2) == 10, "Talos x2 Twin haywire = +10")

	# Unit caps
	var kab := DrukhariEquipment.KABALITE_WARRIORS
	var kab_ok: Array = [
		{DrukhariEquipment.KABALITE_SYBARITE_MELEE_FIELD: "power-weapon", DrukhariEquipment.KABALITE_SYBARITE_RANGED_FIELD: "blast-pistol", DrukhariEquipment.KABALITE_SYBARITE_GEAR_FIELD: "kabalite-icon"},
		{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "blaster"},
		{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "dark-lance"},
		{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "shredder"},
		{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "splinter-cannon"},
	]
	for _i in range(5):
		kab_ok.append({DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "splinter-rifle"})
	check(SavedEquipment.valid_saved_loadout(kab, kab_ok, 10), "Kabalites valid 4 specials accepted")
	var kab_dup := kab_ok.duplicate(true)
	kab_dup[2][DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD] = "blaster"
	check(not SavedEquipment.valid_saved_loadout(kab, kab_dup, 10), "Duplicate Kabalite Blaster rejected")

	var wy_ok: Array = [{DrukhariEquipment.WYCHES_HEKATRIX_PISTOL_FIELD: "blast-pistol", DrukhariEquipment.WYCHES_HEKATRIX_MELEE_FIELD: "power-weapon"}]
	for i in range(9):
		wy_ok.append({DrukhariEquipment.WYCHES_LOADOUT_FIELD: "gladiatorial-weapons" if i < 3 else "default"})
	check(SavedEquipment.valid_saved_loadout(DrukhariEquipment.WYCHES, wy_ok, 10), "Wyches 3 Gladiatorial weapons accepted")
	wy_ok[4][DrukhariEquipment.WYCHES_LOADOUT_FIELD] = "gladiatorial-weapons"
	check(not SavedEquipment.valid_saved_loadout(DrukhariEquipment.WYCHES, wy_ok, 10), "Wyches 4 Gladiatorial weapons rejected")

	var inc5_bad: Array = [{DrukhariEquipment.INCUBI_KLAIVEX_WEAPON_FIELD: "demiklaives", DrukhariEquipment.INCUBI_SHRINE_TOKENS_FIELD: "2"}, {}, {}, {}, {}]
	check(not SavedEquipment.valid_saved_loadout(DrukhariEquipment.INCUBI, inc5_bad, 5), "2 Incubi Shrine tokens rejected on 5 models")
	var inc10_ok: Array = [{DrukhariEquipment.INCUBI_KLAIVEX_WEAPON_FIELD: "demiklaives", DrukhariEquipment.INCUBI_SHRINE_TOKENS_FIELD: "2"}]
	for _i in range(9):
		inc10_ok.append({})
	check(SavedEquipment.valid_saved_loadout(DrukhariEquipment.INCUBI, inc10_ok, 10), "2 Incubi Shrine tokens accepted on 10 models")

	var wr5_ok: Array = [
		{DrukhariEquipment.WRACKS_ACOTHYST_LOADOUT_FIELD: "hexrifle-power-weapon"},
		{DrukhariEquipment.WRACKS_WARRIOR_LOADOUT_FIELD: "liquifier-gun"},
		{DrukhariEquipment.WRACKS_WARRIOR_LOADOUT_FIELD: "ossefactor"},
		{DrukhariEquipment.WRACKS_WARRIOR_LOADOUT_FIELD: "stinger-pistol"},
		{DrukhariEquipment.WRACKS_WARRIOR_LOADOUT_FIELD: "twin-torturers-tools"},
	]
	check(SavedEquipment.valid_saved_loadout(DrukhariEquipment.WRACKS, wr5_ok, 5), "Wracks 5-model mixed special weapons accepted")
	var wr5_dup := wr5_ok.duplicate(true)
	wr5_dup[1][DrukhariEquipment.WRACKS_WARRIOR_LOADOUT_FIELD] = "hexrifle"
	check(not SavedEquipment.valid_saved_loadout(DrukhariEquipment.WRACKS, wr5_dup, 5), "Wracks 5-model duplicate hexrifle rejected")

	var rv3_ok: Array = [
		{DrukhariEquipment.REAVERS_GUN_FIELD: "heat-lance", DrukhariEquipment.REAVERS_GEAR_FIELD: "none"},
		{DrukhariEquipment.REAVERS_GUN_FIELD: "splinter-rifle", DrukhariEquipment.REAVERS_GEAR_FIELD: "grav-talon"},
		{DrukhariEquipment.REAVERS_GUN_FIELD: "splinter-rifle", DrukhariEquipment.REAVERS_GEAR_FIELD: "none"},
	]
	check(SavedEquipment.valid_saved_loadout(DrukhariEquipment.REAVERS, rv3_ok, 3), "Reavers 3-model valid loadout accepted")
	var rv3_bad := rv3_ok.duplicate(true)
	rv3_bad[1][DrukhariEquipment.REAVERS_GUN_FIELD] = "blaster"
	check(not SavedEquipment.valid_saved_loadout(DrukhariEquipment.REAVERS, rv3_bad, 3), "Reavers 3-model 2nd special gun rejected")

	var hoa_ok: Array = [
		{DrukhariEquipment.HOA_ARCHSYBARITE_MELEE_FIELD: "power-weapon", DrukhariEquipment.HOA_ARCHSYBARITE_RANGED_FIELD: "blast-pistol", DrukhariEquipment.HOA_ARCHSYBARITE_GEAR_FIELD: "phantasm-grenade-launcher"},
		{DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "blaster"},
		{DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "dark-lance"},
		{DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "stinger-pistol"},
		{DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "shardcarbine"},
		{DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "pain-sculptors"},
		{DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "razorflail"},
		{DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "stimm-needler"},
		{DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "splinter-rifle"},
		{DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "splinter-rifle"},
	]
	check(SavedEquipment.valid_saved_loadout(DrukhariEquipment.HAND_OF_THE_ARCHON, hoa_ok, 10), "Hand of the Archon valid full specialists accepted")
	var hoa_bad_pair := hoa_ok.duplicate(true)
	hoa_bad_pair[8][DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD] = "shredder"
	check(not SavedEquipment.valid_saved_loadout(DrukhariEquipment.HAND_OF_THE_ARCHON, hoa_bad_pair, 10), "Hand of the Archon blaster + shredder conflict rejected")
	var hoa_bad_dup := hoa_ok.duplicate(true)
	hoa_bad_dup[8][DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD] = "stimm-needler"
	check(not SavedEquipment.valid_saved_loadout(DrukhariEquipment.HAND_OF_THE_ARCHON, hoa_bad_dup, 10), "Hand of the Archon duplicate stimm-needler rejected")

	var sc_sc_ok: Array = [
		{DrukhariEquipment.SCOURGES_SC_SOLARITE_FIELD: "blast-pistol-power-weapon"},
		{DrukhariEquipment.SCOURGES_SC_WEAPON_FIELD: "blaster"},
		{DrukhariEquipment.SCOURGES_SC_WEAPON_FIELD: "shardcarbine"},
		{DrukhariEquipment.SCOURGES_SC_WEAPON_FIELD: "shardcarbine"},
		{DrukhariEquipment.SCOURGES_SC_WEAPON_FIELD: "shardcarbine"},
	]
	check(SavedEquipment.valid_saved_loadout(DrukhariEquipment.SCOURGES_SHARDCARBINES, sc_sc_ok, 5), "Scourges Shardcarbines valid blaster accepted")
	sc_sc_ok[2][DrukhariEquipment.SCOURGES_SC_WEAPON_FIELD] = "shredder"
	check(not SavedEquipment.valid_saved_loadout(DrukhariEquipment.SCOURGES_SHARDCARBINES, sc_sc_ok, 5), "Scourges Shardcarbines 2nd blaster/shredder rejected")

	# Prepare flags & keywords
	var arch_u := {"keywords": DrukhariProfiles.profile("archon").keywords.duplicate()}
	SavedEquipment.prepare(arch_u, DrukhariEquipment.ARCHON, {DrukhariEquipment.ARCHON_PISTOL_FIELD: "soul-trap", DrukhariEquipment.ARCHON_MELEE_FIELD: "agoniser"}, 1, 0)
	check(bool(arch_u.get("drukhari_archon_soul_trap", false)) and arch_u.ranged_weapons.is_empty() and arch_u.melee_weapons[0].id == "agoniser", "Archon soul trap prepares flag + melee weapon only")

	var syb_u := {"keywords": DrukhariProfiles.profile("kabalite-warriors").keywords.duplicate()}
	SavedEquipment.prepare(syb_u, DrukhariEquipment.KABALITE_WARRIORS, {DrukhariEquipment.KABALITE_SYBARITE_GEAR_FIELD: "kabalite-icon"}, 10, 0)
	check(bool(syb_u.get("drukhari_kabalite_icon", false)), "Kabalite icon sets drukhari_kabalite_icon")

	var syb_pgl := {"keywords": DrukhariProfiles.profile("kabalite-warriors").keywords.duplicate()}
	SavedEquipment.prepare(syb_pgl, DrukhariEquipment.KABALITE_WARRIORS, {DrukhariEquipment.KABALITE_SYBARITE_GEAR_FIELD: "phantasm-grenade-launcher"}, 10, 0)
	check("SMOKE" in syb_pgl.keywords and "GRENADES" in syb_pgl.keywords, "Phantasm grenade launcher grants SMOKE & GRENADES")

	var klv_u := {"keywords": DrukhariProfiles.profile("incubi").keywords.duplicate(), "wounds": 1, "max_wounds": 1}
	SavedEquipment.prepare(klv_u, DrukhariEquipment.INCUBI, {DrukhariEquipment.INCUBI_KLAIVEX_WEAPON_FIELD: "demiklaives", DrukhariEquipment.INCUBI_SHRINE_TOKENS_FIELD: "1"}, 5, 0)
	check(klv_u.max_wounds == 2 and klv_u.drukhari_model_role == "klaivex" and int(klv_u.drukhari_incubi_shrine_tokens) == 1, "Klaivex gets W2, role, and token count")

	var tal_two := {"keywords": DrukhariProfiles.profile("talos").keywords.duplicate()}
	SavedEquipment.prepare(tal_two, DrukhariEquipment.TALOS, {DrukhariEquipment.TALOS_RANGED_FIELD: "twin-splinter-cannon", DrukhariEquipment.TALOS_ARM_1_FIELD: "macro-scalpel", DrukhariEquipment.TALOS_ARM_2_FIELD: "macro-scalpel"}, 1, 0)
	check(bool(tal_two.get("drukhari_talos_two_scalpels", false)), "Talos 2 macro-scalpels sets twin-linked flag")
	var tal_one := {"keywords": DrukhariProfiles.profile("talos").keywords.duplicate()}
	SavedEquipment.prepare(tal_one, DrukhariEquipment.TALOS, {DrukhariEquipment.TALOS_RANGED_FIELD: "twin-splinter-cannon", DrukhariEquipment.TALOS_ARM_1_FIELD: "macro-scalpel", DrukhariEquipment.TALOS_ARM_2_FIELD: "chain-flails"}, 1, 0)
	check(not bool(tal_one.get("drukhari_talos_two_scalpels", false)), "Talos 1 scalpel + flails clears twin-linked flag")

	var cr_none := {"keywords": DrukhariProfiles.profile("cronos").keywords.duplicate()}
	SavedEquipment.prepare(cr_none, DrukhariEquipment.CRONOS, {DrukhariEquipment.CRONOS_VORTEX_FIELD: "none"}, 1, 0)
	var cr_vx := {"keywords": DrukhariProfiles.profile("cronos").keywords.duplicate()}
	SavedEquipment.prepare(cr_vx, DrukhariEquipment.CRONOS, {DrukhariEquipment.CRONOS_VORTEX_FIELD: "spirit-vortex"}, 1, 0)
	check(not bool(cr_none.get("drukhari_spirit_vortex", true)) and bool(cr_vx.get("drukhari_spirit_vortex", false)), "Cronos spirit vortex flag tracks wargear")

	var rv_u := {"keywords": DrukhariProfiles.profile("reavers").keywords.duplicate()}
	SavedEquipment.prepare(rv_u, DrukhariEquipment.REAVERS, {DrukhariEquipment.REAVERS_GUN_FIELD: "splinter-rifle", DrukhariEquipment.REAVERS_GEAR_FIELD: "grav-talon"}, 3, 0)
	var hoa_stimm := {"keywords": DrukhariProfiles.profile("hand-of-the-archon").keywords.duplicate()}
	SavedEquipment.prepare(hoa_stimm, DrukhariEquipment.HAND_OF_THE_ARCHON, {DrukhariEquipment.HOA_AGENT_LOADOUT_FIELD: "stimm-needler"}, 10, 1)
	check(bool(rv_u.get("drukhari_grav_talon", false)) and bool(hoa_stimm.get("drukhari_stimm_needler", false)), "Grav-talon and Stimm-needler flags set on prepare")

func _mock_drukhari_state() -> Dictionary:
	return {
		"turn": 1, "round": 1, "active": 1, "phase": "command", "revision": 1, "pack_hash": "",
		"cp": {1: 4, 2: 4}, "events": [],
		"mission": {"objectives": [
			{"id": 0, "kind": "marker", "name": "Home", "position": Vector2(-10, 0), "radius": 3.0, "controller": 1, "deployment_zone_owner": 1},
			{"id": 1, "kind": "marker", "name": "Center", "position": Vector2(0, 0), "radius": 3.0, "controller": 2, "deployment_zone_owner": -1},
		]},
		"squads": {
			1: {"name": "Archon Kabalites", "owner": 1, "faction": "Drukhari", "attached": true, "starting_strength": 3, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 3, "save_target": 4, "invulnerable_target": 6, "objective_control": 2}},
			2: {"name": "Haemonculus Wracks", "owner": 1, "faction": "Drukhari", "attached": true, "starting_strength": 2, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 4, "save_target": 5, "invulnerable_target": 6, "objective_control": 2}},
			3: {"name": "Raider", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 8, "save_target": 4, "invulnerable_target": 6, "objective_control": 2}},
			4: {"name": "Incubi", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 2, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 3, "save_target": 3, "invulnerable_target": 5, "objective_control": 1}},
			5: {"name": "Cronos", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 7, "save_target": 3, "invulnerable_target": 6, "objective_control": 2}},
			6: {"name": "Succubus Wyches", "owner": 1, "faction": "Drukhari", "attached": true, "starting_strength": 2, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 3, "save_target": 6, "invulnerable_target": 6, "objective_control": 2}},
			7: {"name": "Lelith", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 3, "save_target": 6, "invulnerable_target": 4, "objective_control": 1}},
			8: {"name": "Ravager", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 9, "save_target": 4, "invulnerable_target": 6, "objective_control": 3}},
			9: {"name": "Razorwing", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 8, "save_target": 4, "invulnerable_target": 6, "objective_control": 0}},
			10: {"name": "Scourges HW", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 3, "save_target": 4, "invulnerable_target": 5, "objective_control": 1}},
			11: {"name": "Scourges SC", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 3, "save_target": 4, "invulnerable_target": 5, "objective_control": 1}},
			12: {"name": "Talos", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 7, "save_target": 3, "invulnerable_target": 6, "objective_control": 2}},
			13: {"name": "Reavers", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 4, "save_target": 4, "invulnerable_target": 6, "objective_control": 2}},
			14: {"name": "Hellions", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 4, "save_target": 4, "invulnerable_target": 6, "objective_control": 1}},
			15: {"name": "Lady Malys", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 3, "save_target": 4, "invulnerable_target": 4, "objective_control": 2}},
			16: {"name": "Hand of Archon", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 3, "save_target": 4, "invulnerable_target": 6, "objective_control": 1}},
			17: {"name": "Mandrakes", "owner": 1, "faction": "Drukhari", "attached": false, "starting_strength": 1, "enhancement_id": "", "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 3, "save_target": 7, "invulnerable_target": 5, "objective_control": 1}},
			20: {"name": "Enemy Infantry", "owner": 2, "faction": "Leagues of Votann", "starting_strength": 2, "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 5, "save_target": 4, "invulnerable_target": 0, "objective_control": 2}},
			21: {"name": "Enemy Tank", "owner": 2, "faction": "Leagues of Votann", "starting_strength": 1, "battle_shocked": false, "charged": false, "advanced": false, "fell_back": false, "shot": false, "stats": {"toughness": 12, "save_target": 2, "invulnerable_target": 0, "objective_control": 3}},
		},
		"units": {
			100: {"squad": 1, "owner": 1, "definition_id": "40kdc:11e:drukhari:archon", "keywords": ["DRUKHARI", "INFANTRY", "CHARACTER", "KABAL"], "wounds": 4, "max_wounds": 4, "on_battlefield": true, "position": Vector2(-10, 0), "radius": 0.63, "drukhari_archon_soul_trap": true},
			101: {"squad": 1, "owner": 1, "definition_id": "40kdc:11e:drukhari:kabalite-warriors", "keywords": ["DRUKHARI", "INFANTRY", "KABAL"], "wounds": 1, "max_wounds": 1, "on_battlefield": true, "position": Vector2(-11, 0), "radius": 0.49, "drukhari_kabalite_icon": true},
			102: {"squad": 1, "owner": 1, "definition_id": "40kdc:11e:drukhari:drazhar", "keywords": ["DRUKHARI", "INFANTRY", "CHARACTER", "EPIC HERO"], "wounds": 5, "max_wounds": 5, "on_battlefield": true, "position": Vector2(-10, 1), "radius": 0.79},
			200: {"squad": 2, "owner": 1, "definition_id": "40kdc:11e:drukhari:haemonculus", "keywords": ["DRUKHARI", "INFANTRY", "CHARACTER"], "wounds": 5, "max_wounds": 5, "on_battlefield": true, "position": Vector2(-12, 2), "radius": 0.49},
			201: {"squad": 2, "owner": 1, "definition_id": "40kdc:11e:drukhari:wracks", "keywords": ["DRUKHARI", "INFANTRY", "BATTLELINE"], "wounds": 2, "max_wounds": 2, "on_battlefield": true, "position": Vector2(-13, 2), "radius": 0.49},
			300: {"squad": 3, "owner": 1, "definition_id": "40kdc:11e:drukhari:raider", "keywords": ["DRUKHARI", "VEHICLE", "TRANSPORT", "DEDICATED TRANSPORT", "FLY"], "wounds": 10, "max_wounds": 10, "on_battlefield": true, "position": Vector2(-10, -2), "radius": 1.18},
			400: {"squad": 4, "owner": 1, "definition_id": "40kdc:11e:drukhari:incubi", "keywords": ["DRUKHARI", "INFANTRY"], "wounds": 2, "max_wounds": 2, "on_battlefield": true, "position": Vector2(-6, 0), "radius": 0.56},
			401: {"squad": 4, "owner": 1, "definition_id": "40kdc:11e:drukhari:incubi", "keywords": ["DRUKHARI", "INFANTRY"], "wounds": 1, "max_wounds": 1, "embarked_transport": 300, "on_battlefield": false, "position": Vector2(-10, -2), "radius": 0.56},
			500: {"squad": 5, "owner": 1, "definition_id": "40kdc:11e:drukhari:cronos", "keywords": ["DRUKHARI", "MONSTER", "FLY"], "wounds": 7, "max_wounds": 7, "on_battlefield": true, "position": Vector2(-9, 3), "radius": 1.18, "drukhari_spirit_vortex": false},
			600: {"squad": 6, "owner": 1, "definition_id": "40kdc:11e:drukhari:succubus", "keywords": ["DRUKHARI", "INFANTRY", "CHARACTER"], "wounds": 4, "max_wounds": 4, "on_battlefield": true, "position": Vector2(-8, -3), "radius": 0.49},
			601: {"squad": 6, "owner": 1, "definition_id": "40kdc:11e:drukhari:wyches", "keywords": ["DRUKHARI", "INFANTRY", "BATTLELINE"], "wounds": 1, "max_wounds": 1, "on_battlefield": true, "position": Vector2(-7, -3), "radius": 0.49},
			700: {"squad": 7, "owner": 1, "definition_id": "40kdc:11e:drukhari:lelith-hesperax", "keywords": ["DRUKHARI", "INFANTRY", "CHARACTER", "EPIC HERO"], "wounds": 4, "max_wounds": 4, "on_battlefield": true, "position": Vector2(-6, -4), "radius": 0.63},
			800: {"squad": 8, "owner": 1, "definition_id": "40kdc:11e:drukhari:ravager", "keywords": ["DRUKHARI", "VEHICLE", "FLY"], "wounds": 11, "max_wounds": 11, "on_battlefield": true, "position": Vector2(-15, 0), "radius": 1.18},
			900: {"squad": 9, "owner": 1, "definition_id": "40kdc:11e:drukhari:razorwing-jetfighter", "keywords": ["DRUKHARI", "VEHICLE", "FLY", "AIRCRAFT"], "wounds": 10, "max_wounds": 10, "on_battlefield": true, "position": Vector2(-15, 6), "radius": 2.36},
			1000: {"squad": 10, "owner": 1, "definition_id": "40kdc:11e:drukhari:scourges-with-heavy-weapons", "keywords": ["DRUKHARI", "INFANTRY", "FLY"], "wounds": 1, "max_wounds": 1, "on_battlefield": true, "position": Vector2(-15, -5), "radius": 0.63},
			1100: {"squad": 11, "owner": 1, "definition_id": "40kdc:11e:drukhari:scourges-with-shardcarbines", "keywords": ["DRUKHARI", "INFANTRY", "FLY"], "wounds": 1, "max_wounds": 1, "on_battlefield": true, "position": Vector2(-15, -7), "radius": 0.63},
			1200: {"squad": 12, "owner": 1, "definition_id": "40kdc:11e:drukhari:talos", "keywords": ["DRUKHARI", "MONSTER", "FLY"], "wounds": 7, "max_wounds": 7, "on_battlefield": true, "position": Vector2(-12, -5), "radius": 1.18, "drukhari_talos_two_scalpels": true},
			1300: {"squad": 13, "owner": 1, "definition_id": "40kdc:11e:drukhari:reavers", "keywords": ["DRUKHARI", "MOUNTED", "FLY"], "wounds": 2, "max_wounds": 2, "on_battlefield": true, "position": Vector2(-12, -8), "radius": 0.63, "drukhari_grav_talon": true},
			1400: {"squad": 14, "owner": 1, "definition_id": "40kdc:11e:drukhari:hellions", "keywords": ["DRUKHARI", "MOUNTED", "FLY"], "wounds": 2, "max_wounds": 2, "on_battlefield": true, "position": Vector2(-9, -8), "radius": 0.63},
			1500: {"squad": 15, "owner": 1, "definition_id": "40kdc:11e:drukhari:lady-malys", "keywords": ["DRUKHARI", "INFANTRY", "CHARACTER", "EPIC HERO"], "wounds": 5, "max_wounds": 5, "on_battlefield": true, "position": Vector2(-14, 2), "radius": 0.63},
			1600: {"squad": 16, "owner": 1, "definition_id": "40kdc:11e:drukhari:hand-of-the-archon", "keywords": ["DRUKHARI", "INFANTRY"], "wounds": 1, "max_wounds": 1, "on_battlefield": true, "position": Vector2(-14, -2), "radius": 0.49},
			1700: {"squad": 17, "owner": 1, "definition_id": "40kdc:11e:drukhari:mandrakes", "keywords": ["DRUKHARI", "INFANTRY"], "wounds": 1, "max_wounds": 1, "on_battlefield": true, "position": Vector2(10, 8), "radius": 0.56},
			2000: {"squad": 20, "owner": 2, "definition_id": "40kdc:11e:leagues-of-votann:kahl", "keywords": ["LEAGUES OF VOTANN", "INFANTRY", "CHARACTER"], "wounds": 4, "max_wounds": 4, "on_battlefield": true, "position": Vector2(0, 0), "radius": 0.79},
			2001: {"squad": 20, "owner": 2, "definition_id": "40kdc:11e:leagues-of-votann:hearthkyn-warriors", "keywords": ["LEAGUES OF VOTANN", "INFANTRY"], "wounds": 1, "max_wounds": 1, "on_battlefield": true, "position": Vector2(1, 0), "radius": 0.56},
			2100: {"squad": 21, "owner": 2, "definition_id": "40kdc:11e:leagues-of-votann:hekaton-land-fortress", "keywords": ["LEAGUES OF VOTANN", "VEHICLE"], "wounds": 16, "max_wounds": 16, "on_battlefield": true, "position": Vector2(12, 0), "radius": 1.18},
		},
	}

func _test_power_from_pain_and_datasheets() -> void:
	var st := _mock_drukhari_state()
	DrukhariRules.enable(st, {1: "skysplinter-assault"})
	UnitAbilities.enable(st)
	Stratagems.enable(st, true, true, true, true, true, true, true)
	check(DrukhariRules.pain_tokens(st, 1) == 0, "Drukhari start with 0 Pain tokens")

	# Start Command Phase: +1 base + +1 Haemonculus Pain Adept on 4+
	var cmd1 := DrukhariRules.start_command_phase(st, 1, _roller_seq([4]))
	check(int(cmd1.gained) == 2 and DrukhariRules.pain_tokens(st, 1) == 2, "Command phase +1 plus Pain Adept (4) grants 2 Pain tokens")
	var cmd_dup := DrukhariRules.start_command_phase(st, 1, _roller_seq([6]))
	check(int(cmd_dup.gained) == 0, "Duplicate start_command_phase in same turn grants 0 extra tokens")
	st.turn = 3
	st.drukhari_rules.pain_adept_rolled_turn.clear()
	var cmd_fail := DrukhariRules.start_command_phase(st, 1, _roller_seq([3]))
	check(int(cmd_fail.gained) == 1 and DrukhariRules.pain_tokens(st, 1) == 3, "Pain Adept roll of 3 yields only +1 base token")

	# Enemy destroyed (+1, Talos +2) & Battle-shock failed (+1)
	check(DrukhariRules.record_enemy_destroyed(st, 1, 1, 20) == 1, "Normal unit kill grants 1 Pain token")
	check(DrukhariRules.record_enemy_destroyed(st, 1, 12, 20) == 2, "Talos Torture Device kill grants 2 Pain tokens")
	check(DrukhariRules.record_enemy_battle_shock_failed(st, 20) == 1, "Enemy failed Battle-shock grants 1 Pain token")
	check(DrukhariRules.pain_tokens(st, 1) == 7, "Pool now at 7 Pain tokens")

	# Empower validation & Cronos Pain Engine refund (+1 when lacking Spirit Vortex on 4+)
	st.phase = "shooting"
	check(not DrukhariRules.can_empower(st, 1, 6).is_empty(), "Succubus/Wyches cannot Empower in Shooting phase")
	var emp1 := DrukhariRules.empower(st, 1, 1, {}, _roller_seq([4]))
	check(emp1.get("error", "").is_empty() and int(emp1.pain_engine_refunded) == 1 and DrukhariRules.pain_tokens(st, 1) == 7, "Empowering near Cronos without Spirit Vortex refunds token on 4")
	check(not DrukhariRules.empower(st, 1, 1).get("error", "").is_empty(), "Cannot Empower same squad twice in same phase")
	check(DrukhariRules.hit_reroll(st, 1, 100, 20, false) == "all", "Archon Hatred Eternal grants full Hit reroll when Empowered")
	check(DrukhariRules.wound_reroll(st, 1, 101, 20, false) == "all", "Kabalites Sadistic Raiders grants full Wound reroll vs target on objective")
	check(DrukhariRules.wound_reroll(st, 1, 101, 21, false) == "ones", "Kabalites Sadistic Raiders grants Wound 1s off objective")
	check(Morale.objective_control(st, 101) == 3, "Kabalite Icon adds +1 OC via Morale.objective_control")

	# Shadowfield 2++ broken on non-mortal wound lost; mortals do not break
	check(DrukhariRules.invulnerable_save_override(st, st.units[100], false) == 2, "Archon starts with 2++ Shadowfield")
	check(not DrukhariRules.record_archon_wound_lost(st, 100, true), "Mortal wound does not break Shadowfield")
	check(DrukhariRules.record_archon_wound_lost(st, 100, false), "Regular wound breaks Shadowfield")
	check(DrukhariRules.invulnerable_save_override(st, st.units[100], false) == 0, "Broken Archon Shadowfield returns 0")

	# Scourges HW Empowered shooting, Raider Anti-* shooting, Lady Malys Poisoned Tongue, Hand of Archon exclusion
	check(DrukhariRules.empower(st, 1, 10).get("error", "").is_empty() and DrukhariRules.hit_reroll(st, 10, 1000, 21, false) == "all", "Empowered Scourges HW grant full Hit rerolls")
	check(DrukhariRules.empower(st, 1, 3).get("error", "").is_empty(), "Raider Empowers in Shooting")
	check(DrukhariRules.hit_reroll(st, 3, 300, 20, false, {"anti-infantry": 3}) == "all", "Empowered Raider re-rolls Hit on [ANTI-*] weapons while carrying passengers")
	check(DrukhariRules.hit_reroll(st, 3, 300, 21, false, {}) == "none", "Raider does not re-roll Hit on non-[ANTI-*] weapon")
	check(DrukhariRules.can_reroll_advance(st, 3) and DrukhariRules.can_reroll_charge(st, 3), "Raider with passengers can reroll Advance and Charge")
	check(DrukhariRules.empower(st, 1, 15, {"poisoned_tongue": "lethal-hits"}).get("error", "").is_empty(), "Lady Malys accepts poisoned_tongue choice")
	var malys_prof := {"name": "Splinter", "ap": 0, "strength": 3, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 15, 1500, 20, false, malys_prof)
	check(bool(malys_prof.keywords.get("lethal-hits", false)), "Lady Malys grants lethal-hits when chosen")
	check(DrukhariRules.empower(st, 1, 16).get("error", "").is_empty(), "Hand of the Archon Empowers in Shooting")
	var hoa_rifle := {"name": "Splinter rifle", "ap": 0, "strength": 2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 16, 1600, 20, false, hoa_rifle)
	var hoa_lance := {"name": "Dark lance", "ap": -3, "strength": 12, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 16, 1600, 21, false, hoa_lance)
	check(bool(hoa_rifle.keywords.get("lethal-hits", false)) and bool(hoa_rifle.keywords.get("precision", false)), "Assassins' Poisons adds Lethal Hits & Precision to Splinter rifle")
	check(not hoa_lance.keywords.has("lethal-hits") and not hoa_lance.keywords.has("precision"), "Assassins' Poisons excludes Dark lance")

	# Razorwing, Voidraven, Ravager, Scourges SC shooting rules
	check(DrukhariRules.hit_bonus(st, 9, 900, 20, false) == 1 and DrukhariRules.hit_bonus(st, 9, 900, 5, false) == 0, "Razorwing +1 Hit vs non-FLY only")
	DrukhariRules.mark_nowhere_to_run(st, 1, 20)
	check(DrukhariRules.nowhere_to_run_move_penalty(st, 20) == -2 and DrukhariRules.nowhere_to_run_charge_penalty(st, 20) == -2, "Nowhere to Run applies -2 Move & Charge")
	check(UnitAbilities.charge_modifier(st, 20) == -2 and is_equal_approx(Doctrines.movement_bonus(st, 20), -2.0), "Nowhere to Run flows through Doctrines.movement_bonus and UnitAbilities.charge_modifier")
	DrukhariRules.mark_nowhere_to_hide(st, 20)
	check(DrukhariRules.ignores_cover_for_target(st, 20), "Nowhere to Hide strips cover vs marked target")
	check(DrukhariRules.hit_reroll(st, 8, 800, 21, false) == "all", "Ravager Eradicate the Foe re-rolls Hits vs full-strength target")
	DrukhariRules.mark_agonising_suppression(st, 1, 21)
	check(DrukhariRules.hit_bonus(st, 21, 2100, 8, false) == -1, "Agonising Suppression inflicts -1 Hit")
	st.turn = 4
	st.active = 1
	DrukhariRules.end_command(st)
	check(DrukhariRules.nowhere_to_run_move_penalty(st, 20) == 0 and DrukhariRules.hit_bonus(st, 21, 2100, 8, false) == 0, "Next own Command phase clears Nowhere to Run & Agonising Suppression")

	check(DrukhariRules.mark_murderous_crossfire(st, 1, 20).is_empty() and not DrukhariRules.mark_murderous_crossfire(st, 1, 20).is_empty(), "Murderous Crossfire marks once per turn")
	var mc_prof := {"name": "Splinter", "ap": 0, "strength": 2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 16, 1600, 20, false, mc_prof)
	check(int(mc_prof.ap) == -1, "Murderous Crossfire improves ranged AP by 1 against marked target")

	# Movement & Charge abilities
	st.phase = "movement"
	check(DrukhariRules.swooping_descent_deep_strike_range(st, 11) == 8.0, "Non-Empowered Scourges SC Deep Strike is >8 inches")
	check(DrukhariRules.empower(st, 1, 11).get("error", "").is_empty() and DrukhariRules.swooping_descent_deep_strike_range(st, 11) == 6.0, "Empowered Scourges SC Deep Strike improves to 6 inches")
	check(DrukhariRules.empower(st, 1, 13).get("error", "").is_empty() and DrukhariRules.matchless_swiftness_advance_bonus(st, 13) == 8 and UnitAbilities.advance_modifier(st, 13) == 8, "Empowered Reavers get +8 inch Advance")
	st.phase = "charge"
	st.squads[6].advanced = true
	st.squads[6].fell_back = false
	check(not Doctrines.charge_error(st, 6).is_empty(), "Non-Empowered Wyches cannot Charge after Advance")
	check(DrukhariRules.empower(st, 1, 6).get("error", "").is_empty(), "Succubus/Wyches Empower in Charge")
	check(Doctrines.charge_error(st, 6).is_empty() and DrukhariRules.can_reroll_advance(st, 6) and DrukhariRules.can_reroll_charge(st, 6), "Empowered Succubus + Wyches Charge after Advance and re-roll Advance/Charge")
	check(Stratagems.open_roll(st, 1, 6, "after_charge_roll", [2]), "Stratagems opens drukhari-reroll window for Succubus Charge")
	st.stratagems.pending = {}

	# Fight phase abilities
	st.phase = "fight"
	DrukhariRules.add_pain_tokens(st, 1, 6)
	check(FightQueue.first(st, 7) and DrukhariRules.fights_first(st, 7), "Lelith has Fights First")
	check(DrukhariRules.activate_thrilling_spectacle(st, 700).is_empty() and not DrukhariRules.activate_thrilling_spectacle(st, 700).is_empty(), "Thrilling Spectacle activates once per battle")
	check(int(DefenderGroups.profile(st, 700, true).invulnerable_target) == 3, "Thrilling Spectacle sets 3++ melee invulnerable")
	check(DrukhariRules.melee_attack_bonus(st, 700, {"attacks": 8}) == 4, "Thrilling Spectacle sets Lelith melee attacks to 12")
	check(DrukhariRules.empower(st, 1, 7).get("error", "").is_empty(), "Lelith Empowers in Fight")
	var lel_w := {"name": "Lelith's blades", "attacks": 8, "strength": 3, "ap": -2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 7, 700, 20, true, lel_w)
	check(int(lel_w.attacks) == 12 and int(lel_w.strength) == 4 and int(lel_w.ap) == -3, "Lelith Brides of Death + Thrilling Spectacle yields 12A S4 AP-3")

	check(DefenderGroups.profile(st, 601, true).invulnerable_target == 4 and DefenderGroups.profile(st, 601, false).invulnerable_target == 6, "Wyches 4++ in melee, 6++ at range")
	check(DrukhariRules.hit_reroll(st, 6, 600, 20, true) == "all" and DrukhariRules.wound_reroll(st, 6, 600, 20, true) == "all", "Succubus re-rolls Hit & Wound vs CHARACTER in melee")
	var suc_w := {"name": "Archite glaive", "attacks": 7, "strength": 3, "ap": -2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 6, 600, 20, true, suc_w)
	check(int(suc_w.keywords.get("sustained-hits", 0)) == 1, "Succubus Storm of Blades grants Sustained Hits 1 while leading")

	# Drazhar & Incubi
	check(DrukhariRules.empower(st, 1, 1).get("error", "").is_empty(), "Archon+Drazhar unit Empowers in Fight")
	check(DrukhariRules.attacker_wound_modifier(st, 1, true) == 1 and is_equal_approx(DrukhariRules.drazhar_pile_in_distance(st, 4), 3.0), "Empowered Drazhar gives +1 Wound in melee")
	st.units[102].squad = 4
	st.squads[4].attached = true
	check(is_equal_approx(DrukhariRules.drazhar_pile_in_distance(st, 4), 6.0), "Attached Drazhar grants 6 inch pile-in")
	st.units[102].squad = 1
	st.squads[20].battle_shocked = true
	check(DrukhariRules.empower(st, 1, 4).get("error", "").is_empty() and DrukhariRules.hit_bonus(st, 4, 400, 20, true) == 1, "Incubi Tormentors +1 Hit vs Battle-shocked")
	var inc_w := {"name": "Klaive", "attacks": 3, "strength": 5, "ap": -2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 4, 400, 20, true, inc_w)
	check(bool(inc_w.keywords.get("devastating-wounds", false)), "Incubi Decapitating Strikes grants Devastating Wounds vs INFANTRY")
	var inc_tank := {"name": "Klaive", "attacks": 3, "strength": 5, "ap": -2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 4, 400, 21, true, inc_tank)
	check(not inc_tank.keywords.has("devastating-wounds"), "Incubi Decapitating Strikes excludes non-INFANTRY")

	# Wracks Experimental Enhancements & Hellions & Talos & Reavers Grav-talon & Archon Soul Trap
	check(not DrukhariRules.empower(st, 1, 2, {"experimental_enhancements": "bad"}).get("error", "").is_empty(), "Invalid Experimental Enhancements option rejected")
	check(DrukhariRules.empower(st, 1, 2, {"experimental_enhancements": "four_hazardous"}).get("error", "").is_empty(), "Wracks four_hazardous Empower succeeds")
	var wr_w := {"name": "Twin torturer's tools", "attacks": 2, "strength": 4, "ap": -1, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 2, 201, 20, true, wr_w)
	check(int(wr_w.attacks) == 4 and bool(wr_w.keywords.get("hazardous", false)), "Wracks four_hazardous gives 4 attacks + Hazardous")
	var hae_w := {"name": "Haemonculus tools", "attacks": 5, "strength": 3, "ap": -1, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 2, 200, 20, true, hae_w)
	check(int(hae_w.attacks) == 5 and not hae_w.keywords.has("hazardous"), "Experimental Enhancements excludes attached CHARACTER")

	check(DrukhariRules.empower(st, 1, 14).get("error", "").is_empty(), "Hellions Empower in Fight")
	var hel_w := {"name": "Hellglaive", "attacks": 3, "strength": 4, "ap": -1, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 14, 1400, 20, true, hel_w)
	check(int(hel_w.attacks) == 4 and int(hel_w.strength) == 5, "Hellions Battlefield Butchery grants +1 A & +1 S")
	var tal_w := {"name": "Macro-scalpel", "attacks": 5, "strength": 7, "ap": -2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 12, 1200, 20, true, tal_w)
	check(bool(tal_w.keywords.get("twin-linked", false)), "Talos with 2 macro-scalpels gets [TWIN-LINKED]")
	var rv_w := {"name": "Bladevanes", "attacks": 4, "strength": 4, "ap": -1, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 13, 1300, 20, true, rv_w)
	check(int(rv_w.ap) == -2 and bool(rv_w.keywords.get("lethal-hits", false)), "Reavers Grav-talon sets AP -2 & Lethal Hits")

	var arch_w := {"name": "Huskblade", "attacks": 4, "strength": 3, "ap": -2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 1, 100, 20, true, arch_w)
	check(int(arch_w.attacks) == 5 and int(arch_w.strength) == 4, "Archon Soul Trap starts +1 A / +1 S")
	DrukhariRules.record_archon_melee_kill(st, 100)
	var arch_w2 := {"name": "Huskblade", "attacks": 4, "strength": 3, "ap": -2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 1, 100, 20, true, arch_w2)
	check(int(arch_w2.attacks) == 6 and int(arch_w2.strength) == 5, "Archon Soul Trap escalates to +2 A / +2 S after kill")

	# Detection & Feel No Pain 5+
	check(Detection.infiltrators(st, 17) and Detection.stealth(st, 17), "Mandrakes expose Infiltrators & Stealth")
	check(Detection.stealth(st, 9), "Razorwing exposes Stealth")
	check(UnitPrevention.rules(st, 200).any(func(r: Dictionary) -> bool: return int(r.get("target", 0)) == 5), "Haemonculus has Feel No Pain 5+")
	check(UnitPrevention.rules(st, 1500).any(func(r: Dictionary) -> bool: return int(r.get("target", 0)) == 5), "Lady Malys has Feel No Pain 5+")

func _test_skysplinter_assault() -> void:
	var st := _mock_drukhari_state()
	DrukhariRules.enable(st, {1: "skysplinter-assault"})
	CoreReactions.enable(st)
	DrukhariRules.add_pain_tokens(st, 1, 5)
	check(DrukhariRules.skysplinter_active(st, 1), "Skysplinter Assault active")

	# 1. Rain of Cruelty (Disembark Ignored Cover + Lance)
	DrukhariRules.mark_disembarked(st, 4, 300)
	check(DrukhariRules.rain_of_cruelty_active(st, 4), "Rain of Cruelty active after disembark")
	var rc_r := {"name": "Weapon", "ap": 0, "strength": 4, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 4, 400, 20, false, rc_r)
	var rc_m := {"name": "Klaive", "ap": -2, "strength": 5, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 4, 400, 20, true, rc_m)
	check(bool(rc_r.keywords.get("ignores-cover", false)) and bool(rc_m.keywords.get("lance", false)), "Rain of Cruelty grants ranged [IGNORES COVER] & melee [LANCE]")
	DrukhariRules.end_turn(st)
	check(not DrukhariRules.rain_of_cruelty_active(st, 4), "Rain of Cruelty expires on end_turn")

	# 2. All 4 Enhancements
	# Phantasmal Smoke (squad 1 units at (-10,0), (-11,0), (-10,1); Raider 300 at (-10,-2) => wholly <= 6")
	st.squads[1].enhancement_id = "phantasmal-smoke"
	check(DrukhariRules.unit_has_stealth(st, 1) and DrukhariRules.unit_has_cover(st, 1), "Phantasmal Smoke grants Stealth + Cover within 6 inches of Raider")
	st.units[300].position = Vector2(-30, -30)
	check(not DrukhariRules.unit_has_stealth(st, 1), "Phantasmal Smoke drops when Raider moves beyond 6 inches")
	st.units[300].position = Vector2(-10, -2)

	# Sadistic Fulcrum
	st.squads[1].enhancement_id = "sadistic-fulcrum"
	st.phase = "shooting"
	check(DrukhariRules.empower(st, 1, 1, {"sadistic_fulcrum_transport": 3}).get("error", "").is_empty(), "Empower with Sadistic Fulcrum selects Transport 3")
	check(DrukhariRules.hit_reroll(st, 3, 300, 20, false) == "all", "Sadistic Fulcrum gives selected Transport full Hit rerolls in Shooting")

	# Spiteful Raider
	st.phase = "fight"
	st.squads[1].enhancement_id = "spiteful-raider"
	var pt_before := DrukhariRules.pain_tokens(st, 1)
	check(DrukhariRules.record_enemy_destroyed(st, 1, 1, 20) == 2 and DrukhariRules.pain_tokens(st, 1) == pt_before + 2, "Spiteful Raider grants +1 extra Pain token on objective kill in Fight")

	# Nightmare Shroud (blocks Fire Overwatch when disembarked)
	st.phase = "movement"
	st.turn = 2
	st.active = 1
	st.squads[1].enhancement_id = "nightmare-shroud"
	DrukhariRules.mark_disembarked(st, 1, 300)
	st.units[2000].position = Vector2(-4, 0) # within 24"
	check(DrukhariRules.blocks_fire_overwatch(st, 1) and 1 not in CoreReactions.overwatch_targets(st, 20), "Nightmare Shroud excludes disembarked unit from CoreReactions.overwatch_targets")

	# 3. All 6 Stratagems + Devious Mastermind discount + Battle-shock gating
	st.cp[1] = 10
	st.turn = 3
	st.round = 2
	st.active = 1
	st.phase = "movement"
	DrukhariRules.mark_disembarked(st, 1, 300)
	st.squads[1].cannot_charge_until_turn = 3
	var pounce := DrukhariRules.activate_stratagem(st, 1, 1, "pounce-on-the-prey")
	check(pounce.get("error", "").is_empty() and int(pounce.cost_paid) == 0 and not st.squads[1].has("cannot_charge_until_turn"), "Pounce on the Prey uses Archon Devious Mastermind discount (0 CP) and clears charge restriction")
	# 2nd stratagem this round pays full 1 CP
	st.phase = "shooting"
	DrukhariRules.mark_disembarked(st, 16, 300)
	var skyb := DrukhariRules.activate_stratagem(st, 1, 16, "skyborne-annihilation")
	check(skyb.get("error", "").is_empty() and int(skyb.cost_paid) == 1 and DrukhariRules.skyborne_annihilation_level(st, 16) == 2, "Skyborne Annihilation gives Sustained Hits 2 on Hand of the Archon (1 CP)")
	var sky_prof := {"name": "Splinter", "ap": 0, "strength": 2, "keywords": {}}
	DrukhariRules.apply_weapon_bonuses(st, 16, 1600, 20, false, sky_prof)
	check(int(sky_prof.keywords.get("sustained-hits", 0)) == 2, "Skyborne Annihilation sets sustained-hits = 2 in apply_weapon_bonuses")

	st.phase = "fight"
	# Embark 6 Wracks on Transport 300 so Vicious Blades rolls 6 dice (+1 -> 4+ scores MWs, max 6)
	st.units[401].definition_id = "40kdc:11e:drukhari:wracks"
	var vb := DrukhariRules.activate_stratagem(st, 1, 3, "vicious-blades", 20, _roller_seq([4]))
	check(vb.get("error", "").is_empty() and int(vb.mortal_wounds) == 1, "Vicious Blades Wracks +1 turns roll of 4 into 1 MW")
	var wr_strat := DrukhariRules.activate_stratagem(st, 1, 4, "wraithlike-retreat")
	check(wr_strat.get("error", "").is_empty(), "Wraithlike Retreat activates on Drukhari Infantry in Fight")
	st.squads[6].battle_shocked = true
	check(not DrukhariRules.can_use_stratagem(st, 1, 6, "wraithlike-retreat").is_empty(), "Battle-shocked unit cannot be targeted")

	# Opponent turn stratagems: Swooping Mockery & Night Shield
	st.active = 2
	st.phase = "movement"
	st.units[300].position = Vector2(-3, 0)
	st.units[2000].position = Vector2(0, 0)
	var swm := DrukhariRules.activate_stratagem(st, 1, 3, "swooping-mockery", 20)
	check(swm.get("error", "").is_empty(), "Swooping Mockery activates when enemy within 8 inches in opp Movement")
	st.phase = "shooting"
	var nsh := DrukhariRules.activate_stratagem(st, 1, 3, "night-shield")
	check(nsh.get("error", "").is_empty() and DrukhariRules.invulnerable_save_override(st, st.units[300], false) == 4, "Night Shield grants 4++ invulnerable in opp Shooting")

func _build_valid_drukhari_draft() -> Dictionary:
	var digest := DrukhariProfiles.digest()
	var list := Roster.new_list("11e", "Drukhari", "incursion", 1000)
	list.name = "Skysplinter Incursion"
	list.catalog_digest = digest

	var kab_equip: Dictionary = {}
	for m in range(10):
		kab_equip["kab-0:model:%d" % m] = DrukhariEquipment.defaults_for_model(DrukhariEquipment.KABALITE_WARRIORS, 10, m)
	kab_equip["kab-0:model:0"] = {DrukhariEquipment.KABALITE_SYBARITE_MELEE_FIELD: "power-weapon", DrukhariEquipment.KABALITE_SYBARITE_RANGED_FIELD: "blast-pistol", DrukhariEquipment.KABALITE_SYBARITE_GEAR_FIELD: "kabalite-icon"}
	kab_equip["kab-0:model:1"] = {DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "blaster"}
	kab_equip["kab-0:model:2"] = {DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "dark-lance"}

	var inc_equip: Dictionary = {}
	for m in range(5):
		inc_equip["inc-0:model:%d" % m] = DrukhariEquipment.defaults_for_model(DrukhariEquipment.INCUBI, 5, m)
	inc_equip["inc-0:model:0"] = {DrukhariEquipment.INCUBI_KLAIVEX_WEAPON_FIELD: "demiklaives", DrukhariEquipment.INCUBI_SHRINE_TOKENS_FIELD: "1"}

	var sc_equip: Dictionary = {}
	sc_equip["sc-0:model:0"] = {DrukhariEquipment.SCOURGES_HW_SOLARITE_FIELD: "shardcarbine"}
	for m in range(1, 5):
		sc_equip["sc-0:model:%d" % m] = {DrukhariEquipment.SCOURGES_HW_WEAPON_FIELD: "dark-lance" if m <= 2 else "splinter-cannon"}

	list.entries = [
		{"unit_id": DrukhariEquipment.ARCHON, "name": "Archon", "edition": "11e", "faction": "Drukhari", "role": "Personagem", "models": 1, "copies": 1, "cost": 80, "copy_instance_ids": ["arch-0"], "source_digest": digest, "enhancement_id": "nightmare-shroud", "model_equipment_by_id": {"arch-0:model:0": {DrukhariEquipment.ARCHON_PISTOL_FIELD: "soul-trap", DrukhariEquipment.ARCHON_MELEE_FIELD: "huskblade"}}},
		{"unit_id": DrukhariEquipment.KABALITE_WARRIORS, "name": "Kabalite Warriors", "edition": "11e", "faction": "Drukhari", "role": "Linha de batalha", "models": 10, "copies": 1, "cost": 110, "copy_instance_ids": ["kab-0"], "source_digest": digest, "model_equipment_by_id": kab_equip},
		{"unit_id": DrukhariEquipment.INCUBI, "name": "Incubi", "edition": "11e", "faction": "Drukhari", "role": "Other units", "models": 5, "copies": 1, "cost": 90, "third_plus_cost": 100, "copy_instance_ids": ["inc-0"], "source_digest": digest, "model_equipment_by_id": inc_equip},
		{"unit_id": DrukhariEquipment.RAIDER, "name": "Raider", "edition": "11e", "faction": "Drukhari", "role": "Transporte dedicado", "models": 1, "copies": 1, "cost": 75, "fourth_plus_cost": 85, "copy_instance_ids": ["rai-0"], "source_digest": digest, "model_equipment_by_id": {"rai-0:model:0": DrukhariEquipment.defaults(DrukhariEquipment.RAIDER)}},
		{"unit_id": DrukhariEquipment.RAVAGER, "name": "Ravager", "edition": "11e", "faction": "Drukhari", "role": "Other units", "models": 1, "copies": 1, "cost": 110, "copy_instance_ids": ["rav-0"], "source_digest": digest, "model_equipment_by_id": {"rav-0:model:0": DrukhariEquipment.defaults(DrukhariEquipment.RAVAGER)}},
		{"unit_id": DrukhariEquipment.SCOURGES_HEAVY_WEAPONS, "name": "Scourges with Heavy Weapons", "edition": "11e", "faction": "Drukhari", "role": "Other units", "models": 5, "copies": 1, "cost": 110, "third_plus_cost": 120, "copy_instance_ids": ["sc-0"], "source_digest": digest, "model_equipment_by_id": sc_equip},
	]
	return list

func _test_army_legality() -> void:
	var valid_list := _build_valid_drukhari_draft()
	var sum := Roster.summary(valid_list)
	# (80 + 20) + 110 + 90 + 75 + (110 + 15) + (110 + 10) = 620
	check(sum.points == 620, "Draft Roster.summary counts enhancements + Ravager/Scourge surcharges = 620 (got %d)" % int(sum.points))
	var draft_eval := ArmyLegality.evaluate_draft(valid_list, {"detachment_id": "skysplinter-assault"})
	check(bool(draft_eval.get("valid", false)), "Valid Skysplinter Assault draft passes evaluate_draft (%s)" % str(draft_eval.get("errors", [])))

	# Epic Hero Enhancement rejected
	var bad_epic := {
		"schema_version": 2, "faction": "Drukhari", "category": "incursion", "points_limit": 1000,
		"entries": [
			{"definition_id": "40kdc:11e:drukhari:lelith-hesperax", "models": 1, "copies": 1, "enhancement_id": "nightmare-shroud"},
			{"definition_id": DrukhariEquipment.WYCHES, "models": 10, "copies": 1},
		],
	}
	check(not bool(ArmyLegality.evaluate_selection(bad_epic, {"detachment_id": "skysplinter-assault"}).get("valid", true)), "Epic Hero Lelith Enhancement rejected")

	# Non-Character Enhancement rejected
	var bad_unit := {
		"schema_version": 2, "faction": "Drukhari", "category": "incursion", "points_limit": 1000,
		"entries": [
			{"definition_id": DrukhariEquipment.ARCHON, "models": 1, "copies": 1},
			{"definition_id": "40kdc:11e:drukhari:mandrakes", "models": 5, "copies": 1, "enhancement_id": "spiteful-raider"},
		],
	}
	check(not bool(ArmyLegality.evaluate_selection(bad_unit, {"detachment_id": "skysplinter-assault"}).get("valid", true)), "Non-Character Enhancement rejected")

	# Dedicated Transports exceeding embarkable Infantry units rejected
	var bad_transports := {
		"schema_version": 2, "faction": "Drukhari", "category": "incursion", "points_limit": 1000,
		"entries": [
			{"definition_id": DrukhariEquipment.ARCHON, "models": 1, "copies": 1},
			{"definition_id": DrukhariEquipment.RAIDER, "models": 1, "copies": 2},
		],
	}
	check(not bool(ArmyLegality.evaluate_selection(bad_transports, {"detachment_id": "skysplinter-assault"}).get("valid", true)), "Excess Dedicated Transports without Infantry rejected")

	# Over budget rejected
	var over_budget := {
		"schema_version": 2, "faction": "Drukhari", "category": "incursion", "points_limit": 1000,
		"entries": [
			{"definition_id": DrukhariEquipment.ARCHON, "models": 1, "copies": 1},
			{"definition_id": "40kdc:11e:drukhari:voidraven-bomber", "models": 1, "copies": 3},
			{"definition_id": "40kdc:11e:drukhari:razorwing-jetfighter", "models": 1, "copies": 2},
		],
	}
	check(not bool(ArmyLegality.evaluate_selection(over_budget, {"detachment_id": "skysplinter-assault"}).get("valid", true)), "Over-1000-pt roster rejected")

func _test_prepared_training_and_attack_plan() -> void:
	var selections := {
		1: {
			"schema_version": 2,
			"faction": "Drukhari",
			"category": "incursion",
			"points_limit": 1000,
			"entries": [
				{"definition_id": DrukhariEquipment.ARCHON, "models": 1, "copies": 1, "enhancement_id": "phantasmal-smoke",
					"saved_model_loadouts": [{DrukhariEquipment.ARCHON_PISTOL_FIELD: "soul-trap", DrukhariEquipment.ARCHON_MELEE_FIELD: "huskblade"}]},
				{"definition_id": "40kdc:11e:drukhari:lelith-hesperax", "models": 1, "copies": 1},
				{"definition_id": DrukhariEquipment.KABALITE_WARRIORS, "models": 10, "copies": 1,
					"saved_model_loadouts": [[
						{DrukhariEquipment.KABALITE_SYBARITE_MELEE_FIELD: "power-weapon", DrukhariEquipment.KABALITE_SYBARITE_RANGED_FIELD: "splinter-rifle", DrukhariEquipment.KABALITE_SYBARITE_GEAR_FIELD: "kabalite-icon"},
						{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "blaster"},
						{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "dark-lance"},
						{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "splinter-rifle"},
						{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "splinter-rifle"},
						{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "splinter-rifle"},
						{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "splinter-rifle"},
						{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "splinter-rifle"},
						{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "splinter-rifle"},
						{DrukhariEquipment.KABALITE_WARRIOR_WEAPON_FIELD: "splinter-rifle"},
					]]},
				{"definition_id": DrukhariEquipment.INCUBI, "models": 5, "copies": 1,
					"saved_model_loadouts": [[{DrukhariEquipment.INCUBI_KLAIVEX_WEAPON_FIELD: "demiklaives", DrukhariEquipment.INCUBI_SHRINE_TOKENS_FIELD: "1"}, {}, {}, {}, {}]]},
				{"definition_id": DrukhariEquipment.WRACKS, "models": 5, "copies": 1},
				{"definition_id": DrukhariEquipment.RAIDER, "models": 1, "copies": 1},
				{"definition_id": DrukhariEquipment.RAVAGER, "models": 1, "copies": 1},
				{"definition_id": DrukhariEquipment.SCOURGES_HEAVY_WEAPONS, "models": 5, "copies": 1,
					"saved_model_loadouts": [_scourges_hw_loadout(["dark-lance", "dark-lance", "splinter-cannon", "splinter-cannon"])]},
			],
		},
		2: {
			"schema_version": 2,
			"faction": "Leagues of Votann",
			"category": "incursion",
			"points_limit": 1000,
			"entries": [
				{"definition_id": VotannEquipment.KAHL, "models": 1, "copies": 1},
				{"definition_id": VotannEquipment.HEARTHKYN_WARRIORS, "models": 10, "copies": 1},
			],
		},
	}
	var st: Dictionary = PreparedTraining.initial_state({
		"manual_allocation": false,
		"varied_equipment": false,
		"core_stratagems": true,
		"movement_rerolls": true,
		"attack_rerolls": true,
		"unit_abilities": true,
		"drukhari_detachment": "skysplinter-assault",
		"votann_detachment": "needgaard-oathband",
	}, selections, true)
	check(st.get("error", "").is_empty(), "PreparedTraining created Drukhari vs Leagues of Votann match (err: %s)" % str(st.get("error", "")))
	if not st.get("error", "").is_empty():
		return

	check(DrukhariRules.is_drukhari_player(st, 1) and DrukhariRules.skysplinter_active(st, 1), "Player 1 initialized with Drukhari + Skysplinter Assault")
	check(VotannRules.is_votann_player(st, 2), "Player 2 initialized as Leagues of Votann")
	check(int(st.training_points[1]) == 750, "Drukhari training points total 750 (got %d)" % int(st.training_points[1]))

	var archon_sq := -1
	var archon_m := -1
	var lelith_sq := -1
	var lelith_m := -1
	var kab_sq := -1
	var kab_syb := -1
	var inc_sq := -1
	var inc_klv := -1
	var wr_sq := -1
	var raider_sq := -1
	var rav_sq := -1
	var rav_m := -1
	var hw_sq := -1
	var hw_lance_m := -1
	var hw_sq_models: Array[int] = []
	var wr_sq_models: Array[int] = []
	var war_sq := -1
	var war_m := -1
	for m: int in st.units:
		var u: Dictionary = st.units[m]
		var slug := str(u.definition_id).get_slice(":", 3)
		if int(u.owner) == 1:
			check(bool(u.get("drukhari_saved_equipment_locked", false)) or slug == "lelith-hesperax", "Saved equipment locked where supported: " + slug)
		if slug == "archon":
			archon_sq = int(u.squad)
			archon_m = m
		elif slug == "lelith-hesperax":
			lelith_sq = int(u.squad)
			lelith_m = m
		elif slug == "kabalite-warriors":
			kab_sq = int(u.squad)
			if bool(u.get("drukhari_kabalite_icon", false)):
				kab_syb = m
		elif slug == "incubi":
			inc_sq = int(u.squad)
			if str(u.get("drukhari_model_role", "")) == "klaivex":
				inc_klv = m
		elif slug == "wracks":
			wr_sq = int(u.squad)
			wr_sq_models.append(m)
		elif slug == "raider":
			raider_sq = int(u.squad)
		elif slug == "ravager":
			rav_sq = int(u.squad)
			rav_m = m
		elif slug == "scourges-with-heavy-weapons":
			hw_sq = int(u.squad)
			hw_sq_models.append(m)
		elif slug == "hearthkyn-warriors":
			war_sq = int(u.squad)
			if war_m < 0:
				war_m = m
	hw_sq_models.sort()
	wr_sq_models.sort()
	if hw_sq_models.size() > 1:
		hw_lance_m = hw_sq_models[1]

	check(inc_klv >= 0 and int(st.units[inc_klv].max_wounds) == 2, "Prepared Incubi Klaivex has 2 wounds")
	check(kab_syb >= 0 and Morale.objective_control(st, kab_syb) == 3, "Prepared Kabalite Sybarite with Icon has OC 3")

	# Position squads unengaged for shooting along open south/east lanes (Central ruin Rect2(-3,-2,6,4) has walls on y=-2 & x=-3)
	var inc_sq_models: Array[int] = []
	var war_sq_models: Array[int] = []
	for m: int in st.units:
		var u: Dictionary = st.units[m]
		u.on_battlefield = true
		var sq := int(u.squad)
		if sq == inc_sq: inc_sq_models.append(m)
		elif sq == war_sq: war_sq_models.append(m)
	inc_sq_models.sort()
	war_sq_models.sort()

	var x_pos := -16.0
	for m: int in st.units:
		var u: Dictionary = st.units[m]
		var sq := int(u.squad)
		if sq == archon_sq:
			u.position = Vector2(2.0, 10.0)
		elif sq == raider_sq:
			u.position = Vector2(2.0, 12.0) # wholly within 6" of Archon -> Phantasmal Smoke active!
		elif sq == rav_sq:
			u.position = Vector2(5.0, 14.0)
		elif sq == hw_sq:
			u.position = Vector2(-1.0 + float(hw_sq_models.find(m)) * 1.3, 14.0)
		elif sq == kab_sq:
			u.position = Vector2(-2.0, 10.0)
		elif sq == war_sq:
			var w_idx := war_sq_models.find(m)
			u.position = Vector2(0.0 + float(w_idx % 5) * 0.6, 0.0 + float(int(w_idx / 5)) * 0.8) # inside Central ruin -> cover!
		elif int(u.owner) == 2:
			u.position = Vector2(14.0, 14.0)
		else:
			u.position = Vector2(x_pos, -18.0)
			x_pos += 1.5

	# 1. Shooting: Ravager full-strength Hit reroll + Empowered Scourges HW + Rain of Cruelty Ignores Cover vs target in Central ruin
	DrukhariRules.add_pain_tokens(st, 1, 5)
	st.active = 1
	st.phase = "shooting"
	check(DrukhariRules.empower(st, 1, hw_sq).get("error", "").is_empty(), "Scourges HW empower succeeds")

	var kab_cover_plan := AttackPlan.prepare(st, kab_sq, false, [{"model": kab_syb, "weapon": "splinter-rifle", "profile": "standard", "target": war_sq, "amount": 1}], false, -1, false)
	check(kab_cover_plan.get("error", "").is_empty() and bool(kab_cover_plan.batches[0].context.get("benefit_of_cover", false)), "Target inside Central ruin receives Benefit of Cover before disembark (%s)" % str(kab_cover_plan.get("error", "")))

	st.squads[kab_sq].disembarked_turn = int(st.turn)
	var rav_plan := AttackPlan.prepare(st, rav_sq, false, [{"model": rav_m, "weapon": "dark-lance", "profile": "standard", "target": war_sq, "amount": 1}], false, -1, false)
	check(rav_plan.get("error", "").is_empty() and rav_plan.batches[0].context.get("hit_reroll", "none") == "all", "AttackPlan Ravager gets full Hit reroll vs full-strength target (%s)" % str(rav_plan.get("error", "")))

	var sc_plan := AttackPlan.prepare(st, hw_sq, false, [{"model": hw_lance_m, "weapon": "dark-lance", "profile": "standard", "target": war_sq, "amount": 1}], false, -1, false)
	check(sc_plan.get("error", "").is_empty() and sc_plan.batches[0].context.get("hit_reroll", "none") == "all", "AttackPlan Empowered Scourges HW gets full Hit reroll (%s)" % str(sc_plan.get("error", "")))

	var kab_plan := AttackPlan.prepare(st, kab_sq, false, [{"model": kab_syb, "weapon": "splinter-rifle", "profile": "standard", "target": war_sq, "amount": 1}], false, -1, false)
	check(kab_plan.get("error", "").is_empty() and not bool(kab_plan.batches[0].context.get("benefit_of_cover", true)), "AttackPlan disembarked Kabalites strip Benefit of Cover via Rain of Cruelty (%s)" % str(kab_plan.get("error", "")))

	# 2. Enemy shooting Archon w/ Phantasmal Smoke near Raider -> -1 Hit & Benefit of Cover
	st.active = 2
	st.phase = "shooting"
	var smoke_plan := AttackPlan.prepare(st, war_sq, false, [{"model": war_m, "target": archon_sq, "amount": 1}], false, -1, false)
	check(smoke_plan.get("error", "").is_empty(), "Enemy shooting Phantasmal Smoke unit prepares cleanly (%s)" % str(smoke_plan.get("error", "")))
	if smoke_plan.get("error", "").is_empty():
		check(int(smoke_plan.batches[0].context.get("hit_modifier", 0)) == -1 and bool(smoke_plan.batches[0].context.get("benefit_of_cover", false)), "Phantasmal Smoke applies -1 Hit & Benefit of Cover in AttackPlan")

	# Move melee units & target onto open ground (y = -15) for engagement & Fight phase checks
	for i in range(war_sq_models.size()):
		st.units[war_sq_models[i]].position = Vector2(-4.0 + float(i % 5) * 1.5, -15.0 + float(int(i / 5)) * 1.5)
	st.units[lelith_m].position = Vector2(-4.0, -16.5) # within 1" of war_sq_models[0]
	for i in range(inc_sq_models.size()):
		st.units[inc_sq_models[i]].position = Vector2(-4.0 + float(i) * 1.5, -13.6) # each within 1" of war_sq_models[5..9]
	for i in range(wr_sq_models.size()):
		st.units[wr_sq_models[i]].position = Vector2(-4.0 + float(i) * 1.5, -16.4) # each within 1" of war_sq_models[0..4]

	# 3. Fight phase: Lelith Thrilling Spectacle (12A), Disembarked Empowered Incubi ([DEVASTATING WOUNDS] + Lance +1 Wound), Wracks 4 attacks Hazardous
	st.active = 1
	st.phase = "fight"
	st.squads[inc_sq].disembarked_turn = int(st.turn)
	st.squads[inc_sq].charged = true
	check(DrukhariRules.activate_thrilling_spectacle(st, lelith_m).is_empty(), "Lelith activates Thrilling Spectacle")
	var lel_entries := AttackPlan.single_target(st, lelith_sq, war_sq, true)
	check(lel_entries.size() == 1 and int(lel_entries[0].amount) == 12, "AttackPlan.single_target allocates 12 attacks for Lelith Thrilling Spectacle (got %s)" % str(lel_entries))
	var lel_plan := AttackPlan.prepare(st, lelith_sq, true, lel_entries, false, -1, false)
	check(lel_plan.get("error", "").is_empty() and int(lel_plan.batches[0].weapon.attacks) == 12, "AttackPlan Lelith prepares 12 melee attacks (err: %s)" % str(lel_plan.get("error", "")))

	check(DrukhariRules.empower(st, 1, inc_sq).get("error", "").is_empty(), "Incubi Empower in Fight")
	var inc_entries := AttackPlan.single_target(st, inc_sq, war_sq, true)
	var inc_plan := AttackPlan.prepare(st, inc_sq, true, inc_entries, false, -1, false)
	check(inc_plan.get("error", "").is_empty(), "Incubi melee AttackPlan prepares cleanly (%s)" % str(inc_plan.get("error", "")))
	if inc_plan.get("error", "").is_empty():
		check(int(inc_plan.batches[0].context.get("wound_modifier", 0)) == 1, "Disembarked charged Incubi gain +1 Wound via Rain of Cruelty [LANCE]")
		check(bool(inc_plan.batches[0].weapon.keywords.get("devastating-wounds", false)), "Empowered Incubi gain [DEVASTATING WOUNDS] vs Votann INFANTRY")

	check(DrukhariRules.empower(st, 1, wr_sq, {"experimental_enhancements": "four_hazardous"}).get("error", "").is_empty(), "Wracks Empower with four_hazardous")
	var wr_entries := AttackPlan.single_target(st, wr_sq, war_sq, true)
	check(wr_entries.size() == 5 and int(wr_entries[0].amount) == 4, "Wracks single_target allocates 4 attacks per model")
	var wr_plan := AttackPlan.prepare(st, wr_sq, true, wr_entries, false, -1, false)
	check(wr_plan.get("error", "").is_empty(), "Wracks AttackPlan prepares cleanly (%s)" % str(wr_plan.get("error", "")))
	if wr_plan.get("error", "").is_empty():
		check(int(wr_plan.batches[0].weapon.attacks) == 20 and int(wr_plan.get("hazardous_count", 0)) == 5, "Wracks four_hazardous yields 20 total attacks & 5 hazardous slots")
