extends SceneTree
## Focused checks for the seven remaining Chaos Daemons secondary detachments.
const Rules = preload("res://scripts/edition_11/chaos_daemons_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")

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
		"phase": "fight",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:chaos-daemons:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": 1,
		"max_wounds": 1,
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
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("Chaos Daemons")
	check(supported.size() == 9, "All 9 Chaos Daemons detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["legion-of-excess", "scintillating-legion", "plague-legion", "shadow-legion", "cavalcade-of-chaos", "lords-of-the-warp", "warptide"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "legion-of-excess") == 4, "Legion of Excess has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "scintillating-legion") == 4, "Scintillating Legion has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "plague-legion") == 4, "Plague Legion has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "shadow-legion") == 4, "Shadow Legion has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "cavalcade-of-chaos") == 2, "Cavalcade has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "lords-of-the-warp") == 1, "Lords of the Warp has 1 Enhancement")
	check(_count(Rules.ENHANCEMENTS, "warptide") == 2, "Warptide has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "legion-of-excess") == 6, "Legion of Excess has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "scintillating-legion") == 6, "Scintillating Legion has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "plague-legion") == 6, "Plague Legion has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "shadow-legion") == 6, "Shadow Legion has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "cavalcade-of-chaos") == 3, "Cavalcade has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "lords-of-the-warp") == 4, "Lords of the Warp has 4 Stratagems")
	check(_count(Rules.STRATAGEMS, "warptide") == 3, "Warptide has 3 Stratagems")

	# Legion of Excess: Beguiling Aura / Seductive Gambit.
	var state := _state("legion-of-excess")
	_add(state, 1, 1, 1, "daemonettes", Vector2.ZERO, ["LEGIONES DAEMONICA", "SLAANESH", "DAEMON", "INFANTRY"])
	check(Rules.charge_after_fallback(state, 1), "Beguiling Aura lets Slaanesh units charge after Falling Back")
	state.squads[1]["charged"] = true
	check(bool(Rules.activate_seductive_gambit(state, 1).get("ok", false)), "Seductive Gambit is declared after a charge")
	check(Rules.hit_reroll(state, 1, 1, 2, true, {}) == "all", "Seductive Gambit re-rolls Hit rolls")
	check(Rules.wound_reroll(state, 1, 1, 2, true) == "ones", "Seductive Gambit re-rolls Wound rolls of 1")

	# Scintillating Legion: Fates in Flux.
	state = _state("scintillating-legion")
	check(Rules.flux_tokens(state, 1) == 3, "Fates in Flux starts with three Flux tokens")
	state.chaos_daemons.flux_tokens[2] = 0
	check(Rules.spend_flux(state, 1), "A Flux token can be spent")
	check(Rules.flux_tokens(state, 1) == 2 and Rules.flux_tokens(state, 2) == 1, "Spending a Flux token transfers it to the opponent")

	# Plague Legion: Melancholic Miasma.
	state = _state("plague-legion")
	_add(state, 1, 1, 1, "plaguebearers", Vector2.ZERO, ["LEGIONES DAEMONICA", "NURGLE", "DAEMON", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.melancholic_miasma_applies(state, 1, 2), "Melancholic Miasma covers enemies within 9\" of Nurgle units")
	check(bool(Rules.select_miasma_target(state, 1, 2).get("ok", false)), "Melancholic Miasma selects a Battle-shock target")

	# Shadow Legion: First Prince of Chaos.
	state = _state("shadow-legion")
	_add(state, 1, 1, 1, "bloodletters", Vector2.ZERO, ["LEGIONES DAEMONICA", "KHORNE", "DAEMON", "INFANTRY"])
	_add(state, 2, 2, 1, "plaguebearers", Vector2.ZERO, ["LEGIONES DAEMONICA", "NURGLE", "DAEMON", "INFANTRY"])
	check(Rules.shadow_legion_ability_applies(state, 1, "murderers-cowl"), "Murderer's Cowl applies to Khorne units")
	check(Rules.defender_wound_modifier(state, 2, 5, 4, false) == -1, "Gloam Rot subtracts 1 from Wound rolls when S > T")
	check(Rules.shadow_legion_ally_limit("incursion") == 500, "Shadow Legion ally cap matches the snapshot")

	# Cavalcade of Chaos: Unholy Avalanche.
	state = _state("cavalcade-of-chaos")
	_add(state, 1, 1, 1, "seekers", Vector2.ZERO, ["LEGIONES DAEMONICA", "SLAANESH", "DAEMON", "MOUNTED"])
	state.squads[1]["fell_back"] = true
	check(Rules.unholy_avalanche_applies(state, 1) and Rules.shoot_after_fallback(state, 1) and Rules.charge_after_fallback(state, 1), "Unholy Avalanche keeps Mounted units eligible to shoot and charge")

	# Lords of the Warp: Loci of Power.
	state = _state("lords-of-the-warp")
	_add(state, 1, 1, 1, "changecaster", Vector2.ZERO, ["LEGIONES DAEMONICA", "CHARACTER", "DAEMON", "INFANTRY"])
	check(Rules.leadership_override(state, 1, 7) == 6 and Rules.oc_bonus(state, 1) == 1, "Loci of Power grants +1 Ld and OC to a non-Monster Character")

	# Warptide: Shudderblink.
	state = _state("warptide")
	_add(state, 1, 1, 1, "bloodletters", Vector2.ZERO, ["LEGIONES DAEMONICA", "BATTLELINE", "DAEMON", "INFANTRY"])
	state.squads[1]["advanced"] = true
	var profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "range_inches": 18.0, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(bool(profile.keywords.get("assault", false)), "Shudderblink grants Assault after an Advance")

	# Enhancement helpers and target restrictions.
	state = _state("warptide")
	_add(state, 1, 1, 1, "bloodletters", Vector2.ZERO, ["LEGIONES DAEMONICA", "BATTLELINE", "DAEMON"], "bane-forged-weapons")
	var bane := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "range_inches": 18.0, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, bane)
	check(int(bane.strength) == 5, "Bane-Forged Weapons adds 1 Strength")
	check(Rules.enhancement_allowed_for_unit("bane-forged-weapons", "40kdc:11e:chaos-daemons:bloodletters", ["LEGIONES DAEMONICA", "BATTLELINE", "DAEMON"]), "Bane-Forged Weapons is legal on Battleline")
	check(Rules.enhancement_allowed_for_unit("apocalyptic-steeds", "40kdc:11e:chaos-daemons:seekers", ["LEGIONES DAEMONICA", "MOUNTED"]), "Apocalyptic Steeds is legal on Mounted")
	check(not Rules.enhancement_allowed_for_unit("apocalyptic-steeds", "40kdc:11e:chaos-daemons:bloodletters", ["LEGIONES DAEMONICA", "INFANTRY"]), "Apocalyptic Steeds is not legal on Infantry")

	print("Chaos Daemons secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
