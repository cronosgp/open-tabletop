extends SceneTree

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const ECRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const GSCRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const GKRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const CustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const AgentsRules = preload("res://scripts/edition_11/imperial_agents_rules.gd")
const DaemonsRules = preload("res://scripts/edition_11/chaos_daemons_rules.gd")
const WERules = preload("res://scripts/edition_11/world_eaters_rules.gd")
const TSonsRules = preload("res://scripts/edition_11/thousand_sons_rules.gd")
const DGRules = preload("res://scripts/edition_11/death_guard_rules.gd")
const DetectionRules = preload("res://scripts/edition_11/detection_rules.gd")
const SistersRules = preload("res://scripts/edition_11/adepta_sororitas_rules.gd")
const AdMechRules = preload("res://scripts/edition_11/adeptus_mechanicus_rules.gd")
const TauRules = preload("res://scripts/edition_11/tau_empire_rules.gd")
const TyranidsRules = preload("res://scripts/edition_11/tyranids_rules.gd")
const CSMRules = preload("res://scripts/edition_11/chaos_space_marines_rules.gd")
const AeldariRules = preload("res://scripts/edition_11/aeldari_rules.gd")
const GuardRules = preload("res://scripts/edition_11/astra_militarum_rules.gd")
const ChaosKnightsSecondary = preload("res://scripts/edition_11/chaos_knights_secondary_detachments.gd")
const ImperialKnightsSecondary = preload("res://scripts/edition_11/imperial_knights_secondary_detachments.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _count_det_items(table: Dictionary, det_id: String) -> int:
	var n := 0
	for k: Variant in table:
		var rec: Dictionary = table[k]
		if str(rec.get("detachment", "")) == det_id:
			n += 1
	return n

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var all_23: Array[String] = [
		"Space Marines", "Necrons", "Orks", "Chaos Knights", "Imperial Knights",
		"Leagues of Votann", "Drukhari", "Emperor's Children", "Genestealer Cults",
		"Grey Knights", "Adeptus Custodes", "Imperial Agents", "Chaos Daemons",
		"World Eaters", "Thousand Sons", "Death Guard", "Adepta Sororitas",
		"Adeptus Mechanicus", "T'au Empire", "Tyranids", "Chaos Space Marines",
		"Aeldari", "Astra Militarum",
	]
	for faction: String in all_23:
		var sup: Array[Dictionary] = DetachmentCatalog.supported_for_faction(faction)
		check(sup.size() >= 2, "Faction %s has >= 2 supported detachments (got %d)" % [faction, sup.size()])

	var specs := [
		{"faction": "Chaos Knights", "id": "infernal-lance", "mod": ChaosKnightsSecondary, "enh": 4, "str": 6},
		{"faction": "Imperial Knights", "id": "gate-warden-lance", "mod": ImperialKnightsSecondary, "enh": 4, "str": 6},
		{"faction": "Leagues of Votann", "id": "hearthband", "mod": VotannRules, "enh": 4, "str": 6},
		{"faction": "Drukhari", "id": "realspace-raiders", "mod": DrukhariRules, "enh": 4, "str": 6},
		{"faction": "Emperor's Children", "id": "peerless-bladesmen", "mod": ECRules, "enh": 4, "str": 6},
		{"faction": "Genestealer Cults", "id": "biosanctic-broodsurge", "mod": GSCRules, "enh": 4, "str": 6},
		{"faction": "Grey Knights", "id": "warpbane-task-force", "mod": GKRules, "enh": 4, "str": 6},
		{"faction": "Adeptus Custodes", "id": "auric-champions", "mod": CustodesRules, "enh": 3, "str": 2},
		{"faction": "Imperial Agents", "id": "ordo-malleus-daemon-hunters", "mod": AgentsRules, "enh": 4, "str": 6},
		{"faction": "Chaos Daemons", "id": "blood-legion", "mod": DaemonsRules, "enh": 4, "str": 6},
		{"faction": "World Eaters", "id": "vessels-of-wrath", "mod": WERules, "enh": 2, "str": 3},
		{"faction": "Thousand Sons", "id": "hexwarp-thrallband", "mod": TSonsRules, "enh": 4, "str": 6},
		{"faction": "Death Guard", "id": "flyblown-host", "mod": DGRules, "enh": 2, "str": 3},
		{"faction": "Adepta Sororitas", "id": "bringers-of-flame", "mod": SistersRules, "enh": 4, "str": 6},
		{"faction": "Adeptus Mechanicus", "id": "skitarii-hunter-cohort", "mod": AdMechRules, "enh": 4, "str": 6},
		{"faction": "T'au Empire", "id": "montka", "mod": TauRules, "enh": 4, "str": 6},
		{"faction": "Tyranids", "id": "crusher-stampede", "mod": TyranidsRules, "enh": 4, "str": 6},
		{"faction": "Chaos Space Marines", "id": "renegade-raiders", "mod": CSMRules, "enh": 4, "str": 6},
		{"faction": "Aeldari", "id": "windrider-host", "mod": AeldariRules, "enh": 4, "str": 6},
		{"faction": "Astra Militarum", "id": "mechanised-assault", "mod": GuardRules, "enh": 4, "str": 6},
	]
	for sp: Dictionary in specs:
		var det_id := str(sp.id)
		var mod: Script = sp.mod
		check(Capabilities.supported(det_id), "Capability supported: %s" % det_id)
		var sup_list: Array[Dictionary] = DetachmentCatalog.supported_for_faction(str(sp.faction))
		var sup_ids: Array[String] = []
		var rec: Dictionary = {}
		for d: Dictionary in sup_list:
			var did := str(d.id)
			sup_ids.append(did)
			if did == det_id:
				rec = d
		check(det_id in sup_ids, "DetachmentCatalog supported includes %s" % det_id)
		check(bool(rec.get("supported", false)), "%s marked supported in catalog" % det_id)
		check(int(rec.get("dp", 0)) >= 1, "%s has dp >= 1" % det_id)
		check(not (rec.get("force_dispositions", []) as Array).is_empty(), "%s has force_dispositions" % det_id)
		check(_count_det_items(mod.ENHANCEMENTS, det_id) == int(sp.enh), "%s enhancement count matches (%d)" % [det_id, int(sp.enh)])
		check(_count_det_items(mod.STRATAGEMS, det_id) == int(sp.str), "%s stratagem count matches (%d)" % [det_id, int(sp.str)])
		var f_kw := str(sp.faction).to_upper()
		if f_kw == "GREY KNIGHTS":
			f_kw = "GREY KNIGHTS"
		elif f_kw == "DRUKHARI":
			f_kw = "DRUKHARI"
		elif f_kw == "EMPEROR'S CHILDREN":
			f_kw = "EMPEROR'S CHILDREN"
		var st := {
			"squads": {1: {"owner": 1}},
			"units": {1: {"owner": 1, "squad": 1, "wounds": 2, "keywords": [f_kw]}},
			"capabilities": {},
			"battle_size": "strike-force",
		}
		mod.enable(st, {1: det_id})
		check(Capabilities.enabled(st, det_id), "%s admitted on enable()" % det_id)

	# Wave A synthetic hooks
	var lv := {"squads": {1: {"owner": 1}, 2: {"owner": 2}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 2, "position": Vector2(0, 0), "definition_id": "40kdc:11e:leagues-of-votann:einhyr-hearthguard", "keywords": ["LEAGUES OF VOTANN", "EINHYR HEARTHGUARD"]},
		2: {"owner": 2, "squad": 2, "wounds": 2, "position": Vector2(6, 0), "definition_id": "40kdc:11e:necrons:necron-warriors", "keywords": ["NECRONS"]},
	}, "capabilities": {}}
	VotannRules.enable(lv, {1: "hearthband"})
	check(VotannRules.wound_reroll(lv, 1, "eta-carn-plasma-gun", false, 1, 2) == "ones", "Hearthband grants wound reroll ones vs closest target")
	var lv_prof := {"ap": -1, "keywords": {}}
	VotannRules.apply_weapon_bonuses(lv, 1, 1, 2, false, lv_prof)
	check(int(lv_prof.ap) == -2, "Hearthband improves AP by 1 vs closest target")

	var dr := {"squads": {1: {"owner": 1}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 4, "definition_id": "40kdc:11e:drukhari:archon", "keywords": ["DRUKHARI", "ARCHON"]},
		2: {"owner": 1, "squad": 1, "wounds": 1, "definition_id": "40kdc:11e:drukhari:kabalite-warriors", "keywords": ["DRUKHARI", "KABALITE WARRIORS"]},
		3: {"owner": 1, "squad": 1, "wounds": 4, "definition_id": "40kdc:11e:drukhari:succubus", "keywords": ["DRUKHARI", "SUCCUBUS"]},
		4: {"owner": 1, "squad": 1, "wounds": 1, "definition_id": "40kdc:11e:drukhari:wyches", "keywords": ["DRUKHARI", "WYCHES"]},
	}, "capabilities": {}, "battle_size": "strike-force"}
	DrukhariRules.enable(dr, {1: "realspace-raiders"})
	check(int(dr.drukhari_rules.pain_tokens.get(1, 0)) == 4, "Realspace Raiders Alliance of Agony grants +4 Pain tokens for Archon+Kabalites & Succubus+Wyches")

	var ec := {"turn": 1, "phase": "fight", "squads": {1: {"owner": 1, "charged": true}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 2, "position": Vector2.ZERO, "keywords": ["EMPEROR'S CHILDREN"]},
	}, "capabilities": {}}
	ECRules.enable(ec, {1: "peerless-bladesmen"})
	ECRules.set_exquisite_swordsmanship_mode(ec, 1, "lethal-hits")
	var ec_prof := {"keywords": {}}
	ECRules.apply_weapon_bonuses(ec, 1, 1, 2, true, ec_prof)
	check(bool(ec_prof.keywords.get("lethal-hits", false)), "Peerless Bladesmen applies chosen Lethal Hits on charge")

	var gsc := {"squads": {1: {"owner": 1, "charged": true}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 2, "position": Vector2.ZERO, "definition_id": "40kdc:11e:genestealer-cults:aberrants", "keywords": ["GENESTEALER CULTS", "ABERRANTS"]},
	}, "capabilities": {}}
	GSCRules.enable(gsc, {1: "biosanctic-broodsurge"})
	check(GSCRules.charge_modifier(gsc, 1) == 1 and GSCRules.melee_attack_bonus(gsc, 1, {}) == 1, "Biosanctic Broodsurge grants +1 Charge and +1 charged melee Attack")

	var gk := {"board_width": 60.0, "dz_depth": 12.0, "squads": {1: {"owner": 1}, 2: {"owner": 2}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 2, "position": Vector2(5, 10), "definition_id": "40kdc:11e:grey-knights:purifier-squad", "keywords": ["GREY KNIGHTS"]},
		2: {"owner": 2, "squad": 2, "wounds": 2, "position": Vector2(15, 10), "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
	}, "terrain": {"areas": []}, "capabilities": {}}
	GKRules.enable(gk, {1: "warpbane-task-force"})
	var gk_ctx := {}
	var gk_fired := EffectDescriptorEngine.apply_to_combat(gk, 1, 2, 1, false, gk_ctx, {"keywords": {}})
	check(GKRules.hit_reroll(gk, 1, 1, 2, false) == "none" and str(gk_ctx.get("hit_reroll", "none")) == "all" and gk_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "warpbane-hit-reroll-full"), "Warpbane Purifiers in Hallowed Ground get authoritative full Hit rerolls once")

	var ac := {"squads": {1: {"owner": 1}, 2: {"owner": 2}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 5, "position": Vector2.ZERO, "keywords": ["ADEPTUS CUSTODES", "CHARACTER"]},
		2: {"owner": 2, "squad": 2, "wounds": 3, "position": Vector2(4, 0), "keywords": ["ORKS"]},
	}, "capabilities": {}}
	CustodesRules.enable(ac, {1: "auric-champions"})
	CustodesRules.set_dreadful_foe(ac, 1, 2)
	check(CustodesRules.attacker_wound_modifier(ac, 1, 1, 2, true) == 1, "Auric Champions grants +1 Wound vs Dreadful Foe")

	# Wave B synthetic hooks
	var ia := {"squads": {1: {"owner": 1}, 2: {"owner": 2}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 3, "position": Vector2.ZERO, "definition_id": "40kdc:11e:imperial-agents:inquisitor", "keywords": ["AGENTS OF THE IMPERIUM", "INQUISITOR"]},
		2: {"owner": 2, "squad": 2, "wounds": 3, "position": Vector2(4, 0), "keywords": ["LEGIONES DAEMONICA", "DAEMON"]},
	}, "capabilities": {}}
	AgentsRules.enable(ia, {1: "ordo-malleus-daemon-hunters"})
	var agents_ctx := {}
	var agents_fired := EffectDescriptorEngine.apply_to_combat(ia, 1, 2, 1, false, agents_ctx, {"keywords": {}})
	check(AgentsRules.hit_reroll(ia, 1, 1, 2, false) == "none" and AgentsRules.wound_reroll(ia, 1, 1, 2, false) == "none" and str(agents_ctx.get("hit_reroll", "none")) == "ones" and str(agents_ctx.get("wound_reroll", "none")) == "ones" and agents_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "destroy-daemonic-hit-reroll") and agents_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "destroy-daemonic-wound-reroll"), "Destroy the Daemonic authoritative descriptors re-roll Hit/Wound 1s vs Daemon once")

	var cd := {"squads": {1: {"owner": 1}, 2: {"owner": 2}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 2, "position": Vector2(10, 10), "base_radius_inches": 0.5, "definition_id": "40kdc:11e:chaos-daemons:bloodletters", "keywords": ["LEGIONES DAEMONICA", "KHORNE"]},
		2: {"owner": 2, "squad": 2, "wounds": 2, "position": Vector2(15, 10), "base_radius_inches": 0.5, "keywords": ["INFANTRY"]},
	}, "mission": {"objectives": [{"id": "obj1", "position": Vector2(10, 10)}]}, "capabilities": {}}
	DaemonsRules.enable(cd, {1: "blood-legion"})
	check(1 in DaemonsRules.murdercall_eligible_squads(cd, 2), "Blood Legion Murdercall detects Khorne unit within 8 inches")
	check(bool(DaemonsRules.record_blood_tainted_objective(cd, 1, "obj1").get("ok", false)), "Blood Tainted secures objective")

	var we := {"squads": {1: {"owner": 1}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 4, "position": Vector2.ZERO, "keywords": ["WORLD EATERS", "CHARACTER"]},
	}, "capabilities": {}}
	WERules.enable(we, {1: "vessels-of-wrath"})
	WERules.set_wrath_of_khorne_mode(we, 1, "cleave")
	var we_prof := {"ap": -2, "keywords": {}}
	WERules.apply_weapon_bonuses(we, 1, 1, 2, true, we_prof)
	check(int(we_prof.keywords.get("cleave", 0)) == 1, "Vessels of Wrath applies Cleave 1 when chosen")

	var ts := {"board_width": 60.0, "dz_depth": 12.0, "squads": {1: {"owner": 1}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 3, "position": Vector2(5, 5), "keywords": ["THOUSAND SONS", "PSYKER"]},
		2: {"owner": 1, "squad": 2, "wounds": 3, "position": Vector2(30, 5), "keywords": ["THOUSAND SONS", "PSYKER"]},
	}, "mission": {"objectives": [{"id": "nml1", "position": Vector2(30, 15), "controller": 2}]}, "capabilities": {}}
	ts.squads[2] = {"owner": 1}
	TSonsRules.enable(ts, {1: "hexwarp-thrallband"})
	var ts_flow_ctx := {}
	var ts_flow_fired := EffectDescriptorEngine.apply_to_combat(ts, 1, 9, 1, false, ts_flow_ctx, {"keywords": {"psychic": true}})
	check(TSonsRules.attacker_wound_modifier(ts, 1, 1, 9, false) == 0 and int(ts_flow_ctx.get("wound_modifier", 0)) == 1 and ts_flow_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "flow-wound-bonus"), "Hexwarp Thrallband authoritative Psychic Attack gets +1 Wound in Flow of Magic once")
	var ts_outside_ctx := {}
	var ts_outside_fired := EffectDescriptorEngine.apply_to_combat(ts, 2, 9, 2, false, ts_outside_ctx, {"keywords": {"psychic": true}})
	check(TSonsRules.wound_reroll(ts, 2, 2, 9, false) == "none" and str(ts_outside_ctx.get("wound_reroll", "none")) == "ones" and ts_outside_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "flow-wound-reroll"), "Hexwarp Thrallband authoritative Psychic Attack re-rolls Wound 1s outside Flow of Magic once")

	var dg := {"squads": {1: {"owner": 1}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 2, "definition_id": "40kdc:11e:death-guard:plague-marines", "keywords": ["DEATH GUARD", "PLAGUE MARINES"]},
	}, "capabilities": {}}
	DGRules.enable(dg, {1: "flyblown-host"})
	check(str(DGRules.DETACHMENTS["flyblown-host"].get("tag", "")) == "FLYBLOWN", "Flyblown Host carries FLYBLOWN exclusivity tag")
	check(bool(DGRules.select_verminous_haze_units(dg, 1, [1]).get("ok", false)), "Verminous Haze admits Plague Marines squad")
	check(DetectionRules.infiltrators(dg, 1), "DetectionRules.infiltrators honors Verminous Haze override")

	var sor := {"squads": {1: {"owner": 1}, 2: {"owner": 2}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 1, "position": Vector2.ZERO, "base_radius_inches": 0.5, "keywords": ["ADEPTA SORORITAS"]},
		2: {"owner": 2, "squad": 2, "wounds": 1, "position": Vector2(5, 0), "base_radius_inches": 0.5, "keywords": ["INFANTRY"]},
	}, "capabilities": {}}
	SistersRules.enable(sor, {1: "bringers-of-flame"})
	var sor_prof := {"strength": 4, "keywords": {}}
	SistersRules.apply_weapon_bonuses(sor, 1, 1, 2, false, sor_prof)
	check(bool(sor_prof.keywords.get("assault", false)) and int(sor_prof.strength) == 5, "Bringers of Flame grants Assault and +1S within 6 inches")

	# Wave C synthetic hooks
	var amec := {"squads": {1: {"owner": 1}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 1, "keywords": ["ADEPTUS MECHANICUS", "SKITARII", "INFANTRY"]},
	}, "capabilities": {}}
	AdMechRules.enable(amec, {1: "skitarii-hunter-cohort"})
	check(AdMechRules.unit_has_stealth(amec, 1), "Skitarii Hunter Cohort grants Stealth to Skitarii Infantry")

	var tau := {"round": 2, "squads": {1: {"owner": 1}, 2: {"owner": 1}, 3: {"owner": 2}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 2, "keywords": ["T'AU EMPIRE"]},
		2: {"owner": 1, "squad": 2, "wounds": 2, "keywords": ["T'AU EMPIRE"]},
	}, "capabilities": {}}
	TauRules.enable(tau, {1: "montka"})
	TauRules.spot_enemy(tau, 1, 2, 3, false)
	var tau_prof := {"keywords": {}}
	TauRules.apply_weapon_bonuses(tau, 1, 1, 3, false, tau_prof)
	check(bool(tau_prof.keywords.get("assault", false)) and bool(tau_prof.keywords.get("lethal-hits", false)), "Mont'ka grants Assault and Guided Lethal Hits in rounds 1-3")

	var tyr := {"squads": {1: {"owner": 1, "starting_strength": 1}, 2: {"owner": 1, "starting_strength": 1}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 10, "max_wounds": 10, "keywords": ["TYRANIDS", "MONSTER"]},
		2: {"owner": 1, "squad": 2, "wounds": 4, "max_wounds": 10, "keywords": ["TYRANIDS", "MONSTER"]},
	}, "capabilities": {}}
	TyranidsRules.enable(tyr, {1: "crusher-stampede"})
	var tyr_ctx := {}
	var tyr_fired := EffectDescriptorEngine.apply_to_combat(tyr, 2, 9, 2, false, tyr_ctx, {"keywords": {}})
	check(TyranidsRules.oc_bonus(tyr, 1) == 2 and TyranidsRules.hit_bonus(tyr, 2, 2, 9, false) == 0 and TyranidsRules.attacker_wound_modifier(tyr, 2, 2, 9, false) == 0 and int(tyr_ctx.get("hit_modifier", 0)) == 1 and int(tyr_ctx.get("wound_modifier", 0)) == 1 and tyr_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "crusher-hit") and tyr_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "crusher-wound"), "Crusher Stampede Enraged Behemoths grants +2 OC full and authoritative +1 Hit & +1 Wound below half once")

	var csm := {"squads": {1: {"owner": 1}, 2: {"owner": 2}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 2, "position": Vector2.ZERO, "keywords": ["HERETIC ASTARTES"]},
		2: {"owner": 2, "squad": 2, "wounds": 2, "position": Vector2(10, 0), "base_radius_inches": 0.5, "keywords": ["INFANTRY"]},
	}, "mission": {"objectives": [{"id": "o1", "kind": "circle", "position": Vector2(10, 0), "radius": 3.0}]}, "capabilities": {}}
	CSMRules.enable(csm, {1: "renegade-raiders"})
	var csm_prof := {"ap": 0, "keywords": {}}
	CSMRules.apply_weapon_bonuses(csm, 1, 1, 2, false, csm_prof)
	check(bool(csm_prof.keywords.get("assault", false)) and int(csm_prof.ap) == 0, "Renegade Raiders legacy AP branch is guarded while Assault remains")
	var csm_ctx := {}
	var csm_fired := EffectDescriptorEngine.apply_to_combat(csm, 1, 2, 1, false, csm_ctx, csm_prof)
	check(int(csm_prof.ap) == -1 and csm_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "renegade-raiders-ap"), "Renegade Raiders authoritative descriptor grants +1 AP on objectives once")

	var eld := {"squads": {1: {"owner": 1}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 2, "definition_id": "40kdc:11e:aeldari:windriders", "keywords": ["ASURYANI", "AELDARI", "MOUNTED"]},
	}, "capabilities": {}}
	AeldariRules.enable(eld, {1: "windrider-host"})
	check(AeldariRules.reserves_round_bonus(eld, 1) == 1 and AeldariRules.is_battleline_override(eld, eld.units[1]), "Windrider Host grants +1 Reserves round and Windriders Battleline")

	var ig := {"squads": {1: {"owner": 1, "disembarked_this_turn": true}}, "units": {
		1: {"owner": 1, "squad": 1, "wounds": 1, "keywords": ["ASTRA MILITARUM"]},
	}, "capabilities": {}}
	GuardRules.enable(ig, {1: "mechanised-assault"})
	check(GuardRules.attacker_wound_modifier(ig, 1, 1, 9, false) == 1, "Mechanised Assault grants +1 ranged Wound on disembark turn")

	print("M9 all 23 factions secondary detachments checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
