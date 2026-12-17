extends SceneTree
## Focused checks for the 8 new Leagues of Votann standard detachments (Track B).
const Rules = preload("res://scripts/edition_11/votann_secondary_detachments.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state(detachment: String, yield_points: int = 5) -> Dictionary:
	var state := {
		"units": {}, "squads": {}, "turn": 1, "phase": "command", "battle_round": 1,
		"active": 1, "cp": {1: 3, 2: 3}, "mission": {"objectives": []},
		"votann": {"yield_points": {1: yield_points, 2: yield_points}},
	}
	Rules.enable(state, {1: detachment})
	state.votann.yield_points[1] = yield_points
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 2) -> void:
	state.units[id] = {
		"id": id, "definition_id": "40kdc:11e:leagues-of-votann:" + slug, "owner": owner, "squad": squad,
		"wounds": wounds, "max_wounds": wounds, "position": position,
		"base": {"radius_inches": 1.0}, "base_radius_inches": 1.0, "radius": 1.0,
		"keywords": keywords, "movement": 5, "enhancement_id": enhancement,
		"melee_weapons": [{"id": "test-gauntlet"}], "ranged_weapons": [{"id": "test-bolter"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func _profile() -> Dictionary:
	return {"name": "test-bolter", "range_inches": 24.0, "attacks": 2, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total

func run() -> void:
	# 1. Catalog coverage: 10 standard Votann detachments.
	var supported := DetachmentCatalog.supported_for_faction("Leagues of Votann")
	check(supported.size() == 10, "All 10 Leagues of Votann standard detachments are supported (got %d)" % supported.size())
	var expected_ids := [
		"hearthband", "needgaard-oathband", "persecution-prospect", "delve-assault-shift",
		"brandfast-oathband", "hearthfyre-arsenal", "mercenary-oathband",
		"armoured-trailblazers", "farseekers", "hearthguard-covenant",
	]
	for detachment_id: String in expected_ids:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)

	# 2. Exact Enhancement and Stratagem counts (34 / 51).
	var enhancement_counts := {
		"hearthband": 4, "needgaard-oathband": 4, "persecution-prospect": 4,
		"delve-assault-shift": 4, "brandfast-oathband": 4, "hearthfyre-arsenal": 4,
		"mercenary-oathband": 4, "armoured-trailblazers": 2, "farseekers": 2,
		"hearthguard-covenant": 2,
	}
	var stratagem_counts := {
		"hearthband": 6, "needgaard-oathband": 6, "persecution-prospect": 6,
		"delve-assault-shift": 6, "brandfast-oathband": 6, "hearthfyre-arsenal": 6,
		"mercenary-oathband": 6, "armoured-trailblazers": 3, "farseekers": 3,
		"hearthguard-covenant": 3,
	}
	for detachment_id: String in enhancement_counts:
		check(_count(Rules.ENHANCEMENTS, detachment_id) == int(enhancement_counts[detachment_id]), "%s Enhancement count" % detachment_id)
	for detachment_id: String in stratagem_counts:
		check(_count(Rules.STRATAGEMS, detachment_id) == int(stratagem_counts[detachment_id]), "%s Stratagem count" % detachment_id)
	check(Rules.ENHANCEMENTS.size() == 34, "34 Votann Enhancements are registered (got %d)" % Rules.ENHANCEMENTS.size())
	check(Rules.STRATAGEMS.size() == 51, "51 Votann Stratagems are registered (got %d)" % Rules.STRATAGEMS.size())

	# 3. Hearthguard Covenant key disambiguation and stricter Kâhl-only eligibility.
	check(Rules.enhancement_allowed_for_unit("hearthguard-covenant-high-kahl", "40kdc:11e:leagues-of-votann:kahl", ["LEAGUES OF VOTANN", "CHARACTER", "KÂHL"]), "Hearthguard Covenant High Kâhl is legal on a Kâhl")
	check(not Rules.enhancement_allowed_for_unit("hearthguard-covenant-high-kahl", "40kdc:11e:leagues-of-votann:uthar-the-destined", ["LEAGUES OF VOTANN", "CHARACTER", "ÛTHAR THE DESTINED"]), "Hearthguard Covenant High Kâhl is not legal on Ûthar")
	check(Rules.enhancement_allowed_for_unit("hearthguard-covenant-ironskein", "40kdc:11e:leagues-of-votann:kahl", ["LEAGUES OF VOTANN", "CHARACTER", "KÂHL"]), "Hearthguard Covenant Ironskein is legal on a Kâhl")
	check(not Rules.enhancement_allowed_for_unit("hearthguard-covenant-ironskein", "40kdc:11e:leagues-of-votann:einhyr-champion", ["LEAGUES OF VOTANN", "CHARACTER"]), "Hearthguard Covenant Ironskein excludes the Einhyr Champion")
	check(Rules.enhancement_allowed_for_unit("ironskein", "40kdc:11e:leagues-of-votann:einhyr-champion", ["LEAGUES OF VOTANN", "CHARACTER"]), "Hearthband Ironskein still admits the Einhyr Champion")
	check(not Rules.enhancement_allowed_for_unit("hearthguard-covenant-ironskein", "40kdc:11e:leagues-of-votann:kahl", ["LEAGUES OF VOTANN", "CHARACTER", "EPIC HERO"]), "Enhancements reject Epic Heroes")

	# 4. Dêlve Assault Shift Battleline.
	check(Rules.grants_battleline_for_slug("delve-assault-shift", "cthonian-beserks"), "Fury From The Dêlve grants Cthonian Beserks BATTLELINE")
	check(not Rules.grants_battleline_for_slug("persecution-prospect", "cthonian-beserks"), "Battleline grant is detachment-scoped")
	var delve := _state("delve-assault-shift")
	_add(delve, 1, 1, 1, "cthonian-beserks", Vector2.ZERO, ["LEAGUES OF VOTANN", "CTHONIAN BESERKS", "INFANTRY"])
	check(Rules.unit_has_deep_strike(delve, 1), "Fury From The Dêlve gives Cthonian Beserks Deep Strike")
	check(Rules.unit_has_battleline(delve, 1), "unit_has_battleline honours the Dêlve grant")
	var delve_army := ArmyLegality.evaluate_selection({
		"schema_version": 2, "faction": "Leagues of Votann", "category": "strike_force", "points_limit": 2000,
		"entries": [
			{"definition_id": "40kdc:11e:leagues-of-votann:kahl", "models": 1, "copies": 1},
			{"definition_id": "40kdc:11e:leagues-of-votann:cthonian-beserks", "models": 5, "copies": 4},
		],
	}, {"detachment_id": "delve-assault-shift"})
	check(bool(delve_army.get("valid", false)), "Dêlve Assault Shift unlocks 4 Cthonian Beserks units: " + str(delve_army.get("errors", [])))
	var scourge_army := ArmyLegality.evaluate_selection({
		"schema_version": 2, "faction": "Leagues of Votann", "category": "strike_force", "points_limit": 2000,
		"entries": [
			{"definition_id": "40kdc:11e:leagues-of-votann:kahl", "models": 1, "copies": 1},
			{"definition_id": "40kdc:11e:leagues-of-votann:cthonian-beserks", "models": 5, "copies": 4},
		],
	}, {"detachment_id": "persecution-prospect"})
	check(not bool(scourge_army.get("valid", false)), "4 Cthonian Beserks units are rejected without the Dêlve Battleline grant")

	# 5. Persecution Prospect: assailed then pinned.
	var pers := _state("persecution-prospect")
	_add(pers, 1, 1, 1, "hernkyn-yaegirs", Vector2.ZERO, ["LEAGUES OF VOTANN", "HERNKYN", "INFANTRY"])
	_add(pers, 2, 2, 2, "hearthkyn-warriors", Vector2(10, 0), ["LEAGUES OF VOTANN", "INFANTRY"])
	pers.phase = "shooting"
	var mark := Rules.assail_target(pers, 1, 2)
	check(str(mark.get("error", "")).is_empty() and Rules.is_assailed(pers, 2) and not Rules.is_pinned(pers, 2), "Guerrilla Adepts marks the first target as assailed")
	var mark_again := Rules.assail_target(pers, 1, 2)
	check(bool(mark_again.get("pinned", false)) and Rules.is_pinned(pers, 2), "A second mark also pins the target")
	check(Rules.move_penalty(pers, 2) == -2.0 and Rules.charge_modifier(pers, 2) == -2, "Pinned units suffer -2 Move and -2 Charge")
	check(Rules.assail_target(pers, 1, 1).get("error", "") != "", "Guerrilla Adepts rejects friendly targets")

	# 6. Brandfast Oathband Firebase Control.
	var brand := _state("brandfast-oathband")
	_add(brand, 1, 1, 1, "hearthkyn-warriors", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY"])
	_add(brand, 2, 2, 1, "sagitaur", Vector2(3, 0), ["LEAGUES OF VOTANN", "TRANSPORT", "VEHICLE"])
	var brand_profile := _profile()
	Rules.apply_weapon_bonuses(brand, 1, 1, 2, false, brand_profile)
	check(int(brand_profile.keywords.get("sustained-hits", 0)) == 1, "Mobile Sensor Relays grants INFANTRY [SUSTAINED HITS 1] within 6 inches of a Transport")

	# 7. Hearthfyre Arsenal Optimal Application.
	var hf := _state("hearthfyre-arsenal", 2)
	_add(hf, 1, 1, 1, "brokhyr-thunderkyn", Vector2.ZERO, ["LEAGUES OF VOTANN", "BROKHYR", "INFANTRY"])
	_add(hf, 2, 2, 1, "memnyr-strategist", Vector2(1, 0), ["LEAGUES OF VOTANN", "CHARACTER", "MEMNYR"])
	hf.mission = {"objectives": [{"kind": "circle", "position": Vector2(1, 0), "zone": "nml", "radius": 3.0, "controller": 1}]}
	VotannRules.end_command(hf)
	check(int(hf.votann.yield_points[1]) == 3, "Optimal Application gains 1YP from an objective held by a Memnyr Strategist (got %d)" % int(hf.votann.yield_points[1]))
	VotannRules.end_command(hf)
	check(int(hf.votann.yield_points[1]) == 3, "Optimal Application is capped and idempotent per Command phase")
	hf.phase = "shooting"
	var spent := Rules.spend_optimal_application(hf, 1)
	check(str(spent.get("error", "")).is_empty() and int(hf.votann.yield_points[1]) == 2, "Optimal Application spends 1YP")
	check(Rules.hit_reroll(hf, 1, 1, 9, false) == "ones", "Optimal Application grants Hit re-roll 1s")

	# 8. Mercenary Oathband Ruthless Reinvestment.
	var merc := _state("mercenary-oathband", 4)
	_add(merc, 1, 1, 1, "hearthkyn-warriors", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY"])
	check(VotannRules.is_hostile_acquisition(merc, 1), "Mercenary Oathband starts with Hostile Acquisition")
	var switched := Rules.switch_mercenary_mode(merc, 1)
	check(str(switched.get("error", "")).is_empty() and int(merc.votann.yield_points[1]) == 1, "Ruthless Reinvestment spends 3YP to switch mode")
	check(not VotannRules.is_hostile_acquisition(merc, 1) and VotannRules.is_fortify_takeover(merc, 1), "Ruthless Reinvestment switches to Fortify Takeover")
	var again := Rules.switch_mercenary_mode(merc, 1)
	check(not str(again.get("error", "")).is_empty(), "Ruthless Reinvestment requires 3YP for each switch")

	# 9. Armoured Trailblazers and Farseekers.
	var arm := _state("armoured-trailblazers")
	_add(arm, 1, 1, 1, "sagitaur", Vector2.ZERO, ["LEAGUES OF VOTANN", "SAGITAUR", "VEHICLE"])
	check(Rules.scouts_inches(arm, 1) == 6, "Sagitaur Spearhead grants Scouts 6")
	check(Rules.scouts_inches(_state("farseekers"), 1) == 0, "Scouts grant is detachment-scoped")

	var far := _state("farseekers")
	_add(far, 1, 1, 1, "hernkyn-pioneers", Vector2.ZERO, ["LEAGUES OF VOTANN", "HERNKYN", "MOUNTED"])
	_add(far, 2, 2, 2, "hearthkyn-warriors", Vector2(10, 0), ["LEAGUES OF VOTANN", "INFANTRY"])
	var far_ctx := {}
	var far_fired := EffectDescriptorEngine.apply_to_combat(far, 1, 2, 1, false, far_ctx, {"keywords": {}})
	check(Rules.hit_bonus(far, 1, 1, 2, false) == 0 and int(far_ctx.get("hit_modifier", 0)) == 1 and far_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "farseekers-hit"), "Eye of the Hunt authoritative descriptor grants HERNKYN +1 Hit within 12 inches once")
	check(Rules.hit_bonus(_state("hearthfyre-arsenal"), 1, 1, 2, false) == 0, "Eye of the Hunt is detachment-scoped")

	# 10. Hearthguard Covenant Avatars of the Ancestors.
	var hc := _state("hearthguard-covenant")
	_add(hc, 1, 1, 1, "einhyr-hearthguard", Vector2.ZERO, ["LEAGUES OF VOTANN", "EINHYR HEARTHGUARD", "INFANTRY"])
	_add(hc, 2, 2, 2, "hearthkyn-warriors", Vector2(5, 0), ["LEAGUES OF VOTANN", "INFANTRY"])
	var hc_ctx := {}
	var hc_fired := EffectDescriptorEngine.apply_to_combat(hc, 1, 2, 1, false, hc_ctx, {"keywords": {}})
	check(Rules.wound_reroll(hc, 1, 1, 2, false) == "none" and str(hc_ctx.get("wound_reroll", "none")) == "ones" and hc_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "hearthguard-wound-reroll"), "Avatars of the Ancestors authoritative descriptor re-rolls ranged Wound 1s within 9 inches once")

	# 11. Stratagem CP deduction (Frontier Momentum).
	pers.phase = "movement"
	pers.cp = {1: 3, 2: 3}
	var fm := Rules.activate_stratagem(pers, "frontier-momentum", 1)
	check(str(fm.get("error", "")).is_empty() and int(pers.cp[1]) == 2, "Frontier Momentum deducts 1 CP")
	check(int(fm.get("advance_override", 0)) == 6, "Frontier Momentum reports the 6 inch Advance override")
	var repeat := Rules.activate_stratagem(pers, "frontier-momentum", 1)
	check(not str(repeat.get("error", "")).is_empty(), "A Stratagem cannot be re-used on the same turn")

	# 12. FactionRegistry dispatch.
	check(FactionRegistry.hook_hit_bonus(far, 1, 1, 2, false) == 0, "FactionRegistry.hit_bonus legacy Eye of the Hunt branch is guarded after promotion")
	check(FactionRegistry.hook_move_penalty(pers, 2) == -2.0, "FactionRegistry.move_penalty dispatches the pinned penalty")
	check(FactionRegistry.hook_charge_modifier(pers, 2) == -2, "FactionRegistry.charge_modifier dispatches the pinned penalty")
	check(FactionRegistry.hook_wound_reroll(hc, 1, 1, 2, false) == "none", "FactionRegistry.wound_reroll legacy Avatars branch is guarded after promotion")
	check(FactionRegistry.hook_move_bonus(_state("mercenary-oathband"), 1) == 0.0, "FactionRegistry.move_bonus stays inert without Augmented Assault")

	if failures == 0:
		print("VOTANN SECONDARY DETACHMENTS: PASS")
	else:
		print("VOTANN SECONDARY DETACHMENTS: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
