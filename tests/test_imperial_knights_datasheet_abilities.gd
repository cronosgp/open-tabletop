extends SceneTree
## Focused checks for the Imperial Knights datasheet unit-ability layer (Track A).
const Abilities = preload("res://scripts/edition_11/imperial_knights_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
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
		"units": {},
		"squads": {},
		"objectives": {},
		"turn": 1,
		"phase": "fight",
		"battle_round": 1,
		"active": 1,
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 10) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:imperial-knights:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"radius": 1.0,
		"keywords": keywords,
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug, "leadership": 6}

func run() -> void:
	for capability: String in Abilities.DATASHEET_CAPABILITIES:
		check(Capabilities.known(capability), "Registry recognises %s" % capability)
		check(Capabilities.supported(capability), "Registry supports %s" % capability)
		check(Abilities.OWNERSHIP.has(capability), "Ownership is declared for %s" % capability)
	check(Abilities.DATASHEET_CAPABILITIES.size() == 21, "All 21 admitted Imperial Knights datasheet abilities are listed")

	var state := _state()
	_add(state, 1, 1, 1, "knight-gallant", Vector2.ZERO, ["IMPERIAL KNIGHTS", "VEHICLE", "TITANIC", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	FactionRegistry.enable_faction_rules(state, {"imperial_knights_detachment": "valourstrike-lance"})
	check(Abilities.enabled(state), "Datasheet layer enables through FactionRegistry")
	check(Abilities.martial_pride_consolidate_bonus(state, 1) == 3.0, "Martial Pride adds 3\" to a Knight Gallant Consolidate")
	check(Abilities.martial_pride_available(state, 1, true), "Martial Pride requires the unit to be able to end engaged")
	check(not Abilities.martial_pride_available(state, 1, false), "Martial Pride is unavailable when it cannot end engaged")
	check(Abilities.martial_pride_consolidate_bonus(state, 2) == 0.0, "Martial Pride never buffs a non-Knight-Gallant squad")
	Abilities.mark_martial_pride_used(state, 1)
	check(Abilities.martial_pride_used(state, 1), "Martial Pride records its turn of use")
	Abilities.start_battle_round(state)
	check(not Abilities.martial_pride_used(state, 1), "Martial Pride bookkeeping clears each battle round")
	check(Capabilities.enabled(state, "martial-pride"), "Enabling Imperial Knights admits the datasheet ability")
	check(Capabilities.enabled(state, "paladins-duty"), "Bondsman duties are admitted as datasheet capabilities")

	state = _state()
	_add(state, 1, 1, 1, "knight-paladin", Vector2.ZERO, ["IMPERIAL KNIGHTS", "VEHICLE", "TITANIC"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	_add(state, 3, 3, 2, "assault-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	_add(state, 4, 4, 1, "armiger-helverin", Vector2(2, 0), ["IMPERIAL KNIGHTS", "ARMIGER", "VEHICLE"])
	Rules.enable(state, {1: "valourstrike-lance"})
	var bondsman := Rules.select_bondsman(state, 1, 4)
	check(str(bondsman.get("error", "x")).is_empty(), "A Bondsman duty can be selected for a nearby Armiger")
	check(Abilities.paladins_duty_active(state, 4), "Paladin's Duty is visible through the datasheet layer")
	check(not Abilities.errants_duty_active(state, 4), "Only the selected Bondsman duty is active")
	check(Abilities.seasoned_noble_applies(state, 1, 2), "Seasoned Noble applies against the closest eligible target")
	check(not Abilities.seasoned_noble_applies(state, 1, 3), "Seasoned Noble ignores a non-closest target")

	state = _state()
	_add(state, 1, 1, 1, "knight-castellan", Vector2.ZERO, ["IMPERIAL KNIGHTS", "VEHICLE", "TITANIC"])
	_add(state, 2, 2, 1, "armiger-helverin", Vector2(4, 0), ["IMPERIAL KNIGHTS", "ARMIGER", "VEHICLE"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	Rules.enable(state, {1: "valourstrike-lance"})
	check(Abilities.ion_aegis_grants_cover(state, 2), "Ion Aegis grants Benefit of Cover to a nearby Armiger")
	check(not Abilities.ion_aegis_grants_cover(state, 1), "Ion Aegis does not cover the Dominus Knight itself")
	check(Abilities.titan_hunter_applies(state, 1, 3) == false, "Titan Hunter rejects non-MONSTER/VEHICLE targets")

	state = _state()
	_add(state, 1, 1, 1, "knight-warden", Vector2.ZERO, ["IMPERIAL KNIGHTS", "VEHICLE", "TITANIC"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	_add(state, 3, 3, 2, "devastator-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "VEHICLE"], 2)
	Rules.enable(state, {1: "valourstrike-lance"})
	check(Abilities.thin_their_ranks_applies(state, 1, 2), "Thin Their Ranks applies against non-MONSTER/VEHICLE targets")
	check(not Abilities.thin_their_ranks_applies(state, 1, 3), "Thin Their Ranks excludes MONSTERS and VEHICLES")

	print("Imperial Knights datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
