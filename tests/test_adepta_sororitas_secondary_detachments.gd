extends SceneTree
## Focused checks for the six remaining Adepta Sororitas secondary detachments.
const Rules = preload("res://scripts/edition_11/adepta_sororitas_rules.gd")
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

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:adepta-sororitas:" + slug,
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
	var supported := DetachmentCatalog.supported_for_faction("Adepta Sororitas")
	check(supported.size() == 8, "All 8 Adepta Sororitas detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["penitent-host", "army-of-faith", "champions-of-faith", "chorus-of-condemnation", "sacred-champions", "sanctified-orators"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "penitent-host") == 4, "Penitent Host has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "army-of-faith") == 4, "Army of Faith has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "champions-of-faith") == 4, "Champions of Faith has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "chorus-of-condemnation") == 2, "Chorus has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "sacred-champions") == 2, "Sacred Champions has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "sanctified-orators") == 1, "Sanctified Orators has 1 Enhancement")
	check(_count(Rules.STRATAGEMS, "penitent-host") == 6, "Penitent Host has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "army-of-faith") == 6, "Army of Faith has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "champions-of-faith") == 6, "Champions of Faith has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "chorus-of-condemnation") == 3, "Chorus has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "sacred-champions") == 3, "Sacred Champions has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "sanctified-orators") == 0, "Sanctified Orators has no Stratagems")

	# Penitent Host: Vows of Atonement.
	var state := _state("penitent-host")
	_add(state, 1, 1, 1, "repentia-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "PENITENT", "INFANTRY"])
	var vow := Rules.select_vow(state, 1, "path-of-the-penitent")
	check(bool(vow.get("ok", false)), "Penitent Host selects a Vow of Atonement")
	check(is_equal_approx(Rules.move_bonus(state, 1), 3.0), "Path of the Penitent adds 3\" Move to Penitent units")
	state.turn = 2
	state.squads[1]["charged"] = true
	check(bool(Rules.select_vow(state, 1, "absolution-in-battle").get("ok", false)), "A second Vow can be selected in a later Command phase")
	check(Rules.melee_attack_bonus(state, 1, {}) >= 1, "Absolution in Battle adds 1 Attack after a charge")
	check(not Rules.select_vow(state, 1, "path-of-the-penitent").get("ok", false), "Each Vow can only be selected once per battle")

	# Army of Faith: Sacred Rites.
	state = _state("army-of-faith")
	_add(state, 1, 1, 1, "battle-sisters-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	check(Rules.acts_of_faith_per_phase(state, 1) == 2, "Sacred Rites allows two Acts of Faith per phase")

	# Champions of Faith: Righteous Purpose.
	state = _state("champions-of-faith")
	_add(state, 1, 1, 1, "battle-sisters-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var righteous := Rules.select_righteous_units(state, 1, [1])
	check(bool(righteous.get("ok", false)), "Righteous Purpose marks a unit Righteous")
	check(is_equal_approx(Rules.move_bonus(state, 1), 1.0), "Righteous adds 1\" Move")
	check(Rules.leadership_override(state, 1, 7) == 6, "Righteous improves Leadership by 1")
	check(Rules.hit_bonus(state, 1, 1, 2, false) >= 1, "Righteous improves Battle Sisters BS/WS by 1")

	# Chorus of Condemnation: Angelic Judgement.
	state = _state("chorus-of-condemnation")
	state.phase = "shooting"
	_add(state, 1, 1, 1, "seraphim-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY", "FLY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var condemn := Rules.condemn_target(state, 1, 2)
	check(bool(condemn.get("ok", false)) and int(condemn.get("detection_range_bonus", 0)) == 3, "Condemnatory Psalms marks an enemy for +3\" detection")
	check(Rules.is_condemned(state, 2), "Condemned state is recorded")

	# Sacred Champions: Holy Quest.
	state = _state("sacred-champions")
	_add(state, 1, 1, 1, "celestian-sacresants", Vector2.ZERO, ["ADEPTA SORORITAS", "CELESTIAN", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.holy_quest_applies(state, 1) and Rules.hit_bonus(state, 1, 1, 2, true) >= 1, "Holy Quest adds +1 BS/WS to Celestians")

	# Sanctified Orators: Hymns of Battle.
	state = _state("sanctified-orators")
	_add(state, 1, 1, 1, "canoness", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	check(Rules.hymns_of_battle_applies(state, 1) and Rules.leadership_override(state, 1, 7) == 6, "Hymns of Battle adds +1 Ld to Characters")
	check(Rules.enhancements_do_not_count(state, 1), "Sanctified Orators Enhancements do not count toward the limit")

	# Enhancement helpers and target restrictions.
	state = _state("penitent-host")
	_add(state, 1, 1, 1, "repentia-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "PENITENT", "INFANTRY"], "refrain-of-enduring-faith")
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 5, "Refrain of Enduring Faith grants a 5+ invulnerable save")
	check(Rules.enhancement_allowed_for_unit("refrain-of-enduring-faith", "40kdc:11e:adepta-sororitas:repentia-squad", ["ADEPTA SORORITAS", "PENITENT", "INFANTRY"]), "Refrain of Enduring Faith is legal on Penitent units")
	check(not Rules.enhancement_allowed_for_unit("refrain-of-enduring-faith", "40kdc:11e:adepta-sororitas:battle-sisters-squad", ["ADEPTA SORORITAS", "INFANTRY"]), "Refrain of Enduring Faith is not legal on non-Penitent units")
	check(Rules.enhancement_allowed_for_unit("writ-of-compunction", "40kdc:11e:adepta-sororitas:celestian-sacresants", ["ADEPTA SORORITAS", "CELESTIAN", "INFANTRY"]), "Writ of Compunction is legal on Celestian Sacresants")

	print("Adepta Sororitas secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
