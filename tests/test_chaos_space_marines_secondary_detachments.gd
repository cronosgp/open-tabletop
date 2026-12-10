extends SceneTree
## Focused checks for the fifteen remaining Chaos Space Marines secondary detachments.
const Rules = preload("res://scripts/edition_11/chaos_space_marines_rules.gd")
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
		"phase": "command",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 1) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:chaos-space-marines:" + slug,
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

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("Chaos Space Marines")
	check(supported.size() == 17, "All 17 Chaos Space Marines detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["pactbound-zealots", "deceptors", "dread-talons", "fellhammer-siege-host", "chaos-cult", "soulforged-warpack", "creations-of-bile", "cabal-of-chaos", "nightmare-hunt", "hurons-marauders", "renegade-warband", "warpstrike-champions", "cult-of-the-arkifane", "devotees-of-destruction", "murdertalon-raiders"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "pactbound-zealots") == 0, "Pactbound Zealots has 0 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "deceptors") == 4, "Deceptors has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "dread-talons") == 4, "Dread Talons has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "fellhammer-siege-host") == 4, "Fellhammer Siege-host has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "chaos-cult") == 4, "Chaos Cult has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "soulforged-warpack") == 4, "Soulforged Warpack has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "creations-of-bile") == 4, "Creations of Bile has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "cabal-of-chaos") == 2, "Cabal of Chaos has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "nightmare-hunt") == 4, "Nightmare Hunt has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "hurons-marauders") == 4, "Huron's Marauders has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "renegade-warband") == 4, "Renegade Warband has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "warpstrike-champions") == 4, "Warpstrike Champions has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "cult-of-the-arkifane") == 4, "Cult of the Arkifane has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "devotees-of-destruction") == 2, "Devotees of Destruction has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "murdertalon-raiders") == 2, "Murdertalon Raiders has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "pactbound-zealots") == 6, "Pactbound Zealots has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "deceptors") == 6, "Deceptors has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "dread-talons") == 6, "Dread Talons has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "fellhammer-siege-host") == 6, "Fellhammer Siege-host has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "chaos-cult") == 6, "Chaos Cult has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "soulforged-warpack") == 6, "Soulforged Warpack has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "creations-of-bile") == 6, "Creations of Bile has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "cabal-of-chaos") == 3, "Cabal of Chaos has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "nightmare-hunt") == 6, "Nightmare Hunt has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "hurons-marauders") == 6, "Huron's Marauders has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "renegade-warband") == 6, "Renegade Warband has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "warpstrike-champions") == 6, "Warpstrike Champions has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "cult-of-the-arkifane") == 6, "Cult of the Arkifane has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "devotees-of-destruction") == 3, "Devotees of Destruction has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "murdertalon-raiders") == 3, "Murdertalon Raiders has 3 Stratagems")

	# Pactbound Zealots: Marks of Chaos.
	var state := _state("pactbound-zealots")
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "LEGIONARIES", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.select_mark(state, 1, "chaos-undivided").get("ok", false)), "Pactbound Zealots selects a Mark of Chaos")
	check(Rules.mark_active(state, 1, "chaos-undivided"), "Mark of Chaos is recorded")
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "ones", "Chaos Undivided re-rolls Hit 1s")

	# Deceptors: Masters of Misdirection.
	state = _state("deceptors")
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "LEGIONARIES", "INFANTRY"])
	_add(state, 2, 2, 1, "cultist-mob", Vector2(3, 0), ["HERETIC ASTARTES", "CULTIST MOB", "DAMNED", "INFANTRY"])
	check(Rules.deceptors_infiltrators_applies(state, 1), "Deceptors grants Infiltrators to Legionaries")
	check(Rules.deceptors_infiltrators_applies(state, 2), "Deceptors grants Infiltrators to Cultist Mobs")

	# Dread Talons: Terror Descends (Aura).
	state = _state("dread-talons")
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "LEGIONARIES", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[2]["starting_strength"] = 2
	check(Rules.dread_talons_battle_shock_penalty() == -1, "Terror Descends worsens Battle-shock by 1")
	check(Rules.dread_talons_battle_shock_applies(state, 2), "Terror Descends applies below Starting Strength")

	# Fellhammer Siege-host: Iron Fortitude.
	state = _state("fellhammer-siege-host")
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "LEGIONARIES", "INFANTRY"])
	check(Rules.fellhammer_wound_modifier(state, 1, 6, 4, false) == -1, "Iron Fortitude subtracts 1 from high-Strength Wound rolls")
	check(Rules.defender_wound_modifier(state, 1, 3, 4, false) == 0, "Iron Fortitude does not apply when Strength is not greater")

	# Chaos Cult: Desperate Devotion.
	state = _state("chaos-cult")
	_add(state, 1, 1, 1, "cultist-mob", Vector2.ZERO, ["HERETIC ASTARTES", "CULTIST MOB", "DAMNED", "INFANTRY"])
	var pact := Rules.desperate_pact(state, 1)
	check(bool(pact.get("ok", false)), "Damned units can make a Desperate Pact")
	check(Rules.desperate_pact_active(state, 1), "Desperate Pact state is recorded")
	check(is_equal_approx(Rules.move_bonus(state, 1), 2.0), "Desperate Pact adds 2\" Move")
	check(Rules.charge_modifier(state, 1) == 2, "Desperate Pact adds 2 to Charge rolls")

	# Soulforged Warpack: Debt to the Soul Forge.
	state = _state("soulforged-warpack")
	_add(state, 1, 1, 1, "chaos-space-marines-forgefiend", Vector2.ZERO, ["HERETIC ASTARTES", "VEHICLE", "DAEMON"], "", 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.invoke_contract(state, 1).get("ok", false)), "Daemon Vehicles can invoke a Soul Forge contract")
	check(Rules.contract_active(state, 1), "Soul Forge contract state is recorded")
	check(Rules.attacker_wound_modifier(state, 1, 1, 2, false) >= 1, "Soul Forge contract adds 1 to Wound rolls")

	# Creations of Bile: Experimental Augmentations.
	state = _state("creations-of-bile")
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "LEGIONARIES", "INFANTRY"])
	check(bool(Rules.select_augmentations(state, 1, ["hyperadrenal-infusion"]).get("ok", false)), "Creations of Bile selects an augmentation")
	check(Rules.augmentation_active(state, 1, "hyperadrenal-infusion"), "Augmentation state is recorded")
	check(is_equal_approx(Rules.move_bonus(state, 1), 2.0), "Hyperadrenal Infusion adds 2\" Move")

	# Cabal of Chaos: Empyric Wellspring.
	state = _state("cabal-of-chaos")
	check(Rules.gain_cabal_token(state, 1, 2) == 2, "Cabal of Chaos gains Empyric tokens")
	check(Rules.spend_cabal_token(state, 1), "Empyric tokens can be spent")
	check(Rules.cabal_tokens(state, 1) == 1, "Empyric token count updates")

	# Nightmare Hunt: Terror Made Manifest.
	state = _state("nightmare-hunt")
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "LEGIONARIES", "INFANTRY"])
	check(Rules.terror_made_manifest_applies(state, 1), "Terror Made Manifest applies to Heretic Astartes units")

	# Huron's Marauders: Tyrannical Motivation.
	state = _state("hurons-marauders")
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "LEGIONARIES", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.select_vendetta_target(state, 1, 2).get("ok", false)), "Huron's Marauders selects a Vendetta target")
	check(Rules.vendetta_target(state, 1) == 2, "Vendetta target is recorded")

	# Renegade Warband: Twisted Doctrine.
	state = _state("renegade-warband")
	check(bool(Rules.select_doctrine(state, 1, "slaanesh").get("ok", false)), "Renegade Warband selects a doctrine")
	check(Rules.twisted_doctrine_applies(state, 1), "Twisted Doctrine state is recorded")

	# Warpstrike Champions: Warp Portals.
	state = _state("warpstrike-champions")
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "LEGIONARIES", "INFANTRY"])
	Rules.place_warp_portal(state, 1, Vector2.ZERO)
	check(Rules.warp_portal_ingress_applies(state, 1, Vector2(3, 0)), "Warp Portals enable ingress within 6\"")

	# Cult of the Arkifane: Soul Forge Boons.
	state = _state("cult-of-the-arkifane")
	_add(state, 1, 1, 1, "warpsmith", Vector2.ZERO, ["HERETIC ASTARTES", "WARPSMITH", "INFANTRY"], "cybinfernal-font")
	check(Rules.soul_forge_boon_applies(state, 1), "Cybinfernal Font grants the Soul Forge keyword")

	# Devotees of Destruction: Rain of Ruin.
	state = _state("devotees-of-destruction")
	_add(state, 1, 1, 1, "warpsmith", Vector2.ZERO, ["HERETIC ASTARTES", "WARPSMITH", "INFANTRY"])
	check(Rules.rain_of_ruin_applies(state, 1), "Rain of Ruin applies to Warpsmith units")

	# Murdertalon Raiders: Prey on the Weak.
	state = _state("murdertalon-raiders")
	_add(state, 1, 1, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[1]["starting_strength"] = 4
	check(Rules.prey_on_the_weak_applies(state, 1), "Prey on the Weak applies to below-half-strength enemies")

	# Enhancement effects.
	state = _state("creations-of-bile")
	_add(state, 1, 1, 1, "chaos-lord", Vector2.ZERO, ["HERETIC ASTARTES", "CHAOS LORD", "CHARACTER", "INFANTRY"], "living-carapace", 6)
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 5, "Living Carapace grants a 5+ invulnerable save")
	check(_has_fnp(Rules.feels_no_pain_for_unit(state, state.units[1]), 5), "Living Carapace grants Feel No Pain 5+")
	state = _state("murdertalon-raiders")
	_add(state, 1, 1, 1, "chaos-lord-with-jump-pack", Vector2.ZERO, ["HERETIC ASTARTES", "CHAOS LORD", "CHARACTER", "JUMP PACK", "INFANTRY"], "shadowcowl-talisman", 6)
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 5, "Shadowcowl Talisman grants a 5+ invulnerable save")
	state = _state("fellhammer-siege-host")
	_add(state, 1, 1, 1, "legionaries", Vector2.ZERO, ["HERETIC ASTARTES", "LEGIONARIES", "INFANTRY"], "iron-artifice")
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var profile := {"range_inches": 24.0, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile["keywords"].get("anti-vehicle", 0)) == 4, "Iron Artifice grants ANTI-VEHICLE 4+")

	print("Chaos Space Marines secondary detachment checks completed: %d failures" % failures)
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
