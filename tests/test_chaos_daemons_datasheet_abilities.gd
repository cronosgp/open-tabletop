extends SceneTree
## Focused checks for the Chaos Daemons datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/chaos_daemons_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/chaos_daemons_rules.gd")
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
		"mission": {"objectives": []},
		"chaos_daemons": {"enabled": true},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2,
		keywords: Array, role: String = "", wounds: int = 1) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:chaos-daemons:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 1.0},
		"keywords": keywords,
		"movement": 6,
		"attachment_role": role,
		"melee_weapons": [{"id": "test-blade", "name": "Test blade"}],
		"wargear": [],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": role != "", "name": slug}

func run() -> void:
	var khorne := ["LEGIONES DAEMONICA", "KHORNE", "INFANTRY"]
	var tzeentch := ["LEGIONES DAEMONICA", "TZEENTCH", "INFANTRY"]
	var nurgle := ["LEGIONES DAEMONICA", "NURGLE", "INFANTRY"]

	var state := _state()
	_add(state, 1, 1, 1, "skarbrand", Vector2.ZERO, ["LEGIONES DAEMONICA", "KHORNE", "MONSTER"])
	_add(state, 2, 2, 1, "bloodletters", Vector2(3, 0), khorne)
	var profile := {"attacks": 2, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 2, 2, 3, true, profile)
	check(int(profile.attacks) == 3, "Rage Embodied adds 1 melee Attack in Skarbrand's aura")
	check(Abilities.charge_after_advance(state, 1), "Murderlust allows a charge after Advancing")

	state = _state()
	_add(state, 1, 1, 1, "bloodthirster", Vector2.ZERO, ["LEGIONES DAEMONICA", "KHORNE", "MONSTER"])
	_add(state, 2, 2, 1, "bloodletters", Vector2(4, 0), khorne)
	check(Abilities.hit_bonus(state, 2, 2, 9, true) == 1, "Daemon Lord of Khorne adds 1 melee Hit in the aura")
	check(Abilities.hit_bonus(state, 2, 2, 9, false) == 0, "Daemon Lord of Khorne does not affect ranged attacks")

	state = _state()
	_add(state, 1, 1, 1, "bloodcrushers", Vector2.ZERO, khorne)
	_add(state, 2, 1, 1, "bloodcrushers", Vector2(1, 0), khorne)
	_add(state, 3, 1, 1, "bloodcrushers", Vector2(2, 0), khorne)
	state.squads[1]["starting_strength"] = 3
	var d6 := func() -> int: return 4
	var d3 := func() -> int: return 3
	check(Abilities.brass_stampede_mortal_wounds(state, 1, d6, d3) == 9, "Brass Stampede rolls D3 mortals per 4+ model")

	state = _state()
	_add(state, 1, 1, 1, "skulltaker", Vector2.ZERO, ["LEGIONES DAEMONICA", "KHORNE", "CHARACTER"])
	_add(state, 2, 2, 2, "captain", Vector2(2, 0), ["ADEPTUS ASTARTES", "CHARACTER", "INFANTRY"])
	check(Abilities.hit_reroll(state, 1, 1, 2, true) == "failed", "Skulls for Khorne re-rolls Hits against a Character")
	check(Abilities.wound_reroll(state, 1, 1, 2, true) == "failed", "Skulls for Khorne re-rolls Wounds against a Character")
	check(Abilities.skulls_for_khorne_cp(state, 1, 2) == 1, "Skulls for Khorne awards 1 CP for destroying a Character")

	state = _state()
	_add(state, 1, 1, 1, "karanak", Vector2.ZERO, ["LEGIONES DAEMONICA", "KHORNE", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessors", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.select_prey(state, 1, 2).get("ok", false)), "Prey of the Blood God selects a prey in round 1")
	check(Abilities.wound_reroll(state, 1, 1, 2, true) == "failed", "Prey of the Blood God re-rolls melee Wounds against the prey")
	var fnp: Array = Abilities.feels_no_pain_for_unit(state, state.units[1])
	var psychic_fnp := false
	for entry: Dictionary in fnp:
		if int(entry.get("target", 0)) == 3 and str(entry.get("against", "")) == "psychic":
			psychic_fnp = true
	check(psychic_fnp, "Brass Collar of Bloody Vengeance grants Feel No Pain 3+ against Psychic Attacks")

	state = _state()
	_add(state, 1, 1, 2, "chaos-daemons-keeper-of-secrets", Vector2.ZERO, ["LEGIONES DAEMONICA", "SLAANESH", "MONSTER"])
	state.units[1]["cd_shining_aegis"] = true
	check(Abilities.defender_hit_modifier(state, 1, false) == -1, "Mesmerising Form subtracts 1 from attacks targeting the Keeper")
	check(Abilities.save_target_override(state, state.units[1]) == 3, "Shining Aegis sets the bearer's Save characteristic to 3+")

	state = _state()
	_add(state, 1, 1, 1, "bloodletters", Vector2.ZERO, khorne)
	state.units[1]["cd_has_icon"] = true
	state.units[1]["cd_has_instrument"] = true
	check(Abilities.charge_modifier(state, 1) == 1, "Instrument of Chaos adds 1 to Charge rolls")
	check(Abilities.leadership_override(state, 1, 7) == 6, "Daemonic Icon sets the bearer's unit Leadership to 6+")

	state = _state()
	_add(state, 1, 1, 1, "great-unclean-one", Vector2.ZERO, ["LEGIONES DAEMONICA", "NURGLE", "MONSTER"])
	_add(state, 2, 2, 2, "intercessors", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.phase = "movement"
	check(bool(Abilities.apply_nurgles_rot(state, 1, 2).get("ok", false)), "Nurgle's Rot is used at the end of the Movement phase")
	check(Abilities.toughness_modifier(state, 2) == -1, "Nurgle's Rot subtracts 1 Toughness until the next Movement phase")

	state = _state()
	_add(state, 1, 1, 1, "hellflayers", Vector2.ZERO, ["LEGIONES DAEMONICA", "SLAANESH", "MOUNTED"])
	state.squads[1]["charged"] = true
	var cut := {"attacks": 3, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, cut)
	check(int(cut.strength) == 5 and int(cut.damage) == 2, "Cutting Down the Foe adds 1 Strength and 1 Damage after a charge")

	state = _state()
	_add(state, 1, 1, 1, "exalted-flamer", Vector2.ZERO, tzeentch)
	_add(state, 2, 2, 2, "intercessors", Vector2(6, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var aflame := Abilities.apply_flames_of_change(state, 1, 2, func() -> int: return 4)
	check(bool(aflame.get("aflame", false)), "Flames of Change sets an enemy unit aflame on a 4+")
	check(is_equal_approx(Abilities.move_penalty(state, 2), -2.0), "Aflame units subtract 2\" Move")
	check(Abilities.advance_bonus(state, 2) == -2 and Abilities.charge_modifier(state, 2) == -2, "Aflame units subtract 2 from Advance and Charge rolls")

	state = _state()
	state.phase = "shooting"
	_add(state, 1, 1, 1, "intercessors", Vector2(60, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 2, 2, 2, "belakor", Vector2(20, 0), ["LEGIONES DAEMONICA", "MONSTER"])
	_add(state, 3, 3, 2, "bloodletters", Vector2(20, 5), khorne)
	check(bool(Abilities.set_shadow_form(state, "wreathed-in-shadows").get("ok", false)), "Shadow Form selects Wreathed in Shadows")
	check(Abilities.target_blocked(state, 1, 3, false, "shooting"), "Wreathed in Shadows blocks shooting from outside 18\"")

	state = _state()
	state.phase = "fight"
	_add(state, 1, 1, 1, "daemon-prince-of-chaos-with-wings", Vector2.ZERO, ["LEGIONES DAEMONICA", "MONSTER"])
	check(bool(Abilities.activate_malefic_destruction(state, 1).get("ok", false)), "Malefic Destruction is used at the start of the Fight phase")
	var hellforged := {"id": "hellforged-weapons", "name": "Hellforged weapons"}
	check(Abilities.melee_attack_bonus(state, 1, hellforged) == 3, "Malefic Destruction adds 3 Attacks to hellforged weapons")
	check(bool(Abilities.set_harbinger_of_death(state, 1, "precision").get("ok", false)), "Harbinger of Death selects Precision")
	var harbinger_profile := {"id": "hellforged-weapons", "name": "Hellforged weapons", "attacks": 6, "strength": 8, "ap": -2, "damage": 2, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, harbinger_profile)
	check(bool(harbinger_profile.keywords.get("precision", false)), "Harbinger of Death grants Precision to hellforged weapons")

	state = _state()
	_add(state, 1, 1, 1, "daemon-prince-of-chaos", Vector2.ZERO, ["LEGIONES DAEMONICA", "MONSTER"])
	var vigour := Abilities.activate_unholy_vigour(state, 1)
	check(bool(vigour.get("ok", false)) and Abilities.invulnerable_save_override(state, state.units[1], false) == 3, "Unholy Vigour grants a 3+ invulnerable save for the phase")

	state = _state()
	state.phase = "movement"
	_add(state, 1, 1, 1, "tranceweaver", Vector2.ZERO, ["LEGIONES DAEMONICA", "SLAANESH", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessors", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 1, "chaos-daemons-daemonettes", Vector2(1, 0), ["LEGIONES DAEMONICA", "SLAANESH", "INFANTRY"])
	state.squads[2]["battle_shocked"] = true
	check(bool(Abilities.apply_symphony_of_pain(state, 1, 2).get("ok", false)), "Symphony of Pain marks a Battle-shocked enemy")
	check(Abilities.wound_reroll(state, 3, 3, 2, false) == "failed", "Symphony of Pain re-rolls Wounds for Slaanesh Legionaries")

	state = _state()
	_add(state, 1, 1, 1, "nurglings", Vector2(1, 0), ["LEGIONES DAEMONICA", "NURGLE", "SWARM"])
	_add(state, 2, 2, 2, "intercessors", Vector2.ZERO, ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_bonus(state, 2, 2, 1, true) == -1, "Mischief Makers subtracts 1 Hit from engaged enemies")

	state = _state()
	_add(state, 1, 1, 1, "blue-horrors", Vector2.ZERO, ["LEGIONES DAEMONICA", "TZEENTCH", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessors", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var split := Abilities.split_horrors(state, 1, 1, 1, func() -> int: return 4)
	check(int(split.get("blue", 0)) == 2 and int(split.get("brimstone", 0)) == 1, "Split adds 2 Blue and 1 Brimstone Horror on 4+")
	check(Abilities.enemy_leadership_penalty(state, 2) == -1, "Sullen Malevolence worsens enemy Leadership within 6\"")
	var exploding := Abilities.exploding_horrors_mortal_wounds(state, 1, 2, func() -> int: return 4)
	check(int(exploding.get("mortal_wounds", 0)) == 2, "Exploding Horrors destroys Brimstone models for 1 mortal wound each")

	state = _state()
	_add(state, 1, 1, 1, "bloodletters", Vector2.ZERO, khorne)
	_add(state, 2, 2, 2, "intercessors", Vector2(1, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.desperate_escape_required(state, 2), "Bane of Cowards forces Desperate Escape tests on engaged enemies")
	state.squads[2]["battle_shocked"] = true
	check(Abilities.desperate_escape_modifier(state, 2) == -1, "Battle-shocked units subtract 1 from Desperate Escape tests")

	state = _state()
	_add(state, 1, 1, 1, "great-unclean-one", Vector2.ZERO, ["LEGIONES DAEMONICA", "NURGLE", "MONSTER"])
	_add(state, 2, 2, 1, "plaguebearers", Vector2(4, 0), nurgle)
	check(Abilities.toughness_bonus(state, 2) == 1, "Daemon Lord of Nurgle adds 1 Toughness in the aura")

	state = _state()
	_add(state, 1, 1, 1, "bloodmaster", Vector2.ZERO, ["LEGIONES DAEMONICA", "KHORNE", "CHARACTER"], "leader")
	_add(state, 2, 1, 1, "bloodletters", Vector2(1, 0), khorne, "bodyguard")
	check(is_equal_approx(Abilities.consolidate_distance(state, 1), 6.0), "A Gory Path allows a 6\" Consolidate")

	state = _state()
	state.phase = "shooting"
	_add(state, 1, 1, 1, "changecaster", Vector2.ZERO, tzeentch)
	_add(state, 2, 2, 2, "intercessors", Vector2(6, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.storm_of_mutating_sorcery(state, 1, 2).get("ok", false)), "Storm of Mutating Sorcery forces a Battle-shock test")
	check(int(Abilities.storm_of_mutating_sorcery(state, 1, 2).get("battle_shock_test", -1)) == 2, "Battle-shock requirements are returned to the owning flow")

	state = _state()
	_add(state, 1, 1, 1, "daemon-prince-of-chaos", Vector2.ZERO, ["LEGIONES DAEMONICA", "MONSTER"])
	Abilities.set_daemonic_allegiance(state, 1, "TZEENTCH")
	var cannon := {"id": "infernal-cannon", "name": "Infernal cannon", "attacks": 3, "strength": 8, "ap": -2, "damage": 2, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, cannon)
	check(int(cannon.attacks) == 6, "Daemonic Allegiance (Tzeentch) adds 3 infernal cannon Attacks")

	state = _state()
	_add(state, 1, 1, 1, "bloodletters", Vector2(30, 30), khorne)
	_add(state, 2, 2, 1, "bloodthirster", Vector2(33, 30), ["LEGIONES DAEMONICA", "KHORNE", "MONSTER"])
	Rules.enable(state, {1: "daemonic-incursion"})
	check(Abilities.enabled(state), "Chaos Daemons datasheet layer initialises with faction rules")
	check(Rules.DATASHEET_CAPABILITIES.size() == Abilities.DATASHEET_CAPABILITIES.size(), "Rules expose the module's datasheet capability list")
	check(Capabilities.enabled(state, "brass-stampede"), "Registered datasheet abilities are admitted")
	check(str(state.capabilities.get("brass-stampede", {}).get("implementation", "")) == Abilities.ID, "Admission records the datasheet implementation id")
	check(Rules.squad_in_shadow_of_chaos(state, 1, 1), "A Greater Daemon aura extends the Shadow of Chaos through state")
	check(Abilities.DATASHEET_CAPABILITIES.size() == 112, "The module lists all 112 non-core datasheet abilities for the 53 sheets")

	print("Chaos Daemons datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
