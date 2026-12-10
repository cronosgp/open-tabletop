extends SceneTree
## Focused checks for the Imperial Agents datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/imperial_agents_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/imperial_agents_rules.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state() -> Dictionary:
	return {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": "shooting",
		"battle_round": 1,
		"active": 1,
		"imperial_agents": {
			"enabled": true,
			"detachments": {1: "imperialis-fleet", 2: "imperialis-fleet"},
			"at_all_costs": {},
			"active_stratagems": {},
			"fleetmaster_used_round": {},
		},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2,
		keywords: Array, wounds: int = 1, toughness: int = 3) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:imperial-agents:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 0.5},
		"keywords": keywords,
		"movement": 6,
		"defense": {"toughness": toughness, "save_target": 3, "invulnerable_target": 0},
		"melee_weapons": [{"id": "test-blade"}],
		"ranged_weapons": [{"id": "test-gun"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func _lead(state: Dictionary, leader_id: int, leader_slug: String, squad: int, owner: int,
		keywords: Array, position: Vector2 = Vector2.ZERO) -> void:
	_add(state, leader_id, squad, owner, leader_slug, position, keywords, 4)
	state.units[leader_id]["attachment_role"] = "leader"
	var body: int = leader_id + 100
	_add(state, body, squad, owner, "bodyguard-squad", position + Vector2(1, 0), ["AGENTS OF THE IMPERIUM", "INFANTRY"], 1)
	state.units[body]["attachment_role"] = "bodyguard"
	state.squads[squad]["attached"] = true
	state.squads[squad]["starting_strength"] = 2

func _objective_state(state: Dictionary, position: Vector2 = Vector2(2, 0), controller: int = 1) -> void:
	state["mission"] = {"objectives": [{"name": "Objective A", "kind": "marker", "position": position, "controller": controller, "elevation": 0.0}]}

func run() -> void:
	check(Abilities.IMPLEMENTED_SLUGS.size() >= 60, "Datasheet module lists the implemented ability slugs")
	check(Rules.DATASHEET_CAPABILITIES.size() > 0, "Rules module declares admitted datasheet capabilities")

	# Assassins.
	var state := _state()
	_add(state, 1, 1, 1, "vindicare-assassin", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "CHARACTER"])
	check(bool(Abilities.activate_deadshot(state, 1).get("ok", false)), "Deadshot activates for a Vindicare Assassin")
	check(Abilities.deadshot_detection_bonus(state, 1) == 15, "Deadshot grants +15\" detection range")
	check(int(Abilities.activate_shieldbreaker(state, 1).get("wound_bonus", 0)) == 1, "Shieldbreaker adds 1 to the Wound roll")
	check(not Abilities.activate_shieldbreaker(state, 1).get("ok", false), "Shieldbreaker is once per battle")

	state = _state()
	_add(state, 1, 1, 1, "culexus-assassin", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "CHARACTER"])
	var fnp: Array = Abilities.feels_no_pain_for_unit(state, state.units[1])
	check(fnp.size() == 1 and int(fnp[0].get("target", 0)) == 2 and str(fnp[0].get("against", "")) == "psychic",
		"Abomination grants Feel No Pain 2+ against Psychic Attacks")
	state.phase = "movement"
	check(Abilities.etheric_emergence(state, 1).get("ok", false), "Etheric Emergence activates in the Movement phase")
	check(Abilities.charge_blocked(state, 1), "Etheric Emergence blocks charging until end of turn")

	state = _state()
	_add(state, 1, 1, 1, "culexus-assassin", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "INFANTRY"])
	_add(state, 2, 2, 2, "enemy-psyker", Vector2(5, 0), ["CHAOS", "PSYKER", "INFANTRY"])
	_add(state, 3, 3, 2, "enemy-line", Vector2(6, 0), ["CHAOS", "INFANTRY"])
	state.phase = "command"
	var horror := Abilities.soulless_horror(state, 1)
	check(horror.get("ok", false) and (horror.get("targets", []) as Array).size() == 2, "Soulless Horror reaches enemies within 9\"")
	var psyker_modifier := -1
	for target: Dictionary in horror.get("targets", []):
		if int(target.get("squad", -1)) == 2:
			psyker_modifier = int(target.get("modifier", 0))
	check(psyker_modifier == -2, "Soulless Horror subtracts 2 from a PSYKER Battle-shock test")

	# Eversor Overkill.
	state = _state()
	_add(state, 1, 1, 1, "eversor-assassin", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "CHARACTER"], 4)
	state.phase = "movement"
	check(bool(Abilities.activate_overkill(state, 1).get("ok", false)), "Overkill activates in the Movement phase")
	check(Abilities.move_bonus(state, 1) == 6.0, "Overkill adds 6\" Move")
	var profile := {"attacks": 4, "strength": 5, "ap": -2, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(int(profile.attacks) == 7, "Overkill adds 3 melee Attacks")

	# Inquisition characters.
	state = _state()
	_lead(state, 1, "inquisitor-greyfax", 1, 1, ["AGENTS OF THE IMPERIUM", "IMPERIUM", "PSYKER", "CHARACTER", "INQUISITOR"])
	_add(state, 2, 2, 2, "enemy-squad", Vector2(6, 0), ["CHAOS", "INFANTRY"], 1)
	state.squads[2]["starting_strength"] = 3
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "No Mercy adds +1 Hit against Below Half-strength")
	profile = {"attacks": 1, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile.keywords.get("anti-psyker", 0)) == 4, "Psyoculum grants Anti-Psyker 4+ to ranged weapons")

	state = _state()
	_lead(state, 1, "inquisitor-draxus", 1, 1, ["AGENTS OF THE IMPERIUM", "IMPERIUM", "PSYKER", "CHARACTER", "INQUISITOR"])
	_add(state, 2, 2, 2, "enemy-xenos", Vector2(6, 0), ["AELDARI", "INFANTRY"])
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "Xenos Hunter adds +1 Hit against non-IMPERIUM/CHAOS")

	state = _state()
	_lead(state, 1, "inquisitor-coteaz", 1, 1, ["AGENTS OF THE IMPERIUM", "IMPERIUM", "PSYKER", "CHARACTER", "INQUISITOR"])
	check(Abilities.malefic_wardings_invulnerable(state, state.units[1], "psychic", false) == 4,
		"Malefic Wardings grants a 4+ invulnerable save against Psychic Attacks")
	state.phase = "command"
	_add(state, 2, 2, 2, "enemy-squad", Vector2(10, 0), ["CHAOS", "INFANTRY"])
	check(bool(Abilities.mark_glovodan(state, 1, 2).get("ok", false)), "Glovodan marks an enemy within 18\"")
	check(Abilities.ignores_cover(state, 3, 2, false), "Glovodan denies the target the Benefit of Cover")

	# Voidsmen and Breachers.
	state = _state()
	_add(state, 1, 1, 1, "voidsmen-at-arms", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "VOIDFARERS", "INFANTRY"])
	_add(state, 2, 2, 2, "enemy-near", Vector2(5, 0), ["CHAOS", "INFANTRY"])
	_add(state, 3, 3, 2, "enemy-far", Vector2(20, 0), ["CHAOS", "INFANTRY"])
	check(Abilities.masters_of_close_confines_applies(state, 1, 1, 2), "Masters of Close Confines applies to the closest target")
	profile = {"attacks": 1, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(bool(profile.keywords.get("lethal-hits", false)), "Masters of Close Confines grants Lethal Hits")

	state = _state()
	_add(state, 1, 1, 1, "imperial-navy-breachers", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "INFANTRY"])
	_add(state, 2, 2, 2, "enemy-squad", Vector2(8, 0), ["CHAOS", "INFANTRY"])
	_objective_state(state, Vector2(8, 0))
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "failed",
		"Breaching Team re-rolls the whole Wound roll against a unit on an objective")
	check(Abilities.endurant_shield_save(_wargear_unit("endurant-shield")) == 4, "Endurant Shield grants a 4+ invulnerable save")
	check(Abilities.gheistskull_range_inches(state, 1) == 18.0, "Gheistskull extends the Explosives range to 18\"")

	# Arbites.
	state = _state()
	_add(state, 1, 1, 1, "exaction-squad", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "INFANTRY"], 1)
	state.units[1]["ia_arbites_loadout"] = "medi-kit"
	_add(state, 2, 2, 2, "enemy-squad", Vector2(9, 0), ["CHAOS", "INFANTRY"])
	check(bool(Abilities.select_imperial_law_target(state, 1, 2).get("ok", false)), "Imperial Law selects an enemy at battle start")
	profile = {"attacks": 1, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(bool(profile.keywords.get("lethal-hits", false)) and bool(profile.keywords.get("precision", false)),
		"Imperial Law grants Lethal Hits and Precision")
	_add(state, 3, 1, 1, "exaction-squad", Vector2(1, 0), ["AGENTS OF THE IMPERIUM", "INFANTRY"], 1)
	state.units[3]["wounds"] = 0
	state.units[3]["max_wounds"] = 1
	state.phase = "command"
	state.squads[1]["starting_strength"] = 2
	check(int(Abilities.use_arbites_medi_kit(state, 1, 3).get("returned", 0)) == 1, "Arbites Medi-kit returns a destroyed model")

	# Watch Master.
	state = _state()
	_add(state, 1, 1, 1, "imperial-agents-watch-master", Vector2.ZERO,
		["AGENTS OF THE IMPERIUM", "IMPERIUM", "CHARACTER", "INFANTRY"], 5)
	_add(state, 2, 2, 2, "enemy-character", Vector2(8, 0), ["CHAOS", "CHARACTER", "INFANTRY"])
	check(Abilities.hit_reroll(state, 1, 1, 2, false) == "ones", "Watch Master re-rolls Hit rolls of 1 against CHARACTER")
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "ones", "Watch Master re-rolls Wound rolls of 1 against CHARACTER")
	state.phase = "command"
	check(bool(Abilities.set_strategic_acumen(state, 1, "assault").get("ok", false)), "Strategic Acumen sets a doctrine")
	check(Abilities.charge_after_advance(state, 1), "Assault doctrine allows a charge after Advancing")
	check(bool(Abilities.set_purgatus_quarry(state, 1, 2).get("ok", false)), "Purgatus Quarry marks a hunted unit")
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "ones", "Purgatus Quarry re-rolls Wound rolls of 1")

	# Deathwatch and Aquila Kill Team.
	state = _state()
	_add(state, 1, 1, 1, "deathwatch-kill-team", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "IMPERIUM", "INFANTRY"])
	_add(state, 2, 2, 2, "enemy-xenos", Vector2(8, 0), ["AELDARI", "INFANTRY"])
	_add(state, 3, 3, 2, "enemy-imperium", Vector2(9, 0), ["IMPERIUM", "INFANTRY"])
	check(Abilities.hit_reroll(state, 1, 1, 2, false) == "failed", "Death to the Alien re-rolls all Hit rolls against non-IMPERIUM/CHAOS")
	check(Abilities.hit_reroll(state, 1, 1, 3, false) == "ones", "Death to the Alien only re-rolls 1s against IMPERIUM")
	check(Abilities.kill_team_toughness(state, 1) == 3, "Kill Team uses the majority Toughness characteristic")

	# Ministorum Priest and Sanctifiers.
	state = _state()
	_lead(state, 1, "ministorum-priest", 1, 1, ["AGENTS OF THE IMPERIUM", "IMPERIUM", "CHARACTER", "INFANTRY", "MINISTORUM PRIEST"])
	state.units[101]["definition_id"] = "40kdc:11e:imperial-agents:sanctifiers"
	state.units[101]["keywords"] = ["AGENTS OF THE IMPERIUM", "IMPERIUM", "INFANTRY"]
	_add(state, 2, 2, 2, "enemy-squad", Vector2(5, 0), ["CHAOS", "INFANTRY"], 2)
	check(Abilities.attacker_wound_modifier(state, 1, 1, 2, true) == 1,
		"Ministorum Sermon adds +1 to melee Wound rolls while a Ministorum Priest is present")
	state.phase = "fight"
	check(bool(Abilities.activate_zealot(state, 1).get("ok", false)), "Zealot activates in the Fight phase")
	profile = {"attacks": 4, "strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(int(profile.attacks) == 7 and int(profile.strength) == 8, "Zealot adds 3 Strength and Attacks")

	state = _state()
	_add(state, 1, 1, 1, "sanctifiers", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "IMPERIUM", "INFANTRY"])
	state.units[1]["ia_sanctifier_loadout"] = "simulacrum-imperialis"
	check(Abilities.leadership_override(state, 1, 7) == 6, "Simulacrum Imperialis improves Leadership by 1")
	state.units[1]["ia_sanctifier_loadout"] = "standard"
	state.units[1]["ia_cherub"] = true
	check(Abilities.cherub_available(state, 1), "Cherub is available when the unit carries it")
	check(Abilities.stratagem_cp_discount(state, 1, 1, "command-reroll") == 1, "Cherub makes Command Re-roll cost 0CP")
	Abilities.consume_stratagem_cp_discount(state, 1, 1, "command-reroll")
	check(not Abilities.cherub_available(state, 1), "Cherub is spent after use")

	# Grey Knights.
	state = _state()
	_add(state, 1, 1, 1, "grey-knights-terminator-squad", Vector2.ZERO,
		["AGENTS OF THE IMPERIUM", "IMPERIUM", "INFANTRY", "PSYKER", "TERMINATOR"], 3, 6)
	state.squads[1]["charged"] = true
	profile = {"attacks": 3, "strength": 6, "ap": -2, "damage": 2, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(bool(profile.keywords.get("lethal-hits", false)), "Hammerhand grants Lethal Hits after a Charge move")
	state.units[1]["ia_gk_terminator_loadout"] = "ancients-banner"
	check(Abilities.oc_bonus(state, 1) == 1, "Ancient's Banner adds 1 Objective Control")
	state.units[1]["ia_gk_terminator_loadout"] = "narthecium"
	_add(state, 2, 1, 1, "grey-knights-terminator-squad", Vector2(1, 0),
		["AGENTS OF THE IMPERIUM", "IMPERIUM", "INFANTRY", "PSYKER", "TERMINATOR"], 3, 6)
	state.units[2]["wounds"] = 0
	state.phase = "command"
	check(int(Abilities.use_narthecium(state, 1).get("returned", 0)) == 1, "Narthecium returns one destroyed model")

	# Sisters of Battle, transports and Corvus.
	state = _state()
	_add(state, 1, 1, 1, "sisters-of-battle-squad", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "IMPERIUM", "INFANTRY"])
	_objective_state(state, Vector2(1, 0), 1)
	state.phase = "command"
	check(bool(Abilities.mark_defenders_of_the_faith(state, 1, 0).get("ok", false)),
		"Defenders of the Faith secures a controlled objective")
	check(int(state.mission.objectives[0].get("secured", 0)) == 1, "Defenders of the Faith applies sticky control")

	state = _state()
	_add(state, 1, 1, 1, "sisters-of-battle-immolator", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "VEHICLE"], 12, 10)
	_add(state, 2, 2, 2, "enemy-squad", Vector2(10, 0), ["CHAOS", "INFANTRY"])
	check(bool(Abilities.mark_purge_and_cleanse(state, 1, 2).get("ok", false)), "Purge and Cleanse marks a unit hit by the Immolator")
	check(Abilities.ignores_cover(state, 1, 2, false), "Purge and Cleanse denies the target's cover")

	state = _state()
	_add(state, 1, 1, 1, "imperial-agents-corvus-blackstar", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "VEHICLE", "FLY"], 14, 10)
	check(Abilities.blackstar_cluster_launcher(state, 1, 2, func() -> int: return 4) == 6,
		"Blackstar Cluster Launcher inflicts 1 mortal wound per 4+")
	check(Abilities.rapid_deployment_disembark_after_advance(state, 1) == false,
		"Rapid Deployment only applies to the Inquisitorial Chimera")

	# Rhino Self Repair and Chimera Rapid Deployment.
	state = _state()
	_add(state, 1, 1, 1, "imperial-rhino", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "VEHICLE"], 10, 9)
	state.units[1]["wounds"] = 8
	Rules.start_command(state)
	check(int(state.units[1].wounds) == 9, "Self Repair restores 1 lost wound at the start of the Command phase")
	_add(state, 2, 2, 1, "inquisitorial-chimera", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "VEHICLE"], 12, 9)
	check(Abilities.rapid_deployment_disembark_after_advance(state, 2), "Rapid Deployment allows disembarking after Advance")

	# Assigned Agents construction interactions.
	state = _state()
	_add(state, 1, 1, 1, "rogue-trader-entourage", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "IMPERIUM", "VOIDFARERS", "CHARACTER"])
	_add(state, 2, 2, 1, "voidsmen-at-arms", Vector2(1, 0), ["AGENTS OF THE IMPERIUM", "VOIDFARERS", "INFANTRY"])
	check(Abilities.navy_bodyguard_allowance(state, 1) == 1, "Navy Bodyguard counts VOIDFARERS Character units")
	check(Abilities.voidsmen_retinue_exempt(state, 1), "Navy Bodyguard exempts one Voidsmen-at-arms unit")
	_add(state, 3, 3, 1, "inquisitor", Vector2(2, 0), ["AGENTS OF THE IMPERIUM", "IMPERIUM", "CHARACTER", "INQUISITOR"])
	_add(state, 4, 4, 1, "inquisitorial-agents", Vector2(3, 0), ["AGENTS OF THE IMPERIUM", "IMPERIUM", "INFANTRY"])
	check(Abilities.inquisitorial_henchmen_allowance(state, 1) == 1,
		"Inquisitorial Henchmen counts Inquisitor units")
	_add(state, 5, 5, 1, "imperium-battleline", Vector2(4, 0), ["IMPERIUM", "INFANTRY", "BATTLELINE"])
	check(bool(Abilities.warrant_of_trade(state, 1, [5]).get("ok", false)),
		"Warrant of Trade redeploys an IMPERIUM BATTLELINE unit")
	check(Abilities.shadow_assignment_cannot_be_warlord(state.units[1]) == false,
		"Shadow Assignment only applies to OFFICIO ASSASSINORUM models")
	state = _state()
	_add(state, 1, 1, 1, "vindicare-assassin", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "CHARACTER"])
	check(Abilities.shadow_assignment_cannot_be_warlord(state.units[1]), "Shadow Assignment prevents an Assassin Warlord")
	check(bool(Abilities.shadow_assignment_replacement(state, 1, "vindicare-assassin", "callidus-assassin", 110, 100).get("ok", false)),
		"Shadow Assignment replaces an Assassin with a cheaper one")

	state = _state()
	_add(state, 1, 1, 1, "grey-knights-terminator-squad", Vector2.ZERO,
		["AGENTS OF THE IMPERIUM", "IMPERIUM", "INFANTRY", "PSYKER", "TERMINATOR"], 3, 6)
	_add(state, 2, 2, 1, "inquisitor", Vector2(1, 0), ["AGENTS OF THE IMPERIUM", "IMPERIUM", "CHARACTER", "INQUISITOR"])
	state.units[2]["attachment_role"] = "leader"
	state.units[1]["squad"] = 2
	state.squads[2]["attached"] = true
	check(Abilities.rites_of_teleportation(state, 2), "Rites of Teleportation grants Deep Strike to attached Inquisitors")

	state = _state()
	_lead(state, 1, "inquisitor", 1, 1, ["AGENTS OF THE IMPERIUM", "IMPERIUM", "CHARACTER", "INQUISITOR"])
	check(Abilities.authority_of_the_inquisition(state, 1), "Authority of the Inquisition applies while leading a unit")
	state.units[101]["definition_id"] = "40kdc:11e:imperial-agents:sanctifiers"
	state.units[101]["keywords"] = ["AGENTS OF THE IMPERIUM", "IMPERIUM", "INFANTRY"]
	check(Abilities.sanctifiers_attached_scouts(state, 1) == 6, "Attached Unit grants Scouts 6\" to an attached Inquisitor")
	check(Abilities.aquila_attached_unit_allowed(state, 2) == false, "Attached Unit is limited to the declared datasheets")

	# Artemis and capability admission.
	state = _state()
	_add(state, 1, 1, 1, "imperial-agents-watch-captain-artemis", Vector2.ZERO,
		["AGENTS OF THE IMPERIUM", "IMPERIUM", "CHARACTER", "INFANTRY"], 4)
	state.units[1]["wounds"] = 0
	check(Abilities.unstoppable_champion_available(state, 1), "Unstoppable Champion is available once per army")
	var revived := Abilities.use_unstoppable_champion(state, 1, 1, func() -> int: return 2)
	check(bool(revived.get("returned", false)) and int(state.units[1].wounds) == 3,
		"Unstoppable Champion returns Artemis with 3 wounds on a 2+")
	check(not Abilities.unstoppable_champion_available(state, 1), "Unstoppable Champion is once per battle")

	state = _state()
	_add(state, 1, 1, 1, "imperial-agents-watch-captain-artemis", Vector2.ZERO,
		["AGENTS OF THE IMPERIUM", "IMPERIUM", "CHARACTER", "INFANTRY"])
	_add(state, 2, 2, 1, "imperial-agents-watch-master", Vector2(1, 0),
		["AGENTS OF THE IMPERIUM", "IMPERIUM", "CHARACTER", "INFANTRY"], 5)
	_add(state, 3, 3, 1, "imperial-rhino", Vector2(2, 0), ["AGENTS OF THE IMPERIUM", "VEHICLE"], 10, 9)
	Rules.enable(state, {1: "imperialis-fleet", 2: "imperialis-fleet"})
	check(Capabilities.enabled(state, "tactical-instinct"), "Tactical Instinct is admitted")
	check(Capabilities.enabled(state, "watch-master"), "Watch Master is admitted")
	check(Capabilities.enabled(state, "self-repair"), "Self Repair is admitted")
	check(str(state.capabilities.get("watch-master", {}).get("implementation", "")) == Abilities.ID,
		"Admission records the datasheet implementation id")
	check("tactical-instinct" in state.squads[1].get("enabled_abilities", []),
		"Per-squad admission adds datasheet capabilities to the owning squad")

	print("Imperial Agents datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _wargear_unit(id: String) -> Dictionary:
	return {"definition_id": "40kdc:11e:imperial-agents:imperial-navy-breachers", "wargear": [id], "keywords": []}
