extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_adeptus_custodes_profiles.gd")
const Rules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const Equipment = preload("res://scripts/edition_11/adeptus_custodes_saved_equipment.gd")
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
const DefenderGroups = preload("res://scripts/edition_11/defender_groups.gd")
const Stratagems = preload("res://scripts/edition_11/stratagems.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")
const Detection = preload("res://scripts/edition_11/detection_rules.gd")
const Actions = preload("res://scripts/edition_11/actions.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	_test_catalog_provenance_profiles_and_legends_exclusion()
	_test_faction_abilities_and_detachments()
	_test_14_leader_and_3_support_links()
	_test_saved_equipment_all_18_units()
	_test_legality_pricing_and_trajann_supreme_commander()
	_test_prepared_training_match_rules_and_attack_plan()
	print("Adeptus Custodes checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _test_catalog_provenance_profiles_and_legends_exclusion() -> void:
	check(Profiles.SOURCE_BOOK_ID == "000000024" and Profiles.SOURCE_BOOK_TYPE == "App" and Profiles.SOURCE_BOOK_VERSION == "", "Provenance records Adeptus Custodes book 000000024 App (empty version in Source.csv)")
	check(Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records snapshot 20261031T053336Z")
	check(Profiles.SLICE_MANIFEST_SHA256 == "de602ea3e5d8ffb30a16bbd2181cd91508d37587695312ed5538d5d55b2a432a", "Provenance records exact AC slice manifest SHA-256")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Wahapedia AC slice CSV SHA-256 hashes recorded")

	var cat := Profiles.catalog()
	check(cat.size() == 27, "All 27 standard Adeptus Custodes datasheets present (got %d)" % cat.size())
	var excluded_legends := [
		["aleya", "000002088"],
		["valerian", "000002519"],
		["custodian-guard-sodality-with-adrasite-spears", "000004250"],
		["sagittarum-custodians-sodality", "000004260"],
		["custodian-guard-sodality-with-pyrithite-spears", "000004263"],
	]
	for pair: Array in excluded_legends:
		var ex_slug := str(pair[0])
		check(not Profiles.SOURCE_SHEETS.has(ex_slug) and not cat.has(ex_slug), "Excluded sheet %s is absent from AC catalog" % ex_slug)
		check(not ArmyCapabilities.SPECS.has(ex_slug), "Excluded sheet %s is absent from SPECS" % ex_slug)
		check(not AbilityCatalog.RULES.has(ex_slug), "Excluded sheet %s is absent from AbilityCatalog.RULES" % ex_slug)
		check(not LeaderCatalog.ATTACHMENTS.has(Equipment.PREFIX + ex_slug), "Excluded sheet %s is absent from LeaderCatalog" % ex_slug)

	var seen_ids: Dictionary = {}
	for slug: String in Profiles.SOURCE_SHEETS:
		var rec: Dictionary = cat.get(slug, {})
		check(not rec.is_empty(), "Profile %s exists" % slug)
		var did := str(rec.get("source_datasheet_id", ""))
		check(did == str(Profiles.SOURCE_SHEETS[slug].id) and not seen_ids.has(did), "Profile %s unique datasheet id %s matches CSV" % [slug, did])
		seen_ids[did] = slug
		check(did not in ["000002088", "000002519", "000004250", "000004260", "000004263"], "Excluded Legends ID %s cannot appear" % did)
		check(not rec.get("source_ability_bindings", []).is_empty(), "Profile %s includes ability bindings" % slug)
		check(ArmyCapabilities.SPECS.has(slug), "ArmyCapabilities.SPECS registers %s" % slug)
		check(AbilityCatalog.RULES.has(slug), "AbilityCatalog.RULES registers %s" % slug)
		var def_id := Equipment.PREFIX + slug
		var resolved := ArmyCapabilities.resolve("Adeptus Custodes", def_id)
		check(str(resolved.get("error", "")) == "" and bool(resolved.get("uses_current_reference", false)), "ArmyCapabilities.resolve admits %s: %s" % [slug, str(resolved.get("error", ""))])

	# Torrent weapons use skill=0
	var achillus := Profiles.profile("contemptor-achillus-dreadnought")
	var inf_skill: Variant = achillus.additional_weapon_profiles.ranged["twin-infernus-incinerator"].profiles.standard.skill
	check(inf_skill is int and int(inf_skill) == 0, "Achillus Twin Infernus Incinerator Torrent uses skill=0")
	var galatus := Profiles.profile("contemptor-galatus-dreadnought")
	var gal_skill: Variant = galatus.ranged[0].profiles.standard.skill
	check(gal_skill is int and int(gal_skill) == 0, "Galatus Warblade Torrent uses skill=0")
	var witch := Profiles.profile("witchseeker-squad")
	var witch_skill: Variant = witch.ranged[0].profiles.standard.skill
	check(witch_skill is int and int(witch_skill) == 0, "Witchseeker Flamer Torrent uses skill=0")
	var kc := Profiles.profile("knight-centura")
	var kcf_skill: Variant = kc.additional_weapon_profiles.ranged["master-crafted-flamer"].profiles.standard.skill
	check(kcf_skill is int and int(kcf_skill) == 0, "Knight-Centura Master-crafted Flamer Torrent uses skill=0")
	var aq_t := Profiles.profile("aquilon-terminators-with-solarite-power-talons")
	var aq_skill: Variant = aq_t.additional_weapon_profiles.ranged["infernus-firepike"].profiles.standard.skill
	check(aq_skill is int and int(aq_skill) == 0, "Aquilon Infernus Firepike Torrent uses skill=0")
	var cal := Profiles.profile("caladius-grav-tank")
	var cal_skill: Variant = cal.additional_weapon_profiles.ranged["twin-neutronium-cascade-projectors"].profiles.standard.skill
	check(cal_skill is int and int(cal_skill) == 0, "Caladius Twin Neutronium Cascade Projectors Torrent uses skill=0")

	# Tiered copy costs, wargear cost & transports
	var sc := Profiles.profile("shield-captain")
	check(sc.points_by_models == {1: 180} and sc.second_plus_points_by_models == {1: 200} and int(sc.wargear_costs.get("praesidium-shield", 0)) == 25, "Shield-Captain 180 / 2nd+ 200 and +25 Praesidium Shield surcharge match CSV")
	var wardens := Profiles.profile("custodian-wardens")
	check(wardens.points_by_models == {2: 200, 3: 295} and wardens.second_plus_points_by_models == {2: 230, 3: 325}, "Custodian Wardens 200/295 and 2nd+ 230/325 match CSV")
	var guard := Profiles.profile("custodian-guard-sodality")
	check(guard.points_by_models == {3: 240} and guard.fourth_plus_points_by_models == {3: 270}, "Custodian Guard Sodality 240 and 4th+ 270 match CSV")
	var coronus := Profiles.profile("coronus-grav-carrier")
	check(coronus.points_by_models == {1: 225} and coronus.third_plus_points_by_models == {1: 245} and int(coronus.transport.capacity) == 8 and "JUMP PACK" in coronus.transport.forbidden, "Coronus 225 / 3rd+ 245, capacity 8, cannot transport Jump Pack")
	var rhino := Profiles.profile("anathema-psykana-rhino")
	check(rhino.points_by_models == {1: 70} and rhino.fourth_plus_points_by_models == {1: 80} and int(rhino.transport.capacity) == 12 and int(rhino.transport.firing_deck) == 2, "Anathema Psykana Rhino 70 / 4th+ 80, capacity 12, Firing Deck 2")

	# Consolidated ImplementedCatalog
	var ic := ImplementedCatalog.new()
	root.add_child(ic)
	check(ic.select_edition("11e").is_empty(), "11e catalog selects cleanly")
	var ac_units: Array = ic.catalog.units.filter(func(u: Dictionary) -> bool: return str(u.get("faction", "")) == "Adeptus Custodes")
	check(ac_units.size() == 27, "All 27 Adeptus Custodes datasheets appear in consolidated catalog (got %d)" % ac_units.size())
	check(ic.catalog.units.size() >= 457, "Consolidated catalog size reaches at least 457 selectable units (got %d)" % ic.catalog.units.size())
	ic.queue_free()

func _test_faction_abilities_and_detachments() -> void:
	for cap: String in ["martial-katah", "aegis-of-the-emperor", "daughters-of-the-abyss", "aquila-commander", "lions-of-the-emperor"]:
		check(Capabilities.known(cap) and Capabilities.supported(cap), "Capability %s registered and supported" % cap)

	var all_det := DetachmentCatalog.all_for_faction("Adeptus Custodes")
	check(all_det.size() == 13, "DetachmentCatalog exposes all 13 non-Boarding Adeptus Custodes detachments (got %d)" % all_det.size())
	var ids: Array[String] = []
	for det: Dictionary in all_det:
		ids.append(str(det.id))
	for expected: String in ["lions-of-the-emperor", "null-maiden-vigil", "auric-champions", "might-of-the-moritoi", "guardians-of-the-throne", "shadowkeepers", "honoured-companions", "solar-watch", "emperors-chosen", "emissaries-imperatus", "aquilan-shield", "grav-assault-force", "dread-host"]:
		check(expected in ids, "Expected AC detachment %s present" % expected)
	check("voyagers-in-darkness" not in ids and "black-ship-guardians" not in ids, "Boarding Actions AC detachments excluded")

	var lions := DetachmentCatalog.detachment_for("Adeptus Custodes", "lions-of-the-emperor")
	check(str(lions.source_id) == "000001029" and int(lions.dp) == 1 and lions.force_dispositions == ["disruption"] and str(lions.get("ability_id", "")) == "000009986" and bool(lions.get("supported", false)), "Lions of the Emperor matches CSV (000001029, 1 DP, disruption, 000009986 On Gilded Wings)")
	var got := DetachmentCatalog.detachment_for("Adeptus Custodes", "guardians-of-the-throne")
	check(str(got.source_id) == "000001246" and int(got.dp) == 3 and got.force_dispositions == ["priority-assets", "purge-the-foe"] and bool(got.get("supported", false)), "Guardians of the Throne metadata matches CSV (3 DP, priority-assets & purge-the-foe, supported)")

	check(Rules.ENHANCEMENTS.size() == 29 and Rules.ENHANCEMENTS.values().filter(func(e: Dictionary) -> bool: return str(e.get("detachment", "")) == "lions-of-the-emperor").size() == 2, "Lions of the Emperor defines 2 CSV Enhancements and the catalog now tracks 29 across 13 detachments")
	check(Roster.enhancement_cost("lightning-descent") == 20 and Roster.enhancement_cost("leonine-ferocity") == 20, "Lions of the Emperor Enhancement costs match CSV (20/20)")
	check(Rules.enhancement_allowed_for_unit("lightning-descent", Equipment.SHIELD_CAPTAIN_ALLARUS, ["ADEPTUS CUSTODES", "CHARACTER", "TERMINATOR", "SHIELD-CAPTAIN", "INFANTRY"]), "Shield-Captain in Allarus Terminator Armour is eligible for Lions Enhancements")
	check(not Rules.enhancement_allowed_for_unit("lightning-descent", Equipment.SHIELD_CAPTAIN, ["ADEPTUS CUSTODES", "CHARACTER", "SHIELD-CAPTAIN", "INFANTRY"]), "Foot Shield-Captain cannot take Allarus-restricted Lions Enhancements")
	check(not Rules.enhancement_allowed_for_unit("leonine-ferocity", Equipment.PREFIX + "trajann-valoris", ["ADEPTUS CUSTODES", "EPIC HERO", "CHARACTER"]), "Epic Hero Trajann Valoris cannot take Enhancements")
	check(Rules.STRATAGEMS.size() == 41 and Rules.STRATAGEMS.values().filter(func(s: Dictionary) -> bool: return str(s.get("detachment", "")) == "lions-of-the-emperor").size() == 3, "Lions of the Emperor defines 3 CSV Stratagems and the catalog now tracks 41 across 13 detachments")

func _attachment_fixture(leader_slug: String, bodyguard_slug: String) -> Dictionary:
	var state := {
		"squads": {
			1: {"owner": 1, "name": leader_slug, "starting_strength": 1, "disabled_abilities": [], "stats": {"toughness": 7, "save_target": 2, "invulnerable_target": 4, "melee_invulnerable_target": 0, "leadership_target": 5, "objective_control": 2}},
			2: {"owner": 1, "name": bodyguard_slug, "starting_strength": 3, "disabled_abilities": [], "stats": {"toughness": 7, "save_target": 2, "invulnerable_target": 4, "melee_invulnerable_target": 0, "leadership_target": 5, "objective_control": 2}},
		},
		"units": {
			100: {"definition_id": Equipment.PREFIX + leader_slug, "owner": 1, "squad": 1, "wounds": 8, "max_wounds": 8, "on_battlefield": true},
			200: {"definition_id": Equipment.PREFIX + bodyguard_slug, "owner": 1, "squad": 2, "wounds": 5, "max_wounds": 5, "on_battlefield": true},
		},
	}
	UnitAbilities.enable(state)
	return state

func _test_14_leader_and_3_support_links() -> void:
	var leader_pairs := 0
	var leader_slugs := [
		"trajann-valoris",
		"shield-captain",
		"shield-captain-in-allarus-terminator-armour",
		"shield-captain-on-dawneagle-jetbike",
		"blade-champion",
	]
	for lslug: String in leader_slugs:
		var def := Equipment.PREFIX + lslug
		var targets: Array = LeaderCatalog.ATTACHMENTS.get(def, [])
		leader_pairs += targets.size()
		for tdef: String in targets:
			var tslug := tdef.get_slice(":", 3)
			var st := _attachment_fixture(lslug, tslug)
			check(UnitActions.attachment_allowed(st, 100, 2), "AC Leader %s attaches to %s" % [lslug, tslug])
			check(UnitActions._attachment_role_for_target(st, st.units[100], 2) == "leader", "AC Leader %s receives leader role on %s" % [lslug, tslug])
	check(leader_pairs == 17, "Exactly 17 standard AC Leader links registered in LeaderCatalog (got %d)" % leader_pairs)
	check(not UnitActions.attachment_allowed(_attachment_fixture("shield-captain", "allarus-custodians"), 100, 2), "Foot Shield-Captain cannot attach to Allarus Custodians")

	var kc_targets: Array = Supports.BODYGUARDS.get("knight-centura", [])
	check(kc_targets.size() == 3, "Knight-Centura has 3 Support targets in SupportAttachments (got %d)" % kc_targets.size())
	for tslug: String in kc_targets:
		var st := _attachment_fixture("knight-centura", tslug)
		check(UnitActions.attachment_allowed(st, 100, 2), "Knight-Centura Support attaches to %s" % tslug)
		check(UnitActions._attachment_role_for_target(st, st.units[100], 2) == "support", "Knight-Centura receives support role on %s" % tslug)

func _test_saved_equipment_all_18_units() -> void:
	check(Equipment.ALL_SUPPORTED.size() == 18, "Exactly 18 option-bearing AC datasheets registered (got %d)" % Equipment.ALL_SUPPORTED.size())
	for fixed_slug: String in ["trajann-valoris", "contemptor-galatus-dreadnought", "blade-champion", "prosecutor-squad", "venatari-with-verutum-lances", "aquilon-terminators-with-solarite-power-gauntlets", "witchseeker-squad", "vigilator-squad", "venatari-with-kinetic-destroyers"]:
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
			check(bool(u.get("adeptus_custodes_saved_equipment_locked", false)), "prepare locks adeptus_custodes_saved_equipment_locked for %s" % slug)
		else:
			var eq := SavedEquipment.defaults(def_id)
			check(SavedEquipment.valid_saved_loadout(def_id, eq, sz), "Default saved dict valid for %s" % slug)
			var u := {"wounds": 1, "max_wounds": 1, "defense": {}}
			SavedEquipment.prepare(u, def_id, eq, sz, 0)
			check(bool(u.get("adeptus_custodes_saved_equipment_locked", false)), "prepare locks adeptus_custodes_saved_equipment_locked for %s" % slug)

	# Shield-Captain +25 Praesidium Shield surcharge vs 0 for Castellan Axe / Guardian Spear
	check(Equipment.points(Equipment.SHIELD_CAPTAIN, {Equipment.SHIELD_CAPTAIN_LOADOUT_FIELD: "pyrithite-spear-shield"}, 1) == 25, "Shield-Captain default Pyrithite Spear + Praesidium Shield adds +25 pts")
	check(Equipment.points(Equipment.SHIELD_CAPTAIN, {Equipment.SHIELD_CAPTAIN_LOADOUT_FIELD: "paragon-blade-shield"}, 1) == 25, "Shield-Captain Paragon Blade + Praesidium Shield adds +25 pts")
	check(Equipment.points(Equipment.SHIELD_CAPTAIN, {Equipment.SHIELD_CAPTAIN_LOADOUT_FIELD: "castellan-axe"}, 1) == 0, "Shield-Captain Castellan Axe adds +0 pts")

	# Custodian Guard / Sentinel Guard Vexilla max 1/unit
	var guard_ok := [
		{Equipment.GUARD_VEXILLA_FIELD: true},
		{Equipment.GUARD_VEXILLA_FIELD: false},
		{Equipment.GUARD_VEXILLA_FIELD: false},
	]
	check(Equipment.valid_saved(Equipment.CUSTODIAN_GUARD, guard_ok, 3), "Custodian Guard Sodality allows 1 Vexilla")
	guard_ok[1][Equipment.GUARD_VEXILLA_FIELD] = true
	check(not Equipment.valid_saved(Equipment.CUSTODIAN_GUARD, guard_ok, 3), "Custodian Guard Sodality rejects 2 Vexillas")

	# Telemon heavy gun arm swap changes ranged/melee count properly
	var tel_u := {"wounds": 1, "max_wounds": 1, "defense": {}}
	Equipment.prepare(tel_u, Equipment.TELEMON_DREADNOUGHT, {Equipment.TELEMON_ARM_FIELD: "arachnus-storm-cannon"}, 1, 0)
	check(tel_u.ranged_weapons.size() == 3 and tel_u.melee_weapons.size() == 1 and str(tel_u.melee_weapons[0].id) == "caestus-fist", "Telemon single-gun swap equips Spiculus + 1 Cascade + Arachnus + Caestus Fist")

func _test_legality_pricing_and_trajann_supreme_commander() -> void:
	check("trajann-valoris" in ArmyLegality.SUPREME_COMMANDER_SLUGS, "Trajann Valoris is registered in ArmyLegality.SUPREME_COMMANDER_SLUGS")
	check(RosterValidation.DETACHMENTS.has("Adeptus Custodes"), "RosterValidation registers Adeptus Custodes default detachment")

	var digest := Profiles.digest()
	var guard_eq: Dictionary = {}
	for m: int in range(3):
		guard_eq["cg-0:model:%d" % m] = Equipment.defaults_for_model(Equipment.CUSTODIAN_GUARD, 3, m)
	guard_eq["cg-0:model:0"] = {Equipment.GUARD_VEXILLA_FIELD: true}

	var draft := Roster.new_list("11e", "Adeptus Custodes", "incursion", 1000)
	draft.name = "Lions of the Emperor Draft"
	draft.catalog_digest = digest
	draft.entries = [
		{"unit_id": Equipment.SHIELD_CAPTAIN_ALLARUS, "name": "Shield-Captain in Allarus Terminator Armour", "edition": "11e", "faction": "Adeptus Custodes", "role": "Personagem", "models": 1, "copies": 1, "cost": 185, "copy_instance_ids": ["sca-0"], "source_digest": digest, "enhancement_id": "lightning-descent", "model_equipment_by_id": {"sca-0:model:0": Equipment.defaults(Equipment.SHIELD_CAPTAIN_ALLARUS)}},
		{"unit_id": Equipment.SHIELD_CAPTAIN, "name": "Shield-Captain", "edition": "11e", "faction": "Adeptus Custodes", "role": "Personagem", "models": 1, "copies": 1, "cost": 180, "copy_instance_ids": ["sc-0"], "source_digest": digest, "model_equipment_by_id": {"sc-0:model:0": {Equipment.SHIELD_CAPTAIN_LOADOUT_FIELD: "pyrithite-spear-shield"}}},
		{"unit_id": Equipment.CUSTODIAN_GUARD, "name": "Custodian Guard Sodality", "edition": "11e", "faction": "Adeptus Custodes", "role": "Linha de batalha", "models": 3, "copies": 1, "cost": 240, "copy_instance_ids": ["cg-0"], "source_digest": digest, "model_equipment_by_id": guard_eq},
		{"unit_id": Equipment.ALLARUS_CUSTODIANS, "name": "Allarus Custodians", "edition": "11e", "faction": "Adeptus Custodes", "role": "Other units", "models": 2, "copies": 1, "cost": 180, "copy_instance_ids": ["ac-0"], "source_digest": digest, "model_equipment_by_id": {"ac-0:model:0": Equipment.defaults(Equipment.ALLARUS_CUSTODIANS)}},
		{"unit_id": Equipment.PREFIX + "prosecutor-squad", "name": "Prosecutor Squad", "edition": "11e", "faction": "Adeptus Custodes", "role": "Other units", "models": 4, "copies": 1, "cost": 45, "copy_instance_ids": ["ps-0"], "source_digest": digest},
		{"unit_id": Equipment.ANATHEMA_RHINO, "name": "Anathema Psykana Rhino", "edition": "11e", "faction": "Adeptus Custodes", "role": "Transporte dedicado", "models": 1, "copies": 1, "cost": 70, "copy_instance_ids": ["rh-0"], "source_digest": digest, "model_equipment_by_id": {"rh-0:model:0": Equipment.defaults(Equipment.ANATHEMA_RHINO)}},
	]
	# (185+20) + (180+25) + 240 + 180 + 45 + 70 = 945 pts
	check(int(Roster.summary(draft).points) == 945, "Roster.summary prices Allarus SC+Enh + Shield-Captain(+25) + Guard + Allarus + Prosecutors + Rhino = 945 (got %d)" % int(Roster.summary(draft).points))
	var legal_draft := ArmyLegality.evaluate_draft(draft, {"detachment_id": "lions-of-the-emperor"})
	check(bool(legal_draft.get("valid", false)) and int(legal_draft.report.get("total", 0)) == 945, "ArmyLegality validates AC Lions of the Emperor draft at 945 pts: %s" % str(legal_draft.get("errors", [])))

	# Tiered copy costs: 4x Custodian Guard Sodality (240*3 + 270 = 990) + 4x Anathema Rhino (70*3 + 80 = 290) + Knight-Centura (55) + 2x Shield-Captain (180+25 + 200+0 = 405) = 1740
	var sf := ArmyCapabilities.admit({
		"schema_version": 2,
		"faction": "Adeptus Custodes",
		"category": "strike_force",
		"points_limit": 2000,
		"entries": [
			{"definition_id": Equipment.SHIELD_CAPTAIN, "models": 1, "copies": 2, "saved_model_loadouts": [{Equipment.SHIELD_CAPTAIN_LOADOUT_FIELD: "pyrithite-spear-shield"}, {Equipment.SHIELD_CAPTAIN_LOADOUT_FIELD: "guardian-spear"}]},
			{"definition_id": Equipment.CUSTODIAN_GUARD, "models": 3, "copies": 4},
			{"definition_id": Equipment.ANATHEMA_RHINO, "models": 1, "copies": 4},
			{"definition_id": Equipment.KNIGHT_CENTURA, "models": 1, "copies": 1},
		],
	}, 16)
	check(str(sf.get("error", "")) == "" and int(sf.get("total", 0)) == 1740, "AC Strike Force copy tiers + mixed Shield-Captain surcharges = 1740 (got %d, err=%s)" % [int(sf.get("total", 0)), str(sf.get("error", ""))])

	# Supreme Commander + Support sealing checks
	var bad_seal := {
		"points_limit": 1000,
		"unit_abilities": {"warlords": {1: 100}, "reserves": {}},
		"squads": {1: {"owner": 1}, 2: {"owner": 1}},
		"units": {
			100: {"owner": 1, "squad": 1, "definition_id": Equipment.SHIELD_CAPTAIN, "keywords": ["ADEPTUS CUSTODES", "CHARACTER", "INFANTRY"], "name": "Shield-Captain"},
			101: {"owner": 1, "squad": 2, "definition_id": Equipment.PREFIX + "trajann-valoris", "keywords": ["ADEPTUS CUSTODES", "EPIC HERO", "CHARACTER", "INFANTRY"], "name": "Trajann Valoris"},
		},
	}
	check(not bool(ArmyLegality.seal_formations(bad_seal, 1, {"require_occupied_dedicated_transports": false}).get("ok", false)), "Trajann Valoris SUPREME COMMANDER blocks non-Trajann Warlord")

	# Reject Lions Enhancement on non-Allarus Shield-Captain
	var bad_enh := ArmyCapabilities.admit({
		"schema_version": 2,
		"faction": "Adeptus Custodes",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [{"definition_id": Equipment.SHIELD_CAPTAIN, "models": 1, "copies": 1, "enhancement_id": "lightning-descent"}],
	}, 12)
	check(not str(bad_enh.get("error", "")).is_empty(), "Allarus-only Lightning Descent rejected on foot Shield-Captain")

func _test_prepared_training_match_rules_and_attack_plan() -> void:
	var selections := {
		1: {
			"schema_version": 2,
			"faction": "Adeptus Custodes",
			"category": "strike_force",
			"points_limit": 2000,
			"entries": [
				{"definition_id": Equipment.PREFIX + "trajann-valoris", "models": 1, "copies": 1},
				{"definition_id": Equipment.SHIELD_CAPTAIN_ALLARUS, "models": 1, "copies": 1, "enhancement_id": "lightning-descent"},
				{"definition_id": Equipment.SHIELD_CAPTAIN, "models": 1, "copies": 1},
				{"definition_id": Equipment.ALLARUS_CUSTODIANS, "models": 3, "copies": 1, "saved_model_loadouts": [{Equipment.ALLARUS_WEAPON_FIELD: "guardian-spear", Equipment.ALLARUS_VEXILLA_FIELD: true}]},
				{"definition_id": Equipment.CUSTODIAN_WARDENS, "models": 2, "copies": 1},
				{"definition_id": Equipment.CUSTODIAN_GUARD, "models": 3, "copies": 1},
				{"definition_id": Equipment.CALADIUS_ANNIHILATOR, "models": 1, "copies": 1},
				{"definition_id": Equipment.PREFIX + "prosecutor-squad", "models": 4, "copies": 1},
				{"definition_id": Equipment.KNIGHT_CENTURA, "models": 1, "copies": 1},
				{"definition_id": Equipment.PREFIX + "blade-champion", "models": 1, "copies": 1},
			],
		},
		2: {
			"schema_version": 2,
			"faction": "Grey Knights",
			"category": "strike_force",
			"points_limit": 2000,
			"entries": [
				{"definition_id": "40kdc:11e:grey-knights:grand-master-voldus", "models": 1, "copies": 1},
				{"definition_id": "40kdc:11e:grey-knights:strike-squad", "models": 5, "copies": 1},
				{"definition_id": "40kdc:11e:grey-knights:grey-knights-rhino", "models": 1, "copies": 1},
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
		"adeptus_custodes_detachment": "lions-of-the-emperor",
		"grey_knights_detachment": "brotherhood-strike",
	}, selections, true)
	check(str(state.get("error", "")) == "", "PreparedTraining builds Adeptus Custodes vs Grey Knights cleanly: %s" % str(state.get("error", "")))
	if not str(state.get("error", "")).is_empty():
		return
	check(Rules.enabled(state) and Rules.detachment_for(state, 1) == "lions-of-the-emperor", "Lions of the Emperor enabled for player 1")

	var sq_by_slug: Dictionary = {}
	var model_by_slug: Dictionary = {}
	var gk_strike_sq := -1
	var gk_rhino_sq := -1
	for uid: int in state.units:
		var u: Dictionary = state.units[uid]
		var slug := str(u.get("definition_id", "")).get_slice(":", 3)
		if int(u.get("owner", -1)) == 1:
			if Equipment.PREFIX + slug in Equipment.ALL_SUPPORTED:
				check(bool(u.get("adeptus_custodes_saved_equipment_locked", false)), "AC option-bearing %s is equipment-locked" % slug)
			sq_by_slug[slug] = int(u.squad)
			if not model_by_slug.has(slug) or int(uid % 100) < int(model_by_slug[slug] % 100):
				model_by_slug[slug] = uid
		else:
			if slug == "strike-squad":
				gk_strike_sq = int(u.squad)
			elif slug == "grey-knights-rhino":
				gk_rhino_sq = int(u.squad)

	# 1. Aquila Commander (+1 CP when Trajann is Warlord) & Martial Ka'tah readying
	var traj_model := int(model_by_slug["trajann-valoris"])
	if not state.unit_abilities.has("warlords"):
		state.unit_abilities.warlords = {}
	state.unit_abilities.warlords[1] = traj_model
	var cp_before := int(state.cp[1])
	Rules.start_battle_round(state)
	check(int(state.cp[1]) == cp_before + 1, "Aquila Commander grants +1 CP at start of battle round when Trajann is Warlord")

	state.phase = "command"
	state.active = 1
	Rules.start_command(state)
	var guard_sq := int(sq_by_slug["custodian-guard-sodality"])
	var allarus_sq := int(sq_by_slug["allarus-custodians"])
	var caladius_sq := int(sq_by_slug["caladius-annihilator-grav-tank"])
	check(Rules.is_readied(state, guard_sq) and not Rules.is_readied(state, caladius_sq), "Martial Ka'tah readies Custodian Guard at Command start, leaving Caladius un-readied")

	# 2. Unleash the Lions splits 3-model Allarus Custodians into 3x 1-model squads
	var unleash_res := Rules.activate_stratagem(state, 1, "unleash-the-lions", allarus_sq)
	check(bool(unleash_res.get("ok", false)) and unleash_res.get("squads", []).size() == 3, "Unleash the Lions splits 3-model Allarus squad into 3 single-model squads")

	# Place models on clean firing lane y = -15.0 (P1 on x = -12..-8, P2 on x = 2..8)
	for uid: int in state.units:
		state.units[uid].on_battlefield = true
		state.units[uid].in_reserves = false
	for sq_id: int in state.squads:
		state.squads[sq_id].in_reserves = false

	state.units[traj_model].position = Vector2(-10.0, -15.0)
	var guard_models: Array[int] = []
	for uid: int in state.units:
		if int(state.units[uid].squad) == guard_sq:
			state.units[uid].position = Vector2(-11.0, -15.0 - float(uid % 100) * 0.5)
			guard_models.append(uid)
	guard_models.sort()
	state.units[model_by_slug["prosecutor-squad"]].position = Vector2(-11.0, -13.0)
	state.units[model_by_slug["knight-centura"]].position = Vector2(-12.0, -13.0)
	state.units[model_by_slug["shield-captain"]].position = Vector2(-9.0, -15.0)
	state.units[model_by_slug["custodian-wardens"]].position = Vector2(-8.0, -15.0)
	state.units[model_by_slug["caladius-annihilator-grav-tank"]].position = Vector2(-12.0, -18.0)

	for uid: int in state.units:
		if int(state.units[uid].squad) == gk_strike_sq:
			state.units[uid].position = Vector2(2.0 + float(uid % 100) * 0.4, -15.0)
		elif int(state.units[uid].squad) == gk_rhino_sq:
			state.units[uid].position = Vector2(4.0, -18.0)

	# 3. Aegis of the Emperor (5+ mortal FNP) & Daughters of the Abyss (3+ psychic FNP + 6" 5+ aura)
	var guard_fnp: Array = UnitPrevention.rules(state, guard_models[0])
	check({"target": 5, "against": "mortal"} in guard_fnp and {"target": 5, "against": "psychic"} in guard_fnp, "Custodian Guard within 6\" of Prosecutors gains 5+ mortal FNP (Aegis) & 5+ psychic FNP (Psychic Null)")
	var pros_fnp: Array = UnitPrevention.rules(state, int(model_by_slug["prosecutor-squad"]))
	check({"target": 3, "against": "psychic"} in pros_fnp, "Prosecutors gain 3+ psychic FNP from Daughters of the Abyss")

	# 4. Vexilla (+1 OC, ignore Ld modifiers) & Knight-Centura +2" Move
	var allarus_0 := int(model_by_slug["allarus-custodians"])
	check(Morale.objective_control(state, allarus_0) == 3 and Rules.ignores_leadership_modifiers(state, int(state.units[allarus_0].squad)), "Allarus Vexilla grants +1 OC (OC 3) and ignores Ld modifiers")
	check(absf(CombatDoctrines.movement_bonus(state, int(sq_by_slug["knight-centura"])) - 2.0) < 0.01, "Knight-Centura Seeker's Instincts grants +2\" Move")

	# 5. Shield-Captain Praesidium Shield (-1 D), Vigil Unending (-1 D), Moment Shackle (3+ InSv & +3 A)
	var sc_model := int(model_by_slug["shield-captain"])
	check(UnitAbilities.damage(state, sc_model, 3, "normal") == 2 and UnitAbilities.damage(state, sc_model, 1, "normal") == 1, "Shield-Captain Praesidium Shield reduces damage by 1 (min 1)")
	state.phase = "shooting"
	check(Rules.activate_stratagem(state, 1, "vigil-unending", int(state.units[allarus_0].squad)).get("ok", false), "Vigil Unending activates on Terminator unit")
	check(UnitAbilities.damage(state, allarus_0, 2, "normal") == 1, "Vigil Unending reduces damage by 1 (min 1)")
	check(Rules.activate_moment_shackle(state, traj_model, "invuln").get("ok", false), "Moment Shackle invuln mode activates")
	check(int(DefenderGroups.profile(state, traj_model, false).invulnerable_target) == 3, "Trajann Moment Shackle grants 3+ invulnerable save")

	# 6. Purity of Execution (+3" detection range) & Salvus (ignore BS/Hit/Wound modifiers)
	check(Rules.mark_purity_of_execution_detected(state, 1, gk_strike_sq).get("ok", false), "Prosecutor Purity of Execution marks enemy detected")
	var gk_first_model := -1
	for uid: int in state.units:
		if int(state.units[uid].squad) == gk_strike_sq:
			gk_first_model = uid
			break
	check(absf(Detection.detection_range(state, gk_first_model, false) - 18.0) < 0.01, "Detected enemy has +3\" detection range (18.0\")")
	check(Rules.select_katah(state, 1, guard_sq, "salvus").get("ok", false), "Custodian Guard selects Salvus Ka'tah in Shooting phase")
	check(Rules.ignores_bs_modifiers(state, guard_sq, false) and Rules.ignores_hit_wound_modifiers(state, guard_sq, false), "Salvus ignores BS, Hit, and Wound modifiers in Shooting")

	# 7. Caladius Annihilator Advanced Firepower (ranged vs Vehicle -> machine_spirit_power + free_damage_reroll) & Captain-General + Impenetrable Defence
	var cal_model := int(model_by_slug["caladius-annihilator-grav-tank"])
	var cal_plan := AttackPlan.prepare(state, caladius_sq, false, [{"model": cal_model, "target": gk_rhino_sq, "weapon": "arachnus-blaze-carronade", "profile": "standard", "amount": 1}], true, -1, false)
	check(str(cal_plan.get("error", "")) == "" and not cal_plan.get("batches", []).is_empty(), "Caladius Annihilator AttackPlan prepares cleanly: %s" % str(cal_plan.get("error", "")))
	if not cal_plan.get("batches", []).is_empty():
		var cbatch: Dictionary = cal_plan.batches[0]
		check(bool(cbatch.context.get("machine_spirit_power", false)) and bool(cbatch.context.get("free_damage_reroll", false)), "Advanced Firepower grants 1 Hit, 1 Wound, and 1 Damage reroll vs Vehicle")
		check(bool(cbatch.weapon.keywords.get("lethal-hits", false)), "Arachnus Blaze Carronade activates LETHAL HITS against Vehicle")

	# 8. Fight phase: Dacatarai / Rendax Ka'tah + Master of Ka'tahs + Captain-General hit/wound 1s + Blade Champion Swift Onslaught
	state.phase = "fight"
	var sc_sq := int(sq_by_slug["shield-captain"])
	state.units[sc_model].position = Vector2(1.0, -18.0)
	state.units[traj_model].position = Vector2(-2.0, -18.0)
	check(Rules.select_katah(state, 1, sc_sq, "dacatarai").get("ok", false), "Shield-Captain spends readied state on Dacatarai Ka'tah")
	check(Rules.use_master_of_katahs(state, sc_model).get("ok", false), "Shield-Captain Master of Ka'tahs re-readies unit")
	check(Rules.select_katah(state, 1, sc_sq, "rendax").get("ok", false), "Shield-Captain selects Rendax Ka'tah")
	var sc_plan := AttackPlan.prepare(state, sc_sq, true, [{"model": sc_model, "target": gk_rhino_sq, "weapon": "pyrithite-spear", "profile": "standard", "amount": 8}], true, -1, false)
	check(str(sc_plan.get("error", "")) == "" and not sc_plan.get("batches", []).is_empty(), "Shield-Captain Rendax AttackPlan prepares cleanly: %s" % str(sc_plan.get("error", "")))
	if not sc_plan.get("batches", []).is_empty():
		var sbatch: Dictionary = sc_plan.batches[0]
		check(str(sbatch.context.get("hit_reroll", "")) == "ones" and str(sbatch.context.get("wound_reroll", "")) == "ones", "Trajann Captain-General aura grants hit & wound 1s rerolls within 6\"")
		check(bool(sbatch.weapon.keywords.get("lethal-hits", false)), "Rendax Ka'tah grants melee LETHAL HITS vs Vehicle")

	# 9. On Gilded Wings & Fury of the Emperor (+2 Charge after ingress) & Lightning Descent
	var allarus_sc_sq := int(sq_by_slug["shield-captain-in-allarus-terminator-armour"])
	check(Rules.allows_first_turn_ingress(state, allarus_sc_sq), "Lightning Descent allows Round 1 ingress")
	check(Rules.rapid_ingress_bypasses_limit(state, 1, allarus_sc_sq) == false, "Without Leonine Ferocity, Allarus SC does not bypass Rapid Ingress limit")
	state.phase = "charge"
	Rules.record_ingress_setup(state, allarus_sc_sq)
	check(Rules.activate_stratagem(state, 1, "fury-of-the-emperor", allarus_sc_sq).get("ok", false), "Fury of the Emperor activates after ingress")
	check(UnitAbilities.charge_modifier(state, allarus_sc_sq) == 2, "Fury of the Emperor grants +2 to Charge rolls")
	check(Stratagems.open_roll(state, 1, int(sq_by_slug["blade-champion"]), "after_charge_roll", [2, 3]), "Blade Champion Swift Onslaught opens Charge reroll window")
	check(Stratagems.use_error(state, 1, int(sq_by_slug["blade-champion"]), "adeptus-custodes-reroll", int(state.revision)) == "", "adeptus-custodes-reroll validates cleanly")
