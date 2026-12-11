extends SceneTree

const AllyRules = preload("res://scripts/edition_11/ally_rules.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const Capabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const Roster = preload("res://scripts/army_roster.gd")
const TrainingRoster = preload("res://scripts/edition_11/training_roster.gd")
const Prepared = preload("res://scripts/edition_11/prepared_training.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const ChaosKnightsRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")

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

func _sel(faction: String, category: String, points_limit: int, entries: Array, allow_allies: bool = true) -> Dictionary:
	var s := {
		"schema_version": 2,
		"faction": faction,
		"category": category,
		"points_limit": points_limit,
		"entries": entries,
	}
	if allow_allies:
		s.allow_allies = true
	return s

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. Valid Freeblades: Space Marines + 1 TITANIC (Knight Paladin) in Strike Force (2000 pts)
	var sm_captain := _entry("40kdc:11e:adeptus-astartes:captain", 1, 1)
	var sm_intercessors := _entry("40kdc:11e:adeptus-astartes:intercessor-squad", 5, 1)
	var ik_paladin := _entry("40kdc:11e:imperial-knights:knight-paladin", 1, 1)
	var valid_titanic := ArmyLegality.evaluate_selection(
		_sel("Space Marines", "strike_force", 2000, [sm_captain, sm_intercessors, ik_paladin]),
		{"detachment_id": "gladius"}
	)
	check(bool(valid_titanic.get("valid", false)), "Space Marines + 1 TITANIC Freeblade is legal in 11e: " + str(valid_titanic.get("errors", [])))
	var has_allies_check := false
	for chk: Dictionary in valid_titanic.get("checks", []):
		if str(chk.get("id", "")) == "ALLIES_CONTRACT" and bool(chk.get("ok", false)):
			has_allies_check = true
	check(has_allies_check, "ArmyLegality emits passing ALLIES_CONTRACT check for Freeblades")

	# 2. Valid Freeblades: Grey Knights + 3 ARMIGER models
	var gk_bro_cap := _entry("40kdc:11e:grey-knights:brother-captain", 1, 1)
	var ik_warglaive := _entry("40kdc:11e:imperial-knights:armiger-warglaive", 1, 2)
	var ik_helverin := _entry("40kdc:11e:imperial-knights:armiger-helverin", 1, 1)
	var valid_armigers := ArmyLegality.evaluate_selection(
		_sel("Grey Knights", "incursion", 1000, [gk_bro_cap, ik_warglaive, ik_helverin]),
		{"detachment_id": FactionRegistry.default_detachment("Grey Knights")}
	)
	check(bool(valid_armigers.get("valid", false)), "Grey Knights + 3 Armiger Freeblades is legal: " + str(valid_armigers.get("errors", [])))

	# 3. Valid Freeblades: Adeptus Custodes + 1 Armiger
	var ac_shield_cap := _entry("40kdc:11e:adeptus-custodes:shield-captain", 1, 1)
	var valid_custodes := ArmyLegality.evaluate_selection(
		_sel("Adeptus Custodes", "incursion", 1000, [ac_shield_cap, _entry("40kdc:11e:imperial-knights:armiger-helverin", 1, 1)]),
		{"detachment_id": FactionRegistry.default_detachment("Adeptus Custodes")}
	)
	check(bool(valid_custodes.get("valid", false)), "Adeptus Custodes + 1 Armiger Freeblade is legal: " + str(valid_custodes.get("errors", [])))

	# 4. Invalid Freeblades: mixing TITANIC + ARMIGER
	var mixed_ik := ArmyLegality.evaluate_selection(
		_sel("Space Marines", "strike_force", 2000, [sm_captain, ik_paladin, ik_helverin]),
		{"detachment_id": "gladius"}
	)
	check(not bool(mixed_ik.get("valid", false)) and "not both" in str(mixed_ik.get("error", "")), "Freeblades rejects combining TITANIC + ARMIGER: " + str(mixed_ik.get("error", "")))

	# 5. Invalid Freeblades: > 3 ARMIGER models
	var too_many_armigers := ArmyLegality.evaluate_selection(
		_sel("Space Marines", "strike_force", 2000, [sm_captain, _entry("40kdc:11e:imperial-knights:armiger-warglaive", 1, 3), _entry("40kdc:11e:imperial-knights:armiger-helverin", 1, 1)]),
		{"detachment_id": "gladius"}
	)
	check(not bool(too_many_armigers.get("valid", false)) and "up to 3" in str(too_many_armigers.get("error", "")), "Freeblades rejects 4 ARMIGER models: " + str(too_many_armigers.get("error", "")))

	# 6. Invalid Freeblades: Allied Character Knight cannot satisfy Warlord requirement alone
	var ally_only_warlord := ArmyLegality.evaluate_selection(
		_sel("Space Marines", "incursion", 1000, [sm_intercessors, ik_paladin]),
		{"detachment_id": "gladius"}
	)
	check(not bool(ally_only_warlord.get("valid", false)) and "Warlord-eligible" in str(ally_only_warlord.get("errors", [])), "Allied Knight Character does not satisfy Warlord requirement: " + str(ally_only_warlord.get("errors", [])))

	# 7. Invalid Freeblades: Allied unit cannot be given Enhancements
	var ally_enh := ArmyLegality.evaluate_selection(
		_sel("Space Marines", "strike_force", 2000, [sm_captain, _entry("40kdc:11e:imperial-knights:knight-paladin", 1, 1, "bearer-of-the-evanescent-ion")]),
		{"detachment_id": "gladius"}
	)
	check(not bool(ally_enh.get("valid", false)) and "Enhancement" in str(ally_enh.get("error", "")), "Allied Knight cannot be given Enhancements: " + str(ally_enh.get("error", "")))

	# 8. Invalid super-faction: Imperial Knights into Necrons (Xenos)
	var necron_lord := _entry("40kdc:11e:necrons:overlord", 1, 1)
	var xenos_ik := ArmyLegality.evaluate_selection(
		_sel("Necrons", "incursion", 1000, [necron_lord, ik_helverin]),
		{"detachment_id": "awakened-dynasty"}
	)
	check(not bool(xenos_ik.get("valid", false)) and "IMPERIUM" in str(xenos_ik.get("error", "")), "Freeblades rejects non-IMPERIUM primary faction Necrons: " + str(xenos_ik.get("error", "")))

	# 9. Valid Dreadblades: Emperor's Children + 1 TITANIC Chaos Knight OR up to 3 War Dogs
	var ec_lord := _entry("40kdc:11e:emperors-children:lord-exultant", 1, 1)
	var ck_abominant := _entry("40kdc:11e:chaos-knights:knight-abominant", 1, 1)
	var ck_brigand := _entry("40kdc:11e:chaos-knights:war-dog-brigand", 1, 2)
	var ck_karnivore := _entry("40kdc:11e:chaos-knights:war-dog-karnivore", 1, 1)
	var valid_ck_titanic := ArmyLegality.evaluate_selection(
		_sel("Emperor's Children", "incursion", 1000, [ec_lord, ck_abominant]),
		{"detachment_id": "mercurial-host"}
	)
	check(bool(valid_ck_titanic.get("valid", false)), "Emperor's Children + 1 TITANIC Dreadblade is legal: " + str(valid_ck_titanic.get("errors", [])))

	var valid_ck_wardogs := ArmyLegality.evaluate_selection(
		_sel("Emperor's Children", "incursion", 1000, [ec_lord, ck_brigand, ck_karnivore]),
		{"detachment_id": "mercurial-host"}
	)
	check(bool(valid_ck_wardogs.get("valid", false)), "Emperor's Children + 3 War Dog Dreadblades is legal: " + str(valid_ck_wardogs.get("errors", [])))

	# 10. Invalid Dreadblades: 4 War Dogs, mixing Titanic + War Dog, or Chaos Knights in Space Marines
	var too_many_wardogs := ArmyLegality.evaluate_selection(
		_sel("Emperor's Children", "strike_force", 2000, [ec_lord, _entry("40kdc:11e:chaos-knights:war-dog-brigand", 1, 3), ck_karnivore]),
		{"detachment_id": "mercurial-host"}
	)
	check(not bool(too_many_wardogs.get("valid", false)) and "up to 3" in str(too_many_wardogs.get("error", "")), "Dreadblades rejects 4 War Dog models: " + str(too_many_wardogs.get("error", "")))

	var sm_chaos := ArmyLegality.evaluate_selection(
		_sel("Space Marines", "incursion", 1000, [sm_captain, ck_karnivore]),
		{"detachment_id": "gladius"}
	)
	check(not bool(sm_chaos.get("valid", false)) and "CHAOS" in str(sm_chaos.get("error", "")), "Dreadblades rejects non-CHAOS primary faction Space Marines: " + str(sm_chaos.get("error", "")))

	# 11. evaluate_draft & TrainingRoster.inspect round-trip with saved roster
	var draft := Roster.new_list("11e", "Space Marines", "incursion", 1000)
	draft.allow_allies = true
	draft.entries.append({"unit_id": "40kdc:11e:adeptus-astartes:captain", "name": "Captain", "edition": "11e", "faction": "Space Marines", "role": "Character", "models": 1, "cost": 80, "copies": 1, "source_digest": "test"})
	draft.entries.append({"unit_id": "40kdc:11e:imperial-knights:armiger-helverin", "name": "Armiger Helverin", "edition": "11e", "faction": "Imperial Knights", "role": "Other units", "models": 1, "cost": 140, "copies": 2, "source_digest": "test"})
	var draft_eval := ArmyLegality.evaluate_draft(draft, {"detachment_id": "gladius"})
	check(bool(draft_eval.get("valid", false)), "evaluate_draft validates Space Marines + Armiger Helverin draft: " + str(draft_eval.get("errors", [])))
	var inspected := TrainingRoster.inspect(draft, {"marine_detachment": "gladius"}, true)
	check(str(inspected.get("error", "")).is_empty(), "TrainingRoster.inspect admits Space Marines + Freeblades draft: " + str(inspected.get("error", "")))

	# 12. Assigned Agents & Daemonic Pact unlocked in M3 Wave 1; Brood Brothers stub still fails closed
	var agents_res := Capabilities.resolve("Imperial Agents", "40kdc:11e:imperial-agents:inquisitor", true)
	check(str(agents_res.get("error", "")).is_empty(), "Imperial Agents resolves cleanly after Wave 1 admission: " + str(agents_res.get("error", "")))
	var agents_allies := ArmyLegality.evaluate_selection(
		_sel("Space Marines", "incursion", 1000, [
			sm_captain,
			_entry("40kdc:11e:imperial-agents:vindicare-assassin", 1, 1),
			_entry("40kdc:11e:imperial-agents:inquisitorial-agents", 6, 1),
		]),
		{"detachment_id": "gladius"}
	)
	check(bool(agents_allies.get("valid", false)), "Space Marines + Assigned Agents (1 Character 125 pts + 1 Retinue 60 pts) is legal: " + str(agents_allies.get("errors", [])))
	var too_many_ia_chars := ArmyLegality.evaluate_selection(
		_sel("Space Marines", "incursion", 1000, [
			sm_captain,
			_entry("40kdc:11e:imperial-agents:vindicare-assassin", 1, 1),
			_entry("40kdc:11e:imperial-agents:callidus-assassin", 1, 1),
		]),
		{"detachment_id": "gladius"}
	)
	check(not bool(too_many_ia_chars.get("valid", true)) and "CHARACTER" in str(too_many_ia_chars.get("error", "")), "Assigned Agents enforces Incursion 1-Character cap")

	var bad_god_daemons := AllyRules.evaluate_allies("Emperor's Children", "incursion", 1000, true, [
		{"definition_id": "40kdc:11e:chaos-daemons:bloodletters", "entry_faction": "Chaos Daemons", "unit_name": "Bloodletters", "keywords": ["INFANTRY", "BATTLELINE", "LEGIONES DAEMONICA", "CHAOS", "KHORNE"], "models": 10, "copies": 1, "enhancement_id": "", "points": 110}
	], 500)
	check(not bool(bad_god_daemons.get("valid", true)) and "SLAANESH" in str(bad_god_daemons.get("errors", [])), "Daemonic Pact rejects KHORNE Daemon ally in Emperor's Children")
	var valid_slaanesh_daemons := ArmyLegality.evaluate_selection(
		_sel("Emperor's Children", "incursion", 1000, [
			ec_lord,
			_entry("40kdc:11e:chaos-daemons:chaos-daemons-daemonettes", 10, 1),
		]),
		{"detachment_id": "mercurial-host"}
	)
	check(bool(valid_slaanesh_daemons.get("valid", false)), "Emperor's Children + Daemonettes (Slaanesh Battleline <= 250 pts) is legal: " + str(valid_slaanesh_daemons.get("errors", [])))

	var gsc_pat := _entry("40kdc:11e:genestealer-cults:patriarch", 1, 1)
	var valid_brood := ArmyLegality.evaluate_selection(
		_sel("Genestealer Cults", "incursion", 1000, [
			gsc_pat,
			_entry("40kdc:11e:astra-militarum:cadian-shock-troops", 10, 1),
		]),
		{"detachment_id": FactionRegistry.default_detachment("Genestealer Cults")}
	)
	check(bool(valid_brood.get("valid", false)), "Genestealer Cults + Cadian Shock Troops (Brood Brothers <= 250 pts) is legal: " + str(valid_brood.get("errors", [])))
	var too_many_brood := ArmyLegality.evaluate_selection(
		_sel("Genestealer Cults", "incursion", 1000, [
			gsc_pat,
			_entry("40kdc:11e:astra-militarum:rogal-dorn-battle-tank", 1, 1),
		]),
		{"detachment_id": FactionRegistry.default_detachment("Genestealer Cults")}
	)
	check(not bool(too_many_brood.get("valid", true)) and "Brood Brothers Auxilia" in str(too_many_brood.get("errors", [])), "Brood Brothers Auxilia rejects > 250 pts in Incursion")
	var wrong_primary_brood := ArmyLegality.evaluate_selection(
		_sel("Space Marines", "incursion", 1000, [
			sm_captain,
			_entry("40kdc:11e:astra-militarum:cadian-shock-troops", 10, 1),
		]),
		{"detachment_id": "gladius"}
	)
	check(not bool(wrong_primary_brood.get("valid", true)) and "Genestealer Cults" in str(wrong_primary_brood.get("errors", [])), "Brood Brothers Auxilia rejects non-GSC primary faction")

	# 13. Builder filter helper check
	check(not AllyRules.unit_allowed_in_builder("11e", "Space Marines", "Imperial Knights", false, ["IMPERIAL KNIGHTS", "ARMIGER"]), "Freeblades hidden in builder when allow_allies=false")
	check(AllyRules.unit_allowed_in_builder("11e", "Space Marines", "Imperial Knights", true, ["IMPERIAL KNIGHTS", "ARMIGER"]), "Armiger visible in builder for Space Marines when allow_allies=true")
	check(not AllyRules.unit_allowed_in_builder("11e", "Space Marines", "Imperial Knights", true, ["IMPERIAL KNIGHTS", "SIR HEKHTUR"]), "Sir Hekhtur filtered out of builder ally picker")
	check(not AllyRules.unit_allowed_in_builder("11e", "Space Marines", "Orks", true, ["INFANTRY", "ORKS"]), "Non-ally Orks filtered out for Space Marines in 11e builder")

	# 14. Runtime execution gate: PreparedTraining + excluded faction bonus + Warlord guard
	var match_options := {
		"enforce_full_legality": true,
		"legality_mode": "matched_play",
		"combat_doctrines": true,
		"unit_abilities": true,
		"marine_detachment": "gladius",
		"marine_detachments": {1: "gladius", 2: "gladius"},
		"emperors_children_detachment": "mercurial-host",
	}
	var p1_sel := _sel("Space Marines", "strike_force", 2000, [sm_captain, ik_paladin])
	var p2_sel := _sel("Emperor's Children", "strike_force", 2000, [ec_lord, ck_karnivore])
	var state := Prepared.initial_state(match_options, {1: p1_sel, 2: p2_sel})
	check(not state.has("error"), "PreparedTraining initializes allied match cleanly: " + str(state.get("error", "")))
	if not state.has("error"):
		var ik_model := -1
		var sm_model := -1
		var ck_model := -1
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.get("owner", -1)) == 1 and ImperialKnightsRules.is_imperial_knights_model(u):
				ik_model = m_id
			elif int(u.get("owner", -1)) == 1 and str(u.get("definition_id", "")).ends_with(":captain"):
				sm_model = m_id
			elif int(u.get("owner", -1)) == 2 and ChaosKnightsRules.is_chaos_knights_squad(state, int(u.get("squad", -1))):
				ck_model = m_id
		check(ik_model >= 0 and bool(state.units[ik_model].get("allied_unit", false)), "Allied Freeblade model marked allied_unit=true in runtime state")
		check(not ImperialKnightsRules.has_code_chivalric(state.units[ik_model]), "Allied Freeblade does not gain Code Chivalric")
		var oath_err := ImperialKnightsRules.select_oath(state, 1, "reclaim-the-realm", "martial-valour")
		check(not str(oath_err.get("error", "")).is_empty(), "Non-IK primary army cannot activate Code Chivalric Oath for allied Freeblade")
		check(ChaosKnightsRules.active_dread_abilities(state, 2).is_empty(), "Allied Dreadblade does not gain Harbingers of Dread")
		var dread_err := ChaosKnightsRules.select_dread_ability(state, 2, "despair", 1)
		check(not str(dread_err.get("error", "")).is_empty(), "Non-CK primary army cannot activate Harbingers of Dread for allied Dreadblade")
		check(UnitAbilities.cannot_be_warlord(state, ik_model), "UnitAbilities.cannot_be_warlord blocks allied Freeblade Character")
		check(not UnitAbilities.cannot_be_warlord(state, sm_model), "Primary Space Marine Captain remains Warlord-eligible")
		check(ck_model >= 0 and bool(state.units[ck_model].get("allied_unit", false)), "Allied Dreadblade model marked allied_unit=true in runtime state")

	# Milestone C3: detachment-scoped ally contracts (direct contract checks).
	var det_cases: Array = [
		# [primary, ally_faction, ally_keywords, ally_points, detachments, expect_valid, label]
		["Chaos Knights", "Chaos Space Marines", ["DAMNED", "HERETIC ASTARTES"], 300, ["iconoclast-fiefdom"], true, "Iconoclast DAMNED ally within 500"],
		["Chaos Knights", "Chaos Space Marines", ["DAMNED", "HERETIC ASTARTES"], 600, ["iconoclast-fiefdom"], false, "Iconoclast DAMNED ally over 500 rejected"],
		["Chaos Knights", "Chaos Space Marines", ["DAMNED", "HERETIC ASTARTES"], 300, ["traitoris-lance"], false, "DAMNED ally without Iconoclast detachment rejected"],
		["Chaos Knights", "Chaos Space Marines", ["HERETIC ASTARTES"], 300, ["iconoclast-fiefdom"], false, "non-DAMNED CSM ally rejected under Iconoclast"],
		["Imperial Knights", "Adeptus Mechanicus", ["ADEPTUS MECHANICUS", "SKITARII"], 400, ["questor-forgepact"], true, "Questor Forgepact AdMech ally within 500"],
		["Genestealer Cults", "Tyranids", ["VANGUARD INVADER", "TYRANIDS"], 400, ["final-day"], true, "Final Day Vanguard Invader ally within cap"],
		["Genestealer Cults", "Tyranids", ["VANGUARD INVADER", "AIRCRAFT"], 400, ["final-day"], false, "Final Day AIRCRAFT ally excluded"],
		["Chaos Daemons", "Chaos Space Marines", ["HERETIC ASTARTES"], 400, ["shadow-legion"], true, "Shadow Legion Heretic Astartes ally within cap"],
		["World Eaters", "Chaos Daemons", ["LEGIONES DAEMONICA", "KHORNE"], 400, ["khorne-daemonkin"], true, "Khorne Daemonkin KHORNE daemon ally within cap"],
		["World Eaters", "Chaos Daemons", ["LEGIONES DAEMONICA", "TZEENTCH"], 400, ["khorne-daemonkin"], false, "Khorne Daemonkin wrong-god daemon rejected"],
	]
	for case_var: Variant in det_cases:
		var case_data: Array = case_var
		var primary_faction: String = case_data[0]
		var ally_faction: String = case_data[1]
		var ally_keywords: Array = case_data[2]
		var ally_points: int = case_data[3]
		var case_detachments: Array = case_data[4]
		var expect_valid: bool = case_data[5]
		var case_label: String = case_data[6]
		var entries: Array = [
			{"definition_id": "40kdc:11e:test:%s-warrior" % primary_faction.to_lower().replace(" ", "-"), "entry_faction": primary_faction, "unit_name": "Primary unit", "keywords": [primary_faction.to_upper()], "models": 1, "copies": 1, "enhancement_id": "", "points": 200},
			{"definition_id": "40kdc:11e:test:ally-unit", "entry_faction": ally_faction, "unit_name": "Allied unit", "keywords": ally_keywords, "models": 1, "copies": 1, "enhancement_id": "", "points": ally_points},
		]
		var det_result: Dictionary = AllyRules.evaluate_allies(primary_faction, "incursion", 1000, true, entries, 200 + ally_points, case_detachments)
		check(bool(det_result.get("valid", false)) == expect_valid, "detachment ally contract: %s (errors=%s)" % [case_label, str(det_result.get("errors", []))])
	# Devoted of Ynnead: YNNARI Drukhari allies are uncapped but Yvraine or
	# The Yncarne must be included.
	var ynnead_missing: Dictionary = AllyRules.evaluate_allies("Aeldari", "incursion", 1000, true, [
		{"definition_id": "40kdc:11e:aeldari:farseer", "entry_faction": "Aeldari", "unit_name": "Farseer", "keywords": ["ASURYANI"], "models": 1, "copies": 1, "enhancement_id": "", "points": 100},
		{"definition_id": "40kdc:11e:drukhari:kaballe-warriors", "entry_faction": "Drukhari", "unit_name": "Kabalites", "keywords": ["YNNARI", "DRUKHARI"], "models": 10, "copies": 1, "enhancement_id": "", "points": 900},
	], 1000, ["devoted-of-ynnead"])
	check(not bool(ynnead_missing.get("valid", true)), "Devoted of Ynnead without Yvraine/Yncarne rejected")
	var ynnead_ok: Dictionary = AllyRules.evaluate_allies("Aeldari", "incursion", 1000, true, [
		{"definition_id": "40kdc:11e:aeldari:yvraine", "entry_faction": "Aeldari", "unit_name": "Yvraine", "keywords": ["ASURYANI", "YNNARI"], "models": 1, "copies": 1, "enhancement_id": "", "points": 200},
		{"definition_id": "40kdc:11e:drukhari:kaballe-warriors", "entry_faction": "Drukhari", "unit_name": "Kabalites", "keywords": ["YNNARI", "DRUKHARI"], "models": 10, "copies": 1, "enhancement_id": "", "points": 900},
	], 1100, ["devoted-of-ynnead"])
	check(bool(ynnead_ok.get("valid", false)), "Devoted of Ynnead with Yvraine validates (uncapped): %s" % str(ynnead_ok.get("errors", [])))

	if failures == 0:
		print("ALLIES LEGALITY: PASS")
	else:
		print("ALLIES LEGALITY: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
