extends SceneTree
## Focused checks for the Drukhari datasheet unit-ability layer (Track A).
const Abilities = preload("res://scripts/edition_11/drukhari_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/drukhari_rules.gd")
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
		"units": {}, "squads": {}, "turn": 1, "phase": "command", "battle_round": 1,
		"active": 1, "cp": {1: 1}, "mission": {"objectives": [{"position": Vector2.ZERO, "radius": 3.0}]},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 2) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:drukhari:" + slug, "squad": squad, "owner": owner,
		"wounds": wounds, "max_wounds": wounds, "position": position, "radius": 1.0,
		"keywords": keywords,
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug, "leadership": 7}

func run() -> void:
	for capability: String in Abilities.DATASHEET_CAPABILITIES:
		check(Capabilities.known(capability) and Capabilities.supported(capability), "Registry supports %s" % capability)
		check(Abilities.owner_of(capability) in ["datasheet", "faction-rules"], "Ownership declared for %s" % capability)
	check(Abilities.DATASHEET_CAPABILITIES.size() == 65, "All 65 admitted Drukhari datasheet abilities are listed")

	var state := _state()
	_add(state, 1, 1, 1, "haemonculus", Vector2.ZERO, ["DRUKHARI", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "skysplinter-assault"})
	check(Abilities.enabled(state), "Datasheet layer enables with Drukhari rules")
	check(Capabilities.enabled(state, "pain-adept"), "Enabling Drukhari admits the datasheet ability")
	var adept := Abilities.resolve_pain_adept(state, 1, func() -> int: return 4)
	check(bool(adept.get("ok", false)) and int(adept.get("gained", 0)) == 1, "Pain Adept gains a Pain token on a 4+")
	check(int(state.drukhari.pain_tokens.get(1, 0)) == 1, "Pain Adept records the extra Pain token")
	check(Abilities.fear_incarnate_leadership_penalty(state, 2) == -1, "Fear Incarnate worsens Leadership within 6\"")

	state = _state()
	_add(state, 1, 1, 1, "wracks", Vector2.ZERO, ["DRUKHARI", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "devastator-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	Rules.enable(state, {1: "skysplinter-assault"})
	var craft := Abilities.resolve_torturers_craft(state, 1, 2, func() -> int: return 2)
	check(bool(craft.get("ok", false)) and bool(state.squads[2].get("battle_shocked", false)), "Torturer's Craft forces a Battle-shock test")
	check(Abilities.resolve_torturers_craft(state, 1, 3, func() -> int: return 1).has("error"), "Torturer's Craft excludes VEHICLES")
	state.phase = "fight"
	var mode := Abilities.experimental_enhancements(state, 1, "attacks-4-hazardous")
	check(bool(mode.get("ok", false)), "Experimental Enhancements accepts the Hazardous profile")
	check(int(Abilities.experimental_attacks(state, 1).get("attacks", 0)) == 4, "Experimental Enhancements sets Attacks 4")

	state = _state()
	_add(state, 1, 1, 1, "kabalite-warriors", Vector2.ZERO, ["DRUKHARI", "INFANTRY"])
	state.units[1]["drukhari_kabalite_icon"] = true
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "skysplinter-assault"})
	check(Abilities.kabalite_icon_oc_bonus(state, 1) == 1, "Kabalite Icon adds +1 OC while not Battle-shocked")
	state.squads[1]["battle_shocked"] = true
	check(Abilities.kabalite_icon_oc_bonus(state, 1) == 0, "Kabalite Icon stops while Battle-shocked")
	check(Abilities.phantasm_grenade_keywords(state, 1).is_empty(), "Phantasm Grenade Launcher is not granted without the wargear")

	state = _state()
	_add(state, 1, 1, 1, "incubi", Vector2.ZERO, ["DRUKHARI", "INFANTRY"])
	state.units[1]["incubi_shrine_tokens"] = 1
	Rules.enable(state, {1: "skysplinter-assault"})
	check(Abilities.incubi_shrine_tokens(state, 1) == 1, "Incubi Shrine token is available")
	check(int(Abilities.use_incubi_shrine_token(state, 1).get("result", 0)) == 6, "Incubi Shrine token changes a roll to 6")
	check(Abilities.incubi_shrine_tokens(state, 1) == 0, "Incubi Shrine token is consumed")

	state = _state()
	_add(state, 1, 1, 1, "mandrakes", Vector2.ZERO, ["DRUKHARI", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "skysplinter-assault"})
	state.phase = "fight"
	check(bool(Abilities.fade_away_to_reserves(state, 1).get("ok", false)), "Fade Away returns Mandrakes to Strategic Reserves")
	check(Abilities.shade_weavers_range(state, 1) == 18.0, "Shade Weavers limits ranged targeting to 18\"")

	state = _state()
	_add(state, 1, 1, 1, "kabalite-warriors", Vector2.ZERO, ["DRUKHARI", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "skysplinter-assault"})
	state.phase = "command"
	var sticky := Abilities.sticky_objective(state, 1, 1, 0)
	check(bool(sticky.get("ok", false)) and Abilities.objective_is_sticky(state, 0, 1), "Cruel Enforcers sticks an objective")

	state = _state()
	_add(state, 1, 1, 1, "hand-of-the-archon", Vector2.ZERO, ["DRUKHARI", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "skysplinter-assault"})
	check(bool(Abilities.select_archons_will(state, 1, 0).get("ok", false)), "Archon's Will records its objective")
	check(Abilities.archons_will_active(state, 1), "Archon's Will is active while not Battle-shocked")
	state.squads[1]["battle_shocked"] = true
	check(not Abilities.archons_will_active(state, 1), "Archon's Will stops while Battle-shocked")

	print("Drukhari datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
