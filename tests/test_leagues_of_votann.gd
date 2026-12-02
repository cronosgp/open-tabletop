extends SceneTree

const VotannProfiles = preload("res://scripts/edition_11/current_reference_votann_profiles.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const VotannEquipment = preload("res://scripts/edition_11/votann_saved_equipment.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const ArmyCapabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const Roster = preload("res://scripts/army_roster.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
const DefenderGroups = preload("res://scripts/edition_11/defender_groups.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const TransportRules = preload("res://scripts/edition_11/transport_rules.gd")
const DeadlyDemise = preload("res://scripts/edition_11/deadly_demise.gd")
const Stratagems = preload("res://scripts/edition_11/stratagems.gd")
const CoreReactions = preload("res://scripts/edition_11/core_reactions.gd")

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
	_test_profiles_and_tiered_pricing()
	_test_leader_links_and_detachments()
	_test_saved_equipment_and_constraints()
	_test_prioritised_efficiency_and_modes()
	_test_needgaard_enhancements_and_stratagems()
	_test_datasheet_abilities_and_retinues()
	_test_army_legality_and_rosters()
	_test_prepared_training_and_combat()
	if failures > 0:
		push_error("%d failure(s) in test_leagues_of_votann.gd" % failures)
		quit(1)
		return
	print("test_leagues_of_votann: PASS")
	quit(0)

func _test_profiles_and_tiered_pricing() -> void:
	check(VotannProfiles.SOURCE_BOOK_ID == "000000203", "Book ID matches 000000203")
	check(VotannProfiles.SOURCE_BOOK_VERSION == "1.2", "Book version matches 1.2")
	check(VotannProfiles.SLICE_MANIFEST_SHA256 == "7c25aa71c29b35f1ca641cf95897559a0da2e99390d4b80fac4da15c20cac3f0", "Exact slice manifest SHA-256")
	var cat := VotannProfiles.catalog()
	check(cat.size() == 22, "All 22 Leagues of Votann datasheets present (got %d)" % cat.size())
	check(not VotannProfiles.digest().is_empty(), "Digest is populated")

	for slug: String in VotannProfiles.SOURCE_SHEETS:
		var prof: Dictionary = cat[slug]
		check(not prof.is_empty(), "Profile non-empty: " + slug)
		check(prof.get("unsupported_abilities", []).is_empty(), "No unsupported abilities on " + slug)
		var def_id := "40kdc:11e:leagues-of-votann:" + slug
		var resolved := ArmyCapabilities.resolve("Leagues of Votann", def_id)
		check(resolved.get("error", "").is_empty(), "ArmyCapabilities resolves %s (%s)" % [slug, str(resolved.get("error", ""))])

	var sagitaur := VotannProfiles.profile("sagitaur")
	check(sagitaur.points_by_models[1] == 85 and sagitaur.get("fourth_plus_points_by_models", {})[1] == 95, "Sagitaur 1st-3rd=85, 4th+=95")
	check(int(Roster.tiered_cost(85, null, 3, 0, 95, null)) == 255, "3 Sagitaurs = 255")
	check(int(Roster.tiered_cost(85, null, 4, 0, 95, null)) == 350, "4 Sagitaurs = 350")
	check(int(Roster.tiered_cost(85, null, 6, 0, 95, null)) == 540, "6 Sagitaurs = 540")

	var carrier := VotannProfiles.profile("kapricus-carrier")
	check(carrier.points_by_models[1] == 70 and carrier.get("fourth_plus_points_by_models", {})[1] == 80, "Kapricus Carrier 1st-3rd=70, 4th+=80")
	check(int(Roster.tiered_cost(70, null, 4, 0, 80, null)) == 290, "4 Kapricus Carriers = 290")

	var hekaton := VotannProfiles.profile("hekaton-land-fortress")
	check(hekaton.points_by_models[1] == 250 and hekaton.get("second_plus_points_by_models", {})[1] == 270, "Hekaton 1st=250, 2nd+=270")
	check(int(Roster.tiered_cost(250, null, 2, 0, null, 270)) == 520, "2 Hekatons = 520")

	var hg := VotannProfiles.profile("einhyr-hearthguard")
	check(hg.points_by_models[5] == 130 and hg.points_by_models[10] == 270 and hg.third_plus_points_by_models[5] == 140 and hg.third_plus_points_by_models[10] == 280, "Hearthguard 3rd+ tiered costs")
	var pioneers := VotannProfiles.profile("hernkyn-pioneers")
	check(pioneers.points_by_models[3] == 85 and pioneers.points_by_models[6] == 170 and pioneers.third_plus_points_by_models[3] == 95 and pioneers.third_plus_points_by_models[6] == 180, "Pioneers 3rd+ tiered costs")
	var tk := VotannProfiles.profile("brokhyr-thunderkyn")
	check(tk.points_by_models[3] == 80 and tk.points_by_models[6] == 170 and tk.third_plus_points_by_models[3] == 90 and tk.third_plus_points_by_models[6] == 180, "Thunderkyn 3rd+ tiered costs")
	var sj_volk := VotannProfiles.profile("ironkin-steeljacks-with-heavy-volkanite-disintegrators")
	check(sj_volk.points_by_models[3] == 80 and sj_volk.points_by_models[6] == 170 and sj_volk.third_plus_points_by_models[3] == 90 and sj_volk.third_plus_points_by_models[6] == 180, "Steeljacks Volkanite 3rd+ tiered costs")
	var sj_melee := VotannProfiles.profile("ironkin-steeljacks-with-melee-weapons")
	check(sj_melee.points_by_models[3] == 75 and sj_melee.points_by_models[6] == 150 and sj_melee.third_plus_points_by_models[3] == 85 and sj_melee.third_plus_points_by_models[6] == 160, "Steeljacks Melee 3rd+ tiered costs")
	var kd := VotannProfiles.profile("kapricus-defenders")
	check(kd.points_by_models[1] == 75 and kd.points_by_models[2] == 150 and kd.third_plus_points_by_models[1] == 95 and kd.third_plus_points_by_models[2] == 170, "Kapricus Defenders 3rd+ tiered costs")

func _test_leader_links_and_detachments() -> void:
	var expected_links := {
		"uthar-the-destined": ["hearthkyn-warriors", "einhyr-hearthguard"],
		"kahl": ["hearthkyn-warriors", "einhyr-hearthguard"],
		"einhyr-champion": ["einhyr-hearthguard"],
		"grimnyr": ["hearthkyn-warriors"],
		"brokhyr-iron-master": ["hearthkyn-warriors", "brokhyr-thunderkyn"],
		"memnyr-strategist": ["ironkin-steeljacks-with-heavy-volkanite-disintegrators", "ironkin-steeljacks-with-melee-weapons"],
		"berehk-stornbrow": ["cthonian-beserks"],
	}
	var link_count := 0
	for leader_slug: String in expected_links:
		var l_id := "40kdc:11e:leagues-of-votann:" + leader_slug
		var targets: Array = LeaderCatalog.ATTACHMENTS.get(l_id, [])
		for body_slug: String in expected_links[leader_slug]:
			var b_id := "40kdc:11e:leagues-of-votann:" + body_slug
			check(b_id in targets, "Leader link %s -> %s present" % [leader_slug, body_slug])
			link_count += 1
	check(link_count == 11, "All 11 Votann leader links present")

	var all_det := DetachmentCatalog.all_for_faction("Leagues of Votann")
	check(all_det.size() == 10, "All 10 non-Boarding Actions Votann detachments catalogued (got %d)" % all_det.size())
	var needgaard := DetachmentCatalog.detachment_for("Leagues of Votann", "")
	check(str(needgaard.get("id", "")) == "needgaard-oathband" and int(needgaard.get("dp", 0)) == 2 and "purge-the-foe" in needgaard.get("force_dispositions", []) and bool(needgaard.get("supported", false)), "Default Votann detachment is Needgaârd Oathband (2 DP, Purge the Foe, supported)")

func _test_saved_equipment_and_constraints() -> void:
	var option_free := ["uthar-the-destined", "grimnyr", "brokhyr-iron-master", "buri-aegnirssen", "memnyr-strategist", "arkanyst-evaluator"]
	for slug: String in option_free:
		var def := "40kdc:11e:leagues-of-votann:" + slug
		check(not SavedEquipment.supports(def), "Option-free sheet stays fixed: " + slug)

	var option_bearing := [
		["kahl", 1], ["einhyr-champion", 1], ["hearthkyn-warriors", 10], ["einhyr-hearthguard", 5],
		["cthonian-beserks", 5], ["hernkyn-pioneers", 3], ["sagitaur", 1], ["brokhyr-thunderkyn", 3],
		["hekaton-land-fortress", 1], ["hernkyn-yaegirs", 10],
		["ironkin-steeljacks-with-heavy-volkanite-disintegrators", 3],
		["ironkin-steeljacks-with-melee-weapons", 3], ["cthonian-earthshakers", 2],
		["kapricus-defenders", 2], ["kapricus-carrier", 1], ["berehk-stornbrow", 1],
	]
	check(option_bearing.size() == 16, "All 16 Datasheets_options sheets tested")
	for pair: Array in option_bearing:
		var def := "40kdc:11e:leagues-of-votann:" + str(pair[0])
		var n := int(pair[1])
		check(SavedEquipment.supports(def), "SavedEquipment supports " + def)
		var ctrls := SavedEquipment.controls(def)
		check(not ctrls.is_empty(), "Controls non-empty for " + def)
		if SavedEquipment.is_model_scoped(def):
			var arr: Array = []
			for i in range(n):
				var dm := SavedEquipment.defaults_for_model(def, n, i)
				check(SavedEquipment.valid_for_model(def, i, dm, n), "Valid model default %s#%d" % [pair[0], i])
				check(not SavedEquipment.model_label(def, n, i).is_empty(), "Model label non-empty for %s#%d" % [pair[0], i])
				arr.append(dm)
			check(SavedEquipment.valid_saved_loadout(def, arr, n), "Valid saved array loadout for " + str(pair[0]))
		else:
			var d := SavedEquipment.defaults(def)
			check(SavedEquipment.valid(def, d, n), "Valid default dict for " + str(pair[0]))
			check(SavedEquipment.valid_saved_loadout(def, d, n), "Valid saved dict loadout for " + str(pair[0]))
			check(not SavedEquipment.model_label(def, n, 0).is_empty(), "Model label non-empty for " + str(pair[0]))
		check(SavedEquipment.points_for_loadout(def, SavedEquipment.defaults(def) if not SavedEquipment.is_model_scoped(def) else [SavedEquipment.defaults_for_model(def, n, 0)], n) >= 0, "Points lookup safe")

	# Hearthkyn Warriors: duplicate heavy / >2 heavy / >2 knife rejected; valid mix accepted.
	var hw := "40kdc:11e:leagues-of-votann:hearthkyn-warriors"
	var hw_good: Array = [
		{VotannEquipment.WARRIORS_THEYN_RANGED_FIELD: "theyns-pistol", VotannEquipment.WARRIORS_THEYN_MELEE_FIELD: "theyns-melee-weapon"},
		{VotannEquipment.WARRIORS_WARRIOR_FIELD: "magna-rail-rifle"},
		{VotannEquipment.WARRIORS_WARRIOR_FIELD: "l7-missile-launcher"},
		{VotannEquipment.WARRIORS_WARRIOR_FIELD: "plasma-knife"},
		{VotannEquipment.WARRIORS_WARRIOR_FIELD: "plasma-knife"},
	]
	for _i in range(5):
		hw_good.append({VotannEquipment.WARRIORS_WARRIOR_FIELD: "ion-blaster"})
	check(SavedEquipment.valid_saved_loadout(hw, hw_good, 10), "Valid Hearthkyn mixed specialists accepted")
	var hw_dup := hw_good.duplicate(true)
	hw_dup[2][VotannEquipment.WARRIORS_WARRIOR_FIELD] = "magna-rail-rifle"
	check(not SavedEquipment.valid_saved_loadout(hw, hw_dup, 10), "Duplicate Hearthkyn heavy weapons rejected")
	var hw_3_knives := hw_good.duplicate(true)
	hw_3_knives[5][VotannEquipment.WARRIORS_WARRIOR_FIELD] = "plasma-knife"
	check(not SavedEquipment.valid_saved_loadout(hw, hw_3_knives, 10), "More than 2 Hearthkyn plasma knives rejected")

	# Hernkyn Pioneers: duplicate wargear or heavy + wargear on same model rejected.
	var hp := "40kdc:11e:leagues-of-votann:hernkyn-pioneers"
	var hp_good: Array = [
		{VotannEquipment.PIONEERS_SPECIAL_FIELD: "hylas-rotary-cannon", VotannEquipment.PIONEERS_WARGEAR_FIELD: "none"},
		{VotannEquipment.PIONEERS_SPECIAL_FIELD: "none", VotannEquipment.PIONEERS_WARGEAR_FIELD: "multiwave-comms-array"},
		{VotannEquipment.PIONEERS_SPECIAL_FIELD: "none", VotannEquipment.PIONEERS_WARGEAR_FIELD: "rollbar-searchlight"},
	]
	check(SavedEquipment.valid_saved_loadout(hp, hp_good, 3), "Valid Hernkyn Pioneers 3-model loadout accepted")
	var hp_bad_combo := hp_good.duplicate(true)
	hp_bad_combo[0][VotannEquipment.PIONEERS_WARGEAR_FIELD] = "panspectral-scanner"
	check(not SavedEquipment.valid_saved_loadout(hp, hp_bad_combo, 3), "HYLas + Scanner on same Pioneer rejected")
	var hp_bad_dup := hp_good.duplicate(true)
	hp_bad_dup[2][VotannEquipment.PIONEERS_WARGEAR_FIELD] = "multiwave-comms-array"
	check(not SavedEquipment.valid_saved_loadout(hp, hp_bad_dup, 3), "Duplicate Multiwave Comms Array rejected")

	# Prepare materializes weapons, locks flag, Beserks 50mm base, Kapricus SMOKE keyword, Earthshakers 2 pistols.
	var unit_beserk: Dictionary = {}
	SavedEquipment.prepare(unit_beserk, "40kdc:11e:leagues-of-votann:cthonian-beserks",
		{VotannEquipment.BESERKS_BASE_MELEE_FIELD: "concussion-maul", VotannEquipment.BESERKS_GAUNTLETS_FIELD: "1", VotannEquipment.BESERKS_LAUNCHERS_FIELD: "1"}, 5, 4)
	check(bool(unit_beserk.get("votann_saved_equipment_locked", false)), "Beserk sets votann_saved_equipment_locked")
	check(absf(float(unit_beserk.get("radius", 0.0)) - 50.0 / 50.8) < 0.001, "Mole grenade launcher Beserk uses 50mm base radius")
	check(unit_beserk.ranged_weapons.size() == 1 and unit_beserk.ranged_weapons[0].id == "mole-grenade-launcher", "Mole grenade launcher prepared")

	var unit_carrier: Dictionary = {"keywords": VotannProfiles.profile("kapricus-carrier").keywords.duplicate()}
	SavedEquipment.prepare(unit_carrier, "40kdc:11e:leagues-of-votann:kapricus-carrier", {VotannEquipment.CARRIER_SMOKE_FIELD: "smoke-launcher"}, 1, 0)
	check("SMOKE" in unit_carrier.keywords, "Kapricus Carrier smoke launcher grants SMOKE keyword")

	var unit_shaker: Dictionary = {}
	SavedEquipment.prepare(unit_shaker, "40kdc:11e:leagues-of-votann:cthonian-earthshakers", {VotannEquipment.EARTHSHAKERS_ORDNANCE_FIELD: "tremor-shells"}, 2, 0)
	check(unit_shaker.ranged_weapons.size() == 3 and unit_shaker.ranged_weapons[2].id == "tremor-shells", "Earthshakers have 2 bolt pistols + tremor shells")

func _mock_votann_state() -> Dictionary:
	return {
		"turn": 1, "round": 1, "active": 1, "phase": "command", "revision": 1,
		"cp": {1: 2, 2: 2}, "events": [], "detachments": {1: "needgaard-oathband"},
		"mission": {"objectives": [
			{"id": 0, "name": "Home", "position": Vector2(-10, 0), "radius": 3.0, "controller": 1, "deployment_zone_owner": 1},
			{"id": 1, "name": "Center", "position": Vector2(0, 0), "radius": 3.0, "controller": 1, "deployment_zone_owner": -1},
			{"id": 2, "name": "Flank", "position": Vector2(0, 10), "radius": 3.0, "controller": 1, "deployment_zone_owner": -1},
		]},
		"squads": {
			1: {"name": "Warriors", "owner": 1, "faction": "Leagues of Votann", "stats": {"toughness": 5, "save_target": 4, "invulnerable_target": 0}, "enhancement_id": ""},
			3: {"name": "Hekaton", "owner": 1, "faction": "Leagues of Votann", "stats": {"toughness": 12, "save_target": 2, "invulnerable_target": 0}, "enhancement_id": ""},
			2: {"name": "Ork Boyz", "owner": 2, "faction": "Orks", "stats": {"toughness": 5, "save_target": 5, "invulnerable_target": 0}},
		},
		"units": {
			100: {"squad": 1, "owner": 1, "definition_id": "40kdc:11e:leagues-of-votann:hearthkyn-warriors", "keywords": ["LEAGUES OF VOTANN", "INFANTRY"], "wounds": 1, "max_wounds": 1, "on_battlefield": true, "position": Vector2(-10, 0), "radius": 0.56},
			300: {"squad": 3, "owner": 1, "definition_id": "40kdc:11e:leagues-of-votann:hekaton-land-fortress", "keywords": ["LEAGUES OF VOTANN", "VEHICLE"], "wounds": 16, "max_wounds": 16, "on_battlefield": true, "position": Vector2(-12, 0), "radius": 1.18, "ranged_weapons": []},
			200: {"squad": 2, "owner": 2, "definition_id": "40kdc:11e:orks:boyz", "keywords": ["ORKS", "INFANTRY"], "wounds": 1, "max_wounds": 1, "on_battlefield": true, "position": Vector2(0, 0), "radius": 0.63},
		},
	}

func _test_prioritised_efficiency_and_modes() -> void:
	var st := _mock_votann_state()
	VotannRules.enable(st, {1: "needgaard-oathband"})
	check(VotannRules.yield_points(st, 1) == 0, "Starts at 0 YP")
	check(VotannRules.efficiency_mode(st, 1) == VotannRules.MODE_HOSTILE, "Starts battle in Hostile Acquisition")
	check(VotannRules.hit_bonus(st, 1, 100, 2, false) == 1, "Hostile Acquisition grants +1 Hit vs enemy within objective")
	check(VotannRules.can_reroll_advance(st, 1) and VotannRules.can_reroll_charge(st, 1), "Hostile Acquisition enables Advance and Charge re-rolls")
	check(Stratagems.open_roll(st, 1, 1, "after_advance_roll", [2]), "Stratagems.open_roll opens on Hostile Acquisition Advance")
	st.stratagems.pending = {}

	# Round 1 end_command: only +1 for DZ objective (max 1 in R1)
	VotannRules.end_command(st)
	check(VotannRules.yield_points(st, 1) == 1, "Round 1 Command gains +1 YP from DZ objective")
	check(VotannRules.efficiency_mode(st, 1) == VotannRules.MODE_HOSTILE, "1 YP < 7 keeps Hostile Acquisition")

	# Round 2 & 3 end_command: +4 each (+1 DZ, +1 >=1 non-DZ, +1 >=2 non-DZ, +1 more than opp) -> reaches 9 YP -> Fortify Takeover!
	st.round = 2
	st.turn = 3
	VotannRules.end_command(st)
	check(VotannRules.yield_points(st, 1) == 5, "Round 2 Command gains +4 YP -> 5 YP")
	check(VotannRules.efficiency_mode(st, 1) == VotannRules.MODE_HOSTILE, "5 YP < 7 stays Hostile Acquisition")
	st.round = 3
	st.turn = 5
	VotannRules.end_command(st)
	check(VotannRules.yield_points(st, 1) == 9, "Round 3 Command gains +4 YP -> 9 YP")
	check(VotannRules.efficiency_mode(st, 1) == VotannRules.MODE_FORTIFY, "9 YP >= 7 switches to Fortify Takeover")
	check(VotannRules.hit_bonus(st, 1, 100, 2, false) == 1, "Fortify Takeover grants +1 Hit from controlled objective")
	check(VotannRules.defender_wound_modifier(st, 1, 8, 5) == -1, "Fortify Takeover applies -1 Wound when S > T on Infantry")
	check(VotannRules.defender_wound_modifier(st, 1, 5, 5) == 0, "No -1 Wound when S == T")
	check(VotannRules.defender_wound_modifier(st, 3, 18, 12) == 0, "Fortify Takeover excludes VEHICLE from -1 Wound")

	# Spending YP mid-turn down to 6 keeps Fortify Takeover until next own Command phase!
	var spend := VotannRules.spend_yield_points(st, 1, 3, "test spend")
	check(bool(spend.get("ok", false)) and VotannRules.yield_points(st, 1) == 6, "Spent 3 YP leaving 6 YP")
	check(VotannRules.efficiency_mode(st, 1) == VotannRules.MODE_FORTIFY, "Mode does NOT drop mid-turn when spending below 7 YP")
	# Next turn when active == 2 (opponent's Command phase), mode must NOT flip!
	st.active = 2
	st.mission.objectives = []
	VotannRules.end_command(st)
	check(VotannRules.efficiency_mode(st, 1) == VotannRules.MODE_FORTIFY, "Opponent Command phase does not flip Votann mode")
	# Own next Command phase with 6 YP < 7 flips back to Hostile Acquisition!
	st.active = 1
	VotannRules.end_command(st)
	check(VotannRules.efficiency_mode(st, 1) == VotannRules.MODE_HOSTILE, "Own Command phase < 7 YP restores Hostile Acquisition")

func _test_needgaard_enhancements_and_stratagems() -> void:
	var st := _mock_votann_state()
	VotannRules.enable(st, {1: "needgaard-oathband"})
	st.squads[1].enhancement_id = "oathbound-speculator"
	check(VotannRules.wound_reroll(st, 1, "autoch-pattern-bolter", false) == "ones", "Oathbound Speculator re-rolls Wound 1s passively")
	VotannRules.gain_yield_points(st, 1, 8)
	st.phase = "shooting"
	var act_os := VotannRules.activate_enhancement(st, "oathbound-speculator", 100)
	check(act_os.get("error", "").is_empty() and VotannRules.attacker_wound_modifier(st, 1) == 1, "Oathbound Speculator spends 3YP for +1 Wound")

	# Iron Ambassador requires Autoch-pattern combi-bolter
	st.squads[1].enhancement_id = "iron-ambassador"
	check(not VotannRules.activate_enhancement(st, "iron-ambassador", 100, {"yp": 2}).get("error", "").is_empty(), "Iron Ambassador rejects model without combi-bolter")
	st.units[100].ranged_weapons = [{"id": "autoch-pattern-combi-bolter", "profiles": {"standard": {"damage": 1}}}]
	var act_ia := VotannRules.activate_enhancement(st, "iron-ambassador", 100, {"yp": 2})
	check(act_ia.get("error", "").is_empty() and int(act_ia.get("damage_bonus", 0)) == 2, "Iron Ambassador spends 2 YP on combi-bolter bearer")
	var sample_prof := {"damage": 1, "ap": 0, "keywords": {}}
	VotannRules.apply_weapon_bonuses(st, 1, 100, 2, false, sample_prof)
	check(int(sample_prof.damage) == 3, "Iron Ambassador adds spent YP to Damage")

	# Ancestral Crest: 1YP for -1 CP Command Re-roll discount
	st.squads[1].enhancement_id = "ancestral-crest"
	var act_ac := VotannRules.activate_enhancement(st, "ancestral-crest", 100)
	check(act_ac.get("error", "").is_empty() and VotannRules.stratagem_cp_discount(st, 1, 1, "command-reroll") == 1, "Ancestral Crest discounts Command Re-roll by 1 CP")

	# Dead Reckoning: +1 YP at end_turn if 0 YP spent this turn
	st.turn = 2
	st.squads[1].enhancement_id = "dead-reckoning"
	st.units[100].keywords = ["LEAGUES OF VOTANN", "INFANTRY", "CHARACTER"]
	var yp_before := VotannRules.yield_points(st, 1)
	VotannRules.end_turn(st)
	check(VotannRules.yield_points(st, 1) == yp_before + 1, "Dead Reckoning grants +1 YP at end of turn when 0 YP spent")

	# Martial Leverage via DeadlyDemise.begin when enemy squad 2 is destroyed
	st.units[200].wounds = 0
	var yp_pre_kill := VotannRules.yield_points(st, 1)
	DeadlyDemise.begin(st, [200], _roller_seq([4]))
	check(VotannRules.yield_points(st, 1) == yp_pre_kill + 1, "Martial Leverage grants +1 YP when enemy unit destroyed")

	# Needgaârd Stratagems: Fortify Takeover gating + effects
	VotannRules.gain_yield_points(st, 1, 6) # Ensure >= 7 YP for Fortify Takeover on Command phase
	st.cp[1] = 10
	check(not VotannRules.activate_stratagem(st, "void-hardened", 1).get("error", "").is_empty(), "Void Hardened rejected while in Hostile Acquisition")
	st.votann.efficiency_modes[1] = VotannRules.MODE_FORTIFY
	var vh := VotannRules.activate_stratagem(st, "void-hardened", 1)
	check(vh.get("error", "").is_empty(), "Void Hardened succeeds in Fortify Takeover")
	var vh_prof := {"ap": -2, "damage": 1, "keywords": {}}
	VotannRules.apply_weapon_bonuses(st, 2, 200, 1, false, vh_prof)
	check(int(vh_prof.ap) == -1, "Void Hardened worsens AP from -2 to -1")

	st.phase = "shooting"
	var anc := VotannRules.activate_stratagem(st, "ancestral-sentence", 1, {"spend_yp": true})
	check(anc.get("error", "").is_empty() and int(anc.yp_spent) == 3, "Ancestral Sentence spends 3 YP")
	var anc_prof := {"ap": 0, "damage": 1, "keywords": {}}
	VotannRules.apply_weapon_bonuses(st, 1, 100, 2, false, anc_prof)
	check(int(anc_prof.keywords.get("sustained-hits", 0)) == 2, "Ancestral Sentence w/ YP grants Sustained Hits 2")

	var hm := VotannRules.activate_stratagem(st, "huntrs-mark", 1)
	check(hm.get("error", "").is_empty() and VotannRules.hit_reroll(st, 1, 100, 2, false) == "ones" and VotannRules.wound_reroll(st, 1, "any", false) == "ones", "Huntr's Mark grants Hit 1s & Wound 1s re-rolls")

	st.phase = "fight"
	var hon := VotannRules.activate_stratagem(st, "honour-of-the-hold", 1, {"spend_yp": true, "target_squad": 2})
	check(hon.get("error", "").is_empty(), "Honour of the Hold succeeds")
	var hon_prof := {"ap": -1, "damage": 1, "keywords": {}}
	VotannRules.apply_weapon_bonuses(st, 1, 100, 2, true, hon_prof)
	check(int(hon_prof.ap) == -3, "Honour of the Hold w/ 3YP improves melee AP by 2")

	var or_res := VotannRules.activate_stratagem(st, "ordered-retreat", 1)
	check(or_res.get("error", "").is_empty() and VotannRules.ordered_retreat_active(st, 1), "Ordered Retreat enables Fall Back shoot & charge")

	var rr_res := VotannRules.activate_stratagem(st, "reactive-reprisal", 1, {"target_squad": 2})
	check(rr_res.get("error", "").is_empty() and int(rr_res.cp_spent) == 2, "Reactive Reprisal costs 2 CP in Fortify Takeover")

func _test_datasheet_abilities_and_retinues() -> void:
	check(VotannRules.conversion_critical_applies({}, "sp-conversion-beamer", 12.5, false), "Conversion active at >12 inches")
	check(not VotannRules.conversion_critical_applies({}, "sp-conversion-beamer", 12.0, false), "Conversion inactive at <=12 inches")
	check(VotannRules.overcharge_hazard_modifier("transmatter-inverter", "overcharge") == -2, "Overcharge applies -2 to Hazardous")
	check(VotannRules.overcharge_hazard_modifier("transmatter-inverter", "full-charge") == 0, "Full charge does not apply Overcharge -2")

	# Grimnyr CORVs & Brôkhyr Iron-master E-COGs destruction when leader dies (Assistant survives!)
	var st := {
		"turn": 1, "round": 1, "active": 1, "phase": "shooting", "cp": {1: 2, 2: 2}, "events": [],
		"squads": {
			1: {"name": "Grimnyr", "owner": 1, "faction": "Leagues of Votann", "attached": true},
			3: {"name": "Iron-master", "owner": 1, "faction": "Leagues of Votann"},
		},
		"units": {
			100: {"squad": 1, "owner": 1, "definition_id": "40kdc:11e:leagues-of-votann:grimnyr", "votann_model_role": "grimnyr", "keywords": ["LEAGUES OF VOTANN", "PSYKER"], "wounds": 0, "on_battlefield": false},
			101: {"squad": 1, "owner": 1, "definition_id": "40kdc:11e:leagues-of-votann:grimnyr", "votann_model_role": "corv", "keywords": ["LEAGUES OF VOTANN", "CORV"], "wounds": 1, "on_battlefield": true},
			102: {"squad": 1, "owner": 1, "definition_id": "40kdc:11e:leagues-of-votann:grimnyr", "votann_model_role": "corv", "keywords": ["LEAGUES OF VOTANN", "CORV"], "wounds": 1, "on_battlefield": true},
			300: {"squad": 3, "owner": 1, "definition_id": "40kdc:11e:leagues-of-votann:brokhyr-iron-master", "votann_model_role": "iron-master", "keywords": ["LEAGUES OF VOTANN", "IRON-MASTER"], "wounds": 0, "on_battlefield": false},
			301: {"squad": 3, "owner": 1, "definition_id": "40kdc:11e:leagues-of-votann:brokhyr-iron-master", "votann_model_role": "assistant", "keywords": ["LEAGUES OF VOTANN", "IRONKIN ASSISTANT"], "wounds": 1, "on_battlefield": true},
			302: {"squad": 3, "owner": 1, "definition_id": "40kdc:11e:leagues-of-votann:brokhyr-iron-master", "votann_model_role": "ecog-pistol", "keywords": ["LEAGUES OF VOTANN", "E-COG"], "wounds": 1, "on_battlefield": true},
			303: {"squad": 3, "owner": 1, "definition_id": "40kdc:11e:leagues-of-votann:brokhyr-iron-master", "votann_model_role": "ecog-torch", "keywords": ["LEAGUES OF VOTANN", "E-COG"], "wounds": 1, "on_battlefield": true},
		},
	}
	var extra := VotannRules.handle_leader_retinue_destroyed(st, [100, 300])
	check(101 in extra and 102 in extra and st.units[101].wounds == 0, "CORVs destroyed when Grimnyr is destroyed")
	check(302 in extra and 303 in extra and st.units[302].wounds == 0, "E-COGs destroyed when Brôkhyr Iron-master is destroyed")
	check(int(st.units[301].wounds) == 1 and 301 not in extra, "Ironkin Assistant survives Brôkhyr Iron-master destruction")

func _test_army_legality_and_rosters() -> void:
	var digest := VotannProfiles.digest()
	var valid_list := Roster.new_list("11e", "Leagues of Votann", "incursion", 1000)
	valid_list.name = "Needgaârd Draft"
	valid_list.catalog_digest = digest
	var warrior_ids: Array[String] = []
	var warrior_equip: Dictionary = {}
	for c_idx in range(3):
		var cid := "hw-%d" % c_idx
		warrior_ids.append(cid)
		for m_idx in range(10):
			warrior_equip["%s:model:%d" % [cid, m_idx]] = VotannEquipment.defaults_for_model(VotannEquipment.HEARTHKYN_WARRIORS, 10, m_idx)
	var sag_equip: Dictionary = {}
	var sag_ids: Array[String] = []
	for c_idx in range(4):
		var cid := "sag-%d" % c_idx
		sag_ids.append(cid)
		sag_equip[cid + ":model:0"] = VotannEquipment.defaults(VotannEquipment.SAGITAUR)
	valid_list.entries = [
		{"unit_id": VotannEquipment.KAHL, "name": "Kâhl", "edition": "11e", "faction": "Leagues of Votann", "role": "Characters", "models": 1, "copies": 1, "cost": 65, "copy_instance_ids": ["kahl-0"], "source_digest": digest, "enhancement_id": "iron-ambassador", "model_equipment_by_id": {"kahl-0:model:0": VotannEquipment.defaults(VotannEquipment.KAHL)}},
		{"unit_id": VotannEquipment.HEARTHKYN_WARRIORS, "name": "Hearthkyn Warriors", "edition": "11e", "faction": "Leagues of Votann", "role": "Battleline", "models": 10, "copies": 3, "cost": 90, "copy_instance_ids": warrior_ids, "source_digest": digest, "model_equipment_by_id": warrior_equip},
		{"unit_id": VotannEquipment.SAGITAUR, "name": "Sagitaur", "edition": "11e", "faction": "Leagues of Votann", "role": "Dedicated Transports", "models": 1, "copies": 4, "cost": 85, "fourth_plus_cost": 95, "copy_instance_ids": sag_ids, "source_digest": digest, "model_equipment_by_id": sag_equip},
	]
	var legal := ArmyLegality.evaluate_draft(valid_list, {"detachment_id": "needgaard-oathband"})
	check(bool(legal.get("valid", false)), "Needgaârd Oathband roster valid in ArmyLegality (err: %s)" % str(legal.get("errors", [])))

	var bad_enh_list := valid_list.duplicate(true)
	bad_enh_list.entries[0] = {"unit_id": "40kdc:11e:leagues-of-votann:grimnyr", "name": "Grimnyr", "edition": "11e", "faction": "Leagues of Votann", "role": "Characters", "models": 3, "copies": 1, "cost": 65, "source_digest": digest, "enhancement_id": "iron-ambassador"}
	var illegal := ArmyLegality.evaluate_draft(bad_enh_list, {"detachment_id": "needgaard-oathband"})
	check(not bool(illegal.get("valid", true)), "Iron Ambassador rejected on Grimnyr without Autoch-pattern combi-bolter")

func _test_prepared_training_and_combat() -> void:
	var selections := {
		1: {
			"schema_version": 2,
			"faction": "Leagues of Votann",
			"category": "incursion",
			"points_limit": 1000,
			"entries": [
				{"definition_id": "40kdc:11e:leagues-of-votann:uthar-the-destined", "models": 1, "copies": 1},
				{"definition_id": "40kdc:11e:leagues-of-votann:grimnyr", "models": 3, "copies": 1},
				{"definition_id": "40kdc:11e:leagues-of-votann:brokhyr-iron-master", "models": 5, "copies": 1},
				{"definition_id": "40kdc:11e:leagues-of-votann:brokhyr-thunderkyn", "models": 3, "copies": 1,
					"saved_model_loadouts": [{VotannEquipment.THUNDERKYN_WEAPON_FIELD: "sp-conversion-beamer"}]},
				{"definition_id": "40kdc:11e:leagues-of-votann:kapricus-carrier", "models": 1, "copies": 1,
					"saved_model_loadouts": [{VotannEquipment.CARRIER_SMOKE_FIELD: "smoke-launcher"}]},
				{"definition_id": "40kdc:11e:leagues-of-votann:hernkyn-yaegirs", "models": 10, "copies": 1},
				{"definition_id": "40kdc:11e:leagues-of-votann:ironkin-steeljacks-with-heavy-volkanite-disintegrators", "models": 3, "copies": 1},
			],
		},
		2: {
			"schema_version": 2,
			"faction": "Orks",
			"category": "incursion",
			"points_limit": 1000,
			"entries": [
				{"definition_id": "40kdc:11e:orks:boyz", "models": 10, "copies": 1},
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
		"votann_detachment": "needgaard-oathband",
	}, selections, true)
	check(st.get("error", "").is_empty(), "Data-free PreparedTraining match created for Leagues of Votann vs Orks (err: %s)" % str(st.get("error", "")))
	if not st.get("error", "").is_empty():
		return

	check(VotannRules.is_votann_player(st, 1), "Player 1 recognized as Leagues of Votann")
	check(VotannRules.efficiency_mode(st, 1) == VotannRules.MODE_HOSTILE, "Match starts with Hostile Acquisition")

	# Verify Grimnyr 3 models (1 Grimnyr 40mm W4 + 2 CORVs 25mm W1) & Iron-master 5 models (32mm W4 + 28.5mm W1 + 3x25mm W1)
	var grim_models: Array[int] = []
	var im_models: Array[int] = []
	var tk_sq := -1
	var carrier_model := -1
	var yaegir_sq := -1
	var sj_sq := -1
	var boyz_sq := -1
	for m: int in st.units:
		var u: Dictionary = st.units[m]
		var slug := str(u.definition_id).get_slice(":", 3)
		if slug == "grimnyr": grim_models.append(m)
		elif slug == "brokhyr-iron-master": im_models.append(m)
		elif slug == "brokhyr-thunderkyn": tk_sq = int(u.squad)
		elif slug == "kapricus-carrier": carrier_model = m
		elif slug == "hernkyn-yaegirs": yaegir_sq = int(u.squad)
		elif slug == "ironkin-steeljacks-with-heavy-volkanite-disintegrators": sj_sq = int(u.squad)
		elif slug == "boyz": boyz_sq = int(u.squad)
	grim_models.sort()
	im_models.sort()
	check(grim_models.size() == 3 and st.units[grim_models[0]].max_wounds == 4 and st.units[grim_models[1]].max_wounds == 1, "Grimnyr has W4 + W1 CORVs")
	check(im_models.size() == 5 and st.units[im_models[0]].max_wounds == 4 and absf(float(st.units[im_models[1]].radius) - 28.5 / 50.8) < 0.001, "Iron-master has 32mm W4 + 28.5mm Assistant W1 + 25mm E-COGs")
	check("SMOKE" in st.units[carrier_model].keywords and bool(st.units[carrier_model].get("votann_saved_equipment_locked", false)), "Kapricus Carrier smoke keyword and lock applied")
	check(not TransportRules.eligibility_error(st, carrier_model, yaegir_sq, false).is_empty(), "10 Yaegirs > Kapricus Carrier 5-model capacity without splitting")
	check(VotannRules.overwatch_hit_threshold(st, sj_sq) == 5, "Purge Response hits Overwatch on 5+ in Hostile Acquisition")
	st.votann.efficiency_modes[1] = VotannRules.MODE_FORTIFY
	check(VotannRules.overwatch_hit_threshold(st, sj_sq) == 4, "Purge Response hits Overwatch on 4+ in Fortify Takeover")

	# Position Thunderkyn >12 inches from Boyz (outside Central ruin) and verify Conversion Crit Hit on 4+ in AttackPlan
	var tk_model := -1
	var tk_idx := 0
	var boyz_idx := 0
	for m: int in st.units:
		if int(st.units[m].squad) == tk_sq:
			st.units[m].on_battlefield = true
			st.units[m].position = Vector2(-10.0 + float(tk_idx) * 2.0, -15.0)
			tk_idx += 1
			if tk_model < 0: tk_model = m
		elif int(st.units[m].squad) == boyz_sq:
			st.units[m].on_battlefield = true
			st.units[m].position = Vector2(8.0 + float(boyz_idx % 5) * 1.5, -15.0 + float(int(boyz_idx / 5)) * 1.5)
			boyz_idx += 1
	st.active = 1
	st.phase = "shooting"
	var entries := [{"model": tk_model, "weapon": "sp-conversion-beamer", "profile": "standard", "target": boyz_sq, "amount": 1}]
	var plan := AttackPlan.prepare(st, tk_sq, false, entries, false, -1, false)
	check(plan.get("error", "").is_empty(), "Thunderkyn SP conversion beamer AttackPlan prepared (err: %s)" % str(plan.get("error", "")))
	if plan.get("error", "").is_empty():
		check(int(plan.batches[0].context.get("critical_hit_threshold", 6)) == 4, "Conversion sets Critical Hit threshold to 4+ at >12 inches")
