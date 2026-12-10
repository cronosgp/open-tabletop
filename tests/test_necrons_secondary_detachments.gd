extends SceneTree
## Focused checks for the 10 new Necrons standard detachments (Track B).
const Rules = preload("res://scripts/edition_11/necron_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")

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
		"active": 1, "cp": {1: 3, 2: 3}, "battle_size": "strike-force",
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 1) -> void:
	state.units[id] = {
		"id": id, "definition_id": "40kdc:11e:necrons:" + slug, "owner": owner, "squad": squad,
		"wounds": wounds, "max_wounds": wounds, "position": position,
		"base": {"radius_inches": 1.0}, "base_radius_inches": 1.0, "radius": 1.0,
		"keywords": keywords, "movement": 6, "enhancement_id": enhancement,
		"melee_weapons": [{"id": "test-blade"}], "ranged_weapons": [{"id": "test-gun"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func _profile() -> Dictionary:
	return {"name": "test-gun", "range_inches": 24.0, "attacks": 2, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total

func run() -> void:
	# 1. Catalog coverage: 12 standard Necron detachments.
	var supported := DetachmentCatalog.supported_for_faction("Necrons")
	check(supported.size() == 12, "All 12 Necrons standard detachments are supported (got %d)" % supported.size())
	var expected_ids := [
		"awakened-dynasty", "canoptek-court", "annihilation-legion", "obeisance-phalanx",
		"hypercrypt-legion", "starshatter-arsenal", "cryptek-conclave", "cursed-legion",
		"pantheon-of-woe", "hand-of-the-dynasty", "skyshroud-spearhead", "phaerons-armoury",
	]
	for detachment_id: String in expected_ids:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)

	# 2. Exact Enhancement and Stratagem counts (42 / 63).
	var enhancement_counts := {
		"awakened-dynasty": 4, "canoptek-court": 4, "annihilation-legion": 4,
		"obeisance-phalanx": 4, "hypercrypt-legion": 4, "starshatter-arsenal": 4,
		"cryptek-conclave": 4, "cursed-legion": 4, "pantheon-of-woe": 4,
		"hand-of-the-dynasty": 2, "skyshroud-spearhead": 2, "phaerons-armoury": 2,
	}
	var stratagem_counts := {
		"awakened-dynasty": 6, "canoptek-court": 6, "annihilation-legion": 6,
		"obeisance-phalanx": 6, "hypercrypt-legion": 6, "starshatter-arsenal": 6,
		"cryptek-conclave": 6, "cursed-legion": 6, "pantheon-of-woe": 6,
		"hand-of-the-dynasty": 3, "skyshroud-spearhead": 3, "phaerons-armoury": 3,
	}
	for detachment_id: String in enhancement_counts:
		check(_count(Rules.ENHANCEMENTS, detachment_id) == int(enhancement_counts[detachment_id]), "%s Enhancement count" % detachment_id)
	for detachment_id: String in stratagem_counts:
		check(_count(Rules.STRATAGEMS, detachment_id) == int(stratagem_counts[detachment_id]), "%s Stratagem count" % detachment_id)
	check(Rules.ENHANCEMENTS.size() == 42, "42 Necron Enhancements are registered (got %d)" % Rules.ENHANCEMENTS.size())
	check(Rules.STRATAGEMS.size() == 63, "63 Necron Stratagems are registered (got %d)" % Rules.STRATAGEMS.size())

	# 3. Pantheon of Woe C'tan Shard exceptions and general Epic Hero rejection.
	check(Rules.enhancement_allowed_for_unit("singularity-matrix", "40kdc:11e:necrons:ctan-shard-of-the-deceiver", ["NECRONS", "MONSTER", "EPIC HERO"]), "Singularity Matrix is legal on the Deceiver")
	check(Rules.enhancement_allowed_for_unit("quantum-goad", "40kdc:11e:necrons:ctan-shard-of-the-nightbringer", ["NECRONS", "MONSTER", "EPIC HERO"]), "Quantum Goad is legal on the Nightbringer")
	check(Rules.enhancement_allowed_for_unit("animus-damper", "40kdc:11e:necrons:ctan-shard-of-the-void-dragon", ["NECRONS", "MONSTER", "EPIC HERO"]), "Animus Damper is legal on the Void Dragon")
	check(Rules.enhancement_allowed_for_unit("reletavistic-tether", "40kdc:11e:necrons:transcendent-ctan", ["NECRONS", "MONSTER"]), "Reletavistic Tether is legal on a Transcendent C'tan")
	check(not Rules.enhancement_allowed_for_unit("singularity-matrix", "40kdc:11e:necrons:overlord", ["NECRONS", "CHARACTER"]), "Singularity Matrix rejects a non-Deceiver bearer")
	check(not Rules.enhancement_allowed_for_unit("veil-of-darkness", "40kdc:11e:necrons:ctan-shard-of-the-deceiver", ["NECRONS", "MONSTER", "EPIC HERO"]), "Other Enhancements still reject Epic Heroes")
	check(not Rules.enhancement_allowed_for_unit("veil-of-darkness", "40kdc:11e:necrons:the-silent-king", ["NECRONS", "CHARACTER", "EPIC HERO"]), "Other Enhancements still reject non-C'tan Epic Heroes")

	# 4. 1-DP non-Character unit Enhancements.
	check(Rules.enhancement_allowed_for_unit("enlivened-sentinels", "40kdc:11e:necrons:necron-warriors", ["NECRONS", "INFANTRY"]), "Enlivened Sentinels is legal on Necron Warriors")
	check(not Rules.enhancement_allowed_for_unit("enlivened-sentinels", "40kdc:11e:necrons:immortals", ["NECRONS", "INFANTRY"]), "Enlivened Sentinels rejects Immortals")
	check(Rules.enhancement_allowed_for_unit("tools-of-dominion", "40kdc:11e:necrons:immortals", ["NECRONS", "INFANTRY"]), "Tools of Dominion is legal on Immortals")
	check(Rules.enhancement_allowed_for_unit("recursive-reanimation", "40kdc:11e:necrons:tomb-blades", ["NECRONS", "MOUNTED"]), "Recursive Reanimation is legal on Tomb Blades")
	check(Rules.enhancement_allowed_for_unit("mortality-shroud-aura", "40kdc:11e:necrons:obelisk", ["NECRONS", "VEHICLE"]), "Mortality Shroud is legal on an Obelisk")

	# 4b. Army legality accepts the Pantheon exceptions and keeps the detachment scope.
	var pantheon_army := ArmyLegality.evaluate_selection({
		"schema_version": 2, "faction": "Necrons", "category": "incursion", "points_limit": 1000,
		"entries": [
			{"definition_id": "40kdc:11e:necrons:overlord", "models": 1, "copies": 1},
			{"definition_id": "40kdc:11e:necrons:ctan-shard-of-the-deceiver", "models": 1, "copies": 1, "enhancement_id": "singularity-matrix"},
		],
	}, {"detachment_id": "pantheon-of-woe"})
	check(bool(pantheon_army.get("valid", false)), "Pantheon of Woe admits Singularity Matrix on the Deceiver: " + str(pantheon_army.get("errors", [])))
	var wrong_detachment := ArmyLegality.evaluate_selection({
		"schema_version": 2, "faction": "Necrons", "category": "incursion", "points_limit": 1000,
		"entries": [
			{"definition_id": "40kdc:11e:necrons:overlord", "models": 1, "copies": 1},
			{"definition_id": "40kdc:11e:necrons:ctan-shard-of-the-deceiver", "models": 1, "copies": 1, "enhancement_id": "singularity-matrix"},
		],
	}, {"detachment_id": "awakened-dynasty"})
	check(not bool(wrong_detachment.get("valid", false)), "Singularity Matrix is rejected outside Pantheon of Woe")

	# 5. Annihilation Protocol: charge re-roll and below-half bonus.
	var ann := _state("annihilation-legion")
	_add(ann, 1, 1, 1, "skorpekh-destroyers", Vector2.ZERO, ["NECRONS", "DESTROYER CULT", "INFANTRY"], "", 3)
	_add(ann, 2, 2, 2, "necron-warriors", Vector2(10, 0), ["NECRONS", "INFANTRY"], "", 1)
	ann.squads[2].starting_strength = 10
	check(Rules.can_reroll_charge(ann, 1), "Annihilation Protocol grants DESTROYER CULT charge re-rolls")
	check(Rules.annihilation_charge_bonus(ann, 1, 2) == 1, "Annihilation Protocol adds +1 Charge against Below Half-strength targets")
	check(Rules.can_reroll_charge(_state("starshatter-arsenal"), 1) == false, "Annihilation Protocol charge re-rolls are detachment-scoped")

	# 6. Worthy Foes.
	var obe := _state("obeisance-phalanx")
	_add(obe, 1, 1, 1, "overlord", Vector2.ZERO, ["NECRONS", "CHARACTER", "NOBLE"], "", 5)
	_add(obe, 2, 2, 2, "necron-warriors", Vector2(10, 0), ["NECRONS", "INFANTRY"], "", 1)
	var foe := Rules.select_worthy_foe(obe, 1, 2)
	check(str(foe.get("error", "")).is_empty() and Rules.worthy_foe(obe, 1) == 2, "Worthy Foes records the marked enemy")
	check(Rules.attacker_wound_modifier(obe, 1, 1, 2, true) == 1, "Worthy Foes grants NOBLE +1 Wound against the marked enemy")
	check(Rules.attacker_wound_modifier(obe, 1, 1, 99, true) == 0, "Worthy Foes does not apply to other targets")

	# 7. Hyperphasing.
	var hyp := _state("hypercrypt-legion")
	_add(hyp, 1, 1, 1, "necron-warriors", Vector2.ZERO, ["NECRONS", "INFANTRY"], "", 1)
	_add(hyp, 2, 2, 1, "immortals", Vector2(5, 0), ["NECRONS", "INFANTRY"], "", 1)
	check(Rules.hyperphasing_limit(hyp, 1) == 2, "Hyperphasing Strike Force limit is 2")
	var phased := Rules.record_hyperphasing_units(hyp, 1, [1, 2])
	check(str(phased.get("error", "")).is_empty() and bool(hyp.squads[1].get("in_reserves", false)), "Hyperphasing places selected units into Strategic Reserves")
	check(not bool(hyp.units[1].get("on_battlefield", true)), "Hyperphasing removes the models from the battlefield")
	var blocked := Rules.record_hyperphasing_units(hyp, 1, [1])
	check(not str(blocked.get("error", "")).is_empty(), "Hyperphasing rejects an already reserved unit")

	# 8. Technosorcerous Augmentations.
	var crypt := _state("cryptek-conclave")
	_add(crypt, 1, 1, 1, "technomancer", Vector2.ZERO, ["NECRONS", "CHARACTER", "CRYPTEK"], "atomic-disintegrators", 5)
	crypt.phase = "shooting"
	var selected := Rules.select_technosorcerous_augmentation(crypt, 1, "anti-infantry-3")
	check(str(selected.get("error", "")).is_empty(), "Technosorcerous Augmentations accepts a listed ability")
	check("anti-monster-5" in Rules.technosorcerous_options(crypt, 1), "Atomic Disintegrators adds ANTI-MONSTER 5+")
	check(Rules.technosorcerous_abilities(crypt, 1) == ["anti-infantry-3"], "Technosorcerous Augmentations stores the selected ability")
	var second_choice := Rules.select_technosorcerous_augmentation(crypt, 1, "heavy")
	check(not str(second_choice.get("error", "")).is_empty(), "Technosorcerous Augmentations allows one ability unless Untapped Power is active")
	var crypt_profile := _profile()
	Rules.apply_weapon_bonuses(crypt, 1, 1, 2, false, crypt_profile)
	check(bool(crypt_profile.keywords.get("assault", false)), "Technosorcerous Augmentations gives CRYPTEK ranged [ASSAULT]")
	check(int(crypt_profile.keywords.get("anti-infantry", 0)) == 3, "Selected Technosorcerous abilities reach the weapon profile")

	# 9. Cold Fervour.
	var cursed := _state("cursed-legion")
	_add(cursed, 1, 1, 1, "skorpekh-destroyers", Vector2.ZERO, ["NECRONS", "DESTROYER CULT"], "", 3)
	_add(cursed, 2, 2, 1, "necron-warriors", Vector2(5, 0), ["NECRONS", "INFANTRY"], "", 1)
	check(Rules.cold_fervour_strength_bonus(cursed, 1) == 2, "Cold Fervour gives DESTROYER CULT +2 Strength")
	check(Rules.cold_fervour_strength_bonus(cursed, 2) == 0, "Cold Fervour does not buff other units before the trigger")
	Rules.record_cold_fervour_trigger(cursed, 1)
	check(Rules.cold_fervour_strength_bonus(cursed, 2) == 2, "Cold Fervour trigger extends +2 Strength to friendly NECRONS")
	var cursed_profile := _profile()
	Rules.apply_weapon_bonuses(cursed, 1, 1, 2, true, cursed_profile)
	check(int(cursed_profile.strength) == 6, "Cold Fervour raises a S4 weapon to S6")

	# 10. Cosmic Distortion.
	var panth := _state("pantheon-of-woe")
	_add(panth, 1, 1, 1, "ctan-shard-of-the-nightbringer", Vector2.ZERO, ["NECRONS", "MONSTER", "CHARACTER"], "", 12)
	_add(panth, 2, 2, 2, "necron-warriors", Vector2(5, 0), ["NECRONS", "INFANTRY"], "", 1)
	check(Rules.distortion_range(panth, 1) == 6.0, "Cosmic Distortion aura starts at 6 inches")
	check(Rules.is_unravelling(panth, 2), "An enemy within the aura is unravelling")
	check(Rules.defender_ap_adjustment(panth, 2, 0) == -1, "Unravelling targets suffer +1 AP")
	var extended := Rules.activate_distortion_fields(panth, 1, 1)
	check(str(extended.get("error", "")).is_empty() and int(panth.units[1].wounds) == 9, "Cosmic Distortion spends 3 mortal wounds")
	check(Rules.distortion_range(panth, 1) == 9.0, "Cosmic Distortion extends the aura to 9 inches")

	# 11. Hypermotility, Transdimensional Deployment and Empowered Engines.
	var hand := _state("hand-of-the-dynasty")
	_add(hand, 1, 1, 1, "necron-warriors", Vector2.ZERO, ["NECRONS", "INFANTRY", "NECRON WARRIORS"], "", 1)
	hand.squads[1].advanced = true
	check(Rules.allows_action_override(hand, 1), "Hypermotility Protocols allow an action after Advancing")
	var hand_profile := _profile()
	Rules.apply_weapon_bonuses(hand, 1, 1, 2, false, hand_profile)
	check(bool(hand_profile.keywords.get("assault", false)), "Hypermotility Protocols give NECRON WARRIORS ranged [ASSAULT]")

	var sky := _state("skyshroud-spearhead")
	_add(sky, 1, 1, 1, "tomb-blades", Vector2.ZERO, ["NECRONS", "MOUNTED", "TOMB BLADES"], "", 2)
	_add(sky, 2, 2, 2, "necron-warriors", Vector2(12, 0), ["NECRONS", "INFANTRY"], "", 1)
	check(Rules.unit_has_deep_strike(sky, 1), "Transdimensional Deployment gives TOMB BLADES Deep Strike")
	sky.unit_abilities = {"ingress_history": {1: true}}
	check(Rules.hit_bonus(sky, 1, 1, 2, false) == 1, "Transdimensional Deployment grants +1 Hit after ingress")

	var phaer := _state("phaerons-armoury")
	_add(phaer, 1, 1, 1, "tesseract-vault", Vector2.ZERO, ["NECRONS", "TITANIC", "FLY", "VEHICLE"], "", 12)
	check(Rules.move_bonus(phaer, 1) == 6.0, "Empowered Engines grants TITANIC FLY +6 inch Move")
	check(Rules.move_bonus(_state("hypercrypt-legion"), 1) == 0.0, "Empowered Engines is detachment-scoped")

	# 12. Relentless Onslaught.
	var star := _state("starshatter-arsenal")
	_add(star, 1, 1, 1, "doomsday-ark", Vector2.ZERO, ["NECRONS", "VEHICLE"], "", 12)
	_add(star, 2, 2, 2, "necron-warriors", Vector2(10, 0), ["NECRONS", "INFANTRY"], "", 1)
	star.mission = {"objectives": [{"kind": "circle", "position": Vector2(10, 0), "zone": "nml", "radius": 3.0}]}
	check(Rules.hit_bonus(star, 1, 1, 2, false) == 1, "Relentless Onslaught grants +1 Hit against a unit on an objective")
	var star_profile := _profile()
	Rules.apply_weapon_bonuses(star, 1, 1, 2, false, star_profile)
	check(bool(star_profile.keywords.get("assault", false)), "Relentless Onslaught gives VEHICLE ranged [ASSAULT]")

	# 13. Stratagem CP deduction and buff.
	var gambit := _state("cursed-legion")
	_add(gambit, 1, 1, 1, "necron-warriors", Vector2.ZERO, ["NECRONS", "INFANTRY"], "", 1)
	_add(gambit, 2, 2, 2, "necron-warriors", Vector2(6, 0), ["NECRONS", "INFANTRY"], "", 1)
	gambit.phase = "shooting"
	var act := Rules.activate_stratagem(gambit, 1, 1, "methodical-murder")
	check(str(act.get("error", "")).is_empty() and int(gambit.cp[1]) == 2, "Methodical Murder deducts 1 CP")
	var gambit_profile := _profile()
	Rules.apply_weapon_bonuses(gambit, 1, 1, 2, false, gambit_profile)
	check(int(gambit_profile.keywords.get("sustained-hits", 0)) == 1, "Methodical Murder grants [SUSTAINED HITS 1]")
	var second := Rules.activate_stratagem(gambit, 1, 1, "methodical-murder")
	check(not str(second.get("error", "")).is_empty(), "A Stratagem cannot target the same unit twice in one phase")

	# 14. FactionRegistry dispatch.
	check(FactionRegistry.hook_move_bonus(phaer, 1) == 6.0, "FactionRegistry.move_bonus dispatches Empowered Engines")
	check(FactionRegistry.hook_hit_bonus(star, 1, 1, 2, false) == 1, "FactionRegistry.hit_bonus dispatches Relentless Onslaught")
	check(FactionRegistry.hook_can_reroll_charge(ann, 1), "FactionRegistry.can_reroll_charge dispatches Annihilation Protocol")
	check(FactionRegistry.hook_defender_ap_adjustment(panth, 2, 0) == -1, "FactionRegistry.defender_ap_adjustment dispatches Cosmic Distortion")
	check(FactionRegistry.hook_attacker_wound_modifier(obe, 1, 1, 2, true) == 1, "FactionRegistry.attacker_wound_modifier dispatches Worthy Foes")

	if failures == 0:
		print("NECRONS SECONDARY DETACHMENTS: PASS")
	else:
		print("NECRONS SECONDARY DETACHMENTS: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
