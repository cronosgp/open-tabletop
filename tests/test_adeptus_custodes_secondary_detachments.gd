extends SceneTree
## Focused checks for the eleven remaining Adeptus Custodes secondary detachments.
const Rules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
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
		"definition_id": "40kdc:11e:adeptus-custodes:" + slug,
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
	var supported := DetachmentCatalog.supported_for_faction("Adeptus Custodes")
	check(supported.size() == 13, "All 13 Adeptus Custodes detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["null-maiden-vigil", "might-of-the-moritoi", "shadowkeepers", "guardians-of-the-throne", "honoured-companions", "solar-watch", "emperors-chosen", "emissaries-imperatus", "aquilan-shield", "grav-assault-force", "dread-host"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "null-maiden-vigil") == 2, "Null Maiden Vigil has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "might-of-the-moritoi") == 2, "Might of the Moritoi has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "shadowkeepers") == 2, "Shadowkeepers has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "guardians-of-the-throne") == 4, "Guardians of the Throne has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "honoured-companions") == 2, "Honoured Companions has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "solar-watch") == 2, "Solar Watch has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "emperors-chosen") == 2, "Emperor's Chosen has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "emissaries-imperatus") == 2, "Emissaries Imperatus has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "aquilan-shield") == 2, "Aquilan Shield has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "grav-assault-force") == 2, "Grav-Assault Force has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "dread-host") == 2, "Dread Host has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "null-maiden-vigil") == 3, "Null Maiden Vigil has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "might-of-the-moritoi") == 3, "Might of the Moritoi has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "shadowkeepers") == 3, "Shadowkeepers has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "guardians-of-the-throne") == 6, "Guardians of the Throne has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "honoured-companions") == 3, "Honoured Companions has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "solar-watch") == 3, "Solar Watch has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "emperors-chosen") == 3, "Emperor's Chosen has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "emissaries-imperatus") == 3, "Emissaries Imperatus has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "aquilan-shield") == 3, "Aquilan Shield has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "grav-assault-force") == 3, "Grav-Assault Force has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "dread-host") == 3, "Dread Host has 3 Stratagems")

	# Null Maiden Vigil: Silent Sisterhood.
	var state := _state()
	_add(state, 1, 1, 1, "prosecutor-squad", Vector2.ZERO, ["ADEPTUS CUSTODES", "ANATHEMA PSYKANA", "INFANTRY"])
	_enable(state, "null-maiden-vigil")
	check(Rules.silent_sisterhood_applies(state, 1), "Silent Sisterhood applies to Anathema Psykana units")

	# Might of the Moritoi: Moritoi Ancients.
	state = _state()
	_add(state, 1, 1, 1, "contemptor-achillus-dreadnought", Vector2.ZERO, ["ADEPTUS CUSTODES", "DREADNOUGHT", "VEHICLE"], "", 10)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "might-of-the-moritoi")
	check(Rules.moritoi_applies(state, 1), "Moritoi Ancients applies to Dreadnoughts")
	check(Rules.oc_bonus(state, 1) == 2, "Moritoi Ancients adds 2 OC through the authoritative descriptor at starting strength")
	state.squads[1]["starting_strength"] = 2
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "none", "Moritoi Ancients legacy Hit re-roll branch is guarded after promotion")
	var moritoi_ctx := {}
	var moritoi_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, moritoi_ctx, {"keywords": {}})
	check(str(moritoi_ctx.get("hit_reroll", "none")) == "ones" and moritoi_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "moritoi-hit-reroll"), "Moritoi Ancients authoritative descriptor re-rolls Hit 1s below starting strength once")
	state.squads[1]["starting_strength"] = 4
	var moritoi_wound_ctx := {}
	EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, moritoi_wound_ctx, {"keywords": {}})
	check(Rules.wound_reroll(state, 1, 1, 2, false) == "none" and str(moritoi_wound_ctx.get("wound_reroll", "none")) == "ones", "Moritoi Ancients authoritative descriptor re-rolls Wound 1s below half-strength once")

	# Shadowkeepers: Wardens of the Dark Cells.
	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY", "TRUSTED SENTINEL"])
	_enable(state, "shadowkeepers")
	check(Rules.wardens_of_dark_cells_applies(state, 1), "Wardens of the Dark Cells applies to Custodes Infantry")
	check(Rules.defender_wound_modifier(state, 1, 8, 5, true) == -1, "Wardens of the Dark Cells subtracts 1 from high-Strength melee Wounds")

	# Guardians of the Throne: Martial Mastery.
	state = _state()
	_add(state, 1, 1, 1, "allarus-custodians", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY", "TERMINATOR"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "guardians-of-the-throne")
	check(Rules.martial_mastery_applies(state, 1), "Martial Mastery applies to Custodes units")
	var mastery := {"name": "test blade", "attacks": 2, "strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, mastery)
	check(int(mastery["keywords"].get("sustained-hits", 0)) >= 1, "Martial Mastery grants Sustained Hits 1")

	# Honoured Companions: Companion's Watch.
	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY", "TRUSTED SENTINEL"])
	_enable(state, "honoured-companions")
	check(Rules.companions_watch_applies(state, 1), "Companion's Watch applies to Trusted Sentinels")
	state.mission["objectives"] = [{"kind": "marker", "position": Vector2.ZERO}]
	check(Rules.wound_reroll(state, 1, 1, 2, false) == "none", "Companion's Watch legacy Wound re-roll branch is guarded after promotion")
	var watch_ctx := {}
	EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, watch_ctx, {"keywords": {}})
	check(str(watch_ctx.get("wound_reroll", "none")) == "ones", "Companion's Watch authoritative descriptor re-rolls Wound 1s while within objective range once")

	# Solar Watch: Talon Sortie.
	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY"])
	_enable(state, "solar-watch")
	check(Rules.talon_sortie_applies(state, 1), "Talon Sortie applies to Custodes units")
	check(Rules.charge_after_fallback(state, 1), "Talon Sortie allows a charge after Fall Back")

	# Emperor's Chosen: Magna Imperator.
	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "emperors-chosen")
	check(Rules.magna_imperator_applies(state, 1), "Magna Imperator applies to Custodes units")
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "ones", "Magna Imperator re-rolls Hit 1s")

	# Emissaries Imperatus: Heralds of the Throne.
	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY"])
	_enable(state, "emissaries-imperatus")
	check(Rules.heralds_of_the_throne_applies(state, 1), "Heralds of the Throne applies to Custodes units")
	check(Rules.fights_first(state, 1), "Heralds of the Throne grants Fights First")

	# Aquilan Shield: Gilded Guardians.
	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY"])
	_enable(state, "aquilan-shield")
	check(Rules.gilded_guardians_applies(state, 1), "Gilded Guardians applies to Custodes units")
	check(Rules.defender_wound_modifier(state, 1, 8, 5, false) == -1, "Gilded Guardians subtracts 1 from high-Strength ranged Wounds")

	# Grav-Assault Force: Flare Shields.
	state = _state()
	_add(state, 1, 1, 1, "caladius-grav-tank", Vector2.ZERO, ["ADEPTUS CUSTODES", "GRAV-ASSAULT", "VEHICLE"], "", 14)
	_enable(state, "grav-assault-force")
	check(Rules.flare_shields_applies(state, 1), "Flare Shields applies to Grav-Assault units")
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 4, "Flare Shields grants a 4+ invulnerable save against ranged attacks")

	# Dread Host: Instruments of the Emperor's Wrath.
	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY"])
	_enable(state, "dread-host")
	check(Rules.instruments_of_wrath_applies(state, 1), "Instruments of the Emperor's Wrath applies to Custodes units")

	# Enhancement effects and target restrictions.
	state = _state()
	_add(state, 1, 1, 1, "contemptor-achillus-dreadnought", Vector2.ZERO, ["ADEPTUS CUSTODES", "DREADNOUGHT", "VEHICLE"], "augury-uplink", 10)
	_enable(state, "might-of-the-moritoi")
	check(_has_fnp(Rules.feels_no_pain_for_unit(state, state.units[1]), 5), "Augury Uplink grants Feel No Pain 5+")
	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY"], "from-the-hall-of-armouries")
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "emperors-chosen")
	var hall := {"name": "test blade", "attacks": 2, "strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, hall)
	check(bool(hall["keywords"].get("devastating-wounds", false)), "From the Hall of Armouries grants Devastating Wounds")
	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY"], "auric-eagle")
	_enable(state, "solar-watch")
	check(Rules.charge_modifier(state, 1) == 1, "Auric Eagle adds 1 to Charge rolls")
	check(Rules.enhancement_allowed_for_unit("augury-uplink", "40kdc:11e:adeptus-custodes:contemptor-achillus-dreadnought", ["ADEPTUS CUSTODES", "DREADNOUGHT", "VEHICLE"]), "Augury Uplink is legal on a Dreadnought")
	check(not Rules.enhancement_allowed_for_unit("augury-uplink", "40kdc:11e:adeptus-custodes:custodian-guard-sodality", ["ADEPTUS CUSTODES", "INFANTRY"]), "Augury Uplink is not legal on Custodian Guard")
	check(Rules.enhancement_allowed_for_unit("flawless-bladework", "40kdc:11e:adeptus-custodes:shield-captain", ["ADEPTUS CUSTODES", "CHARACTER", "INFANTRY"]), "Flawless Bladework is legal on a Shield-Captain")

	print("Adeptus Custodes secondary detachment checks completed: %d failures" % failures)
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
