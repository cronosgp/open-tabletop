extends SceneTree
## Focused checks for the Adeptus Mechanicus datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/adeptus_mechanicus_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/adeptus_mechanicus_rules.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state(phase: String = "shooting") -> Dictionary:
	var state := {
		"units": {}, "squads": {}, "turn": 1, "phase": phase,
		"battle_round": 1, "active": 1, "mission": {"objectives": []},
		"adeptus_mechanicus": {
			"enabled": true,
			"detachments": {1: "rad-zone-corps", 2: "rad-zone-corps"},
		},
	}
	Abilities.ensure_state(state)
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String,
		position: Vector2, keywords: Array, wounds: int = 1, role: String = "") -> void:
	state.units[id] = {
		"id": id, "definition_id": "40kdc:11e:adeptus-mechanicus:" + slug,
		"squad": squad, "owner": owner, "wounds": wounds, "max_wounds": wounds,
		"position": position, "elevation": 0.0, "base": {"radius_inches": 1.0},
		"keywords": keywords, "movement": 6, "leadership": 7, "attachment_role": role,
		"melee_weapons": [{"id": "close-combat-weapon"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {
			"owner": owner, "starting_strength": 1, "attached": false, "name": slug,
		}

func _objective(state: Dictionary, index: int, controller: int, position: Vector2) -> void:
	state.mission.objectives.append({
		"index": index, "controller": controller, "position": position,
		"kind": "marker", "secured": -1, "name": "Objective %d" % index,
	})

func run() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "archaeopter-stratoraptor", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "VEHICLE", "FLY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(6, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "jump-unit", Vector2(6, 0), ["INFANTRY", "FLY"])
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "Strafing Run adds +1 Hit")
	check(Abilities.hit_bonus(state, 1, 1, 3, false) == 0, "Strafing Run ignores FLY targets")

	state = _state()
	_add(state, 1, 1, 1, "kataphron-breachers", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "INFANTRY"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(12, 0), ["INFANTRY"])
	_add(state, 3, 3, 1, "skitarii-rangers", Vector2(4, 0),
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII", "BATTLELINE"])
	check(Abilities.hit_reroll(state, 1, 1, 2, true, {}) == "all",
		"Breaching Command re-rolls the Hit roll near Battleline")
	var breach_far := _state()
	_add(breach_far, 1, 1, 1, "kataphron-breachers", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "INFANTRY"])
	_add(breach_far, 2, 2, 2, "enemy-infantry", Vector2(12, 0), ["INFANTRY"])
	check(Abilities.hit_reroll(breach_far, 1, 1, 2, true, {}) == "ones",
		"Breaching Command re-rolls Hit rolls of 1 without Battleline")

	state = _state()
	_add(state, 1, 1, 1, "skitarii-marshal", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "CHARACTER", "SKITARII"], 4, "leader")
	_add(state, 2, 1, 1, "skitarii-rangers", Vector2(1, 0),
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII"], 1, "bodyguard")
	_add(state, 3, 2, 2, "enemy-infantry", Vector2(8, 0), ["INFANTRY"])
	check(Abilities.hit_reroll(state, 1, 2, 3, true, {}) == "all",
		"Control Edict re-rolls Hit rolls while leading")

	state = _state()
	_add(state, 1, 1, 1, "sydonian-dragoons-with-radium-jezzails", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "SKITARII", "VEHICLE"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(12, 0), ["INFANTRY"])
	_add(state, 3, 3, 2, "enemy-vehicle", Vector2(12, 0), ["VEHICLE"])
	check(bool(Abilities.set_focused_hunter_target(state, 1, 2).get("ok", false)),
		"Focused Hunters selects an enemy unit at the start of the battle")
	check(Abilities.hit_reroll(state, 1, 1, 2, false, {}) == "all",
		"Focused Hunters re-rolls the Hit roll against its target")
	check(Abilities.hit_reroll(state, 1, 1, 3, false, {}) == "none",
		"Focused Hunters does not re-roll against another unit")

	state = _state()
	_add(state, 1, 1, 1, "tech-priest-manipulus", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "CHARACTER"], 4, "leader")
	_add(state, 2, 1, 1, "skitarii-rangers", Vector2(1, 0),
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII"], 1, "bodyguard")
	var galvanic := {"name": "Galvanic rifle", "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, false, galvanic)
	check(bool(galvanic.keywords.get("lethal-hits", false)),
		"Galvanic Field grants Lethal Hits while leading")

	state = _state("command")
	_add(state, 1, 1, 1, "cybernetica-datasmith", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "CHARACTER", "VEHICLE"], 4, "leader")
	_add(state, 2, 1, 1, "kastelan-robots", Vector2(2, 0),
		["ADEPTUS MECHANICUS", "VEHICLE", "KASTELAN ROBOTS"], 7, "bodyguard")
	check(Abilities.kastelan_protocol(state, 1) == "aegis",
		"Kastelan Robots start in Aegis Protocols")
	check(bool(Abilities.set_kastelan_protocol(state, 1, "protector").get("ok", false)),
		"Battle Protocols change in the Command phase")
	var kastelan_ranged := {"name": "Heavy phosphor blaster", "attacks": 3, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, false, kastelan_ranged)
	check(int(kastelan_ranged.attacks) == 5, "Protector Protocol adds 2 ranged Attacks")
	var kastelan_melee := {"name": "Kastelan fist", "attacks": 4, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, true, kastelan_melee)
	check(int(kastelan_melee.attacks) == 4, "Protector Protocol does not add melee Attacks")
	Abilities.set_kastelan_protocol(state, 1, "conqueror")
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, true, kastelan_melee)
	check(int(kastelan_melee.attacks) == 6, "Conqueror Protocol adds 2 melee Attacks")

	state = _state()
	_add(state, 1, 1, 1, "cybernetica-datasmith", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "CHARACTER", "VEHICLE"], 4, "leader")
	_add(state, 2, 1, 1, "kastelan-robots", Vector2(2, 0),
		["ADEPTUS MECHANICUS", "VEHICLE", "KASTELAN ROBOTS"], 7, "bodyguard")
	var robotic := Abilities.feels_no_pain_for_unit(state, state.units[1])
	check(robotic.size() == 1 and int(robotic[0].get("target", 0)) == 4,
		"Robotic Bodyguard grants the Datasmith Feel No Pain 4+")

	state = _state()
	_add(state, 1, 1, 1, "corpuscarii-electro-priests", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "INFANTRY"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(8, 0), ["INFANTRY"])
	_add(state, 3, 3, 2, "enemy-monster", Vector2(8, 0), ["MONSTER"])
	check(bool(Abilities.apply_electro_shock(state, 1, 2).get("ok", false)),
		"Electro-shock marks a non-Monster/Vehicle unit")
	check(Abilities.is_shocked(state, 2), "Shocked units are tracked")
	check(Abilities.move_penalty(state, 2) == -2.0, "Electro-shock subtracts 2\" Move")
	check(Abilities.advance_bonus(state, 2) == -2, "Electro-shock subtracts 2 from Advance")
	check(Abilities.charge_modifier(state, 2) == -2, "Electro-shock subtracts 2 from Charge")
	check(not bool(Abilities.apply_electro_shock(state, 1, 3).get("ok", false)),
		"Electro-shock cannot target MONSTER units")

	state = _state()
	_add(state, 1, 1, 1, "sicarian-ruststalkers", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII"])
	_add(state, 2, 2, 1, "skitarii-rangers", Vector2(4, 0),
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII", "BATTLELINE"])
	check(Abilities.advance_bonus(state, 1) == 2, "Optimised Gait adds 2 near Battleline")
	check(Abilities.charge_modifier(state, 1) == 2, "Optimised Gait adds 2 to Charge near Battleline")

	state = _state()
	_add(state, 1, 1, 1, "onager-dunecrawler", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "VEHICLE"])
	_add(state, 2, 2, 1, "skitarii-rangers", Vector2(5, 0),
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII", "BATTLELINE"])
	check(Abilities.invulnerable_save_override(state, state.units[2], false) == 4,
		"Emanatus Force Field grants a 4+ invulnerable save against ranged attacks")
	check(Abilities.invulnerable_save_override(state, state.units[2], true) == 0,
		"Emanatus Force Field does not apply in melee")

	state = _state()
	_add(state, 1, 1, 1, "tech-priest-dominus", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "CHARACTER"], 6, "leader")
	_add(state, 2, 1, 1, "fulgurite-electro-priests", Vector2(1, 0),
		["ADEPTUS MECHANICUS", "INFANTRY", "ELECTRO-PRIESTS"], 1, "bodyguard")
	var electro_fnp := Abilities.feels_no_pain_for_unit(state, state.units[2])
	check(electro_fnp.size() == 1 and int(electro_fnp[0].get("target", 0)) == 4,
		"Lord of the Machine Cult grants Electro-priests Feel No Pain 4+")

	state = _state("command")
	_add(state, 1, 1, 1, "belisarius-cawl", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "MONSTER", "CHARACTER"], 10)
	_add(state, 2, 2, 1, "skitarii-rangers", Vector2(4, 0),
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII", "BATTLELINE"])
	_add(state, 3, 3, 2, "enemy-infantry", Vector2(12, 0), ["INFANTRY"])
	check(bool(Abilities.set_canticle(state, 1, "shroudpsalm").get("ok", false)),
		"Canticles of the Omnissiah select at the start of the Command phase")
	check(Abilities.unit_has_stealth(state, 2), "Shroudpsalm grants Stealth in the aura")
	Abilities.set_canticle(state, 1, "mantra-of-discipline")
	check(Abilities.oc_bonus(state, 2) == 1, "Binharic Courage adds 1 Objective Control")
	check(Abilities.leadership_override(state, 2, 7) == 6,
		"Binharic Courage adds 1 to Leadership tests")
	Abilities.set_canticle(state, 1, "invocation-of-machine-vengeance")
	check(bool(Abilities.set_machine_vengeance_target(state, 1, 3).get("ok", false)),
		"Invocation of Machine Vengeance marks an enemy unit")
	check(Abilities.hit_reroll(state, 2, 2, 3, false, {}) == "all",
		"Machine Vengeance re-rolls the Hit roll against its target")

	state = _state("command")
	_add(state, 1, 1, 1, "thulia-ghuld", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "MONSTER", "CHARACTER"], 8)
	_add(state, 2, 2, 1, "sicarian-ruststalkers", Vector2(4, 0),
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII"])
	check(bool(Abilities.set_icon_of_war(state, 1, "the-fires-of-mars", 2).get("ok", false)),
		"Rod of the War Forge selects an Icon of War ability")
	check(Abilities.fires_of_mars_active(state, 2),
		"The Fires of Mars activates both Imperatives for the unit")
	Abilities.set_icon_of_war(state, 1, "fanatical-devotion", 2)
	check(Abilities.shoot_after_advance(state, 2) and Abilities.charge_after_advance(state, 2),
		"Fanatical Devotion allows shooting and charging after Advancing")

	state = _state()
	_add(state, 1, 1, 1, "skorpius-dunerider", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "VEHICLE", "TRANSPORT"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(10, 0), ["INFANTRY"])
	_add(state, 3, 3, 1, "skitarii-rangers", Vector2(2, 0),
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII"])
	state.squads[3]["disembarked_from_transport"] = 1
	state.squads[3]["disembarked_turn"] = 1
	check(bool(Abilities.mark_fire_support(state, 1, 2).get("ok", false)),
		"Fire Support marks a unit hit by the Dunerider")
	check(Abilities.wound_reroll(state, 3, 3, 2, false) == "failed",
		"Fire Support re-rolls the Wound roll for disembarked units")

	state = _state()
	_add(state, 1, 1, 1, "serberys-sulphurhounds", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "MOUNTED", "SKITARII"])
	_add(state, 2, 1, 1, "serberys-sulphurhounds", Vector2(1, 0),
		["ADEPTUS MECHANICUS", "MOUNTED", "SKITARII"])
	_add(state, 3, 2, 2, "enemy-infantry", Vector2(2, 0), ["INFANTRY"])
	state.squads[1]["charged"] = true
	var d4 := func() -> int: return 4
	check(Abilities.line_breakers_mortal_wounds(state, 1, 2, d4) == 2,
		"Line-breakers rolls one D6 per engaged model on a 4+")
	check(Abilities.line_breakers_mortal_wounds(state, 1, 2, d4, true) >= 2,
		"Line-breakers adds 2 when the charge started near Battleline")

	state = _state("fight")
	_add(state, 1, 1, 1, "archaeopter-fusilave", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "VEHICLE", "AIRCRAFT"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(20, 0), ["INFANTRY"])
	check(Abilities.bomb_rack_mortal_wounds(state, 1, 2, d4) == 6,
		"Bomb Rack rolls six D6 and inflicts a mortal wound on each 4+")

	state = _state()
	_add(state, 1, 1, 1, "skorpius-disintegrator", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "VEHICLE"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(12, 0), ["INFANTRY"])
	_add(state, 3, 3, 2, "enemy-monster", Vector2(12, 0), ["MONSTER"])
	check(Abilities.blistering_salvoes_hit_bonus(state, 1, "belleros energy cannon", 2) == 1,
		"Blistering Salvoes adds 1 with a belleros cannon against Infantry")
	check(Abilities.blistering_salvoes_hit_bonus(state, 1, "belleros energy cannon", 3) == 0,
		"Blistering Salvoes does not help belleros against Monsters")

	state = _state()
	_add(state, 1, 1, 1, "sydonian-skatros", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(12, 0), ["INFANTRY"])
	_add(state, 3, 3, 2, "enemy-vehicle", Vector2(12, 0), ["VEHICLE"])
	check(Abilities.achillan_eye_wound_reroll(state, 1, "radium jezzail", 2) == "failed",
		"Achillan Eye re-rolls Wounds with a radium jezzail against Infantry")
	check(Abilities.achillan_eye_wound_reroll(state, 1, "skatros transuranic arquebus", 3)
		== "failed", "Achillan Eye re-rolls Wounds with the arquebus against Vehicles")

	state = _state("command")
	_add(state, 1, 1, 1, "skitarii-rangers", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII", "BATTLELINE"])
	_objective(state, 0, 1, Vector2(1, 0))
	check(Abilities.objective_scouted_secure(state, 1).begins_with("Objective Scouted"),
		"Objective Scouted secures a controlled objective at the end of the Command phase")

	state = _state()
	_add(state, 1, 1, 1, "skitarii-rangers", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII", "BATTLELINE"])
	_add(state, 2, 2, 1, "kataphron-breachers", Vector2(10, 0),
		["ADEPTUS MECHANICUS", "INFANTRY"])
	check(Abilities.sentinel_directives_hit_threshold(state, 2) == 0,
		"Sentinel Directives only applies to Kataphron Destroyers")
	_add(state, 3, 3, 1, "kataphron-destroyers", Vector2(10, 0),
		["ADEPTUS MECHANICUS", "INFANTRY"])
	check(Abilities.sentinel_directives_hit_threshold(state, 3) == 5,
		"Sentinel Directives scores Fire Overwatch hits on 5+")
	check(Abilities.network_override_active(state, 1) == false,
		"Network Override needs a Tech-Priest in the Servitor unit")

	state = _state()
	_add(state, 1, 1, 1, "skitarii-rangers", Vector2.ZERO,
		["ADEPTUS MECHANICUS", "INFANTRY", "SKITARII", "BATTLELINE"])
	check(Rules.DATASHEET_CAPABILITIES.size() == 62,
		"Datasheet capability list covers every implemented slug")
	check("battle-protocols" in Rules.DATASHEET_CAPABILITIES,
		"Datasheet capability list includes Battle Protocols")
	Rules.enable(state, {1: "rad-zone-corps"})
	check(Capabilities.enabled(state, "supreme-commander"),
		"Datasheet abilities are admitted into the capability registry")
	check(str(state.capabilities.get("supreme-commander", {}).get("implementation", "")) ==
		Abilities.ID, "Admission records the datasheet implementation id")
	check("supreme-commander" in state.squads[1].get("enabled_abilities", []),
		"Datasheet abilities are admitted on Adeptus Mechanicus squads")

	print("Adeptus Mechanicus datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
