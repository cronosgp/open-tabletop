extends SceneTree
## Focused checks for the Chaos Space Marines datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/chaos_space_marines_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/chaos_space_marines_rules.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state() -> Dictionary:
	var state := {
		"units": {}, "squads": {}, "turn": 1, "phase": "command",
		"battle_round": 1, "active": 1, "chaos_space_marines": {"enabled": true},
	}
	Abilities.ensure_state(state)
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2,
		keywords: Array, wounds: int = 1, role: String = "") -> void:
	state.units[id] = {
		"id": id, "definition_id": "40kdc:11e:chaos-space-marines:" + slug,
		"squad": squad, "owner": owner, "wounds": wounds, "max_wounds": wounds,
		"position": position, "elevation": 0.0, "base": {"radius_inches": 1.0},
		"keywords": keywords, "movement": 6, "leadership": 6, "attachment_role": role,
		"melee_weapons": [{"id": "accursed-weapon"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func _record_attached(state: Dictionary, squad: int, strength: int = 2) -> void:
	state.squads[squad]["attached"] = true
	state.squads[squad]["starting_strength"] = strength

func run() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "chaos-space-marines-heldrake", Vector2.ZERO, ["HERETIC ASTARTES", "VEHICLE", "FLY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(4, 0), ["ADEPTUS ASTARTES", "INFANTRY", "FLY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(4, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "Airborne Predator adds +1 Hit against FLY")
	check(Abilities.hit_bonus(state, 1, 1, 3, false) == 0, "Airborne Predator does not add Hit against non-FLY")

	state = _state()
	_add(state, 1, 1, 1, "chaos-space-marines-chaos-predator-annihilator", Vector2.ZERO, ["HERETIC ASTARTES", "VEHICLE"])
	_add(state, 2, 2, 2, "enemy-vehicle", Vector2(8, 0), ["VEHICLE"])
	_add(state, 3, 3, 2, "enemy-infantry", Vector2(8, 0), ["INFANTRY"])
	check(Abilities.free_damage_reroll(state, 1, 2, false), "Annihilator re-rolls Damage against a Vehicle")
	check(not Abilities.free_damage_reroll(state, 1, 3, false), "Annihilator does not re-roll Damage against Infantry")

	state = _state()
	_add(state, 1, 1, 1, "chaos-terminator-squad", Vector2.ZERO, ["HERETIC ASTARTES", "INFANTRY"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(8, 0), ["INFANTRY"])
	state.chaos_space_marines.dark_pacts = {1: {1: "lethal-hits"}}
	check(Abilities.hit_reroll(state, 1, 1, 2, true, {}) == "all", "Despoilers re-roll Hit after a Dark Pact")
	state.chaos_space_marines.dark_pacts = {1: {1: "sustained-hits"}}
	check(Abilities.hit_reroll(state, 1, 1, 2, true, {}) == "all", "Despoilers work with either Dark Pact")

	state = _state()
	_add(state, 1, 1, 1, "chaos-space-marines-chaos-predator-destructor", Vector2.ZERO, ["HERETIC ASTARTES", "VEHICLE"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(8, 0), ["INFANTRY"])
	var profile := {"ap": 0, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile.get("ap", 0)) == -1, "Destructor improves AP by 1 against Infantry")
	var vehicle_profile := {"ap": 0, "keywords": {}}
	_add(state, 3, 3, 2, "enemy-vehicle", Vector2(8, 0), ["VEHICLE"])
	Abilities.apply_weapon_bonuses(state, 1, 1, 3, false, vehicle_profile)
	check(int(vehicle_profile.get("ap", 0)) == 0, "Destructor does not improve AP against Vehicles")

	state = _state()
	_add(state, 1, 1, 1, "abaddon-the-despoiler", Vector2.ZERO, ["HERETIC ASTARTES", "CHARACTER", "INFANTRY"])
	_add(state, 2, 2, 1, "legionaries", Vector2(3, 0), ["HERETIC ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "enemy-infantry", Vector2(8, 0), ["INFANTRY"])
	state.phase = "command"
	check(bool(Abilities.set_warmaster_mode(state, 1, "paragon-of-hatred").get("ok", false)), "The Warmaster selects Paragon of Hatred")
	state.phase = "shooting"
	check(Abilities.hit_reroll(state, 2, 2, 3, false, {}) == "all", "Paragon of Hatred grants full Hit re-rolls in Abaddon's aura")
	check(Abilities.dark_destiny_cp_gain(state, 1, 7) == 1, "Dark Destiny grants 1CP on a 7+ Dark Pact test")
	check(Abilities.dark_destiny_cp_gain(state, 1, 6) == 0, "Dark Destiny does not grant CP below 7")
	state.chaos_space_marines["dark_pacts"] = {}
	var abaddon_pact := Rules.make_dark_pact(state, 1, 1, "lethal-hits", 7, 0)
	check(int(abaddon_pact.get("cp", 0)) == 1, "Dark Pact integration reports Dark Destiny's CP")
	state.battle_round = 2
	state.phase = "command"
	Abilities.set_warmaster_mode(state, 1, "mark-of-chaos-ascendant")
	check(Abilities.invulnerable_save_override(state, state.units[2], false) == 4, "Mark of Chaos Ascendant grants a 4+ invulnerable save")

	state = _state()
	_add(state, 1, 1, 1, "heretic-astartes-daemon-prince", Vector2.ZERO, ["HERETIC ASTARTES", "DAEMON", "MONSTER"])
	_add(state, 2, 2, 1, "legionaries", Vector2(3, 0), ["HERETIC ASTARTES", "INFANTRY"])
	check(Abilities.unit_has_cover(state, 2), "Dark Blessing grants Cover to nearby Heretic Astartes Infantry")
	check(Abilities.unit_has_cover(state, 1) == false, "Dark Blessing does not grant Cover to the Daemon Prince")
	check(bool(Abilities.set_daemonic_allegiance(state, 1, "khorne").get("ok", false)), "Daemonic Allegiance records Khorne")
	var khorne := {"name": "Hellforged weapons – strike", "strength": 8, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, khorne)
	check(int(khorne.get("strength", 0)) == 10, "Khorne adds 2 Strength to hellforged weapons")

	state = _state()
	_add(state, 1, 1, 1, "chaos-space-marines-sorcerer", Vector2.ZERO, ["HERETIC ASTARTES", "CHARACTER", "PSYKER"], 4, "leader")
	_add(state, 2, 1, 1, "legionaries", Vector2(1, 0), ["HERETIC ASTARTES", "INFANTRY"], 2, "bodyguard")
	_record_attached(state, 1, 2)
	check(Abilities.defender_hit_modifier(state, 1, false) == -1, "Prescience subtracts 1 from Hit rolls against the led unit")
	_add(state, 3, 2, 1, "legionaries", Vector2(6, 0), ["HERETIC ASTARTES", "INFANTRY"])
	check(Abilities.defender_hit_modifier(state, 2, false) == 0, "Prescience does not affect a unit the Sorcerer does not lead")

	state = _state()
	_add(state, 1, 1, 1, "warpsmith", Vector2.ZERO, ["HERETIC ASTARTES", "CHARACTER", "INFANTRY"])
	_add(state, 2, 2, 1, "chaos-space-marines-forgefiend", Vector2(2, 0), ["HERETIC ASTARTES", "VEHICLE"], 10)
	state.units[2].wounds = 6
	var repaired := Abilities.use_master_of_mechanisms(state, 1, 2, func() -> int: return 3)
	check(bool(repaired.get("ok", false)) and int(repaired.get("healed", 0)) == 3, "Master of Mechanisms restores up to D3 wounds")
	check(Abilities.hit_bonus(state, 2, 2, 3, false) == 1, "Master of Mechanisms adds +1 Hit to the selected Vehicle")

	state = _state()
	_add(state, 1, 1, 1, "chaos-space-marines-chaos-rhino", Vector2.ZERO, ["HERETIC ASTARTES", "VEHICLE"], 10)
	state.units[1].wounds = 7
	Abilities.start_command(state)
	check(int(state.units[1].wounds) == 8, "Self Repair restores 1 wound at the start of Command")
	check(int(Abilities.self_repair(state, 1).get("healed", 0)) == 1, "Self Repair exposes the same heal as a helper")

	state = _state()
	_add(state, 1, 1, 1, "chosen", Vector2.ZERO, ["HERETIC ASTARTES", "INFANTRY"])
	_add(state, 2, 2, 1, "legionaries", Vector2(3, 0), ["HERETIC ASTARTES", "INFANTRY"])
	check(Abilities.charge_after_advance(state, 1) and Abilities.charge_after_fallback(state, 1), "Chosen Marauders can charge after Advance or Fall Back")
	check(Abilities.shoot_after_fallback(state, 1), "Chosen Marauders can shoot after Fall Back")
	check(not Abilities.charge_after_advance(state, 2), "Legionaries do not have Chosen Marauders")

	state = _state()
	_add(state, 1, 1, 1, "possessed", Vector2.ZERO, ["HERETIC ASTARTES", "INFANTRY", "DAEMON"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(8, 0), ["INFANTRY"])
	state.phase = "fight"
	check(not Abilities.activate_unholy_bloodshed(state, 1).get("ok", false), "Unholy Bloodshed requires a Dark Pact")
	state.chaos_space_marines.dark_pacts = {1: {1: "lethal-hits"}}
	check(Abilities.activate_unholy_bloodshed(state, 1).get("ok", false), "Unholy Bloodshed activates after a Dark Pact")
	check(not Abilities.chaos_icon_reroll_dark_pact(state, 1), "Chaos Icon is absent without the wargear")
	state.units[1]["csm_extra"] = true
	check(Abilities.chaos_icon_reroll_dark_pact(state, 1), "Chaos Icon allows re-rolling the Dark Pact test")
	var possessed := {"attacks": 3, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, possessed)
	check(bool(possessed.keywords.get("devastating-wounds", false)), "Unholy Bloodshed grants Devastating Wounds")

	state = _state()
	_add(state, 1, 1, 1, "chaos-space-marines-helbrute", Vector2.ZERO, ["HERETIC ASTARTES", "VEHICLE"])
	state.units[1].melee_weapons = [{"id": "helbrute-fist"}, {"id": "power-scourge"}, {"id": "close-combat-weapon"}]
	_add(state, 2, 2, 1, "legionaries", Vector2(3, 0), ["HERETIC ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "enemy-infantry", Vector2(8, 0), ["INFANTRY"])
	state.chaos_space_marines.dark_pacts = {1: {2: "lethal-hits"}}
	var dark_ascension := {"attacks": 3, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 2, 2, 3, true, dark_ascension)
	check(bool(dark_ascension.keywords.get("lethal-hits", false)) and int(dark_ascension.keywords.get("sustained-hits", 0)) == 1, "Dark Ascension grants both Dark Pact abilities")
	var devoted := {"attacks": 3, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 3, true, devoted)
	check(int(devoted.get("attacks", 0)) == 5, "Devoted to Destruction adds 2 Attacks with two melee weapons")

	state = _state()
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "INFANTRY"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(1, 0), ["INFANTRY"])
	check(Abilities.wound_reroll(state, 1, 1, 2, true) == "ones", "Veterans of the Long War re-roll Wound rolls of 1")
	state.mission = {"objectives": [{"kind": "point", "position": Vector2(1, 0), "controller": 2}]}
	check(Abilities.wound_reroll(state, 1, 1, 2, true) == "failed", "Veterans of the Long War re-roll the Wound roll against an objective")

	state = _state()
	_add(state, 1, 1, 1, "traitor-enforcer", Vector2.ZERO, ["HERETIC ASTARTES", "CHARACTER", "DAMNED"], 4, "leader")
	_add(state, 2, 1, 1, "traitor-guardsmen-squad", Vector2(1, 0), ["HERETIC ASTARTES", "INFANTRY"], 1, "bodyguard")
	state.units[2]["model_role"] = "Traitor Ogryn"
	_record_attached(state, 1, 2)
	check(Abilities.stratagem_cp_discount(state, 1, 1, "fire-overwatch") == 1, "Brutal Example makes Fire Overwatch 0CP")
	var fnp: Array = Abilities.feels_no_pain_for_unit(state, state.units[1])
	check(fnp.size() == 1 and int(fnp[0].get("target", 0)) == 4, "Mutated Bodyguard grants Character models Feel No Pain 4+")
	Abilities.consume_stratagem_cp_discount(state, 1, 1, "fire-overwatch")
	check(int(state.units[2].get("wounds", 0)) == 0, "Brutal Example destroys one Bodyguard model")

	state = _state()
	_add(state, 1, 1, 1, "mutilators", Vector2.ZERO, ["HERETIC ASTARTES", "INFANTRY", "DAEMON"])
	_add(state, 2, 1, 1, "mutilators", Vector2(1, 0), ["HERETIC ASTARTES", "INFANTRY", "DAEMON"])
	_add(state, 3, 2, 2, "enemy-infantry", Vector2(1.5, 0), ["INFANTRY"])
	state.phase = "charge"
	state.squads[1]["charged"] = true
	check(Abilities.can_reroll_charge(state, 1), "Crushing Charge re-rolls Charge rolls")
	var crush := Abilities.crushing_charge_mortal_wounds(state, 1, 2, func() -> int: return 4, func() -> int: return 3)
	check(int(crush.get("mortal_wounds", 0)) == 6, "Crushing Charge rolls D3 per engaged model on a 4+")

	state = _state()
	_add(state, 1, 1, 1, "noctilith-crown", Vector2.ZERO, ["HERETIC ASTARTES", "FORTIFICATION"])
	_add(state, 2, 2, 1, "legionaries", Vector2(6, 0), ["HERETIC ASTARTES", "INFANTRY"])
	check(Abilities.leadership_override(state, 2, 6) == 5, "Malevolent Locus improves Leadership by 1")
	_add(state, 3, 3, 1, "legionaries", Vector2(20, 0), ["HERETIC ASTARTES", "INFANTRY"])
	check(Abilities.leadership_override(state, 3, 6) == 6, "Malevolent Locus does not reach beyond 9\"")

	state = _state()
	_add(state, 1, 1, 1, "red-corsairs-raiders", Vector2.ZERO, ["HERETIC ASTARTES", "INFANTRY"])
	check(Abilities.oc_bonus(state, 1) == 0, "Trophy Takers starts without an OC bonus")
	Abilities.record_trophy_taker_kill(state, 1)
	check(Abilities.oc_bonus(state, 1) == 1, "Trophy Takers adds +1 OC after the first kill")

	state = _state()
	_add(state, 1, 1, 1, "kravek-morne", Vector2.ZERO, ["HERETIC ASTARTES", "CHARACTER", "INFANTRY"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(2, 0), ["INFANTRY"])
	_add(state, 3, 3, 2, "enemy-infantry", Vector2(8, 0), ["INFANTRY"])
	check(bool(Abilities.set_hated_foe(state, 1, 2).get("ok", false)), "Architect of Ruin selects a hated foe")
	check(Abilities.wound_reroll(state, 1, 1, 2, true) == "failed", "Architect of Ruin re-rolls Wound against the hated foe")
	check(Abilities.wound_reroll(state, 1, 1, 3, true) == "none", "Architect of Ruin does not re-roll against another unit")

	state = _state()
	_add(state, 1, 1, 1, "vashtorr-the-arkifane", Vector2.ZERO, ["HERETIC ASTARTES", "CHARACTER", "MONSTER"])
	_add(state, 2, 2, 2, "enemy-infantry", Vector2(12, 0), ["INFANTRY"])
	check(Abilities.reorder_reality_hit_modifier(state, 1, 2) == -1, "Reorder Reality subtracts 1 from an attacker within 18\"")

	state = _state()
	_add(state, 1, 1, 1, "fellgor-beastmen", Vector2.ZERO, ["HERETIC ASTARTES", "INFANTRY"])
	check(Abilities.allows_first_turn_ingress(state, 1), "Bestial Raiders allows first-turn ingress")
	check(Abilities.strategic_reserve_round_bonus(state, 1) == 1, "Bestial Raiders treats the battle round as one higher")
	check(not Abilities.unit_has_stealth(state, 1) and not Abilities.ignores_cover(state, 1, 1, false), "No CSM datasheet ability grants Stealth or ignores Cover in this snapshot")

	state = _state()
	_add(state, 1, 1, 1, "chaos-space-marines-helbrute", Vector2.ZERO, ["HERETIC ASTARTES", "VEHICLE"])
	Rules.enable(state, {1: "veterans-of-the-long-war"})
	check(Capabilities.enabled(state, "devoted-to-destruction") and Capabilities.enabled(state, "airborne-predator"), "CSM datasheet abilities are admitted into the capability registry")
	check(str(state.capabilities.get("airborne-predator", {}).get("implementation", "")) == Abilities.ID, "Admission records the datasheet implementation id")

	print("Chaos Space Marines datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
