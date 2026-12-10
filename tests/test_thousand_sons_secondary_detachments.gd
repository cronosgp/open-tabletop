extends SceneTree
## Focused checks for the seven remaining Thousand Sons secondary detachments.
const Rules = preload("res://scripts/edition_11/thousand_sons_rules.gd")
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
		"phase": "shooting",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:thousand-sons:" + slug,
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
	var supported := DetachmentCatalog.supported_for_faction("Thousand Sons")
	check(supported.size() == 9, "All 9 Thousand Sons detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["changehost-of-deceit", "warpmeld-pact", "rubricae-phalanx", "warpforged-cabal", "ritual-of-regeneration", "sekhetar-cohort", "servants-of-change"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "changehost-of-deceit") == 4, "Changehost has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "warpmeld-pact") == 4, "Warpmeld Pact has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "rubricae-phalanx") == 4, "Rubricae Phalanx has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "warpforged-cabal") == 4, "Warpforged Cabal has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "ritual-of-regeneration") == 2, "Ritual of Regeneration has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "sekhetar-cohort") == 2, "Sekhetar Cohort has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "servants-of-change") == 2, "Servants of Change has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "changehost-of-deceit") == 6, "Changehost has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "warpmeld-pact") == 6, "Warpmeld Pact has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "rubricae-phalanx") == 6, "Rubricae Phalanx has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "warpforged-cabal") == 6, "Warpforged Cabal has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "ritual-of-regeneration") == 3, "Ritual of Regeneration has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "sekhetar-cohort") == 3, "Sekhetar Cohort has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "servants-of-change") == 3, "Servants of Change has 3 Stratagems")

	# Changehost of Deceit: Infernal Pacts.
	var state := _state("changehost-of-deceit")
	_add(state, 1, 1, 1, "thousand-sons-sorcerer", Vector2.ZERO, ["THOUSAND SONS", "PSYKER", "CHARACTER"])
	_add(state, 2, 2, 1, "thousand-sons-blue-horrors", Vector2(3, 0), ["SCINTILLATING LEGIONS", "INFANTRY", "DAEMON"])
	check(Rules.daemonic_illusions_applies(state, state.units[2]), "Daemonic Illusions applies near a Thousand Sons Psyker")
	check(Rules.invulnerable_save_override(state, state.units[2], false) == 4, "Daemonic Illusions grants a 4+ ranged invulnerable save")
	check(Rules.scintillating_legions_limit("incursion") == 500, "Scintillating Legions ally cap matches the snapshot")

	# Warpmeld Pact: Warpmeld Sacrifice.
	state = _state("warpmeld-pact")
	_add(state, 1, 1, 1, "tzaangors", Vector2.ZERO, ["THOUSAND SONS", "TZEENTCH", "MUTANT", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var sacrifice := Rules.activate_warpmeld_sacrifice(state, 1, "defence")
	check(bool(sacrifice.get("ok", false)), "Warpmeld Sacrifice activates in defence mode")
	check(Rules.defender_wound_modifier(state, 1, 4, 4, false) == -1, "Warpmeld Sacrifice subtracts 1 from Wound rolls")
	check(Rules.activate_warpmeld_sacrifice(state, 1, "offence").get("ok", false) == true, "Warpmeld Sacrifice can switch to offence mode")

	# Rubricae Phalanx: All is Dust.
	state = _state("rubricae-phalanx")
	_add(state, 1, 1, 1, "rubric-marines", Vector2.ZERO, ["THOUSAND SONS", "RUBRICAE", "INFANTRY"])
	check(Rules.all_is_dust_applies(state, state.units[1], 1), "All is Dust applies to Damage 1 attacks against Rubricae")
	check(not Rules.all_is_dust_applies(state, state.units[1], 2), "All is Dust does not apply to Damage 2 attacks")

	# Warpforged Cabal: Warpfire Infusion.
	state = _state("warpforged-cabal")
	_add(state, 1, 1, 1, "thousand-sons-forgefiend", Vector2.ZERO, ["THOUSAND SONS", "VEHICLE"])
	_add(state, 2, 2, 1, "thousand-sons-sorcerer", Vector2(3, 0), ["THOUSAND SONS", "PSYKER", "CHARACTER"])
	check(Rules.warpfire_infusion_applies(state, 1), "Warpfire Infusion applies to Thousand Sons Vehicles")
	check(Rules.free_damage_reroll(state, 1, 3, false), "Warpfire Infusion enables a Damage re-roll")
	check(Rules.warpfire_deadly_demise_threshold(state, state.units[1]) == 5, "Warpfire Infusion improves Deadly Demise to 5+ near a Psyker")

	# Ritual of Regeneration: Sorcerous Invigoration.
	state = _state("ritual-of-regeneration")
	_add(state, 1, 1, 1, "thousand-sons-sorcerer", Vector2.ZERO, ["THOUSAND SONS", "PSYKER", "INFANTRY"])
	check(Rules.sorcerous_invigoration_heal(state, 1, func() -> int: return 6) == 3, "Sorcerous Invigoration heals D3 wounds")
	check(Rules.sorcerous_invigoration_heal(state, 1, func() -> int: return 6) == 0, "Sorcerous Invigoration is once per turn per unit")

	# Sekhetar Cohort: Ensorcelled Animus.
	state = _state("sekhetar-cohort")
	_add(state, 1, 1, 1, "sekhetar-robots", Vector2.ZERO, ["THOUSAND SONS", "SEKHETAR ROBOTS", "VEHICLE"])
	_add(state, 2, 2, 1, "thousand-sons-sorcerer", Vector2(6, 0), ["THOUSAND SONS", "PSYKER", "CHARACTER"])
	check(Rules.sekhetar_attacks_psychic(state, 1), "Ensorcelled Animus makes Sekhetar Robots attacks Psychic")
	check(Rules.infusion_ws_bonus(state, 1) == 1, "Infusion grants Sekhetar Robots +1 WS near a Psyker")

	# Servants of Change: All-Seeing Mutant Hordes.
	state = _state("servants-of-change")
	_add(state, 1, 1, 1, "tzaangors", Vector2.ZERO, ["THOUSAND SONS", "TZAANGORS", "MUTANT", "INFANTRY"])
	check(Rules.tzaangors_battleline(state, 1), "Tzaangors gain Battleline")
	check(is_equal_approx(Rules.mutant_detection_bonus(state, 1), 6.0), "Mutant shooting gives enemies +6\" detection range")

	# Enhancement helpers.
	state = _state("rubricae-phalanx")
	_add(state, 1, 1, 1, "rubric-marines", Vector2.ZERO, ["THOUSAND SONS", "RUBRICAE", "INFANTRY"], "lord-of-the-rubricae")
	check(Rules.lord_of_the_rubricae_applies(state, 1) and Rules.hit_bonus(state, 1, 1, 2, false) >= 1, "Lord of the Rubricae adds 1 to Hit")
	state = _state("servants-of-change")
	_add(state, 1, 1, 1, "thousand-sons-chaos-spawn", Vector2.ZERO, ["THOUSAND SONS", "SPAWN"], "thicket-of-bladed-bone")
	var profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(int(profile.ap) == -1 and int(profile.keywords.get("cleave", 0)) >= 1, "Thicket of Bladed Bone adds AP and Cleave")

	# Enhancement target restrictions.
	check(Rules.enhancement_allowed_for_unit("risen-rubricae", "40kdc:11e:thousand-sons:rubric-marines", ["THOUSAND SONS", "RUBRICAE", "INFANTRY"]), "Risen Rubricae is legal on Thousand Sons")
	check(Rules.enhancement_allowed_for_unit("flowing-flesh", "40kdc:11e:thousand-sons:tzaangor-shaman", ["THOUSAND SONS", "TZAANGOR", "CHARACTER"]), "Flowing Flesh is legal on a Tzaangor Shaman")
	check(not Rules.enhancement_allowed_for_unit("flowing-flesh", "40kdc:11e:thousand-sons:rubric-marines", ["THOUSAND SONS", "INFANTRY"]), "Flowing Flesh is not legal on Rubric Marines")

	print("Thousand Sons secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
