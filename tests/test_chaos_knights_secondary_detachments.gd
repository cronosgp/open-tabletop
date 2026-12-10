extends SceneTree
## Focused checks for the 6 new Chaos Knights standard detachments (Track B).
const Rules = preload("res://scripts/edition_11/chaos_knights_secondary_detachments.gd")
const ChaosKnightsRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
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
		"units": {}, "squads": {}, "turn": 1, "phase": "command", "battle_round": 1,
		"active": 1, "cp": {1: 3, 2: 3}, "mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 14) -> void:
	state.units[id] = {
		"id": id, "definition_id": "40kdc:11e:chaos-knights:" + slug, "owner": owner, "squad": squad,
		"wounds": wounds, "max_wounds": wounds, "position": position,
		"base": {"radius_inches": 1.0}, "base_radius_inches": 1.0, "radius": 1.0,
		"keywords": keywords, "movement": 8, "enhancement_id": enhancement,
		"melee_weapons": [{"id": "test-claw"}], "ranged_weapons": [{"id": "test-cannon"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func _profile() -> Dictionary:
	return {"name": "test-cannon", "range_inches": 36.0, "attacks": 2, "strength": 10, "ap": -1, "damage": 2, "keywords": {}}

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total

func run() -> void:
	# 1. Catalog coverage: all 8 standard Chaos Knights detachments.
	var supported := DetachmentCatalog.supported_for_faction("Chaos Knights")
	check(supported.size() == 8, "All 8 Chaos Knights standard detachments are supported (got %d)" % supported.size())
	var expected_ids := [
		"traitoris-lance", "lords-of-dread", "iconoclast-fiefdom", "infernal-lance",
		"houndpack-lance", "helhunt-lance", "bastions-of-tyranny", "hunting-warpack",
	]
	for detachment_id: String in expected_ids:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)

	# 2. Exact Enhancement and Stratagem counts.
	var enhancement_counts := {
		"traitoris-lance": 4, "lords-of-dread": 6, "iconoclast-fiefdom": 2,
		"infernal-lance": 4, "houndpack-lance": 4, "helhunt-lance": 4,
		"bastions-of-tyranny": 2, "hunting-warpack": 2,
	}
	var stratagem_counts := {
		"traitoris-lance": 6, "lords-of-dread": 6, "iconoclast-fiefdom": 3,
		"infernal-lance": 6, "houndpack-lance": 6, "helhunt-lance": 6,
		"bastions-of-tyranny": 3, "hunting-warpack": 3,
	}
	for detachment_id: String in enhancement_counts:
		check(_count(Rules.ENHANCEMENTS, detachment_id) == int(enhancement_counts[detachment_id]), "%s Enhancement count" % detachment_id)
	for detachment_id: String in stratagem_counts:
		check(_count(Rules.STRATAGEMS, detachment_id) == int(stratagem_counts[detachment_id]), "%s Stratagem count" % detachment_id)
	check(Rules.ENHANCEMENTS.size() == 28, "28 Chaos Knights Enhancements are registered (got %d)" % Rules.ENHANCEMENTS.size())
	check(Rules.STRATAGEMS.size() == 39, "39 Chaos Knights Stratagems are registered (got %d)" % Rules.STRATAGEMS.size())

	# 3. Per-datasheet Enhancement eligibility.
	check(Rules.enhancement_allowed_for_unit("final-howl", "40kdc:11e:chaos-knights:war-dog-karnivore", ["CHAOS KNIGHTS", "WAR DOG"]), "Final Howl is legal on a War Dog")
	check(not Rules.enhancement_allowed_for_unit("final-howl", "40kdc:11e:chaos-knights:knight-despoiler", ["CHAOS KNIGHTS", "CHARACTER", "TITANIC"]), "Final Howl is rejected on a Titanic Knight")
	check(Rules.enhancement_allowed_for_unit("throne-tyrannicus", "40kdc:11e:chaos-knights:knight-abominant", ["CHAOS KNIGHTS", "CHARACTER", "TITANIC"]), "Throne Tyrannicus is legal on a Titanic Chaos Knight")
	check(not Rules.enhancement_allowed_for_unit("throne-tyrannicus", "40kdc:11e:chaos-knights:war-dog-karnivore", ["CHAOS KNIGHTS", "WAR DOG"]), "Throne Tyrannicus is rejected on a War Dog")
	check(Rules.enhancement_allowed_for_unit("octagram-of-conjuration", "40kdc:11e:chaos-knights:knight-abominant", ["CHAOS KNIGHTS", "CHARACTER", "TITANIC", "KNIGHT ABOMINANT"]), "Octagram of Conjuration is legal on a Knight Abominant")
	check(not Rules.enhancement_allowed_for_unit("octagram-of-conjuration", "40kdc:11e:chaos-knights:knight-despoiler", ["CHAOS KNIGHTS", "CHARACTER", "TITANIC"]), "Octagram of Conjuration is rejected on a Despoiler")
	check(Rules.enhancement_allowed_for_unit("pterrorshade-rookery", "40kdc:11e:chaos-knights:knight-tyrant", ["CHAOS KNIGHTS", "CHARACTER", "TITANIC", "KNIGHT TYRANT"]), "Pterrorshade Rookery is legal on a Knight Tyrant")
	check(Rules.enhancement_allowed_for_unit("soul-spoor-auspicator", "40kdc:11e:chaos-knights:war-dog-huntsman", ["CHAOS KNIGHTS", "WAR DOG", "HUNTSMAN"]), "Soul-Spoor Auspicator is legal on a Huntsman")
	check(not Rules.enhancement_allowed_for_unit("soul-spoor-auspicator", "40kdc:11e:chaos-knights:war-dog-executioner", ["CHAOS KNIGHTS", "WAR DOG", "EXECUTIONER"]), "Soul-Spoor Auspicator is rejected on an Executioner")
	check(Rules.enhancement_allowed_for_unit("snarling-rivalry", "40kdc:11e:chaos-knights:war-dog-executioner", ["CHAOS KNIGHTS", "WAR DOG", "EXECUTIONER"]), "Snarling Rivalry is legal on an Executioner")
	check(not Rules.enhancement_allowed_for_unit("aspect-of-the-beast", "40kdc:11e:chaos-knights:knight-abominant", ["CHAOS KNIGHTS", "CHARACTER", "EPIC HERO"]), "Enhancements reject Epic Heroes")

	# 4. Iconoclast Fiefdom: Wretched Thralls and Avenge the Masters!.
	var icon := _state("iconoclast-fiefdom")
	_add(icon, 1, 1, 1, "knight-despoiler", Vector2.ZERO, ["CHAOS KNIGHTS", "CHARACTER", "TITANIC"], "cruel-lashmaster")
	_add(icon, 2, 2, 1, "cultist-mob", Vector2(20, 0), ["DAMNED", "INFANTRY"])
	_add(icon, 3, 3, 2, "intercessor-squad", Vector2(40, 0), ["INFANTRY"])
	check(Rules.wretched_thralls_allowed(icon, 1) and Rules.damned_leadership_reroll(icon, 2), "Wretched Thralls admits DAMNED allies and their Leadership re-rolls")
	check(not Rules.damned_leadership_reroll(icon, 1), "Wretched Thralls does not grant Leadership re-rolls to Chaos Knights")
	check(Rules.move_bonus(icon, 2) == 0.0, "Cruel Lashmaster aura requires a nearby bearer")
	icon.units[2].position = Vector2(2, 0)
	check(Rules.move_bonus(icon, 2) == 2.0, "Cruel Lashmaster grants +2 Move to DAMNED within 6 inches")
	icon.units[1].enhancement_id = "iconoclast-idol"
	var mark := Rules.activate_stratagem(icon, 1, "avenge-the-masters", 1, {"target_squad": 3})
	check(str(mark.get("error", "")).is_empty() and Rules.is_marked(icon, 3), "Avenge the Masters! marks the enemy unit")
	check(int(icon.cp[1]) == 2, "Avenge the Masters! deducts 1 CP")
	var icon_profile := _profile()
	Rules.apply_weapon_bonuses(icon, 2, 2, 3, false, icon_profile)
	check(bool(icon_profile.keywords.get("lethal-hits", false)), "Avenge the Masters! grants DAMNED Lethal Hits against the marked unit")
	check(Rules.stratagem_cp_discount(icon, 1, 2, "heroic-intervention") == 1, "Iconoclast Idol discounts Heroic Intervention for nearby DAMNED")

	# 5. Infernal Lance: Malefic Surge and its abilities.
	var inf := _state("infernal-lance")
	_add(inf, 1, 1, 1, "knight-rampager", Vector2.ZERO, ["CHAOS KNIGHTS", "CHARACTER", "TITANIC"], "knight-diabolus")
	inf.units[1].leadership_target = 6
	var surge := Rules.make_malefic_surge(inf, 1, 1, 4, "diabolic-power")
	check(str(surge.get("error", "")).is_empty() and int(surge.get("mortal_wounds", 0)) > 0, "Malefic Surge fails its Leadership test and suffers mortal wounds")
	check(Rules.malefic_ability(inf, 1) == "diabolic-power", "Malefic Surge records the chosen ability")
	var inf_profile := _profile()
	Rules.apply_weapon_bonuses(inf, 1, 1, 3, true, inf_profile)
	check(bool(inf_profile.keywords.get("lance", false)), "Knight Diabolus grants [LANCE] while Diabolic Power is active")
	inf.units[1].enhancement_id = ""
	inf.chaos_knights.secondary.malefic.erase(1)
	var surge2 := Rules.make_malefic_surge(inf, 1, 1, 9, "unnatural-fortitude")
	check(str(surge2.get("error", "")).is_empty() and Rules.invulnerable_save_override(inf, inf.units[1], false) == 5, "Unnatural Fortitude grants a 5+ invulnerable save")
	check(Rules.feels_no_pain_for_unit(inf, inf.units[1]).size() == 1, "Unnatural Fortitude grants Feel No Pain 6+")
	check(FactionRegistry.hook_feels_no_pain_for_unit(inf, inf.units[1]).size() == 1, "FactionRegistry.feels_no_pain_for_unit dispatches Unnatural Fortitude")
	check(FactionRegistry.hook_invulnerable_save_override(inf, inf.units[1], false) == 5, "FactionRegistry.invulnerable_save_override dispatches Unnatural Fortitude")
	inf.chaos_knights.secondary.malefic.erase(1)
	var surge3 := Rules.make_malefic_surge(inf, 1, 1, 9, "unholy-hunger")
	check(str(surge3.get("error", "")).is_empty() and Rules.move_bonus(inf, 1) == 3.0, "Unholy Hunger grants +3 Move")
	inf.chaos_knights.secondary.malefic.erase(1)
	var profane := Rules.activate_stratagem(inf, 1, "profane-symbiosis", 1, {"leadership_roll": 9, "ability": "unholy-hunger"})
	check(str(profane.get("error", "")).is_empty(), "Profane Symbiosis resolves a Malefic Surge")

	# 6. Houndpack Lance: Marked Prey, Battleline and CHARACTER selection.
	var hound := _state("houndpack-lance")
	_add(hound, 1, 1, 1, "war-dog-karnivore", Vector2.ZERO, ["CHAOS KNIGHTS", "WAR DOG"], "final-howl")
	_add(hound, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["INFANTRY"])
	check(str(Rules.select_marked_prey(hound, 1, 2).get("error", "")).is_empty() and Rules.marked_prey_for(hound, 1) == 2, "Marked Prey records the selected enemy")
	var hound_profile := _profile()
	Rules.apply_weapon_bonuses(hound, 1, 1, 2, false, hound_profile)
	check(int(hound_profile.keywords.get("sustained-hits", 0)) == 1, "Marked Prey grants Sustained Hits 1 to War Dogs against the marked unit")
	check(Rules.grants_battleline_for_slug("houndpack-lance", "war-dog-karnivore") and Rules.unit_has_battleline(hound, 1), "Houndpack Lance grants WAR DOG Battleline")
	check(Rules.wound_reroll(hound, 1, 1, 2, false) == "ones", "Final Howl re-rolls Wound rolls of 1")
	var chars := Rules.select_war_dog_characters(hound, 1, [1])
	check(not str(chars.get("error", "")).is_empty(), "Houndpack Lance requires exactly three War Dog CHARACTER selections")

	# 7. Helhunt Lance: Masters of the Pack.
	var hel := _state("helhunt-lance")
	_add(hel, 1, 1, 1, "knight-desecrator", Vector2.ZERO, ["CHAOS KNIGHTS", "CHARACTER", "TITANIC"])
	_add(hel, 2, 2, 1, "war-dog-karnivore", Vector2(6, 0), ["CHAOS KNIGHTS", "WAR DOG"])
	_add(hel, 3, 3, 1, "war-dog-brigand", Vector2(0, 6), ["CHAOS KNIGHTS", "WAR DOG"])
	check(Rules.masters_of_the_pack_active(hel, hel.units[1]), "Masters of the Pack activates with two War Dogs within range")
	check(ChaosKnightsRules.hit_reroll_ones_from_aura(hel, 1, false), "Masters of the Pack lets a TITANIC Knight benefit from its own War Dog aura")
	hel.units[3].position = Vector2(30, 30)
	check(not Rules.masters_of_the_pack_active(hel, hel.units[1]), "Masters of the Pack requires two nearby War Dogs")

	# 8. Bastions of Tyranny: Annihilate the Unworthy.
	var bast := _state("bastions-of-tyranny")
	_add(bast, 1, 1, 1, "knight-tyrant", Vector2.ZERO, ["CHAOS KNIGHTS", "CHARACTER", "TITANIC", "KNIGHT TYRANT"], "hate-filled-dominion", 26)
	_add(bast, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["INFANTRY"])
	bast.squads[2].battle_shocked = true
	check(Rules.hit_bonus(bast, 1, 1, 2, false) == 1, "Annihilate the Unworthy grants +1 Hit against a Battle-shocked unit")

	# 9. Hunting Warpack: Scenting Fear and Stalking Focus.
	var hunt := _state("hunting-warpack")
	_add(hunt, 1, 1, 1, "war-dog-huntsman", Vector2.ZERO, ["CHAOS KNIGHTS", "WAR DOG", "HUNTSMAN"], "soul-spoor-auspicator")
	_add(hunt, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["INFANTRY"])
	_add(hunt, 3, 3, 1, "war-dog-executioner", Vector2(2, 0), ["CHAOS KNIGHTS", "WAR DOG", "EXECUTIONER"], "snarling-rivalry")
	hunt.phase = "shooting"
	var scent := Rules.scenting_fear(hunt, 1, 2)
	check(str(scent.get("error", "")).is_empty() and int(scent.get("detection_bonus", 0)) == 6, "Scenting Fear marks a visible enemy within 12 inches")
	check(not str(Rules.scenting_fear(hunt, 1, 2).get("error", "")).is_empty(), "Scenting Fear is once per battle round")
	check(Rules.ignores_cover(hunt, 3, 2, false), "Snarling Rivalry grants [IGNORES COVER] to an Executioner")
	var stalking := Rules.activate_stratagem(hunt, 1, "stalking-focus", 1)
	check(str(stalking.get("error", "")).is_empty() and Rules.defender_ap_adjustment(hunt, 1, -1) == 0, "Stalking Focus worsens incoming AP by 1")

	# 10. FactionRegistry dispatch.
	check(FactionRegistry.hook_hit_bonus(bast, 1, 1, 2, false) == 1, "FactionRegistry.hit_bonus dispatches Annihilate the Unworthy")
	check(FactionRegistry.hook_move_bonus(inf, 1) == 3.0, "FactionRegistry.move_bonus dispatches Unholy Hunger")
	check(FactionRegistry.hook_wound_reroll(hound, 1, 1, 2, false) == "ones", "FactionRegistry.wound_reroll dispatches Final Howl")

	if failures == 0:
		print("CHAOS KNIGHTS SECONDARY DETACHMENTS: PASS")
	else:
		print("CHAOS KNIGHTS SECONDARY DETACHMENTS: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
