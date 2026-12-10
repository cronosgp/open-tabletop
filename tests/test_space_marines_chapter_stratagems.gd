extends SceneTree
## Focused effect tests for the 55 Space Marine chapter stratagems wired into
## the shared detachment stratagem system.
const Doctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const DetachmentStratagems = preload("res://scripts/edition_11/detachment_stratagems.gd")
const ChapterStratagems = preload("res://scripts/edition_11/marine_chapter_stratagems.gd")
const AbilityCatalog = preload("res://scripts/edition_11/unit_ability_catalog.gd")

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
			1: {"definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "owner": 1, "squad": 1, "wounds": 2, "max_wounds": 2, "position": Vector2.ZERO, "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]},
		},
		"squads": {1: {"owner": 1, "starting_strength": 1, "name": "Intercessor Squad"}},
		"turn": 1, "phase": "fight", "active": 1, "round": 1, "battle_round": 1,
		"cp": {1: 10, 2: 10},
		"stratagems": {"uses": []},
		"unit_abilities": {"implementation": AbilityCatalog.ID, "used": {}, "sources": {}},
	}
	Doctrines.enable(state, {1: detachment, 2: "none"})
	DetachmentStratagems.enable(state)
	return state

func run() -> void:
	var by_detachment := {}
	for rule: Variant in ChapterStratagems.STRATAGEMS:
		var meta: Dictionary = ChapterStratagems.STRATAGEMS[rule]
		var det := str(meta.get("detachment", ""))
		if not by_detachment.has(det):
			by_detachment[det] = []
		by_detachment[det].append(str(rule))
	check(by_detachment.size() == 12, "All 12 chapter detachments have stratagems (got %d)" % by_detachment.size())
	check(ChapterStratagems.STRATAGEMS.size() == 55, "55 chapter stratagems are defined (got %d)" % ChapterStratagems.STRATAGEMS.size())

	for detachment: String in by_detachment:
		for rule: String in by_detachment[detachment]:
			var state := _state(detachment)
			var meta: Dictionary = ChapterStratagems.STRATAGEMS[rule]
			state.phase = str(meta.get("phase", "any")) if str(meta.get("phase", "any")) != "any" else "fight"
			state.active = 1 if str(meta.get("turn", "either")) != "opponent" else 2
			if str(meta.get("turn", "either")) == "own" and state.active != 1:
				state.active = 1
			var choices := DetachmentStratagems.choices(state, 1)
			var choice: Dictionary = {}
			for entry: Variant in choices:
				if entry is Dictionary and str(entry.get("value", "")) == rule:
					choice = entry
					break
			check(not choice.is_empty(), "%s offers a choice in its phase" % rule)
			if choice.is_empty():
				continue
			var before_cp := int(state.cp[1])
			var result := DetachmentStratagems.apply(state, 1, choice)
			check(str(result.get("error", "")).is_empty(), "%s applies cleanly (%s)" % [rule, str(result.get("error", ""))])
			check(int(state.cp[1]) == before_cp - int(meta.get("cp", 1)), "%s spends its CP cost" % rule)
			check(not ChapterStratagems.buff(state, 1).is_empty(), "%s records a phase buff" % rule)
			check(ChapterStratagems.buff_active(state, 1), "%s buff is active in the current phase" % rule)
			check(not DetachmentStratagems.error(state, 1, 1, rule).is_empty(), "%s cannot be reused in the same phase" % rule)

	# Wrong-phase and wrong-owner validation.
	var state := _state("black-spear-task-force")
	state.phase = "fight"
	check(not DetachmentStratagems.error(state, 1, 1, "black-spear-task-force-kraken-rounds").is_empty(), "Kraken Rounds rejects the Fight phase")
	state.phase = "shooting"
	check(DetachmentStratagems.error(state, 1, 1, "black-spear-task-force-kraken-rounds").is_empty(), "Kraken Rounds accepts the Shooting phase")
	check(not DetachmentStratagems.error(state, 1, 99, "black-spear-task-force-kraken-rounds").is_empty(), "Kraken Rounds rejects an unknown unit")

	# Combat-modifier integration for the non-empty effect kinds.
	var combat := _state("angelic-inheritors")
	combat.phase = "fight"
	var focused := DetachmentStratagems.apply(combat, 1, {"stratagem": "angelic-inheritors-focused-fury", "value": "angelic-inheritors-focused-fury", "target": 1})
	check(str(focused.get("error", "")).is_empty(), "Focused Fury applies")
	var focused_profile := {"keywords": {}}
	ChapterStratagems.weapon_keywords(combat, 1, focused_profile)
	check(bool(focused_profile["keywords"].get("lethal-hits", false)), "Focused Fury adds Lethal Hits to the weapon profile")
	check(bool(focused_profile["keywords"].get("lance", false)), "Focused Fury adds Lance to the weapon profile")

	var guidance := _state("champions-of-fenris")
	guidance.phase = "fight"
	var guidance_result := DetachmentStratagems.apply(guidance, 1, {"stratagem": "champions-of-fenris-champions-guidance", "value": "champions-of-fenris-champions-guidance", "target": 1})
	check(str(guidance_result.get("error", "")).is_empty(), "Champion's Guidance applies")
	check(ChapterStratagems.hit_reroll(guidance, 1) == "ones", "Champion's Guidance exposes a Hit re-roll of 1")

	var charge_state := _state("forgefathers-seekers")
	charge_state.phase = "charge"
	charge_state.active = 2
	var charge_result := DetachmentStratagems.apply(charge_state, 1, {"stratagem": "forgefathers-seekers-blazing-earth", "value": "forgefathers-seekers-blazing-earth", "target": 1})
	check(str(charge_result.get("error", "")).is_empty(), "Blazing Earth applies")
	check(ChapterStratagems.charge_modifier(charge_state, 1) == 1, "Blazing Earth adds to the Charge roll")

	var precision := _state("saga-of-the-great-wolf")
	precision.phase = "fight"
	var precision_result := DetachmentStratagems.apply(precision, 1, {"stratagem": "saga-of-the-great-wolf-fangs-of-the-pack", "value": "saga-of-the-great-wolf-fangs-of-the-pack", "target": 1})
	check(str(precision_result.get("error", "")).is_empty(), "Fangs of the Pack applies")
	var precision_profile := {"keywords": {}}
	ChapterStratagems.weapon_keywords(precision, 1, precision_profile)
	check(bool(precision_profile["keywords"].get("precision", false)), "Fangs of the Pack adds Precision")

	print("Space Marine chapter stratagem checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
