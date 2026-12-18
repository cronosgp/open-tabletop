extends SceneTree
## Milestone B: unified faction interactive actions dispatcher.
const Prepared = preload("res://scripts/edition_11/prepared_training.gd")
const FIA = preload("res://scripts/edition_11/faction_interactive_actions.gd")
const MCS = preload("res://scripts/edition_11/match_command_service.gd")
const Chaos = preload("res://scripts/ai/chaos_ai_controller.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _selection(roster: Resource, faction: String) -> Dictionary:
	var template: Dictionary = roster.template(faction, "training", 500)
	if template.has("error") and not str(template.get("error", "")).is_empty():
		return {}
	if not template.get("list", null) is Dictionary:
		return {}
	var report: Dictionary = roster.inspect(template.list)
	return report.get("selection", {})

func _find(rows: Array, action_id: String) -> Dictionary:
	for row_var: Variant in rows:
		var row: Dictionary = row_var
		if str(row.get("action_id", "")) == action_id:
			return row
	return {}

func run() -> void:
	var roster: Resource = load("res://scripts/edition_11/training_roster.gd")
	var marine := _selection(roster, "Space Marines")
	var necron := _selection(roster, "Necrons")
	check(not marine.is_empty() and not necron.is_empty(), "training selections build")
	var options := {"unit_abilities": true, "core_stratagems": true, "awakened_dynasty": true, "reanimation_protocols": true, "combat_doctrines": true}
	var state: Dictionary = Prepared.initial_state(options, {1: marine, 2: necron})
	check(not state.has("error"), "prepared state builds: %s" % str(state.get("error", "")))
	if state.has("error"):
		quit(1)
		return
	state.phase = "shooting"
	state.active = 2
	state.turn = 2
	state.round = 2
	state.cp = {1: 5, 2: 5}
	var rows := FIA.available_actions(state, 2)
	var tyrant := _find(rows, "protocol-of-the-conquering-tyrant")
	check(not tyrant.is_empty(), "Necron shooting stratagem discovered for active player")
	check(str(tyrant.get("source_kind", "")) == FIA.SOURCE_STRATAGEM and int(tyrant.get("cp_cost", -1)) == 1, "descriptor normalized with cost")
	# Turn ownership: same stratagem is not offered on the opponent's turn.
	state.active = 1
	check(_find(FIA.available_actions(state, 2), "protocol-of-the-conquering-tyrant").is_empty(), "your-turn stratagem hidden on opponent turn")
	state.active = 2
	# Stale revision is rejected without CP changes.
	var cp_before := int(state.cp[2])
	var rev_before := int(state.revision)
	var stale := MCS.execute(state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "protocol-of-the-conquering-tyrant", "squad": int(tyrant.get("squad", -1)), "revision": rev_before + 99}, func(): return 6)
	check(not str(stale.get("error", "")).is_empty() and int(state.cp[2]) == cp_before, "stale revision rejected without spending CP")
	# Live execution through MatchCommandService.
	var result := MCS.execute(state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "protocol-of-the-conquering-tyrant", "squad": int(tyrant.get("squad", -1)), "revision": rev_before}, func(): return 6)
	check(str(result.get("error", "")).is_empty(), "faction action executes: %s" % str(result.get("error", "")))
	check(int(state.cp[2]) == cp_before - 1, "CP deducted exactly once")
	check(int(state.get("capability_activations", {}).get("protocol-of-the-conquering-tyrant", 0)) == 1, "activation recorded")
	check(int(state.revision) > rev_before, "revision advanced deterministically")
	# Once-per-phase ledger blocks a second use.
	check(_find(FIA.available_actions(state, 2), "protocol-of-the-conquering-tyrant").is_empty(), "once-per-phase ledger hides reuse")
	var second := MCS.execute(state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "protocol-of-the-conquering-tyrant", "squad": int(tyrant.get("squad", -1)), "revision": int(state.revision)}, func(): return 6)
	check(not str(second.get("error", "")).is_empty(), "second use rejected by ledger")
	# Chaos bot surfaces faction actions as legal explorable commands.
	state.phase = "shooting"
	state.active = 2
	state.cp = {1: 5, 2: 5}
	state.faction_action_uses = {}
	state.capability_activations = {}
	var chaos = Chaos.new()
	chaos.configure(7)
	var legal := chaos.legal_actions(state, 2)
	var offered := false
	for row_var2: Variant in legal:
		var row2: Dictionary = row_var2
		if str(row2.get("tag", "")) == "faction-action":
			offered = true
	check(offered, "chaos bot offers faction-action commands")
	# Generic catalog path: Tyranids expose STRATAGEMS without an activator
	# hook, so discovery/execution run on a minimal hand-built state (the
	# training templates only cover Space Marines/Necrons).
	var tstate: Dictionary = {
		"phase": "shooting", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"detachments": {2: "invasion-fleet"},
		"tyranids": {"enabled": true, "detachments": {2: "invasion-fleet"}, "active_stratagems": {}},
		"squads": {10: {"id": 10, "owner": 2, "faction": "Tyranids"}},
		"units": {100: {"squad": 10, "wounds": 5, "on_battlefield": true, "definition_id": "40kdc:11e:tyranids:termagants"}},
	}
	var trows := FIA.available_actions(tstate, 2)
	var rapid := _find(trows, "rapid-regeneration")
	check(not rapid.is_empty(), "Tyranid catalog stratagem discovered without activator hook")
	if not rapid.is_empty():
		var tcp := int(tstate.cp[2])
		var tres := MCS.execute(tstate, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "rapid-regeneration", "squad": 10, "revision": 0}, func(): return 6)
		check(str(tres.get("error", "")).is_empty(), "generic stratagem activation executes: %s" % str(tres.get("error", "")))
		check(int(tstate.cp[2]) == tcp - 1, "generic path deducts CP in dispatcher")
		check(int(tstate.get("capability_activations", {}).get("rapid-regeneration", 0)) == 1, "generic activation recorded")
		check((tstate.tyranids.get("active_stratagems", {}).get(10, {}) as Dictionary).has("rapid-regeneration"), "activator records into the Tyranids module bucket")
	# Space Marines discovery through DetachmentStratagems.error().
	var sm_state: Dictionary = Prepared.initial_state({"unit_abilities": true, "core_stratagems": true, "combat_doctrines": true, "marine_detachments": {1: "gladius", 2: "gladius"}}, {1: marine, 2: necron})
	check(not sm_state.has("error"), "SM prepared state builds: %s" % str(sm_state.get("error", "")))
	if not sm_state.has("error"):
		sm_state.phase = "shooting"
		sm_state.active = 1
		sm_state.turn = 2
		sm_state.cp = {1: 5, 2: 5}
		var sm_rows := FIA.available_actions(sm_state, 1)
		var sm_descriptor: Dictionary = {}
		for row_var3: Variant in sm_rows:
			var row3: Dictionary = row_var3
			if str(row3.get("faction_id", "")) == "Space Marines":
				sm_descriptor = row3
				break
		check(not sm_descriptor.is_empty(), "Space Marine stratagem discovered via dispatcher")
		if not sm_descriptor.is_empty():
			var sm_cp_before := int(sm_state.cp[1])
			var sm_result := MCS.execute(sm_state, 1, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": str(sm_descriptor.get("action_id", "")), "squad": int(sm_descriptor.get("squad", -1)), "revision": int(sm_state.revision)}, func(): return 6)
			check(str(sm_result.get("error", "")).is_empty(), "Space Marine stratagem executes through dispatcher: %s" % str(sm_result.get("error", "")))
			check(int(sm_state.cp[1]) < sm_cp_before, "Space Marine stratagem spent CP")
	# Consuming hooks: Tyranid Rapid Regeneration FNP reaches UnitPrevention
	# aggregation through the module hook after a real activation.
	if not rapid.is_empty():
		var fnp_found := false
		var hooks: Array = []
		# FactionRegistry aggregation requires the module active; call the
		# module hook directly for the consumption assertion.
		var tyr_mod: Variant = load("res://scripts/edition_11/tyranids_rules.gd")
		hooks = tyr_mod.call("feels_no_pain_for_unit", tstate, tstate.units[100])
		for hook_entry: Variant in hooks:
			if hook_entry is Dictionary and int((hook_entry as Dictionary).get("target", -1)) == 6:
				fnp_found = true
		check(fnp_found, "Rapid Regeneration FNP 6+ consumed after activation: %s" % str(hooks))
	# CSM Dark Pact interactive hook (hand-built enabled state).
	var csm_state: Dictionary = {
		"phase": "shooting", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"chaos_space_marines": {"enabled": true, "detachments": {2: "veterans-of-the-long-war"}, "dark_pacts": {2: {}}, "active_stratagems": {}},
		"squads": {20: {"id": 20, "owner": 2, "faction": "Chaos Space Marines"}},
		"units": {200: {"squad": 20, "owner": 2, "wounds": 2, "max_wounds": 2, "leadership": 6, "on_battlefield": true, "definition_id": "40kdc:11e:chaos-space-marines:legionaries", "keywords": ["HERETIC ASTARTES", "INFANTRY"]}},
	}
	var csm_rows := FIA.available_actions(csm_state, 2)
	var pact_row: Dictionary = {}
	for row_var4: Variant in csm_rows:
		var row4: Dictionary = row_var4
		if str(row4.get("action_id", "")) == "dark-pact" and str(row4.get("option", "")) == "lethal-hits":
			pact_row = row4
			break
	check(not pact_row.is_empty(), "CSM Dark Pact interactive action offered")
	if not pact_row.is_empty():
		var pact_result := MCS.execute(csm_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "dark-pact", "squad": 20, "option": "lethal-hits", "revision": 0}, func(): return 6)
		check(str(pact_result.get("error", "")).is_empty(), "Dark Pact executes: %s" % str(pact_result.get("error", "")))
		check(str(csm_state.chaos_space_marines.dark_pacts.get(2, {}).get(20, "")) == "lethal-hits", "Dark Pact recorded on the squad")
	# AM Voice of Command interactive hook (hand-built enabled state).
	var am_state: Dictionary = {
		"phase": "command", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"astra_militarum": {"enabled": true, "detachments": {2: "combined-arms"}, "orders": {}, "active_stratagems": {}},
		"squads": {30: {"id": 30, "owner": 2, "faction": "Astra Militarum"}},
		"units": {300: {"squad": 30, "owner": 2, "wounds": 3, "max_wounds": 3, "on_battlefield": true, "definition_id": "40kdc:11e:astra-militarum:command-squad", "keywords": ["OFFICER", "INFANTRY"]}},
	}
	var am_rows := FIA.available_actions(am_state, 2)
	var order_row: Dictionary = {}
	for row_var5: Variant in am_rows:
		var row5: Dictionary = row_var5
		if str(row5.get("action_id", "")) == "issue-order":
			order_row = row5
			break
	check(not order_row.is_empty(), "AM Voice of Command interactive action offered")
	if not order_row.is_empty():
		var order_result := MCS.execute(am_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "issue-order", "squad": int(order_row.get("squad", -1)), "target_squad": int(order_row.get("target_squad", -1)), "option": str(order_row.get("option", "")), "revision": 0}, func(): return 6)
		check(str(order_result.get("error", "")).is_empty(), "Order executes: %s" % str(order_result.get("error", "")))
		check(not str(am_state.astra_militarum.orders.get(30, "")).is_empty(), "Order recorded on the target squad")
	# Photon Grenades: battle-shock immediate consumption (Tau Kauyon).
	var tau_state: Dictionary = {
		"phase": "charge", "active": 1, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"tau_empire": {"enabled": true, "detachments": {2: "kauyon"}, "active_stratagems": {}, "used_once": {}},
		"squads": {40: {"id": 40, "owner": 2, "faction": "Tau Empire", "stats": {"leadership_target": 6}}, 41: {"id": 41, "owner": 1, "faction": "Space Marines", "stats": {"leadership_target": 6}}},
		"units": {
			400: {"squad": 40, "owner": 2, "wounds": 2, "max_wounds": 2, "leadership_target": 6, "position": Vector2(0, 0), "on_battlefield": true, "definition_id": "40kdc:11e:tau-empire:breacher-team", "keywords": ["TAU EMPIRE", "INFANTRY", "GRENADES"]},
			410: {"squad": 41, "owner": 1, "wounds": 2, "max_wounds": 2, "leadership_target": 6, "position": Vector2(5, 0), "on_battlefield": true, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
		},
	}
	var tau_rows := FIA.available_actions(tau_state, 2)
	var grenade_row: Dictionary = {}
	for row_var6: Variant in tau_rows:
		var row6: Dictionary = row_var6
		if str(row6.get("action_id", "")) == "photon-grenades":
			grenade_row = row6
			break
	check(not grenade_row.is_empty(), "Photon Grenades offered in opponent Charge phase")
	if not grenade_row.is_empty():
		var grenade_result := MCS.execute(tau_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "photon-grenades", "squad": 40, "target_squad": 41, "revision": 0}, func(): return 1)
		check(str(grenade_result.get("error", "")).is_empty(), "Photon Grenades executes: %s" % str(grenade_result.get("error", "")))
		check(bool(tau_state.squads[41].get("battle_shocked", false)), "Photon Grenades battle-shocks the charging enemy (rolled 1+1 vs LD 6)")
	# Aeldari Feigned Retreat flag consumption (shoot after Fall Back).
	var eld_state: Dictionary = {
		"phase": "movement", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"aeldari": {"enabled": true, "detachments": {2: "warhost"}, "active_stratagems": {}, "used_once": {}},
		"squads": {50: {"id": 50, "owner": 2, "faction": "Aeldari", "fell_back": true}},
		"units": {500: {"squad": 50, "owner": 2, "wounds": 2, "max_wounds": 2, "on_battlefield": true, "definition_id": "40kdc:11e:aeldari:dire-avengers", "keywords": ["ASURYANI", "INFANTRY"]}},
	}
	var eld_rows := FIA.available_actions(eld_state, 2)
	var retreat_row: Dictionary = {}
	for row_var7: Variant in eld_rows:
		var row7: Dictionary = row_var7
		if str(row7.get("action_id", "")) == "feigned-retreat":
			retreat_row = row7
			break
	check(not retreat_row.is_empty(), "Feigned Retreat offered in Movement phase")
	if not retreat_row.is_empty():
		var retreat_result := MCS.execute(eld_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "feigned-retreat", "squad": 50, "revision": 0}, func(): return 6)
		check(str(retreat_result.get("error", "")).is_empty(), "Feigned Retreat executes: %s" % str(retreat_result.get("error", "")))
		var effects_mod: Variant = load("res://scripts/edition_11/stratagem_effects.gd")
		check(bool(effects_mod.call("allows_shoot_after_fallback", eld_state, 50)), "Feigned Retreat flag allows shooting after Fall Back")
	# Reinforcements!: return-unit-to-reserves immediate (AM Combined Arms).
	# The destroyed squad (60) revives into Strategic Reserves at full
	# strength; squad 61 stays living so discovery can offer the card.
	var am_ret_state: Dictionary = {
		"phase": "shooting", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"detachments": {2: "combined-arms"},
		"astra_militarum": {"enabled": true, "detachments": {2: "combined-arms"}, "active_stratagems": {}, "used_once": {}, "orders": {}},
		"squads": {60: {"id": 60, "owner": 2, "faction": "Astra Militarum", "name": "Infantry Squad", "training_cost": 60}, 61: {"id": 61, "owner": 2, "faction": "Astra Militarum", "name": "Command Squad"}},
		"units": {
			600: {"squad": 60, "owner": 2, "wounds": 0, "max_wounds": 2, "on_battlefield": false, "definition_id": "40kdc:11e:astra-militarum:infantry-squad", "keywords": ["REGIMENT", "INFANTRY"]},
			610: {"squad": 61, "owner": 2, "wounds": 3, "max_wounds": 3, "on_battlefield": true, "definition_id": "40kdc:11e:astra-militarum:command-squad", "keywords": ["REGIMENT", "INFANTRY"]},
		},
	}
	check(not _find(FIA.available_actions(am_ret_state, 2), "reinforcements").is_empty(), "Reinforcements! offered")
	var reinf_result := MCS.execute(am_ret_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "reinforcements", "squad": 60, "revision": 0}, func(): return 6)
	check(str(reinf_result.get("error", "")).is_empty(), "Reinforcements! executes: %s" % str(reinf_result.get("error", "")))
	check(int(am_ret_state.units[600].get("wounds", 0)) == 2 and not bool(am_ret_state.units[600].get("on_battlefield", true)), "destroyed model restored to full wounds in Reserves")
	check((am_ret_state.get("unit_abilities", {}).get("reserves", {}) as Dictionary).has(60), "returned squad recorded in Strategic Reserves")
	check(bool((am_ret_state.get("faction_stratagem_once", {}) as Dictionary).get("reinforcements", false)), "once-per-battle ledger recorded for Reinforcements!")
	# Wall of Mirrors: redeploy-to-reserves immediate (Tau Kauyon).
	var tau_redeploy_state: Dictionary = {
		"phase": "fight", "active": 1, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"detachments": {2: "kauyon"},
		"tau_empire": {"enabled": true, "detachments": {2: "kauyon"}, "active_stratagems": {}, "used_once": {}},
		"squads": {80: {"id": 80, "owner": 2, "faction": "Tau Empire", "name": "Stealth Team"}},
		"units": {800: {"squad": 80, "owner": 2, "wounds": 2, "max_wounds": 2, "on_battlefield": true, "definition_id": "40kdc:11e:tau-empire:stealth-battlesuits", "keywords": ["STEALTH", "INFANTRY"]}},
	}
	check(not _find(FIA.available_actions(tau_redeploy_state, 2), "wall-of-mirrors").is_empty(), "Wall of Mirrors offered in opponent Fight phase")
	var wall_result := MCS.execute(tau_redeploy_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "wall-of-mirrors", "squad": 80, "revision": 0}, func(): return 6)
	check(str(wall_result.get("error", "")).is_empty(), "Wall of Mirrors executes: %s" % str(wall_result.get("error", "")))
	check((tau_redeploy_state.get("unit_abilities", {}).get("reserves", {}) as Dictionary).has(80) and not bool(tau_redeploy_state.units[800].get("on_battlefield", false)), "Wall of Mirrors redeploys the unit to Strategic Reserves")
	# Blessed Transmutations: return-models immediate (TS Warpmeld Pact).
	# D3+1 with a rolled 6 returns 3, capped by the 2 destroyed models.
	var ts_ret_state: Dictionary = {
		"phase": "command", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"detachments": {2: "warpmeld-pact"},
		"thousand_sons": {"enabled": true, "detachments": {2: "warpmeld-pact"}, "active_stratagems": {}, "used_once": {}},
		"squads": {70: {"id": 70, "owner": 2, "faction": "Thousand Sons", "name": "Tzaangors"}},
		"units": {
			700: {"squad": 70, "owner": 2, "wounds": 1, "max_wounds": 1, "on_battlefield": true, "definition_id": "40kdc:11e:thousand-sons:tzaangors", "keywords": ["TZAANGORS", "INFANTRY"]},
			701: {"squad": 70, "owner": 2, "wounds": 0, "max_wounds": 1, "on_battlefield": false, "definition_id": "40kdc:11e:thousand-sons:tzaangors", "keywords": ["TZAANGORS", "INFANTRY"]},
			702: {"squad": 70, "owner": 2, "wounds": 0, "max_wounds": 1, "on_battlefield": false, "definition_id": "40kdc:11e:thousand-sons:tzaangors", "keywords": ["TZAANGORS", "INFANTRY"]},
		},
	}
	check(not _find(FIA.available_actions(ts_ret_state, 2), "blessed-transmutations").is_empty(), "Blessed Transmutations offered in Command phase")
	var blessed_result := MCS.execute(ts_ret_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "blessed-transmutations", "squad": 70, "revision": 0}, func(): return 6)
	check(str(blessed_result.get("error", "")).is_empty(), "Blessed Transmutations executes: %s" % str(blessed_result.get("error", "")))
	check(int(ts_ret_state.units[701].get("wounds", 0)) == 1 and int(ts_ret_state.units[702].get("wounds", 0)) == 1 and "2 destroyed model(s) returned" in str(blessed_result.get("message", "")), "both destroyed Tzaangor models returned to play")
	# Twisted Mirage: setup-positioning immediate. The Tzaangors squad in
	# Reserves is set up around the explicit payload point, more than 6"
	# from the enemy, and cannot charge this turn.
	var ts_setup_state: Dictionary = {
		"phase": "movement", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5}, "board_size": Vector2(60, 44),
		"detachments": {2: "warpmeld-pact"},
		"thousand_sons": {"enabled": true, "detachments": {2: "warpmeld-pact"}, "active_stratagems": {}, "used_once": {}},
		"unit_abilities": {"reserves": {70: {"cost": 100, "source": "strategic-reserves", "deep_strike": false}}},
		"squads": {70: {"id": 70, "owner": 2, "faction": "Thousand Sons", "name": "Tzaangors"}, 71: {"id": 71, "owner": 2, "faction": "Thousand Sons", "name": "Exalted Sorcerer"}, 72: {"id": 72, "owner": 1, "faction": "Space Marines", "name": "Intercessors"}},
		"units": {
			700: {"squad": 70, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": false, "definition_id": "40kdc:11e:thousand-sons:tzaangors", "keywords": ["TZAANGORS", "TZEENTCH MUTANT", "INFANTRY"]},
			701: {"squad": 70, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": false, "definition_id": "40kdc:11e:thousand-sons:tzaangors", "keywords": ["TZAANGORS", "TZEENTCH MUTANT", "INFANTRY"]},
			702: {"squad": 70, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": false, "definition_id": "40kdc:11e:thousand-sons:tzaangors", "keywords": ["TZAANGORS", "TZEENTCH MUTANT", "INFANTRY"]},
			710: {"squad": 71, "owner": 2, "wounds": 3, "max_wounds": 3, "position": Vector2(-20, -15), "on_battlefield": true, "definition_id": "40kdc:11e:thousand-sons:exalted-sorcerer", "keywords": ["PSYKER", "INFANTRY"]},
			720: {"squad": 72, "owner": 1, "wounds": 2, "max_wounds": 2, "position": Vector2(10, 0), "on_battlefield": true, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
		},
	}
	check(not _find(FIA.available_actions(ts_setup_state, 2), "twisted-mirage").is_empty(), "Twisted Mirage offered in Movement phase")
	var mirage_desc := _find(FIA.available_actions(ts_setup_state, 2), "twisted-mirage")
	check(str(mirage_desc.get("placement_mode", "")) == "point" and is_equal_approx(float(mirage_desc.get("placement_exclusion", -1)), 6.0) and is_equal_approx(float(mirage_desc.get("placement_range", -1)), 0.0), "Twisted Mirage descriptor annotates point placement with 6\" exclusion")
	var mirage_result := MCS.execute(ts_setup_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "twisted-mirage", "squad": 70, "params": {"position": Vector2(-15, -10)}, "revision": 0}, func(): return 6)
	check(str(mirage_result.get("error", "")).is_empty(), "Twisted Mirage executes: %s" % str(mirage_result.get("error", "")))
	var mirage_center := Vector2.ZERO
	for mirage_model: int in [700, 701, 702]:
		mirage_center += Vector2(ts_setup_state.units[mirage_model].position)
		check(bool(ts_setup_state.units[mirage_model].get("on_battlefield", false)), "Twisted Mirage model %d set up on the battlefield" % mirage_model)
	mirage_center /= 3.0
	check(mirage_center.distance_to(Vector2(-15, -10)) < 2.5, "Twisted Mirage placed around the explicit point (center %s)" % str(mirage_center))
	for mirage_model2: int in [700, 701, 702]:
		check(Vector2(ts_setup_state.units[mirage_model2].position).distance_to(Vector2(10, 0)) > 6.0, "Twisted Mirage model %d more than 6 inches from the enemy" % mirage_model2)
	check(int(ts_setup_state.squads[70].get("cannot_charge_until_turn", -1)) == 2, "Twisted Mirage unit cannot charge this turn")
	check(not (ts_setup_state.get("unit_abilities", {}).get("reserves", {}) as Dictionary).has(70), "Twisted Mirage clears the Reserves record")
	# Summoned by Slaughter: anchor setup immediate. Bloodletters in
	# Reserves are set up within 9" of the destroyed anchor model and more
	# than 6" from enemy models, once per battle round.
	var we_setup_state: Dictionary = {
		"phase": "shooting", "active": 1, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5}, "board_size": Vector2(60, 44),
		"detachments": {2: "khorne-daemonkin"},
		"world_eaters": {"enabled": true, "detachments": {2: "khorne-daemonkin"}, "active_stratagems": {}, "used_once": {}},
		"unit_abilities": {"reserves": {91: {"cost": 100, "source": "strategic-reserves", "deep_strike": false}}},
		"squads": {90: {"id": 90, "owner": 2, "faction": "World Eaters", "name": "Destroyed Berzerkers"}, 91: {"id": 91, "owner": 2, "faction": "World Eaters", "name": "Bloodletters"}, 92: {"id": 92, "owner": 2, "faction": "World Eaters", "name": "Eightbound"}, 93: {"id": 93, "owner": 1, "faction": "Space Marines", "name": "Intercessors"}},
		"units": {
			900: {"squad": 90, "owner": 2, "wounds": 0, "max_wounds": 2, "position": Vector2(0, 0), "on_battlefield": true, "definition_id": "40kdc:11e:world-eaters:jakhals", "keywords": ["INFANTRY"]},
			910: {"squad": 91, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": false, "definition_id": "40kdc:11e:chaos-daemons:bloodletters", "keywords": ["BLOODLETTERS", "DAEMON", "INFANTRY"]},
			911: {"squad": 91, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": false, "definition_id": "40kdc:11e:chaos-daemons:bloodletters", "keywords": ["BLOODLETTERS", "DAEMON", "INFANTRY"]},
			920: {"squad": 92, "owner": 2, "wounds": 3, "max_wounds": 3, "position": Vector2(-20, -15), "on_battlefield": true, "definition_id": "40kdc:11e:world-eaters:eightbound", "keywords": ["INFANTRY"]},
			930: {"squad": 93, "owner": 1, "wounds": 2, "max_wounds": 2, "position": Vector2(20, 0), "on_battlefield": true, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
		},
	}
	check(not _find(FIA.available_actions(we_setup_state, 2), "summoned-by-slaughter").is_empty(), "Summoned by Slaughter offered")
	var summoned_desc := _find(FIA.available_actions(we_setup_state, 2), "summoned-by-slaughter")
	check(str(summoned_desc.get("placement_mode", "")) == "point" and is_equal_approx(float(summoned_desc.get("placement_range", -1)), 9.0) and is_equal_approx(float(summoned_desc.get("placement_exclusion", -1)), 6.0), "Summoned by Slaughter descriptor annotates anchored point placement (range 9, exclusion 6)")
	var summoned_result := MCS.execute(we_setup_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "summoned-by-slaughter", "squad": 92, "target_squad": 90, "revision": 0}, func(): return 6)
	check(str(summoned_result.get("error", "")).is_empty(), "Summoned by Slaughter executes: %s" % str(summoned_result.get("error", "")))
	for summoned_model: int in [910, 911]:
		check(bool(we_setup_state.units[summoned_model].get("on_battlefield", false)), "Summoned Bloodletter %d set up on the battlefield" % summoned_model)
		check(Vector2(we_setup_state.units[summoned_model].position).distance_to(Vector2(0, 0)) <= 9.5, "Summoned Bloodletter %d wholly within 9 inches of the destroyed anchor" % summoned_model)
		check(Vector2(we_setup_state.units[summoned_model].position).distance_to(Vector2(20, 0)) > 6.0, "Summoned Bloodletter %d more than 6 inches from the enemy" % summoned_model)
	check(int((we_setup_state.get("faction_stratagem_once_round", {}) as Dictionary).get("summoned-by-slaughter", -1)) == 2, "Summoned by Slaughter once-per-round ledger recorded")
	# Fire and Fade: surge-move immediate away from the enemy, with the
	# no-charge restriction (Aeldari Warhost).
	var fade_state: Dictionary = {
		"phase": "shooting", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5}, "board_size": Vector2(60, 44),
		"detachments": {2: "warhost"},
		"aeldari": {"enabled": true, "detachments": {2: "warhost"}, "active_stratagems": {}, "used_once": {}},
		"squads": {50: {"id": 50, "owner": 2, "faction": "Aeldari", "name": "Dire Avengers"}, 51: {"id": 51, "owner": 1, "faction": "Space Marines", "name": "Intercessors"}},
		"units": {
			500: {"squad": 50, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": true, "definition_id": "40kdc:11e:aeldari:dire-avengers", "keywords": ["ASURYANI", "INFANTRY"]},
			501: {"squad": 50, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(2, 0), "on_battlefield": true, "definition_id": "40kdc:11e:aeldari:dire-avengers", "keywords": ["ASURYANI", "INFANTRY"]},
			510: {"squad": 51, "owner": 1, "wounds": 2, "max_wounds": 2, "position": Vector2(6, 0), "on_battlefield": true, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
		},
	}
	check(not _find(FIA.available_actions(fade_state, 2), "fire-and-fade").is_empty(), "Fire and Fade offered in own Shooting phase")
	var fade_desc := _find(FIA.available_actions(fade_state, 2), "fire-and-fade")
	check(str(fade_desc.get("placement_mode", "")) == "direction", "Fire and Fade descriptor annotates direction placement")
	var fade_result := MCS.execute(fade_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "fire-and-fade", "squad": 50, "revision": 0}, func(): return 6)
	check(str(fade_result.get("error", "")).is_empty(), "Fire and Fade executes: %s" % str(fade_result.get("error", "")))
	check(Vector2(fade_state.units[500].position).distance_to(Vector2(0, 0)) >= 6.5 and Vector2(fade_state.units[500].position).x < 0.0, "Fire and Fade moves the unit away from the enemy (rolled D6+1 = 7): %s" % str(fade_state.units[500].position))
	check(int(fade_state.squads[50].get("cannot_charge_until_turn", -1)) == 2, "Fire and Fade unit cannot charge this turn")
	# Momentum Feedback: surge-move immediate toward the enemy (AdMech).
	var surge_state: Dictionary = {
		"phase": "shooting", "active": 1, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5}, "board_size": Vector2(60, 44),
		"detachments": {2: "luminen-auto-choir"},
		"adeptus_mechanicus": {"enabled": true, "detachments": {2: "luminen-auto-choir"}, "active_stratagems": {}, "used_once": {}},
		"squads": {60: {"id": 60, "owner": 2, "faction": "Adeptus Mechanicus", "name": "Electro-Priests"}, 61: {"id": 61, "owner": 1, "faction": "Space Marines", "name": "Intercessors"}},
		"units": {
			600: {"squad": 60, "owner": 2, "wounds": 2, "max_wounds": 2, "position": Vector2(0, 0), "on_battlefield": true, "definition_id": "40kdc:11e:adeptus-mechanicus:electro-priests", "keywords": ["ELECTRO-PRIESTS", "INFANTRY"]},
			610: {"squad": 61, "owner": 1, "wounds": 2, "max_wounds": 2, "position": Vector2(10, 0), "on_battlefield": true, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
		},
	}
	check(not _find(FIA.available_actions(surge_state, 2), "momentum-feedback").is_empty(), "Momentum Feedback offered in opponent Shooting phase")
	var surge_result := MCS.execute(surge_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "momentum-feedback", "squad": 60, "revision": 0}, func(): return 4)
	check(str(surge_result.get("error", "")).is_empty(), "Momentum Feedback executes: %s" % str(surge_result.get("error", "")))
	check(absf(Vector2(surge_state.units[600].position).distance_to(Vector2(10, 0)) - 6.0) < 0.5, "Momentum Feedback surges 4 inches toward the enemy (rolled D6 = 4): %s" % str(surge_state.units[600].position))
	# Aggressive Disembarkation: embarked unit is set up within 6 inches of
	# the transport and its embarked state is cleared (World Eaters).
	var disembark_state: Dictionary = {
		"phase": "movement", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5}, "board_size": Vector2(60, 44),
		"detachments": {2: "goretrack-onslaught"},
		"world_eaters": {"enabled": true, "detachments": {2: "goretrack-onslaught"}, "active_stratagems": {}, "used_once": {}},
		"squads": {80: {"id": 80, "owner": 2, "faction": "World Eaters", "name": "Rhino"}, 81: {"id": 81, "owner": 2, "faction": "World Eaters", "name": "Khorne Berzerkers", "embarked_in": 800}, 83: {"id": 83, "owner": 1, "faction": "Space Marines", "name": "Intercessors"}},
		"units": {
			800: {"squad": 80, "owner": 2, "wounds": 10, "max_wounds": 10, "position": Vector2(0, 0), "on_battlefield": true, "definition_id": "40kdc:11e:world-eaters:rhino", "keywords": ["RHINO", "VEHICLE", "TRANSPORT"]},
			810: {"squad": 81, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": false, "definition_id": "40kdc:11e:world-eaters:khorne-berzerkers", "keywords": ["KHORNE BERZERKERS", "INFANTRY"]},
			811: {"squad": 81, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": false, "definition_id": "40kdc:11e:world-eaters:khorne-berzerkers", "keywords": ["KHORNE BERZERKERS", "INFANTRY"]},
			830: {"squad": 83, "owner": 1, "wounds": 2, "max_wounds": 2, "position": Vector2(15, 0), "on_battlefield": true, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
		},
	}
	check(not _find(FIA.available_actions(disembark_state, 2), "aggressive-disembarkation").is_empty(), "Aggressive Disembarkation offered in own Movement phase")
	var disembark_desc := _find(FIA.available_actions(disembark_state, 2), "aggressive-disembarkation")
	check(str(disembark_desc.get("placement_mode", "")) == "point" and is_equal_approx(float(disembark_desc.get("placement_range", -1)), 6.0), "Aggressive Disembarkation descriptor annotates point placement within 6\"")
	var disembark_result := MCS.execute(disembark_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "aggressive-disembarkation", "squad": 80, "target_squad": 81, "revision": 0}, func(): return 6)
	check(str(disembark_result.get("error", "")).is_empty(), "Aggressive Disembarkation executes: %s" % str(disembark_result.get("error", "")))
	for disembark_model: int in [810, 811]:
		check(bool(disembark_state.units[disembark_model].get("on_battlefield", false)), "disembarked Berzerker %d on the battlefield" % disembark_model)
		check(Vector2(disembark_state.units[disembark_model].position).distance_to(Vector2(0, 0)) <= 6.5, "disembarked Berzerker %d within 6 inches of the Rhino" % disembark_model)
	check(not disembark_state.squads[81].has("embarked_in"), "disembarked squad embarked state cleared")
	# Overrun consolidation allowance (reader consumption): engaged gains
	# +3 inches; unengaged in Synapse Range may Normal-move 6" instead.
	var overrun_state: Dictionary = {
		"phase": "fight", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"tyranids": {"enabled": true, "detachments": {2: "invasion-fleet"}, "active_stratagems": {10: {"overrun": {"turn": 2, "phase_key": "2:fight"}}}},
		"squads": {10: {"id": 10, "owner": 2, "faction": "Tyranids"}},
		"units": {100: {"squad": 10, "owner": 2, "wounds": 5, "max_wounds": 5, "position": Vector2(0, 0), "on_battlefield": true, "definition_id": "40kdc:11e:tyranids:termagants", "keywords": ["SYNAPSE", "INFANTRY"]}},
	}
	var overrun_effects: Variant = load("res://scripts/edition_11/stratagem_effects.gd")
	check(absf(float(overrun_effects.call("consolidate_allowance_bonus", overrun_state, 10, true)) - 3.0) < 0.001, "Overrun grants +3 consolidation inches while engaged")
	check(absf(float(overrun_effects.call("consolidate_allowance_bonus", overrun_state, 10, false)) - 3.0) < 0.001, "Overrun in Synapse Range grants the 6-inch Normal move instead (additional 3 over base)")
	overrun_state.units[100].keywords = ["INFANTRY"]
	check(absf(float(overrun_effects.call("consolidate_allowance_bonus", overrun_state, 10, false))) < 0.001, "Overrun Normal-move clause requires Synapse Range")
	# Explicit human direction: Fire and Fade with params.direction north
	# (0,1) — perpendicular to the auto away-from-enemy (west) fallback.
	var fade_dir_state: Dictionary = {
		"phase": "shooting", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5}, "board_size": Vector2(60, 44),
		"detachments": {2: "warhost"},
		"aeldari": {"enabled": true, "detachments": {2: "warhost"}, "active_stratagems": {}, "used_once": {}},
		"squads": {50: {"id": 50, "owner": 2, "faction": "Aeldari", "name": "Dire Avengers"}, 51: {"id": 51, "owner": 1, "faction": "Space Marines", "name": "Intercessors"}},
		"units": {
			500: {"squad": 50, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": true, "definition_id": "40kdc:11e:aeldari:dire-avengers", "keywords": ["ASURYANI", "INFANTRY"]},
			501: {"squad": 50, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(2, 0), "on_battlefield": true, "definition_id": "40kdc:11e:aeldari:dire-avengers", "keywords": ["ASURYANI", "INFANTRY"]},
			510: {"squad": 51, "owner": 1, "wounds": 2, "max_wounds": 2, "position": Vector2(6, 0), "on_battlefield": true, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
		},
	}
	var fade_dir_result := MCS.execute(fade_dir_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "fire-and-fade", "squad": 50, "params": {"direction": Vector2(0, 1)}, "revision": 0}, func(): return 6)
	check(str(fade_dir_result.get("error", "")).is_empty(), "Fire and Fade with explicit direction executes: %s" % str(fade_dir_result.get("error", "")))
	check(Vector2(fade_dir_state.units[500].position).y > 5.0 and absf(Vector2(fade_dir_state.units[500].position).x) < 1.5, "Explicit direction moves the unit north instead of the auto away fallback: %s" % str(fade_dir_state.units[500].position))
	# Explicit disembark position: Berzerkers placed around the human point
	# (0,5) north of the Rhino instead of the deterministic scan spot.
	var disembark_point_state: Dictionary = {
		"phase": "movement", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5}, "board_size": Vector2(60, 44),
		"detachments": {2: "goretrack-onslaught"},
		"world_eaters": {"enabled": true, "detachments": {2: "goretrack-onslaught"}, "active_stratagems": {}, "used_once": {}},
		"squads": {80: {"id": 80, "owner": 2, "faction": "World Eaters", "name": "Rhino"}, 81: {"id": 81, "owner": 2, "faction": "World Eaters", "name": "Khorne Berzerkers", "embarked_in": 800}, 83: {"id": 83, "owner": 1, "faction": "Space Marines", "name": "Intercessors"}},
		"units": {
			800: {"squad": 80, "owner": 2, "wounds": 10, "max_wounds": 10, "position": Vector2(0, 0), "on_battlefield": true, "definition_id": "40kdc:11e:world-eaters:rhino", "keywords": ["RHINO", "VEHICLE", "TRANSPORT"]},
			810: {"squad": 81, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": false, "definition_id": "40kdc:11e:world-eaters:khorne-berzerkers", "keywords": ["KHORNE BERZERKERS", "INFANTRY"]},
			811: {"squad": 81, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2(0, 0), "on_battlefield": false, "definition_id": "40kdc:11e:world-eaters:khorne-berzerkers", "keywords": ["KHORNE BERZERKERS", "INFANTRY"]},
			830: {"squad": 83, "owner": 1, "wounds": 2, "max_wounds": 2, "position": Vector2(15, 0), "on_battlefield": true, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
		},
	}
	var disembark_point_result := MCS.execute(disembark_point_state, 2, {"kind": MCS.FACTION_INTERACTIVE_ACTION, "action_id": "aggressive-disembarkation", "squad": 80, "target_squad": 81, "params": {"position": Vector2(0, 5)}, "revision": 0}, func(): return 6)
	check(str(disembark_point_result.get("error", "")).is_empty(), "Aggressive Disembarkation with explicit position executes: %s" % str(disembark_point_result.get("error", "")))
	var disembark_center := Vector2.ZERO
	for point_model: int in [810, 811]:
		disembark_center += Vector2(disembark_point_state.units[point_model].position)
	disembark_center /= 2.0
	check(disembark_center.distance_to(Vector2(0, 5)) < 2.5 and disembark_center.y > 3.0, "Explicit disembark point honored over the scan spot (center %s)" % str(disembark_center))
	# Set BS primitive: Auto-divinatory Targeting sets BS to 3+ through the
	# ModifierPipeline Set stage (11e §04 order: Set before Add/Sub).
	var set_skill_state: Dictionary = {
		"phase": "shooting", "active": 1, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"adeptus_mechanicus": {"enabled": true, "active_stratagems": {60: {"auto-divinatory-targeting": {"turn": 2, "phase_key": "2:shooting"}}}},
		"squads": {60: {"id": 60, "owner": 1, "faction": "Adeptus Mechanicus", "name": "Skitarii"}},
		"units": {},
	}
	var stratagem_effects_script: Variant = load("res://scripts/edition_11/stratagem_effects.gd")
	check(int(stratagem_effects_script.call("set_ballistic_skill", set_skill_state, 60, false)) == 3, "Auto-divinatory Targeting reader sets Ballistic Skill to 3+ for ranged attacks")
	check(int(stratagem_effects_script.call("set_ballistic_skill", set_skill_state, 60, true)) == 0, "Set BS does not leak into melee (ranged_only)")
	var attack_plan_script: Variant = load("res://scripts/edition_11/attack_plan.gd")
	var set_then_add: Dictionary = attack_plan_script.call("_resolve_skill_with_set", set_skill_state, 60, false, 4, 1, false)
	check(int(set_then_add.get("value", -1)) == 2 and int((set_then_add.get("pipe", {}) as Dictionary).get("final", -1)) == 2, "Set-then-Add resolves BS4 -> set 3+ -> +1 modifier = 2+: %s" % str(set_then_add))
	var set_pipe_entries: Array = (set_then_add.get("pipe", {}) as Dictionary).get("entries", [])
	check(set_pipe_entries.size() == 2 and int((set_pipe_entries[0] as Dictionary).get("layer", -1)) == 10 and int((set_pipe_entries[1] as Dictionary).get("layer", -1)) == 40, "Skill pipe records the Set entry (layer 10) before the Add entry (layer 40)")
	var set_ignored: Dictionary = attack_plan_script.call("_resolve_skill_with_set", set_skill_state, 60, false, 4, 1, true)
	check(int(set_ignored.get("value", -1)) == 4, "Ignored skill modifiers also suppress the stratagem Set (base BS4 preserved)")
	var set_no_effect: Dictionary = attack_plan_script.call("_resolve_skill_with_set", set_skill_state, 60, true, 4, 1, false)
	check(int(set_no_effect.get("value", -1)) == 3 and (set_no_effect.get("pipe", {}) as Dictionary).is_empty(), "Without a Set the legacy additive path is unchanged (BS4 +1 = 3+) with no pipe evidence")
	# Truthful Log-only disclosure for generic recorded-only stratagems.
	check(bool(tyrant.get("automated_effect", false)), "Automated Necron stratagem exposes automated_effect=true")
	check(bool(rapid.get("automated_effect", false)), "Automated Tyranid stratagem exposes automated_effect=true")
	var log_only_state: Dictionary = {
		"phase": "command", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5},
		"detachments": {2: "invasion-fleet"},
		"tyranids": {"enabled": true, "detachments": {2: "invasion-fleet"}, "active_stratagems": {}},
		"squads": {10: {"id": 10, "owner": 2, "faction": "Tyranids"}},
		"units": {100: {"squad": 10, "wounds": 5, "on_battlefield": true, "definition_id": "40kdc:11e:tyranids:termagants"}},
	}
	var log_only_rows := FIA.available_actions(log_only_state, 2)
	var predatory := _find(log_only_rows, "predatory-imperative")
	check(not predatory.is_empty() and not bool(predatory.get("automated_effect", true)), "Duration-only metadata stratagem exposes automated_effect=false")
	var panel_script: Variant = load("res://scripts/ui/faction_actions_panel.gd")
	var panel: Control = panel_script.new()
	root.add_child(panel)
	await process_frame
	var auto_panel_state := tstate.duplicate(true)
	auto_panel_state["faction_action_uses"] = {}
	panel.refresh_actions(auto_panel_state, 2)
	await process_frame
	var saw_automated_btn := false
	for btn: Button in panel._buttons:
		if "Rapid Regeneration" in btn.text:
			saw_automated_btn = true
			check("Log only" not in btn.text, "Automated stratagem button omits Log only badge: %s" % btn.text)
	check(saw_automated_btn, "FactionActionsPanel rendered automated stratagem button")
	panel.refresh_actions(log_only_state, 2)
	await process_frame
	var saw_log_only_btn := false
	for btn2: Button in panel._buttons:
		if "Predatory Imperative" in btn2.text:
			saw_log_only_btn = true
			check("Log only" in btn2.text and "manually" in btn2.tooltip_text.to_lower(), "Log-only stratagem button renders badge and tooltip: %s" % btn2.text)
	check(saw_log_only_btn, "FactionActionsPanel rendered log-only stratagem button")
	panel.queue_free()
	await process_frame
	print("Faction interactive actions: %d failures" % failures)
	quit(0 if failures == 0 else 1)
