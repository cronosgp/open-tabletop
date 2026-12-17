extends SceneTree
## Focused checks for the nine remaining Astra Militarum secondary detachments.
const Rules = preload("res://scripts/edition_11/astra_militarum_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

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
		"definition_id": "40kdc:11e:astra-militarum:" + slug,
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
	var supported := DetachmentCatalog.supported_for_faction("Astra Militarum")
	check(supported.size() == 11, "All 11 Astra Militarum detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["bridgehead-strike", "siege-regiment", "hammer-of-the-emperor", "recon-element", "grizzled-company", "steel-hammer", "armoured-infantry", "abhuman-auxiliaries", "designation-force"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "bridgehead-strike") == 2, "Bridgehead Strike has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "siege-regiment") == 4, "Siege Regiment has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "hammer-of-the-emperor") == 4, "Hammer of the Emperor has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "recon-element") == 4, "Recon Element has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "grizzled-company") == 4, "Grizzled Company has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "steel-hammer") == 4, "Steel Hammer has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "armoured-infantry") == 4, "Armoured Infantry has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "abhuman-auxiliaries") == 2, "Abhuman Auxiliaries has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "designation-force") == 2, "Designation Force has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "bridgehead-strike") == 3, "Bridgehead Strike has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "siege-regiment") == 6, "Siege Regiment has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "hammer-of-the-emperor") == 6, "Hammer of the Emperor has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "recon-element") == 6, "Recon Element has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "grizzled-company") == 6, "Grizzled Company has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "steel-hammer") == 6, "Steel Hammer has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "armoured-infantry") == 6, "Armoured Infantry has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "abhuman-auxiliaries") == 3, "Abhuman Auxiliaries has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "designation-force") == 3, "Designation Force has 3 Stratagems")

	# Bridgehead Strike: Fire Zone Purge.
	var state := _state("bridgehead-strike")
	_add(state, 1, 1, 1, "tempestus-scions", Vector2.ZERO, ["ASTRA MILITARUM", "MILITARUM TEMPESTUS", "INFANTRY", "REGIMENT"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[1]["set_up_this_turn"] = true
	check(Rules.fire_zone_purge_applies(state, 1), "Fire Zone Purge applies to a Tempestus unit set up this turn")
	check(Rules.hit_bonus(state, 1, 1, 2, false) == 0, "Fire Zone Purge legacy Hit branch is guarded after promotion")
	var purge_ctx := {}
	var purge_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, purge_ctx, {"keywords": {}})
	check(int(purge_ctx.get("hit_modifier", 0)) == 1 and purge_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "bridgehead-hit"), "Fire Zone Purge authoritative descriptor adds 1 to ranged Hit rolls once")
	check(Rules.tempestus_battleline_applies(state, 1), "Tempestus Scions gain BATTLELINE")
	check(Rules.oc_bonus(state, 1) >= 1, "Fire Zone Purge adds 1 OC")

	# Siege Regiment: Artillery Support.
	state = _state("siege-regiment")
	_add(state, 1, 1, 1, "cadian-shock-troops", Vector2.ZERO, ["ASTRA MILITARUM", "REGIMENT", "INFANTRY", "PLATOON"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.select_artillery_support(state, 1, "creeping-barrage").get("ok", false)), "Siege Regiment selects an Artillery Support")
	state.squads[2]["shaken"] = true
	check(Rules.shaken_applies(state, 2), "Creeping Barrage marks an enemy shaken")
	check(is_equal_approx(Rules.move_penalty(state, 2), -2.0), "Shaken subtracts 2\" Move")
	check(Rules.charge_modifier(state, 2) == -2, "Shaken subtracts 2 from Charge rolls")
	state.squads[2]["scattered"] = true
	check(Rules.ignores_cover(state, 1, 2, false), "Scattered units cannot have the Benefit of Cover")
	Rules.select_artillery_support(state, 1, "smoke-shells")
	check(Rules.unit_has_stealth(state, 1), "Smoke Shells grants Stealth")

	# Hammer of the Emperor: Iron Tread.
	state = _state("hammer-of-the-emperor")
	_add(state, 1, 1, 1, "leman-russ-battle-tank", Vector2.ZERO, ["ASTRA MILITARUM", "SQUADRON", "VEHICLE"], "", 12)
	check(Rules.iron_tread_applies(state, 1), "Iron Tread applies to Squadron units")
	check(is_equal_approx(Rules.iron_tread_advance_distance(), 6.0), "Iron Tread advances 6\"")
	check(Rules.advance_override(state, 1) == 6, "Iron Tread authoritative descriptor fixes Advance at +6\" without a roll")

	# Recon Element: Masters of Camouflage.
	state = _state("recon-element")
	_add(state, 1, 1, 1, "cadian-shock-troops", Vector2.ZERO, ["ASTRA MILITARUM", "REGIMENT", "INFANTRY"])
	check(Rules.masters_of_camouflage_applies(state, 1), "Masters of Camouflage applies to Astra Militarum units")
	check(Rules.unit_has_stealth(state, 1), "Masters of Camouflage grants Stealth")

	# Grizzled Company: Ruthless Discipline.
	state = _state("grizzled-company")
	_add(state, 1, 1, 1, "cadian-command-squad", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY", "CHARACTER", "OFFICER"])
	_add(state, 2, 2, 1, "cadian-shock-troops", Vector2(5, 0), ["ASTRA MILITARUM", "REGIMENT", "INFANTRY", "PLATOON"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.issue_order(state, 1, 1, 2, "take-aim").get("ok", false)), "An Officer can issue an Order")
	check(Rules.ruthless_discipline_applies(state, 2), "Ruthless Discipline applies to ordered units")
	check(Rules.hit_reroll(state, 2, 2, 3, false) == "ones", "Ruthless Discipline re-rolls Hit 1s")
	check(Rules.ruthless_discipline_orders_bonus(state, 1) == 1, "Ruthless Discipline adds 1 Order")

	# Steel Hammer: Ceaseless Cannonade.
	state = _state("steel-hammer")
	_add(state, 1, 1, 1, "baneblade", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE", "TITANIC"], "", 26)
	check(Rules.ceaseless_cannonade_applies(state, 1), "Ceaseless Cannonade applies to Titanic units")
	check(Rules.titanic_character_eligible(state, 1), "Titanic units can gain the CHARACTER keyword")

	# Armoured Infantry: Squadron Command.
	state = _state("armoured-infantry")
	_add(state, 1, 1, 1, "leman-russ-battle-tank", Vector2.ZERO, ["ASTRA MILITARUM", "SQUADRON", "VEHICLE"], "", 12)
	_add(state, 2, 2, 1, "baneblade", Vector2(5, 0), ["ASTRA MILITARUM", "VEHICLE", "TITANIC"], "", 26)
	check(Rules.armoured_skirmisher_applies(state, 1), "Leman Russ units gain ARMOURED SKIRMISHER")
	check(not Rules.armoured_skirmisher_applies(state, 2), "Titanic units are not Armoured Skirmishers")
	check(Rules.on_my_signal_applies(state, 1), "On My Signal applies to Armoured Skirmishers")

	# Abhuman Auxiliaries: Absolutist Principles.
	state = _state("abhuman-auxiliaries")
	_add(state, 1, 1, 1, "bullgryn-squad", Vector2.ZERO, ["ASTRA MILITARUM", "BULLGRYN SQUAD", "OGRYN", "INFANTRY"])
	_add(state, 2, 2, 1, "ratlings", Vector2(5, 0), ["ASTRA MILITARUM", "RATLINGS", "INFANTRY"])
	check(Rules.abhuman_applies(state, 1), "Bullgryn Squads gain ABHUMAN")
	check(Rules.commissar_can_order_abhuman(state, 1), "Commissars can Order ABHUMAN units")

	# Designation Force: Designated Targets.
	state = _state("designation-force")
	_add(state, 1, 1, 1, "scout-sentinels", Vector2.ZERO, ["ASTRA MILITARUM", "SCOUT SENTINELS", "SQUADRON", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.signal_flares_applies(state, 1), "Scout Sentinels gain Signal Flares")
	var designated := Rules.designate_target(state, 1, 2)
	check(bool(designated.get("ok", false)) and int(designated.get("detection_range_bonus", 0)) == 3, "Signal Flares designates an enemy for +3\" detection")
	check(Rules.is_designated(state, 2), "Designated state is recorded")

	# Enhancement helpers and target restrictions.
	state = _state("hammer-of-the-emperor")
	_add(state, 1, 1, 1, "leman-russ-commander", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE", "CHARACTER", "OFFICER", "SQUADRON"], "regimental-banner", 12)
	check(Rules.oc_bonus(state, 1) >= 3, "Regimental Banner adds 3 OC")
	_add(state, 2, 2, 1, "leman-russ-commander", Vector2(5, 0), ["ASTRA MILITARUM", "VEHICLE", "CHARACTER", "OFFICER", "SQUADRON"], "indomitable-steed", 12)
	check(_has_fnp(Rules.feels_no_pain_for_unit(state, state.units[2]), 6), "Indomitable Steed grants Feel No Pain 6+")
	state = _state("abhuman-auxiliaries")
	_add(state, 1, 1, 1, "commissar", Vector2.ZERO, ["ASTRA MILITARUM", "CHARACTER", "OFFICER", "COMMISSAR"], "exemplar-of-duty")
	check(_has_fnp(Rules.feels_no_pain_for_unit(state, state.units[1]), 4), "Exemplar of Duty grants Feel No Pain 4+")
	check(Rules.enhancement_allowed_for_unit("bombast-class-vox-array", "40kdc:11e:astra-militarum:militarum-tempestus-command-squad", ["ASTRA MILITARUM", "MILITARUM TEMPESTUS", "OFFICER", "CHARACTER"]), "Bombast-class Vox-array is legal on a Tempestus Officer")
	check(not Rules.enhancement_allowed_for_unit("bombast-class-vox-array", "40kdc:11e:astra-militarum:cadian-shock-troops", ["ASTRA MILITARUM", "INFANTRY", "OFFICER"]), "Bombast-class Vox-array is not legal on a non-Tempestus Officer")
	check(Rules.enhancement_allowed_for_unit("sharp-eyes", "40kdc:11e:astra-militarum:ratlings", ["ASTRA MILITARUM", "RATLINGS", "INFANTRY"]), "Sharp Eyes is legal on Ratlings")
	check(Rules.enhancement_allowed_for_unit("long-range-scout", "40kdc:11e:astra-militarum:scout-sentinels", ["ASTRA MILITARUM", "SCOUT SENTINELS", "SQUADRON"]), "Long-Range Scout is legal on Scout Sentinels")
	check(Rules.enhancement_allowed_for_unit("omnissian-unguents", "40kdc:11e:astra-militarum:astra-militarum-tech-priest-enginseer", ["ASTRA MILITARUM", "TECH-PRIEST ENGINSEER", "CHARACTER"]), "Omnissian Unguents is legal on a Tech-Priest Enginseer")

	print("Astra Militarum secondary detachment checks completed: %d failures" % failures)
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
