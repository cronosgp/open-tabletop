extends SceneTree

const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const Capabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const Prepared = preload("res://scripts/edition_11/prepared_training.gd")
const ImplementedCatalog = preload("res://scripts/implemented_army_catalog.gd")
const CanoptekCourt = preload("res://scripts/edition_11/canoptek_court.gd")
const GreenTide = preload("res://scripts/edition_11/green_tide.gd")
const SpearheadAtArms = preload("res://scripts/edition_11/spearhead_at_arms.gd")
const LordsOfDread = preload("res://scripts/edition_11/lords_of_dread.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const ChaosKnightsRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const DefenderGroups = preload("res://scripts/edition_11/defender_groups.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")

var failures := 0

func check(cond: bool, message: String) -> void:
	if not cond:
		push_error("FAIL: " + message)
		failures += 1

func _entry(definition_id: String, models: int, copies: int = 1, enhancement_id: String = "") -> Dictionary:
	var item := {"definition_id": definition_id, "models": models, "copies": copies}
	if not enhancement_id.is_empty():
		item.enhancement_id = enhancement_id
	return item

func _sel(faction: String, category: String, points_limit: int, entries: Array) -> Dictionary:
	return {"schema_version": 2, "faction": faction, "category": category, "points_limit": points_limit, "entries": entries}

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. Detachment catalog & FactionRegistry checks
	var nec_dets := DetachmentCatalog.supported_for_faction("Necrons").map(func(d: Dictionary) -> String: return str(d.id))
	var ork_dets := DetachmentCatalog.supported_for_faction("Orks").map(func(d: Dictionary) -> String: return str(d.id))
	var ik_dets := DetachmentCatalog.supported_for_faction("Imperial Knights").map(func(d: Dictionary) -> String: return str(d.id))
	var ck_dets := DetachmentCatalog.supported_for_faction("Chaos Knights").map(func(d: Dictionary) -> String: return str(d.id))
	check("awakened-dynasty" in nec_dets and "canoptek-court" in nec_dets, "Necrons supports Awakened Dynasty and Canoptek Court")
	check("war-horde" in ork_dets and "green-tide" in ork_dets, "Orks supports War Horde and Green Tide")
	check("valourstrike-lance" in ik_dets and "spearhead-at-arms" in ik_dets, "Imperial Knights supports Valourstrike Lance and Spearhead-At-Arms")
	check("traitoris-lance" in ck_dets and "lords-of-dread" in ck_dets, "Chaos Knights supports Traitoris Lance and Lords of Dread")

	# 2. ImplementedArmyCatalog includes unit keywords and secondary enhancements
	var catalog_node := ImplementedCatalog.new()
	catalog_node.select_edition("11e")
	var enh_ids: Array = catalog_node.catalog.get("enhancements", []).map(func(e: Dictionary) -> String: return str(e.get("id", "")))
	for expected_enh: String in ["dimensional-sanctum", "ferocious-show-off", "ardboyz", "mentors-pride", "putrid-carapace"]:
		check(expected_enh in enh_ids, "ImplementedArmyCatalog exposes secondary enhancement: " + expected_enh)
	check(not catalog_node.catalog.units.is_empty() and catalog_node.catalog.units[0].has("keywords"), "ImplementedArmyCatalog includes keywords on units")
	catalog_node.free()

	# 3. Necrons — Canoptek Court legality & Power Matrix mechanics
	var technomancer := _entry("40kdc:11e:necrons:technomancer", 1, 1, "dimensional-sanctum")
	var overlord_bad := _entry("40kdc:11e:necrons:overlord", 1, 1, "dimensional-sanctum")
	var wraiths := _entry("40kdc:11e:necrons:canoptek-wraiths", 3, 1)
	var cc_legal := ArmyLegality.evaluate_selection(_sel("Necrons", "incursion", 1000, [technomancer, wraiths]), {"detachment_id": "canoptek-court"})
	check(bool(cc_legal.get("valid", false)), "Canoptek Court admits Technomancer with Dimensional Sanctum: " + str(cc_legal.get("errors", [])))
	var cc_wrong_bearer := ArmyLegality.evaluate_selection(_sel("Necrons", "incursion", 1000, [overlord_bad, wraiths]), {"detachment_id": "canoptek-court"})
	check(not bool(cc_wrong_bearer.get("valid", false)), "Dimensional Sanctum rejects non-Cryptek Overlord")
	var cc_wrong_det := ArmyLegality.evaluate_selection(_sel("Necrons", "incursion", 1000, [technomancer, wraiths]), {"detachment_id": "awakened-dynasty"})
	check(not bool(cc_wrong_det.get("valid", false)), "Canoptek Court enhancement rejected under Awakened Dynasty")

	# Runtime Canoptek Court state
	var cc_state := Prepared.initial_state(
		{"unit_abilities": true, "reanimation_protocols": true, "necron_detachment": "canoptek-court", "ork_detachment": "green-tide"},
		{1: _sel("Necrons", "incursion", 1000, [_entry("40kdc:11e:necrons:technomancer", 1, 1, "hyperphasic-fulcrum"), wraiths]), 2: _sel("Orks", "incursion", 1000, [_entry("40kdc:11e:orks:warboss", 1, 1, "ferocious-show-off"), _entry("40kdc:11e:orks:boyz", 10, 1, "ardboyz")])}
	)
	check(not cc_state.has("error"), "PreparedTraining initializes Canoptek Court + Green Tide: " + str(cc_state.get("error", "")))
	if not cc_state.has("error"):
		check(CanoptekCourt.is_canoptek_court(cc_state, 1), "Player 1 Canoptek Court enabled")
		check(str(cc_state.match_manifest.get("faction_detachments", {}).get(1, "")) == "canoptek-court", "MatchManifest stamps canoptek-court")
		var wraith_sq := -1
		var techno_sq := -1
		var boyz_model := -1
		var warboss_model := -1
		for m_id: int in cc_state.units:
			var u: Dictionary = cc_state.units[m_id]
			var slug := str(u.get("definition_id", "")).get_slice(":", 3)
			if slug == "canoptek-wraiths":
				wraith_sq = int(u.squad)
				u.position = Vector2(-18.0, 0.0) # Inside Own DZ Power Matrix
			elif slug == "technomancer":
				techno_sq = int(u.squad)
				u.position = Vector2(-18.0, 2.0)
			elif slug == "boyz" and boyz_model < 0:
				boyz_model = m_id
			elif slug == "warboss":
				warboss_model = m_id
		check(CanoptekCourt.hit_reroll_mode(cc_state, wraith_sq) == "all", "Canoptek Wraiths in DZ Power Matrix re-roll all Hits")
		check(CanoptekCourt.hyperphasic_fulcrum_wound_reroll_ones(cc_state, techno_sq), "Hyperphasic Fulcrum grants Wound re-roll 1s in Power Matrix")
		# Move Wraiths into unpowered NML
		for m_id: int in cc_state.units:
			if int(cc_state.units[m_id].squad) == wraith_sq:
				cc_state.units[m_id].position = Vector2(0.0, 0.0)
		cc_state.mission = {"objectives": [{"position": Vector2(0.0, 0.0), "zone": "nml", "controller": 0}, {"position": Vector2(0.0, 10.0), "zone": "nml", "controller": 2}]}
		check(CanoptekCourt.hit_reroll_mode(cc_state, wraith_sq) == "ones", "Canoptek Wraiths in unpowered NML re-roll Hit 1s")
		# Control >= half of NML objectives
		cc_state.mission.objectives[0].controller = 1
		check(CanoptekCourt.hit_reroll_mode(cc_state, wraith_sq) == "all", "Controlling half of NML empowers Power Matrix")
		cc_state.cp = {1: 2, 2: 2}
		cc_state.turn = 1
		cc_state.phase = "shooting"
		var cyno := CanoptekCourt.use_cynosure(cc_state, 1, wraith_sq)
		check(str(cyno.get("error", "")).is_empty() and CanoptekCourt.cynosure_devastating_wounds(cc_state, wraith_sq), "Cynosure of Eradication grants Devastating Wounds in Power Matrix")

		# 4. Orks — Green Tide runtime checks
		check(GreenTide.is_green_tide(cc_state, 2), "Player 2 Green Tide enabled when ork_detachment=green-tide")
		var boyz_sq := int(cc_state.units[boyz_model].squad)
		check(GreenTide.boyz_sustained_hits(cc_state, boyz_sq, true) == 1, "Green Tide Boyz gain Sustained Hits 1 in melee")
		cc_state.squads[boyz_sq].charged = true
		cc_state.squads[techno_sq].OwnerCheck = true
		check(GreenTide.infantry_charge_lethal_hits(cc_state, boyz_sq, techno_sq, true), "Green Tide Orks Infantry gains Lethal Hits on charge vs Infantry")
		check(GreenTide.ferocious_show_off_attacks_bonus(cc_state, warboss_model) == 1, "Ferocious Show-off grants +1 Attack (<11 models)")
		var def_boyz := DefenderGroups.profile(cc_state, boyz_model, false)
		check(int(def_boyz.get("save_target", 5)) == 4, "'Ardboyz enhancement gives Boyz unit 4+ Save")
		var car := GreenTide.use_unbridled_carnage(cc_state, 2, boyz_sq)
		check(str(car.get("error", "")).is_empty() and GreenTide.unbridled_carnage_attacks_bonus(cc_state, boyz_sq, true) == 1, "Unbridled Carnage grants +1 melee Attack on charged Boyz")

	# Green Tide enhancement rejection on wrong bearer
	var ardboyz_nobz := ArmyLegality.evaluate_selection(_sel("Orks", "incursion", 1000, [_entry("40kdc:11e:orks:warboss", 1, 1), _entry("40kdc:11e:orks:nobz", 5, 1, "ardboyz")]), {"detachment_id": "green-tide"})
	check(not bool(ardboyz_nobz.get("valid", false)), "'Ardboyz enhancement rejects Nobz bearer")

	# 5. Imperial Knights — Spearhead-At-Arms legality & Knightly Teachings multi-Bondsman
	var preceptor := _entry("40kdc:11e:imperial-knights:knight-preceptor", 1, 1, "mentors-pride")
	var four_helverins := _entry("40kdc:11e:imperial-knights:armiger-helverin", 1, 4)
	var saa_legal := ArmyLegality.evaluate_selection(_sel("Imperial Knights", "strike_force", 2000, [preceptor, four_helverins]), {"detachment_id": "spearhead-at-arms"})
	check(bool(saa_legal.get("valid", false)), "Spearhead-At-Arms unlocks BATTLELINE (4+ copies) for Armigers: " + str(saa_legal.get("errors", [])))
	var val_illegal := ArmyLegality.evaluate_selection(_sel("Imperial Knights", "strike_force", 2000, [_entry("40kdc:11e:imperial-knights:knight-preceptor", 1, 1), four_helverins]), {"detachment_id": "valourstrike-lance"})
	check(not bool(val_illegal.get("valid", false)), "4 Armigers rejected under Valourstrike Lance (non-Battleline max 3)")

	# 6. Chaos Knights — Lords of Dread legality & runtime OC / 0 CP Stratagem / Enhancements
	var abominant := _entry("40kdc:11e:chaos-knights:knight-abominant", 1, 1, "putrid-carapace")
	var wardog := _entry("40kdc:11e:chaos-knights:war-dog-brigand", 1, 2)
	var lod_legal := ArmyLegality.evaluate_selection(_sel("Chaos Knights", "incursion", 1000, [abominant, wardog]), {"detachment_id": "lords-of-dread"})
	check(bool(lod_legal.get("valid", false)), "Lords of Dread admits Knight Abominant with Putrid Carapace: " + str(lod_legal.get("errors", [])))

	var knights_state := Prepared.initial_state(
		{"unit_abilities": true, "imperial_knights_detachment": "spearhead-at-arms", "chaos_knights_detachment": "lords-of-dread"},
		{1: _sel("Imperial Knights", "strike_force", 2000, [preceptor, _entry("40kdc:11e:imperial-knights:armiger-helverin", 1, 3)]), 2: _sel("Chaos Knights", "strike_force", 2000, [abominant, _entry("40kdc:11e:chaos-knights:knight-rampager", 1, 1, "blessing-of-the-dark-master")])}
	)
	check(not knights_state.has("error"), "PreparedTraining initializes Spearhead-At-Arms + Lords of Dread: " + str(knights_state.get("error", "")))
	if not knights_state.has("error"):
		var preceptor_model := -1
		var armiger_squads: Array[int] = []
		var abom_model := -1
		var ramp_model := -1
		for m_id: int in knights_state.units:
			var u: Dictionary = knights_state.units[m_id]
			var slug := str(u.get("definition_id", "")).get_slice(":", 3)
			if slug == "knight-preceptor":
				preceptor_model = m_id
				u.position = Vector2(-15.0, 0.0)
			elif slug == "armiger-helverin":
				armiger_squads.append(int(u.squad))
				u.position = Vector2(-12.0, float(armiger_squads.size()) * 3.0 - 6.0)
			elif slug == "knight-abominant":
				abom_model = m_id
				u.warlord = true
			elif slug == "knight-rampager":
				ramp_model = m_id
		var multi_b := ImperialKnightsRules.select_bondsman_many(knights_state, preceptor_model, armiger_squads)
		check(str(multi_b.get("error", "")).is_empty(), "Knightly Teachings applies Bondsman to 3 Armigers at once: " + str(multi_b.get("error", "")))
		check(SpearheadAtArms.armiger_has_bonded_enhancement(knights_state, armiger_squads[0], "mentors-pride"), "Mentor's Pride triggers when 2+ Armigers are Bonded")

		# Lords of Dread checks
		check(LordsOfDread.oc_bonus(knights_state, knights_state.units[abom_model]) == 2, "Tyrannical Court grants +2 OC to Chaos Knights Character")
		check(Morale.objective_control(knights_state, abom_model) == int(knights_state.units[abom_model].get("objective_control", knights_state.squads[knights_state.units[abom_model].squad].stats.objective_control)) + 2, "Morale.objective_control includes Tyrannical Court +2 OC")
		check(int(DefenderGroups.profile(knights_state, abom_model, false).get("save_target", 3)) == 2, "Putrid Carapace improves Save to 2+")
		check(ChaosKnightsRules.unit_has_stealth(knights_state, int(knights_state.units[ramp_model].squad)), "Blessing of the Dark Master grants Stealth")
		knights_state.cp = {1: 1, 2: 1}
		knights_state.round = 1
		knights_state.mission = {"objectives": [{"position": Vector2.ZERO, "controller": 2}]}
		var free_claim := LordsOfDread.use_claimed_for_the_dark_gods(knights_state, 2, int(knights_state.units[abom_model].squad), 0)
		check(str(free_claim.get("error", "")).is_empty() and int(free_claim.get("cp_spent", -1)) == 0, "Tyrannical Court makes first Claimed for the Dark Gods 0 CP with Warlord")
		var paid_claim := LordsOfDread.use_claimed_for_the_dark_gods(knights_state, 2, int(knights_state.units[abom_model].squad), 0)
		check(str(paid_claim.get("error", "")).is_empty() and int(paid_claim.get("cp_spent", -1)) == 1, "Second Claimed for the Dark Gods in same round costs 1 CP")

	if failures == 0:
		print("SECONDARY DETACHMENTS: PASS")
	else:
		print("SECONDARY DETACHMENTS: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
