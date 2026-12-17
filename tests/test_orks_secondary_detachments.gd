extends SceneTree
## Focused checks for the 13 remaining Orks standard detachments (Track B).
## Mirrors tests/test_drukhari_secondary_detachments.gd for the Orks rules module.
const Rules = preload("res://scripts/edition_11/orks_rules.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const OrksWaaagh = preload("res://scripts/edition_11/orks_waaagh.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state(detachment: String) -> Dictionary:
	var state := {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": "command",
		"battle_round": 1,
		"active": 1,
		"cp": {1: 3, 2: 3},
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 1) -> void:
	state.units[id] = {
		"id": id,
		"definition_id": "40kdc:11e:orks:" + slug,
		"owner": owner,
		"squad": squad,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 1.0},
		"base_radius_inches": 1.0,
		"keywords": keywords,
		"movement": 6,
		"enhancement_id": enhancement,
		"melee_weapons": [{"id": "test-choppa"}],
		"ranged_weapons": [{"id": "test-shoota"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug, "objectives": []}

func _profile(name: String = "test-shoota", melee: bool = false) -> Dictionary:
	return {"name": name, "range_inches": 24.0, "attacks": 2, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total

func _roll(face: int) -> Callable:
	return func() -> int: return face

func _run_rolls(values: Array) -> Callable:
	var cursor := {"index": 0}
	return func() -> int:
		var value := int(values[mini(cursor.index, values.size() - 1)])
		cursor.index += 1
		return value

func run() -> void:
	# 1. All 15 standard detachments are supported by the catalog.
	var supported := DetachmentCatalog.supported_for_faction("Orks")
	check(supported.size() == 15, "All 15 Orks standard detachments are supported (got %d)" % supported.size())
	var expected_ids := [
		"war-horde", "green-tide", "da-big-hunt", "kult-of-speed", "dread-mob", "bully-boyz",
		"taktikal-brigade", "blitz-brigade", "wreckas", "runt-swarm", "shoota-boyz",
		"madcap-meks", "brute-bosses", "flyboyz", "wurrband",
	]
	for detachment_id: String in expected_ids:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)

	# Exact Enhancement and Stratagem counts (38 total Enhancements, 40 total Stratagems).
	var enhancement_counts := {
		"war-horde": 4, "green-tide": 2, "da-big-hunt": 2, "kult-of-speed": 2, "dread-mob": 2,
		"bully-boyz": 2, "taktikal-brigade": 2, "blitz-brigade": 2, "wreckas": 2, "runt-swarm": 2,
		"shoota-boyz": 2, "madcap-meks": 3, "brute-bosses": 6, "flyboyz": 2, "wurrband": 3,
	}
	var stratagem_counts := {
		"war-horde": 6, "green-tide": 3, "da-big-hunt": 3, "kult-of-speed": 3, "dread-mob": 3,
		"bully-boyz": 3, "taktikal-brigade": 3, "blitz-brigade": 3, "wreckas": 3, "runt-swarm": 3,
		"shoota-boyz": 3, "madcap-meks": 1, "brute-bosses": 0, "flyboyz": 3, "wurrband": 0,
	}
	for detachment_id: String in enhancement_counts:
		check(_count(Rules.ENHANCEMENTS, detachment_id) == int(enhancement_counts[detachment_id]), "%s Enhancement count" % detachment_id)
	for detachment_id: String in stratagem_counts:
		check(_count(Rules.STRATAGEMS, detachment_id) == int(stratagem_counts[detachment_id]), "%s Stratagem count" % detachment_id)
	check(Rules.ENHANCEMENTS.size() == 38, "38 standard Orks Enhancements are registered (got %d)" % Rules.ENHANCEMENTS.size())
	check(Rules.STRATAGEMS.size() == 40, "40 standard Orks Stratagems are registered (got %d)" % Rules.STRATAGEMS.size())

	# 2. Enhancement eligibility (including non-Character units and weapon-granting wargear).
	check(Rules.enhancement_allowed_for_unit("smoky-gubbinz", "40kdc:11e:orks:warbikers", ["ORKS", "MOUNTED", "SPEED FREEKS"]), "Smoky Gubbinz is legal on Warbikers")
	check(not Rules.enhancement_allowed_for_unit("smoky-gubbinz", "40kdc:11e:orks:warboss", ["ORKS", "WARBOSS", "CHARACTER"]), "Smoky Gubbinz is not legal on a Warboss")
	check(Rules.enhancement_allowed_for_unit("ardboyz", "40kdc:11e:orks:boyz", ["ORKS", "INFANTRY", "BATTLELINE"]), "'Ardboyz is legal on Boyz")
	check(not Rules.enhancement_allowed_for_unit("ardboyz", "40kdc:11e:orks:nobz", ["ORKS", "INFANTRY"]), "'Ardboyz is not legal on Nobz")
	check(Rules.enhancement_allowed_for_unit("flyboss", "40kdc:11e:orks:dakkajet", ["ORKS", "AIRCRAFT", "VEHICLE"]), "Flyboss is legal on a Dakkajet")
	check(not Rules.enhancement_allowed_for_unit("flyboss", "40kdc:11e:orks:boyz", ["ORKS", "INFANTRY"]), "Flyboss is not legal on Boyz")
	check(Rules.enhancement_allowed_for_unit("mekwaaagh-mastermind", "40kdc:11e:orks:big-mek", ["ORKS", "BIG MEK", "CHARACTER"]), "Mekwaaagh! Mastermind is legal on a Big Mek")
	check(not Rules.enhancement_allowed_for_unit("mekwaaagh-mastermind", "40kdc:11e:orks:warboss", ["ORKS", "WARBOSS", "CHARACTER"]), "Mekwaaagh! Mastermind is not legal on a Warboss")
	check(not Rules.enhancement_allowed_for_unit("da-krunch", "40kdc:11e:orks:ghazghkull-thraka", ["ORKS", "WARBOSS", "EPIC HERO"]), "Weapon Enhancements reject Epic Heroes")
	for weapon_enh: String in ["da-gobshot-thunderbuss", "da-krunch", "eadbanger"]:
		check(Rules.enhancement_weapons(weapon_enh).size() == 1, "%s grants one weapon profile" % weapon_enh)
	var gobshot: Dictionary = Rules.enhancement_weapons("da-gobshot-thunderbuss")[0]
	check(int(gobshot.get("damage", 0)) == 2 and int(gobshot.get("attacks", 0)) == 6 and int(gobshot.get("ap", 0)) == -2, "Da Gobshot Thunderbuss profile matches Enhancements_wargear.csv")
	var eadbanger: Dictionary = Rules.enhancement_weapons("eadbanger")[0]
	check(int(eadbanger.get("strength", 0)) == 6 and int(eadbanger.get("damage", 0)) == 3 and bool(eadbanger.keywords.get("precision", false)), "'Eadbanger profile matches Enhancements_wargear.csv")

	# 3. Da Big Hunt: Da Hunt is On (+1 AP vs MONSTER/VEHICLE for BEAST SNAGGA).
	var state := _state("da-big-hunt")
	_add(state, 1, 1, 1, "beastboss", Vector2.ZERO, ["ORKS", "BEAST SNAGGA", "WARBOSS", "CHARACTER"], "", 5)
	_add(state, 2, 2, 2, "battlewagon", Vector2(10, 0), ["ORKS", "VEHICLE"], "", 16)
	var prof := _profile()
	state.phase = "shooting"
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, prof)
	check(int(prof.ap) == -1, "Da Hunt is On improves AP by 1 against MONSTER/VEHICLE")
	_add(state, 3, 3, 2, "boyz", Vector2(11, 0), ["ORKS", "INFANTRY"], "", 1)
	var prof_poor := _profile()
	Rules.apply_weapon_bonuses(state, 1, 1, 3, false, prof_poor)
	check(int(prof_poor.ap) == 0, "Da Hunt is On does not apply against INFANTRY")

	# 4. Kult of Speed: Adrenaline Junkies and Warbikers Battleline.
	state = _state("kult-of-speed")
	_add(state, 1, 1, 1, "warbikers", Vector2.ZERO, ["ORKS", "MOUNTED", "SPEED FREEKS"])
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	state.squads[1].advanced = true
	var speed_prof := _profile()
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, speed_prof)
	check(bool(speed_prof.keywords.get("assault", false)), "Adrenaline Junkies grants Assault after an Advance move")
	check(Rules.grants_battleline("kult-of-speed", "warbikers"), "Kult of Speed makes Warbikers Battleline")
	check(Rules.unit_has_battleline(state, 1), "Battleline helper recognises Warbikers in Kult of Speed")
	check(Rules.charge_after_advance(state, 1) and Rules.charge_after_fallback(state, 1), "Adrenaline Junkies keeps Speed Freeks charge-eligible after moving")
	state.cp = {1: 2, 2: 2}
	state.phase = "shooting"
	var dakkastorm := Rules.activate_stratagem(state, 1, 1, "dakkastorm")
	check(str(dakkastorm.get("error", "")).is_empty() and int(state.cp[1]) == 1, "DAKKASTORM spends 1 CP")
	var dakka_prof := _profile()
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, dakka_prof)
	check(int(dakka_prof.keywords.get("sustained-hits", 0)) == 1, "DAKKASTORM grants Sustained Hits 1")

	# 5. Dread Mob: Try Dat Button! and Dread Power.
	state = _state("dread-mob")
	_add(state, 1, 1, 1, "deff-dread", Vector2.ZERO, ["ORKS", "VEHICLE", "WALKER"], "", 10)
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	state.phase = "shooting"
	var button := Rules.resolve_try_dat_button(state, 1, 1, _roll(5))
	check(str(button.get("error", "")).is_empty() and int(button.bonuses.ap) == 1, "Try Dat Button! maps 5-6 to +1 AP")
	var button_prof := _profile("test-big-shoota")
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, button_prof)
	check(int(button_prof.ap) == -1, "Try Dat Button! AP bonus is consumed by the attack profile")
	var two_dice := Rules.resolve_try_dat_button(state, 1, 2, _run_rolls([1, 1, 6]))
	check(str(two_dice.get("error", "")).is_empty() and int(two_dice.get("hazard_rolls", 0)) == 1 and two_dice.rolls.size() == 2, "Try Dat Button! re-rolls duplicates and requires a hazard roll on two dice")
	state.phase = "movement"
	var dread_power := Rules.activate_stratagem(state, 1, 1, "dread-power")
	check(str(dread_power.get("error", "")).is_empty() and OrksWaaagh.is_riled_up(state, 1), "DREAD POWER riles up the selected Walker")

	# 6. Bully Boyz: Displays of Savagery, HULKING BRUTES and ARMED TO DA TEEF.
	state = _state("bully-boyz")
	_add(state, 1, 1, 1, "meganobz", Vector2.ZERO, ["ORKS", "INFANTRY", "MEGA ARMOUR"], "", 3)
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	var nob_prof := _profile("test-power-klaw", true)
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, nob_prof)
	check(int(nob_prof.keywords.get("sustained-hits", 0)) == 1, "Displays of Savagery grants MEGANOBZ melee Sustained Hits 1")
	state.phase = "shooting"
	var hulking := Rules.activate_stratagem(state, 1, 1, "hulking-brutes")
	check(str(hulking.get("error", "")).is_empty(), "HULKING BRUTES activates for MEGANOBZ")
	check(Rules.defender_wound_modifier(state, 1, 9, 5, false) == -1, "HULKING BRUTES subtracts 1 from high-Strength Wound rolls")
	state.phase = "fight"
	var teef := Rules.activate_stratagem(state, 1, 1, "armed-to-da-teef")
	check(str(teef.get("error", "")).is_empty(), "ARMED TO DA TEEF activates for MEGANOBZ")
	check(Rules.hit_reroll(state, 1, 1, 2, true) == "ones", "ARMED TO DA TEEF re-rolls Hit 1s while not riled up")
	OrksWaaagh.set_riled_up(state, 1, 2, "test")
	check(Rules.hit_reroll(state, 1, 1, 2, true) == "all", "ARMED TO DA TEEF re-rolls all Hits while riled up")

	# 7. Taktikal Brigade: Suspiciously Well Organised and Throat-slittas.
	state = _state("taktikal-brigade")
	_add(state, 1, 1, 1, "kommandos", Vector2.ZERO, ["ORKS", "INFANTRY", "SMOKE"], "throat-slittas", 1)
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	var komman_prof := _profile("test-choppa", true)
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, komman_prof)
	check(bool(komman_prof.keywords.get("lethal-hits", false)), "Throat-slittas grants Lethal Hits against non-MONSTER/VEHICLE targets")
	check(Rules.grants_battleline("taktikal-brigade", "stormboyz"), "Taktikal Brigade makes Stormboyz Battleline")
	check(Rules.charge_after_fallback(state, 1), "Suspiciously Well Organised keeps Kommandos charge-eligible after Falling Back")

	# 8. Blitz Brigade: Unstoppable Momentum and Targetin' Gizmos.
	state = _state("blitz-brigade")
	_add(state, 1, 1, 1, "battlewagon", Vector2.ZERO, ["ORKS", "VEHICLE", "WAGON", "TRANSPORT", "FRAME"], "targetin-gizmos", 16)
	_add(state, 2, 2, 1, "big-mek", Vector2.ZERO, ["ORKS", "BIG MEK", "CHARACTER"])
	state.units[2].embarked_transport = 1
	_add(state, 3, 3, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	state.phase = "shooting"
	check(Rules.can_reroll_charge(state, 1), "Unstoppable Momentum lets a WAGON re-roll Charge rolls")
	check(Rules.blitz_brigade_advance_override(state, 1) == 6, "Unstoppable Momentum changes a WAGON Advance roll to 6")
	check(Rules.ignores_cover(state, 1, 3, false), "Targetin' Gizmos grants Ignores Cover while a Big Mek is embarked")

	# 9. Wreckas: Wreckin' and Lootin' and Supa-snazz Dakka.
	state = _state("wreckas")
	_add(state, 1, 1, 1, "flash-gitz", Vector2.ZERO, ["ORKS", "INFANTRY"], "", 2)
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	state.mission = {"objectives": [{"kind": "circle", "position": Vector2.ZERO, "zone": "nml", "radius": 3.0}]}
	state.phase = "shooting"
	var wrecka_ctx := {}
	var wrecka_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, wrecka_ctx, {"keywords": {}})
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "none" and str(wrecka_ctx.get("hit_reroll", "none")) == "ones" and wrecka_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "wreckas-hit-reroll"), "Wreckin' and Lootin' authoritative descriptor re-rolls Hit 1s once while the unit is within range of an objective")
	check(Rules.enhancement_allowed_for_unit("supa-snazz-dakka", "40kdc:11e:orks:flash-gitz", ["ORKS", "INFANTRY"]), "Supa-snazz Dakka is legal on Flash Gitz")

	# 10. Runt Swarm: Sneaky Little Gitz.
	state = _state("runt-swarm")
	_add(state, 1, 1, 1, "gretchin", Vector2.ZERO, ["ORKS", "INFANTRY", "GROTS"])
	check(Rules.grants_battleline("runt-swarm", "gretchin"), "Runt Swarm makes Gretchin Battleline")
	state.squads[1].fell_back = true
	check(Rules.allows_action_override(state, 1), "Sneaky Little Gitz keeps Gretchin action-eligible after Falling Back")

	# 11. Shoota Boyz: Dakka! Dakka! Dakka! and KUSTOM DAKKA.
	state = _state("shoota-boyz")
	_add(state, 1, 1, 1, "boyz", Vector2.ZERO, ["ORKS", "INFANTRY", "BATTLELINE"], "", 1)
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	state.phase = "shooting"
	var shoota_prof := _profile()
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, shoota_prof)
	check(bool(shoota_prof.keywords.get("assault", false)), "Dakka! Dakka! Dakka! grants Assault to Orks Infantry ranged attacks")
	OrksWaaagh.set_riled_up(state, 1, 2, "test")
	var riled_prof := _profile()
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, riled_prof)
	check(is_equal_approx(float(riled_prof.range_inches), 27.0), "Dakka! Dakka! Dakka! adds 3 inches Range while riled up")
	var kustom := Rules.activate_stratagem(state, 1, 1, "kustom-dakka")
	check(str(kustom.get("error", "")).is_empty(), "KUSTOM DAKKA activates")
	check(Rules.attacker_wound_modifier(state, 1, 1, 2, false) == 1, "KUSTOM DAKKA adds +1 to Wound against non-MONSTER/VEHICLE")

	# 12. Madcap Meks: Unpredictable Genius and Mekwaaagh! Mastermind.
	state = _state("madcap-meks")
	_add(state, 1, 1, 1, "mek-gunz", Vector2.ZERO, ["ORKS", "VEHICLE", "GROTS"], "", 3)
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	state.phase = "shooting"
	var genius := Rules.resolve_unpredictable_genius(state, 1, 2, _roll(4))
	check(str(genius.get("error", "")).is_empty() and genius.effect == "seekerz", "Unpredictable Genius maps a 4 to Seekerz")
	check(Rules.hit_bonus(state, 1, 1, 2, false) == 1, "Unpredictable Genius Seekerz grants +1 to Hit")
	var mek_state := _state("madcap-meks")
	_add(mek_state, 1, 1, 1, "big-mek", Vector2.ZERO, ["ORKS", "BIG MEK", "CHARACTER"], "mekwaaagh-mastermind", 5)
	check(OrksWaaagh.is_riled_up(mek_state, 1), "Mekwaaagh! Mastermind makes its unit permanently riled up")

	# 13. Brute Bosses: 'Ard as Nails and Brutal But Kunnin'.
	state = _state("brute-bosses")
	_add(state, 1, 1, 1, "warboss", Vector2.ZERO, ["ORKS", "WARBOSS", "CHARACTER"], "brutal-but-kunnin", 5)
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	state.phase = "fight"
	var nails := Rules.resolve_ard_as_nails(state, 1, _roll(2))
	check(str(nails.get("error", "")).is_empty() and not bool(nails.survives), "'Ard as Nails fails on a 2 without the riled-up bonus")
	OrksWaaagh.set_riled_up(state, 1, 2, "test")
	var nails_riled := Rules.resolve_ard_as_nails(state, 1, _roll(2))
	check(bool(nails_riled.survives) and int(nails_riled.bonus) == 1, "'Ard as Nails survives on a 2 while riled up")
	var brutal := _profile("test-klaw", true)
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, brutal)
	check(int(brutal.damage) == 2, "Brutal But Kunnin' adds 1 melee Damage")

	# 14. Flyboyz: Skyborne Loons and Impulsive Recon.
	state = _state("flyboyz")
	_add(state, 1, 1, 1, "dakkajet", Vector2.ZERO, ["ORKS", "VEHICLE", "AIRCRAFT", "FLY"], "impulsive-recon", 12)
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	OrksWaaagh.set_riled_up(state, 1, 2, "test")
	state.phase = "shooting"
	check(Rules.hit_bonus(state, 1, 1, 2, false) == 1, "Skyborne Loons grants +1 ranged Hit to a riled-up Aircraft")
	check(Rules.allows_first_turn_ingress(state, 1), "Impulsive Recon allows a first-turn ingress move")
	check(Rules.aircraft_reserves_exempt(state, 1, 1), "Skyborne Loons exempts Orks Aircraft from the Strategic Reserves points cap")

	# 15. Wurrband: Powers of da Waaagh!
	state = _state("wurrband")
	_add(state, 1, 1, 1, "weirdboy", Vector2.ZERO, ["ORKS", "PSYKER", "CHARACTER"], "da-krunch", 4)
	_add(state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	check(Rules.powers_of_da_waaagh_strength_bonus(state, 1) == 1, "Powers of da Waaagh! grants +1 Strength to a lone Orks Psyker")
	var visions := Rules.activate_visions_of_violence(state, 1, 1)
	check(str(visions.get("error", "")).is_empty() and Rules.fights_first(state, 1), "Visions of Violence grants Fights First")
	for index in range(2, 6):
		_add(state, index + 10, 1, 1, "weirdboy", Vector2(float(index), 0.0), ["ORKS", "PSYKER"])
	check(Rules.powers_of_da_waaagh_strength_bonus(state, 1) == 2, "Powers of da Waaagh! adds +1 Strength per 5 models")

	# 16. Army legality: detachment-scoped Enhancement eligibility.
	var legion := ArmyLegality.evaluate_selection(
		{"schema_version": 2, "faction": "Orks", "category": "incursion", "points_limit": 1000,
		 "entries": [{"definition_id": "40kdc:11e:orks:warboss", "models": 1, "copies": 1},
		             {"definition_id": "40kdc:11e:orks:nobz", "models": 5, "copies": 1, "enhancement_id": "glory-hog"}]},
		{"detachment_id": "da-big-hunt"})
	check(not bool(legion.get("valid", false)), "Da Big Hunt Glory Hog rejects a Nobz bearer")

	# 17. FactionRegistry dispatch (the path consumed by AttackPlan / CombatDoctrines).
	var registry_state := _state("dread-mob")
	_add(registry_state, 1, 1, 1, "big-mek", Vector2.ZERO, ["ORKS", "BIG MEK", "CHARACTER"], "cybork-boosta", 5)
	check(is_equal_approx(FactionRegistry.hook_move_bonus(registry_state, 1), 2.0), "FactionRegistry.hook_move_bonus dispatches Cybork Boosta")
	var registry_state_bully := _state("bully-boyz")
	_add(registry_state_bully, 1, 1, 1, "meganobz", Vector2.ZERO, ["ORKS", "INFANTRY"], "", 3)
	_add(registry_state_bully, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	var registry_profile := _profile("test-klaw", true)
	FactionRegistry.hook_apply_weapon_bonuses(registry_state_bully, 1, 1, 2, true, registry_profile)
	check(int(registry_profile.keywords.get("sustained-hits", 0)) == 1, "FactionRegistry.hook_apply_weapon_bonuses dispatches Displays of Savagery")
	check(FactionRegistry.hook_charge_after_fallback(_state("taktikal-brigade"), 1) == false, "FactionRegistry fallback hook stays inert for an unknown squad")
	var wrecka_state := _state("wreckas")
	_add(wrecka_state, 1, 1, 1, "flash-gitz", Vector2.ZERO, ["ORKS", "INFANTRY"], "", 2)
	_add(wrecka_state, 2, 2, 2, "boyz", Vector2(10, 0), ["ORKS", "INFANTRY"])
	wrecka_state.mission = {"objectives": [{"kind": "circle", "position": Vector2.ZERO, "zone": "nml", "radius": 3.0}]}
	wrecka_state.phase = "shooting"
	var wrecka_registry_ctx := {}
	EffectDescriptorEngine.apply_to_combat(wrecka_state, 1, 2, 1, false, wrecka_registry_ctx, {"keywords": {}})
	check(FactionRegistry.hook_hit_reroll(wrecka_state, 1, 1, 2, false) == "none" and str(wrecka_registry_ctx.get("hit_reroll", "none")) == "ones", "Wreckin' and Lootin' legacy branch is guarded and authoritative descriptor applies once through the combat context")

	if failures == 0:
		print("ORKS SECONDARY DETACHMENTS: PASS")
	else:
		print("ORKS SECONDARY DETACHMENTS: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
