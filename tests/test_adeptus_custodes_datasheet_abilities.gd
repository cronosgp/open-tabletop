extends SceneTree
## Focused checks for the Adeptus Custodes datasheet unit-ability layer (Track A).
const Abilities = preload("res://scripts/edition_11/adeptus_custodes_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state() -> Dictionary:
	return {
		"units": {}, "squads": {}, "turn": 1, "phase": "shooting", "battle_round": 1,
		"active": 1, "cp": {1: 1}, "mission": {"objectives": [{"position": Vector2.ZERO, "radius": 3.0}]},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 2) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:adeptus-custodes:" + slug, "squad": squad, "owner": owner,
		"wounds": wounds, "max_wounds": wounds, "position": position, "radius": 1.0,
		"keywords": keywords,
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug, "leadership": 6}

func run() -> void:
	for capability: String in Abilities.DATASHEET_CAPABILITIES:
		check(Capabilities.known(capability) and Capabilities.supported(capability), "Registry supports %s" % capability)
		check(Abilities.owner_of(capability) in ["datasheet", "faction-rules"], "Ownership declared for %s" % capability)
	check(Abilities.DATASHEET_CAPABILITIES.size() == 34, "All 34 admitted Adeptus Custodes datasheet abilities are listed")

	var state := _state()
	_add(state, 1, 1, 1, "shield-captain", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(Abilities.enabled(state), "Datasheet layer enables with Adeptus Custodes rules")
	check(Capabilities.enabled(state, "vengeful-surge"), "Enabling Adeptus Custodes admits the datasheet ability")
	check(Abilities.vengeful_surge_distance(state, 1, false, func() -> int: return 4) == 0, "Vengeful Surge requires a lost wound")
	check(Abilities.vengeful_surge_distance(state, 1, true, func() -> int: return 4) == 6, "Vengeful Surge moves D6+2")
	check(Abilities.vengeful_surge_distance(state, 1, true, func() -> int: return 4) == 0, "Vengeful Surge is once per battle")

	state = _state()
	_add(state, 1, 1, 1, "shield-captain-on-dawneagle-jetbike", Vector2.ZERO, ["ADEPTUS CUSTODES", "MOUNTED", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	state.phase = "fight"
	var advance := Abilities.sweeping_advance(state, 1, false)
	check(advance.has("error"), "Sweeping Advance requires eligibility to fight")
	var sweep := Abilities.sweeping_advance(state, 1, true)
	check(bool(sweep.get("ok", false)) and str(sweep.get("mode", "")) == "normal", "Sweeping Advance makes a Normal move while unengaged")

	state = _state()
	_add(state, 1, 1, 1, "coronus-grav-carrier", Vector2.ZERO, ["ADEPTUS CUSTODES", "VEHICLE", "TRANSPORT"], 6)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(Abilities.repulsor_suspensor_distance(state, 1, false, func() -> int: return 4) == 0, "Repulsor Suspensor Technology requires a lost wound")
	check(Abilities.repulsor_suspensor_distance(state, 1, true, func() -> int: return 4) == 4, "Repulsor Suspensor Technology moves D6\"")

	state = _state()
	_add(state, 1, 1, 1, "venatari-with-verutum-lances", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(Abilities.stratagem_cp_discount(state, 1, 1, "rapid-ingress") == 1, "Swift Ruin discounts Rapid Ingress")
	check(FactionRegistry.hook_stratagem_cp_discount(state, 1, 1, "rapid-ingress") == 1, "Swift Ruin dispatches through the registry hook")
	Abilities.consume_stratagem_cp_discount(state, 1, 1, "rapid-ingress")
	check(Abilities.stratagem_cp_discount(state, 1, 1, "rapid-ingress") == 0, "Swift Ruin is once per phase per army")

	state = _state()
	_add(state, 1, 1, 1, "custodian-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY", "BATTLELINE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "devastator-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(Abilities.impenetrable_defence_applies(state, 1, 2), "Impenetrable Defence applies near an objective")
	check(not Abilities.impenetrable_defence_applies(state, 1, 3), "Impenetrable Defence excludes MONSTERS and VEHICLES")

	state = _state()
	_add(state, 1, 1, 1, "sentinel-guard-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY", "BATTLELINE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(1, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(Abilities.stand_vigil_applies(state, 1, 2), "Stand Vigil applies near an objective")

	state = _state()
	_add(state, 1, 1, 1, "gyrfalcon-jetbike-sodality", Vector2.ZERO, ["ADEPTUS CUSTODES", "MOUNTED"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[1]["charged"] = true
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(Abilities.death_blow_applies(state, 1), "Death Blow applies after a Charge move")
	state.squads[1]["charged"] = false
	check(not Abilities.death_blow_applies(state, 1), "Death Blow requires a Charge move")

	state = _state()
	_add(state, 1, 1, 1, "venatari-with-kinetic-destroyers", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(not Abilities.strike_from_the_skies_applies(state, 1), "Strike from the Skies requires an ingress move")
	state.adeptus_custodes["ingress"] = {1: {"turn": 1}}
	state.turn = 1
	check(Abilities.strike_from_the_skies_applies(state, 1), "Strike from the Skies applies after an ingress move")

	state = _state()
	_add(state, 1, 1, 1, "coronus-grav-carrier", Vector2.ZERO, ["ADEPTUS CUSTODES", "VEHICLE", "TRANSPORT"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(Abilities.assault_vehicle_applies(state, 1), "Assault Vehicle applies to the Coronus Grav-carrier")

	state = _state()
	_add(state, 1, 1, 1, "trajann-valoris", Vector2.ZERO, ["ADEPTUS CUSTODES", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 1, "custodian-guard-sodality", Vector2(3, 0), ["ADEPTUS CUSTODES", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(Abilities.captain_general_applies(state, 2), "Captain-General reaches friendly Custodes units within 6\"")
	check(Abilities.praesidium_shield_applies(state, 2) == false, "Praesidium Shield requires its bearer squad")

	state = _state()
	_add(state, 1, 1, 1, "knight-centura", Vector2.ZERO, ["ANATHEMA PSYKANA", "ADEPTUS CUSTODES", "INFANTRY"])
	Rules.enable(state, {1: "lions-of-the-emperor"})
	check(Abilities.seekers_instincts_move_bonus(state, 1) == 2, "Seeker's Instincts adds 2\" Move")
	check(Abilities.seekers_instincts_rerolls(state, 1), "Seeker's Instincts re-rolls Advance and Charge")

	print("Adeptus Custodes datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
