extends SceneTree
## Focused checks for the 6 new Imperial Knights standard detachments (Track B).
const Rules = preload("res://scripts/edition_11/imperial_knights_secondary_detachments.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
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
		"units": {}, "squads": {}, "turn": 1, "phase": "command", "battle_round": 1,
		"active": 1, "cp": {1: 3, 2: 3}, "mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 26) -> void:
	state.units[id] = {
		"id": id, "definition_id": "40kdc:11e:imperial-knights:" + slug, "owner": owner, "squad": squad,
		"wounds": wounds, "max_wounds": wounds, "position": position,
		"base": {"radius_inches": 1.0}, "base_radius_inches": 1.0, "radius": 1.0,
		"keywords": keywords, "movement": 10, "enhancement_id": enhancement,
		"objective_control": 5,
		"melee_weapons": [{"id": "test-blade"}], "ranged_weapons": [{"id": "test-cannon"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func _profile() -> Dictionary:
	return {"name": "test-cannon", "range_inches": 36.0, "attacks": 2, "strength": 10, "ap": -1, "damage": 2, "keywords": {}}

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total

func run() -> void:
	# 1. Catalog coverage: all 8 standard Imperial Knights detachments.
	var supported := DetachmentCatalog.supported_for_faction("Imperial Knights")
	check(supported.size() == 8, "All 8 Imperial Knights standard detachments are supported (got %d)" % supported.size())
	var expected_ids := [
		"valourstrike-lance", "spearhead-at-arms", "questor-forgepact",
		"gate-warden-lance", "questoris-companions", "freeblade-company",
		"dominus-foebreakers", "throne-bonded-outriders",
	]
	for detachment_id: String in expected_ids:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)

	# 2. Exact Enhancement and Stratagem counts.
	var enhancement_counts := {
		"valourstrike-lance": 4, "spearhead-at-arms": 4, "questor-forgepact": 2,
		"gate-warden-lance": 4, "questoris-companions": 4, "freeblade-company": 4,
		"dominus-foebreakers": 2, "throne-bonded-outriders": 2,
	}
	var stratagem_counts := {
		"valourstrike-lance": 6, "spearhead-at-arms": 6, "questor-forgepact": 3,
		"gate-warden-lance": 6, "questoris-companions": 6, "freeblade-company": 6,
		"dominus-foebreakers": 3, "throne-bonded-outriders": 3,
	}
	for detachment_id: String in enhancement_counts:
		check(_count(Rules.ENHANCEMENTS, detachment_id) == int(enhancement_counts[detachment_id]), "%s Enhancement count" % detachment_id)
	for detachment_id: String in stratagem_counts:
		check(_count(Rules.STRATAGEMS, detachment_id) == int(stratagem_counts[detachment_id]), "%s Stratagem count" % detachment_id)
	check(Rules.ENHANCEMENTS.size() == 26, "26 Imperial Knights Enhancements are registered (got %d)" % Rules.ENHANCEMENTS.size())
	check(Rules.STRATAGEMS.size() == 39, "39 Imperial Knights Stratagems are registered (got %d)" % Rules.STRATAGEMS.size())

	# 3. Shared FULL TILT names keep distinct keys, source ids and CP costs.
	check(str(Rules.STRATAGEMS["full-tilt"].get("name", "")) == "FULL TILT" and int(Rules.STRATAGEMS["full-tilt"].get("cost", 0)) == 2, "Valourstrike FULL TILT costs 2 CP")
	check(str(Rules.STRATAGEMS["freeblade-company-full-tilt"].get("id", "")) == "000010756004" and int(Rules.STRATAGEMS["freeblade-company-full-tilt"].get("cost", 0)) == 1, "Freeblade Company FULL TILT keeps its distinct id and 1 CP cost")

	# 4. Per-datasheet Enhancement eligibility.
	check(Rules.enhancement_allowed_for_unit("blessed-plate", "40kdc:11e:imperial-knights:knight-castellan", ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC", "DOMINUS"]), "Blessed Plate is legal on a Dominus Knight")
	check(not Rules.enhancement_allowed_for_unit("blessed-plate", "40kdc:11e:imperial-knights:knight-paladin", ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC", "QUESTORIS"]), "Blessed Plate is rejected on a Questoris Knight")
	check(Rules.enhancement_allowed_for_unit("gyro-optimised-actuators", "40kdc:11e:imperial-knights:armiger-helverin", ["IMPERIAL KNIGHTS", "ARMIGER"]), "Gyro-Optimised Actuators is legal on an Armiger")
	check(not Rules.enhancement_allowed_for_unit("gyro-optimised-actuators", "40kdc:11e:imperial-knights:knight-paladin", ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"]), "Gyro-Optimised Actuators is rejected on a Titanic Knight")
	check(Rules.enhancement_allowed_for_unit("magos-questoris", "40kdc:11e:imperial-knights:tech-priest-dominus", ["TECH-PRIEST", "ADEPTUS MECHANICUS"]), "Magos Questoris is legal on a Tech-Priest")
	check(not Rules.enhancement_allowed_for_unit("magos-questoris", "40kdc:11e:imperial-knights:knight-paladin", ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"]), "Magos Questoris is rejected on an Imperial Knight")
	check(not Rules.enhancement_allowed_for_unit("sanctuary", "40kdc:11e:imperial-knights:canis-rex", ["IMPERIAL KNIGHTS", "CHARACTER", "EPIC HERO", "TITANIC"]), "Enhancements reject Canis Rex as an Epic Hero")

	# 5. Questor Forgepact: Cogbound Alliance.
	var forge := _state("questor-forgepact")
	_add(forge, 1, 1, 1, "knight-paladin", Vector2.ZERO, ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"])
	_add(forge, 2, 2, 1, "skitarii-rangers", Vector2(4, 0), ["ADEPTUS MECHANICUS", "INFANTRY"])
	_add(forge, 3, 3, 1, "tech-priest-dominus", Vector2(5, 0), ["TECH-PRIEST", "ADEPTUS MECHANICUS"])
	_add(forge, 4, 4, 1, "knight-crusader", Vector2(6, 0), ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"], "", 10)
	forge.units[4].max_wounds = 16
	check(Rules.assisted_targeting(forge, 2), "Assisted Targeting applies to Adeptus Mechanicus within 6 inches of an Imperial Knight")
	check(Rules.mechanicus_allies_allowed(forge, 1), "Cogbound Alliance admits Adeptus Mechanicus allies")
	var pledge := Rules.sacristan_pledge(forge, 3, 4, 3)
	check(str(pledge.get("error", "")).is_empty() and int(pledge.get("healed", 0)) == 3, "Sacristan Pledge heals D3 wounds")

	# 6. Gate Warden Lance: foundations, defensive line, Against the Horde.
	var gate := _state("gate-warden-lance")
	gate.mission = {"objectives": [
		{"position": Vector2(0, 0), "radius": 3.0},
		{"position": Vector2(10, 0), "radius": 3.0},
	]}
	_add(gate, 1, 1, 1, "knight-crusader", Vector2(5, 0), ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"], "purgations-hand")
	_add(gate, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["INFANTRY"])
	check(str(Rules.set_foundations(gate, 1, [0, 1]).get("error", "")).is_empty(), "Gate Warden Lance selects two foundations")
	check(Rules.is_on_defensive_line(gate, 1), "A model between the foundations is on the defensive line")
	check(Rules.against_the_horde_active(gate, 1), "Against the Horde applies to an Imperial Knights unit on the line")
	check(Rules.wound_reroll(gate, 1, 1, 2, true) == "ones", "Purgation's Hand re-rolls Wound 1s while on the line")
	var gate_profile := _profile()
	Rules.apply_weapon_bonuses(gate, 1, 1, 2, false, gate_profile)
	check(int(gate_profile.keywords.get("sustained-hits", 0)) == 1, "Against the Horde grants Sustained Hits 1")

	# 7. Questoris Companions: Heroes of Legend and Valour's Reward.
	var companions := _state("questoris-companions")
	companions.imperial_knights = companions.get("imperial_knights", {})
	companions.imperial_knights["oaths"] = {1: {"deed": "lay-low-the-tyrants", "quality": "martial-valour", "honoured": true}}
	_add(companions, 1, 1, 1, "knight-paladin", Vector2.ZERO, ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"])
	check(Rules.additional_oath_allowed(companions, 1), "An honoured Oath unlocks an additional Oath")
	var extra := Rules.select_additional_oath(companions, 1, "reclaim-the-realm", "eager-for-the-challenge")
	check(str(extra.get("error", "")).is_empty(), "Heroes of Legend selects a new Deed and Quality")
	check(not str(Rules.select_additional_oath(companions, 1, "lay-low-the-tyrants", "legacy-unsullied").get("error", "")).is_empty(), "Heroes of Legend rejects a reused Deed")
	var before_cp := int(companions.cp[1])
	var fulfilled := Rules.fulfil_additional_oath(companions, 1)
	check(str(fulfilled.get("error", "")).is_empty() and int(companions.cp[1]) == before_cp + 1, "Fulfilling an additional Oath awards 1 CP")
	check(Rules.quality_active(companions, 1, "martial-valour") and Rules.quality_active(companions, 1, "eager-for-the-challenge"), "Fulfilled Oath Qualities remain active")
	check(ImperialKnightsRules.move_bonus(companions, 1) == 2.0, "An honoured additional Quality still applies through the main Code Chivalric helpers")
	Rules.expend_enhancement(companions, 1, "herald-of-triumph")
	check(Rules.enhancement_expended(companions, 1, "herald-of-triumph"), "Valour's Reward can expend an Enhancement")
	Rules.refresh_expended(companions, 1)
	check(not Rules.enhancement_expended(companions, 1, "herald-of-triumph"), "Fulfilling an Oath refreshes expended Enhancements")

	# 8. Freeblade Company: Knights of Legend.
	var free := _state("freeblade-company")
	_add(free, 1, 1, 1, "knight-errant", Vector2.ZERO, ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"], "bringer-of-justice", 17)
	free.units[1].max_wounds = 20
	check(Rules.feels_no_pain_for_unit(free, free.units[1]).size() == 1, "Knights of Legend grants Feel No Pain 6+")
	Rules.start_command(free)
	check(int(free.units[1].wounds) == 18, "Knights of Legend regains 1 lost wound at the start of the Command phase")
	var free_profile := {"attacks": 3, "keywords": {}}
	Rules.apply_weapon_bonuses(free, 1, 1, 2, true, free_profile)
	check(int(free_profile.attacks) == 5, "Bringer of Justice adds 2 melee Attacks")
	check(Rules.hit_bonus(free, 1, 1, 2, true) == 1, "Bringer of Justice adds 1 to melee Hit rolls")

	# 9. Dominus Foebreakers: Rain of Devastation.
	var dom := _state("dominus-foebreakers")
	dom.terrain = {"areas": [{"bounds": Rect2(0, 0, 20, 20), "category": "dense"}]}
	_add(dom, 1, 1, 1, "knight-castellan", Vector2.ZERO, ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC", "DOMINUS"], "blessed-plate")
	_add(dom, 2, 2, 2, "intercessor-squad", Vector2(5, 5), ["INFANTRY"])
	check(Rules.hit_bonus(dom, 1, 1, 2, false) == 0, "Rain of Devastation legacy Hit branch is guarded after declarative promotion")
	var dominus_ctx := {}
	var dominus_fired := EffectDescriptorEngine.apply_to_combat(dom, 1, 2, 1, false, dominus_ctx, {"keywords": {}})
	check(int(dominus_ctx.get("hit_modifier", 0)) == 1 and dominus_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "dominus-hit"), "Rain of Devastation authoritative descriptor grants +1 Hit against a unit in a terrain area once")
	check(Rules.toughness_bonus(dom, 1) == 1, "Blessed Plate adds 1 Toughness")
	dom.units[2].position = Vector2(30, 30)
	check(Rules.hit_bonus(dom, 1, 1, 2, false) == 0, "Rain of Devastation requires the target to be in a terrain area")

	# 10. Throne-Bonded Outriders: Driven from Their Lairs.
	var throne := _state("throne-bonded-outriders")
	_add(throne, 1, 1, 1, "armiger-helverin", Vector2.ZERO, ["IMPERIAL KNIGHTS", "ARMIGER"], "ancestral-overbleed")
	_add(throne, 2, 2, 1, "knight-paladin", Vector2(8, 0), ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"])
	check(not Rules.ignores_cover(throne, 1, 2, false), "Driven from Their Lairs requires an active Bondsman ability")
	throne.imperial_knights["bondsman"] = {1: {"ability": "paladins-duty", "source_model": 2, "owner": 1, "turn": 1}}
	check(Rules.ignores_cover(throne, 1, 2, false), "Driven from Their Lairs grants [IGNORES COVER] to a bonded Armiger")
	check(Rules.stratagem_cp_discount(throne, 1, 1, "fire-overwatch") == 1, "Ancestral Overbleed discounts Fire Overwatch")

	# 11. CP deduction for a Questor Forgepact stratagem.
	forge.phase = "any"
	forge.cp = {1: 3, 2: 3}
	var grace := Rules.activate_stratagem(forge, 1, "omnissiahs-grace", 1)
	check(str(grace.get("error", "")).is_empty() and int(forge.cp[1]) == 2, "Omnissiah's Grace deducts 1 CP")
	check(Rules.feels_no_pain_for_unit(forge, forge.units[1]).size() >= 1, "Omnissiah's Grace grants Feel No Pain against mortal wounds")

	# 12. FactionRegistry dispatch.
	check(FactionRegistry.hook_hit_bonus(dom, 1, 1, 2, false) == 0, "FactionRegistry.hit_bonus respects the terrain requirement after moving the target")
	dom.units[2].position = Vector2(5, 5)
	var dom_ctx := {}
	var dom_fired := EffectDescriptorEngine.apply_to_combat(dom, 1, 2, 1, false, dom_ctx, {"keywords": {}})
	check(FactionRegistry.hook_hit_bonus(dom, 1, 1, 2, false) == 0 and int(dom_ctx.get("hit_modifier", 0)) == 1 and dom_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "dominus-hit"), "FactionRegistry legacy Rain of Devastation is guarded and authoritative descriptor supplies the Hit bonus once")
	check(FactionRegistry.hook_toughness_bonus(dom, 1) == 1, "FactionRegistry.toughness_bonus dispatches Blessed Plate")
	check(FactionRegistry.hook_feels_no_pain_for_unit(free, free.units[1]).size() == 1, "FactionRegistry.feels_no_pain_for_unit dispatches Knights of Legend")
	check(FactionRegistry.hook_ignores_cover(throne, 1, 2, false), "FactionRegistry.ignores_cover dispatches Driven from Their Lairs")

	if failures == 0:
		print("IMPERIAL KNIGHTS SECONDARY DETACHMENTS: PASS")
	else:
		print("IMPERIAL KNIGHTS SECONDARY DETACHMENTS: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
