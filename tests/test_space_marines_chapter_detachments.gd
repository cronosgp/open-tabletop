extends SceneTree
## Audit and focused checks for the chapter detachments added to the shared
## Space Marine Combat Doctrines system.
const Catalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const Doctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const ChapterRules = preload("res://scripts/edition_11/chapter_rules.gd")
const ChapterDetachments = preload("res://scripts/edition_11/marine_chapter_detachments.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Enhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")

const NEW_DETACHMENTS := [
	"black-spear-task-force", "deathwatch-support", "angelic-inheritors",
	"encarmine-speartip", "wrath-of-the-doomed", "champions-of-fenris",
	"saga-of-the-great-wolf", "saga-of-the-beastslayer", "forgefathers-seekers",
	"shadowmark-talon", "ceramite-sentinels", "marshals-household",
]

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state(detachment: String) -> Dictionary:
	var state := {
		"units": {
			1: {
				"definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad",
				"owner": 1, "squad": 1, "wounds": 2, "max_wounds": 2,
				"position": Vector2.ZERO, "keywords": ["ADEPTUS ASTARTES", "INFANTRY"],
			},
		},
		"squads": {1: {"owner": 1, "starting_strength": 1}},
		"turn": 1, "phase": "command", "active": 1, "battle_round": 1,
	}
	Doctrines.enable(state, {1: detachment, 2: "none"})
	return state

func run() -> void:
	var all := Catalog.all_for_faction("Space Marines")
	var ids: Array[String] = []
	for entry: Dictionary in all:
		var id := str(entry.get("id", ""))
		if id not in ids:
			ids.append(id)
	check(ids.size() >= 35, "Space Marine catalog exposes at least 35 unique detachments (got %d)" % ids.size())
	for detachment_id: String in NEW_DETACHMENTS:
		check(detachment_id in ids, "%s is catalogued" % detachment_id)
		check(ChapterRules.DETACHMENT_CHAPTERS.has(detachment_id), "%s has a chapter requirement" % detachment_id)
		var state := _state(detachment_id)
		check(Doctrines.detachment_for(state, 1) == detachment_id, "%s is selectable through Combat Doctrines" % detachment_id)
		check(not ChapterDetachments.rule_name(detachment_id).is_empty(), "%s has a core rule name" % detachment_id)
		var roster: Array = ChapterDetachments.ROSTER_KEYS.get(detachment_id, [])
		check(roster.size() > 0, "%s has catalogued enhancement/stratagem keys" % detachment_id)
		for key: Variant in roster:
			check(Capabilities.known(str(key)), "roster key %s is registered" % str(key))
		var has_record := false
		for record_id: Variant in Enhancements.RECORDS:
			if str(Enhancements.RECORDS[record_id].get("detachment", "")) == detachment_id:
				has_record = true
				break
		check(has_record, "%s has at least one Enhancement record" % detachment_id)

	# Rule helpers.
	var state := _state("angelic-inheritors")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "BLOOD ANGELS", "CHARACTER", "INFANTRY"]
	check(ChapterDetachments.legacy_of_the_angel_applies(state, 1), "Legacy of the Angel applies to Blood Angels Characters")

	state = _state("encarmine-speartip")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "SANGUINARY GUARD", "INFANTRY"]
	check(ChapterDetachments.wrath_of_angels_applies(state, 1), "Wrath of Angels applies to Sanguinary Guard")

	state = _state("wrath-of-the-doomed")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "DEATH COMPANY", "INFANTRY"]
	check(ChapterDetachments.sanguinius_fury_applies(state, 1), "Sanguinius' Fury applies to Death Company")

	state = _state("champions-of-fenris")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "CHARACTER", "INFANTRY"]
	check(ChapterDetachments.great_wolf_watches_applies(state, 1), "The Great Wolf Watches applies to Astartes Characters")

	state = _state("saga-of-the-great-wolf")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "INFANTRY"]
	check(ChapterDetachments.master_of_wolves_applies(state, 1, "assault"), "Master of Wolves applies under the assault doctrine")

	state = _state("saga-of-the-beastslayer")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "BLOOD CLAWS", "INFANTRY"]
	state.units[2] = {"definition_id": "40kdc:11e:adeptus-astartes:redemptor-dreadnought", "owner": 2, "squad": 2, "wounds": 2, "max_wounds": 2, "keywords": ["ADEPTUS ASTARTES", "VEHICLE"]}
	state.squads[2] = {"owner": 2, "starting_strength": 1}
	check(ChapterDetachments.legendary_slayers_applies(state, 1, 2), "Legendary Slayers applies against Vehicles")

	state = _state("forgefathers-seekers")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "INFANTRY"]
	check(ChapterDetachments.vulkans_quest_applies(state, 1), "Vulkan's Quest applies to Adeptus Astartes units")

	state = _state("shadowmark-talon")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "PHOBOS", "INFANTRY"]
	check(ChapterDetachments.shadow_tactics_applies(state, 1), "Shadow Tactics applies to Adeptus Astartes units")
	check(is_equal_approx(ChapterDetachments.shadow_detection_penalty(state, 1), 3.0), "Shadow Tactics reduces Phobos detection range by 3\"")

	state = _state("ceramite-sentinels")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "INFANTRY"]
	state.squads[1]["entrenched"] = true
	check(ChapterDetachments.adaptive_defence_applies(state, 1), "Adaptive Defence applies to entrenched Astartes units")

	state = _state("marshals-household")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "SWORD BRETHREN SQUAD", "INFANTRY"]
	check(ChapterDetachments.faith_fuelled_resolve_applies(state, 1), "Faith-fuelled Resolve applies to Sword Brethren")

	state = _state("black-spear-task-force")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "KILL TEAM", "INFANTRY"]
	state.units[2] = {"definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "owner": 2, "squad": 2, "wounds": 2, "max_wounds": 2, "keywords": ["ADEPTUS ASTARTES", "CHARACTER", "INFANTRY"]}
	state.squads[2] = {"owner": 2, "starting_strength": 1}
	check(ChapterDetachments.black_spear_tactics(state, 1, "devastator", 2), "Mission Tactics applies Furor under the devastator doctrine")
	check(ChapterDetachments.black_spear_tactics(state, 1, "assault", 2), "Mission Tactics applies Purgatus under the assault doctrine")

	state = _state("angelic-inheritors")
	state.units[1]["keywords"] = ["ADEPTUS ASTARTES", "BLOOD ANGELS", "CHARACTER", "INFANTRY"]
	state.units[1]["enhancement_id"] = "000009835002"
	check(Enhancements.active(state, 1, "000009835002"), "Prescient Flash is active when selected for the bearer")
	check(Capabilities.known("black-spear-task-force-kraken-rounds"), "Black Spear stratagem keys are registered")
	check(Capabilities.known("angelic-inheritors-focused-fury"), "Angelic Inheritors stratagem keys are registered")

	print("Space Marine chapter detachment audit completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
