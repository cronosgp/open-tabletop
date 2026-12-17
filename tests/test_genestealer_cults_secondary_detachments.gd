extends SceneTree
## Focused checks for the seven remaining Genestealer Cults secondary detachments.
const Rules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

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
		"phase": "command",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 1) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:genestealer-cults:" + slug,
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
		"melee_weapons": [{"id": "test-blade"}],
		"ranged_weapons": [{"id": "test-rifle"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug, "objectives": []}

func _enable(state: Dictionary, detachment: String) -> void:
	Rules.enable(state, {1: detachment, 2: detachment})

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("Genestealer Cults")
	check(supported.size() == 9, "All 9 Genestealer Cults detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["xenocreed-congregation", "outlander-claw", "brood-brother-auxilia", "final-day", "heroes-of-the-uprising", "purestrain-broodswarm", "xenocult-masses"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "xenocreed-congregation") == 4, "Xenocreed Congregation has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "outlander-claw") == 4, "Outlander Claw has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "brood-brother-auxilia") == 4, "Brood Brother Auxilia has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "final-day") == 2, "Final Day has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "heroes-of-the-uprising") == 2, "Heroes of the Uprising has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "purestrain-broodswarm") == 2, "Purestrain Broodswarm has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "xenocult-masses") == 2, "Xenocult Masses has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "xenocreed-congregation") == 6, "Xenocreed Congregation has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "outlander-claw") == 6, "Outlander Claw has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "brood-brother-auxilia") == 2, "Brood Brother Auxilia has 2 Stratagems")
	check(_count(Rules.STRATAGEMS, "final-day") == 3, "Final Day has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "heroes-of-the-uprising") == 3, "Heroes of the Uprising has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "purestrain-broodswarm") == 3, "Purestrain Broodswarm has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "xenocult-masses") == 3, "Xenocult Masses has 3 Stratagems")

	# Xenocreed Congregation: Unquestioning Fanaticism.
	var state := _state()
	_add(state, 1, 1, 1, "acolyte-hybrids-with-autopistols", Vector2.ZERO, ["GENESTEALER CULTS", "ACOLYTE HYBRIDS", "INFANTRY"])
	_add(state, 2, 1, 1, "magus", Vector2(2, 0), ["GENESTEALER CULTS", "CHARACTER", "MAGUS", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "xenocreed-congregation")
	state.squads[1]["attached"] = true
	check(Rules.unquestioning_fanaticism_applies(state, 1), "Unquestioning Fanaticism applies to led Hybrid units")
	check(_has_fnp(Rules.feels_no_pain_for_unit(state, state.units[2]), 3), "Unquestioning Fanaticism grants the Magus Feel No Pain 3+")

	# Outlander Claw: Rapid Takeover.
	state = _state()
	_add(state, 1, 1, 1, "atalan-jackals", Vector2.ZERO, ["GENESTEALER CULTS", "MOUNTED"])
	_enable(state, "outlander-claw")
	check(Rules.rapid_takeover_applies(state, 1), "Rapid Takeover applies to Mounted units")
	check(Rules.oc_bonus(state, 1) == 1, "Rapid Takeover adds 1 OC")

	# Brood Brother Auxilia: Integrated Tactics.
	state = _state()
	_add(state, 1, 1, 1, "neophyte-hybrids", Vector2.ZERO, ["GENESTEALER CULTS", "NEOPHYTE HYBRIDS", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "brood-brother-auxilia")
	Rules.mark_overlapping_fire(state, 2)
	check(Rules.overlapping_fire_applies(state, 2), "Integrated Tactics marks overlapping fire")
	check(Rules.hit_bonus(state, 1, 1, 2, false) >= 1, "Overlapping fire adds 1 to Genestealer Cults Hit rolls")

	# Final Day: Psionic Parasitism.
	state = _state()
	_add(state, 1, 1, 1, "neophyte-hybrids", Vector2.ZERO, ["GENESTEALER CULTS", "NEOPHYTE HYBRIDS", "INFANTRY"])
	_enable(state, "final-day")
	check(Rules.psionic_parasitism_applies(state, 1), "Psionic Parasitism applies to Genestealer Cults units")

	# Heroes of the Uprising: Killer Reputation.
	state = _state()
	_add(state, 1, 1, 1, "kelermorph", Vector2.ZERO, ["GENESTEALER CULTS", "KELERMORPH", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "heroes-of-the-uprising")
	check(Rules.killer_reputation_applies(state, 1), "Killer Reputation applies to Kelermorphs")
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "none" and Rules.wound_reroll(state, 1, 1, 2, false) == "none", "Killer Reputation legacy re-roll branches are guarded after promotion")
	var killer_ctx := {}
	var killer_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, killer_ctx, {"keywords": {}})
	check(str(killer_ctx.get("hit_reroll", "none")) == "ones" and str(killer_ctx.get("wound_reroll", "none")) == "ones", "Killer Reputation authoritative descriptors re-roll Hit 1s and Wound 1s once")
	check(killer_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "killer-hit-reroll") and killer_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "killer-wound-reroll"), "Killer Reputation descriptors are attributed")

	# Purestrain Broodswarm: Enemy Within.
	state = _state()
	_add(state, 1, 1, 1, "purestrain-genestealers", Vector2.ZERO, ["GENESTEALER CULTS", "PURESTRAIN GENESTEALERS", "INFANTRY"])
	_enable(state, "purestrain-broodswarm")
	check(Rules.enemy_within_applies(state, 1), "Enemy Within applies to Purestrain Genestealers")

	# Xenocult Masses: Hordes of the Faithful.
	state = _state()
	_add(state, 1, 1, 1, "neophyte-hybrids", Vector2.ZERO, ["GENESTEALER CULTS", "NEOPHYTE HYBRIDS", "INFANTRY"], "", 2)
	_enable(state, "xenocult-masses")
	state.squads[1]["in_terrain"] = true
	state.units[1]["wounds"] = 1
	check(Rules.hordes_of_the_faithful_applies(state, 1), "Hordes of the Faithful applies to Neophytes in terrain")
	check(Rules.heal_horde(state, 1) == 3, "Hordes of the Faithful heals 3 wounds")

	# Enhancement effects and target restrictions.
	state = _state()
	_add(state, 1, 1, 1, "purestrain-genestealers", Vector2.ZERO, ["GENESTEALER CULTS", "PURESTRAIN GENESTEALERS", "INFANTRY"], "mark-of-the-star-children")
	_enable(state, "purestrain-broodswarm")
	var star := {"name": "test blade", "attacks": 2, "strength": 3, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, star)
	check(int(star["strength"]) == 4, "Mark of the Star Children adds 1 melee Strength")
	state = _state()
	_add(state, 1, 1, 1, "kelermorph", Vector2.ZERO, ["GENESTEALER CULTS", "KELERMORPH", "CHARACTER"], "contraband-munitions")
	_enable(state, "heroes-of-the-uprising")
	var contraband := {"name": "test rifle", "range_inches": 24.0, "attacks": 2, "strength": 3, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, contraband)
	check(int(contraband["strength"]) == 5, "Contraband Munitions adds 2 ranged Strength")
	check(Rules.enhancement_allowed_for_unit("mark-of-the-star-children", "40kdc:11e:genestealer-cults:purestrain-genestealers", ["GENESTEALER CULTS", "PURESTRAIN GENESTEALERS", "INFANTRY"]), "Mark of the Star Children is legal on Purestrain Genestealers")
	check(not Rules.enhancement_allowed_for_unit("mark-of-the-star-children", "40kdc:11e:genestealer-cults:neophyte-hybrids", ["GENESTEALER CULTS", "NEOPHYTE HYBRIDS", "INFANTRY"]), "Mark of the Star Children is not legal on Neophytes")
	check(Rules.enhancement_allowed_for_unit("gene-tailored-toxins", "40kdc:11e:genestealer-cults:locus", ["GENESTEALER CULTS", "LOCUS", "CHARACTER"]), "Gene-Tailored Toxins is legal on a Locus")

	print("Genestealer Cults secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total

func _has_fnp(entries: Array, target: int) -> bool:
	for entry: Variant in entries:
		if entry is Dictionary and int(entry.get("target", 0)) == target:
			return true
	return false
