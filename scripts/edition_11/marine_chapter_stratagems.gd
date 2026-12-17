extends RefCounted
## Individual stratagem handlers for the Space Marine chapter detachments added
## to the shared Combat Doctrines system. Each entry spends CP, records usage
## and exposes a phase-scoped buff that the combat layers can query.

const ID := "space-marine-chapter-stratagems-11e-v1"
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const STRATAGEMS := {
	"angelic-inheritors-focused-fury": {"id": "000009836002", "name": "FOCUSED FURY", "detachment": "angelic-inheritors", "cp": 1, "turn": "either", "phase": "fight", "effects": {"lethal": 1, "lance": 1}},
	"angelic-inheritors-in-the-shadow-of-great-wings": {"id": "000009836007", "name": "IN THE SHADOW OF GREAT WINGS", "detachment": "angelic-inheritors", "cp": 1, "turn": "opponent", "phase": "shooting", "effects": {}},
	"angelic-inheritors-instant-of-grace": {"id": "000009836004", "name": "INSTANT OF GRACE", "detachment": "angelic-inheritors", "cp": 1, "turn": "own", "phase": "command", "effects": {}},
	"angelic-inheritors-measured-strategist": {"id": "000009836005", "name": "MEASURED STRATEGIST", "detachment": "angelic-inheritors", "cp": 1, "turn": "own", "phase": "command", "effects": {}},
	"angelic-inheritors-strike-now-for-glory": {"id": "000009836003", "name": "STRIKE NOW FOR GLORY", "detachment": "angelic-inheritors", "cp": 1, "turn": "own", "phase": "shooting", "effects": {"sustained": 1}},
	"angelic-inheritors-unto-the-burning-skies": {"id": "000009836006", "name": "UNTO THE BURNING SKIES", "detachment": "angelic-inheritors", "cp": 1, "turn": "opponent", "phase": "fight", "effects": {}},
	"black-spear-task-force-adaptive-tactics": {"id": "000008523006", "name": "ADAPTIVE TACTICS", "detachment": "black-spear-task-force", "cp": 1, "turn": "own", "phase": "command", "effects": {}},
	"black-spear-task-force-armour-of-contempt": {"id": "000008523002", "name": "ARMOUR OF CONTEMPT", "detachment": "black-spear-task-force", "cp": 1, "turn": "either", "phase": "shooting", "effects": {}},
	"black-spear-task-force-dragonfire-rounds": {"id": "000008523005", "name": "DRAGONFIRE ROUNDS", "detachment": "black-spear-task-force", "cp": 1, "turn": "own", "phase": "shooting", "effects": {"wound_reroll": "ones"}},
	"black-spear-task-force-hellfire-rounds": {"id": "000008523004", "name": "HELLFIRE ROUNDS", "detachment": "black-spear-task-force", "cp": 1, "turn": "own", "phase": "shooting", "effects": {}},
	"black-spear-task-force-kraken-rounds": {"id": "000008523003", "name": "KRAKEN ROUNDS", "detachment": "black-spear-task-force", "cp": 1, "turn": "own", "phase": "shooting", "effects": {}},
	"black-spear-task-force-site-to-site-teleportation": {"id": "000008523007", "name": "SITE-TO-SITE TELEPORTATION", "detachment": "black-spear-task-force", "cp": 1, "turn": "opponent", "phase": "fight", "effects": {"deep_strike": 1}},
	"ceramite-sentinels-augmented-targeting": {"id": "000010760004", "name": "AUGMENTED TARGETING", "detachment": "ceramite-sentinels", "cp": 1, "turn": "either", "phase": "shooting", "effects": {"sustained": 1, "lethal": 1}},
	"ceramite-sentinels-establish-supremacy": {"id": "000010760005", "name": "ESTABLISH SUPREMACY", "detachment": "ceramite-sentinels", "cp": 1, "turn": "either", "phase": "fight", "effects": {}},
	"ceramite-sentinels-evasive-repositioning": {"id": "000010760007", "name": "EVASIVE REPOSITIONING", "detachment": "ceramite-sentinels", "cp": 1, "turn": "opponent", "phase": "shooting", "effects": {}},
	"ceramite-sentinels-priority-strike": {"id": "000010760006", "name": "PRIORITY STRIKE", "detachment": "ceramite-sentinels", "cp": 1, "turn": "either", "phase": "shooting", "effects": {}},
	"ceramite-sentinels-stand-to-the-end": {"id": "000010760003", "name": "STAND TO THE END", "detachment": "ceramite-sentinels", "cp": 1, "turn": "either", "phase": "shooting", "effects": {}},
	"ceramite-sentinels-unyielding-might": {"id": "000010760002", "name": "UNYIELDING MIGHT", "detachment": "ceramite-sentinels", "cp": 1, "turn": "either", "phase": "command", "effects": {}},
	"champions-of-fenris-birth-of-a-saga": {"id": "000009852004", "name": "BIRTH OF A SAGA", "detachment": "champions-of-fenris", "cp": 1, "turn": "own", "phase": "command", "effects": {}},
	"champions-of-fenris-champions-guidance": {"id": "000009852002", "name": "CHAMPION'S GUIDANCE", "detachment": "champions-of-fenris", "cp": 1, "turn": "either", "phase": "fight", "effects": {"hit_reroll": "ones"}},
	"champions-of-fenris-heroic-resolve": {"id": "000009852003", "name": "HEROIC RESOLVE", "detachment": "champions-of-fenris", "cp": 2, "turn": "either", "phase": "shooting", "effects": {}},
	"deathwatch-support-blackstar-extraction": {"id": "000011169005", "name": "BLACKSTAR EXTRACTION", "detachment": "deathwatch-support", "cp": 1, "turn": "opponent", "phase": "fight", "effects": {}},
	"deathwatch-support-dragonfire-rounds": {"id": "000011169003", "name": "DRAGONFIRE ROUNDS", "detachment": "deathwatch-support", "cp": 1, "turn": "own", "phase": "shooting", "effects": {"wound_reroll": "ones"}},
	"deathwatch-support-hellfire-rounds": {"id": "000011169004", "name": "HELLFIRE ROUNDS", "detachment": "deathwatch-support", "cp": 1, "turn": "own", "phase": "shooting", "effects": {}},
	"deathwatch-support-kraken-rounds": {"id": "000011169002", "name": "KRAKEN ROUNDS", "detachment": "deathwatch-support", "cp": 1, "turn": "own", "phase": "shooting", "effects": {}},
	"encarmine-speartip-blinding-blurs-of-vengeance": {"id": "000011084004", "name": "BLINDING BLURS OF VENGEANCE", "detachment": "encarmine-speartip", "cp": 1, "turn": "opponent", "phase": "shooting", "effects": {}},
	"encarmine-speartip-inexorable-valour": {"id": "000011084003", "name": "INEXORABLE VALOUR", "detachment": "encarmine-speartip", "cp": 1, "turn": "opponent", "phase": "movement", "effects": {}},
	"encarmine-speartip-judgement-of-the-golden-host": {"id": "000011084002", "name": "JUDGEMENT OF THE GOLDEN HOST", "detachment": "encarmine-speartip", "cp": 1, "turn": "own", "phase": "charge", "effects": {}},
	"forgefathers-seekers-blazing-earth": {"id": "000010369002", "name": "BLAZING EARTH", "detachment": "forgefathers-seekers", "cp": 1, "turn": "opponent", "phase": "charge", "effects": {"charge": 1}},
	"forgefathers-seekers-burning-vengeance": {"id": "000010369007", "name": "BURNING VENGEANCE", "detachment": "forgefathers-seekers", "cp": 1, "turn": "opponent", "phase": "shooting", "effects": {}},
	"forgefathers-seekers-crucible-of-battle": {"id": "000010369006", "name": "CRUCIBLE OF BATTLE", "detachment": "forgefathers-seekers", "cp": 1, "turn": "either", "phase": "shooting", "effects": {"hit_reroll": "ones", "wound_reroll": "ones"}},
	"forgefathers-seekers-forged-in-fire": {"id": "000010369004", "name": "FORGED IN FIRE", "detachment": "forgefathers-seekers", "cp": 1, "turn": "own", "phase": "shooting", "effects": {}},
	"forgefathers-seekers-immolation-protocols": {"id": "000010369005", "name": "IMMOLATION PROTOCOLS", "detachment": "forgefathers-seekers", "cp": 1, "turn": "own", "phase": "shooting", "effects": {}},
	"forgefathers-seekers-wrath-and-ruin": {"id": "000010369003", "name": "WRATH AND RUIN", "detachment": "forgefathers-seekers", "cp": 1, "turn": "own", "phase": "command", "effects": {}},
	"marshals-household-blade-of-detestation": {"id": "000011076004", "name": "BLADE OF DETESTATION", "detachment": "marshals-household", "cp": 1, "turn": "own", "phase": "charge", "effects": {}},
	"marshals-household-slayers-of-abominations": {"id": "000011076002", "name": "SLAYERS OF ABOMINATIONS", "detachment": "marshals-household", "cp": 1, "turn": "either", "phase": "fight", "effects": {}},
	"marshals-household-unsparing-execution": {"id": "000011076003", "name": "UNSPARING EXECUTION", "detachment": "marshals-household", "cp": 1, "turn": "opponent", "phase": "movement", "effects": {}},
	"saga-of-the-beastslayer-co-ordinated-strike": {"id": "000010270003", "name": "CO-ORDINATED STRIKE", "detachment": "saga-of-the-beastslayer", "cp": 1, "turn": "opponent", "phase": "fight", "effects": {}},
	"saga-of-the-beastslayer-impetuosity": {"id": "000010270004", "name": "IMPETUOSITY", "detachment": "saga-of-the-beastslayer", "cp": 1, "turn": "opponent", "phase": "shooting", "effects": {}},
	"saga-of-the-beastslayer-unbridled-feroicity": {"id": "000010270002", "name": "UNBRIDLED FEROICITY", "detachment": "saga-of-the-beastslayer", "cp": 1, "turn": "either", "phase": "fight", "effects": {"lance": 1}},
	"saga-of-the-great-wolf-battle-instincts": {"id": "000010661007", "name": "BATTLE INSTINCTS", "detachment": "saga-of-the-great-wolf", "cp": 1, "turn": "opponent", "phase": "shooting", "effects": {}},
	"saga-of-the-great-wolf-eye-of-the-pack": {"id": "000010661002", "name": "EYE OF THE PACK", "detachment": "saga-of-the-great-wolf", "cp": 1, "turn": "either", "phase": "shooting", "effects": {"wound_reroll": "ones"}},
	"saga-of-the-great-wolf-fangs-of-the-pack": {"id": "000010661004", "name": "FANGS OF THE PACK", "detachment": "saga-of-the-great-wolf", "cp": 1, "turn": "either", "phase": "fight", "effects": {"precision": 1}},
	"saga-of-the-great-wolf-fenrisian-ferocity": {"id": "000010661005", "name": "FENRISIAN FEROCITY", "detachment": "saga-of-the-great-wolf", "cp": 1, "turn": "own", "phase": "movement", "effects": {}},
	"saga-of-the-great-wolf-grimnars-command": {"id": "000010661006", "name": "GRIMNAR'S COMMAND", "detachment": "saga-of-the-great-wolf", "cp": 1, "turn": "own", "phase": "command", "effects": {}},
	"saga-of-the-great-wolf-wolf-totems": {"id": "000010661003", "name": "WOLF TOTEMS", "detachment": "saga-of-the-great-wolf", "cp": 1, "turn": "either", "phase": "any", "effects": {}},
	"shadowmark-talon-feint-and-thrust": {"id": "000010467006", "name": "FEINT AND THRUST", "detachment": "shadowmark-talon", "cp": 1, "turn": "own", "phase": "command", "effects": {}},
	"shadowmark-talon-into-darkness": {"id": "000010467002", "name": "INTO DARKNESS", "detachment": "shadowmark-talon", "cp": 1, "turn": "opponent", "phase": "fight", "effects": {}},
	"shadowmark-talon-lay-low-the-tyrants": {"id": "000010467007", "name": "LAY LOW THE TYRANTS", "detachment": "shadowmark-talon", "cp": 1, "turn": "either", "phase": "fight", "effects": {"precision": 1}},
	"shadowmark-talon-murderous-fusillade": {"id": "000010467004", "name": "MURDEROUS FUSILLADE", "detachment": "shadowmark-talon", "cp": 1, "turn": "own", "phase": "shooting", "effects": {}},
	"shadowmark-talon-raptorial-vigilance": {"id": "000010467003", "name": "RAPTORIAL VIGILANCE", "detachment": "shadowmark-talon", "cp": 1, "turn": "opponent", "phase": "movement", "effects": {}},
	"shadowmark-talon-suppressed-weapons": {"id": "000010467005", "name": "SUPPRESSED WEAPONS", "detachment": "shadowmark-talon", "cp": 1, "turn": "own", "phase": "shooting", "effects": {}},
	"wrath-of-the-doomed-death-begets-vengeance": {"id": "000011088002", "name": "DEATH BEGETS VENGEANCE", "detachment": "wrath-of-the-doomed", "cp": 1, "turn": "either", "phase": "any", "effects": {}},
	"wrath-of-the-doomed-no-barrier-to-retribution": {"id": "000011088003", "name": "NO BARRIER TO RETRIBUTION", "detachment": "wrath-of-the-doomed", "cp": 1, "turn": "own", "phase": "movement", "effects": {}},
	"wrath-of-the-doomed-rage-fuelled-response": {"id": "000011088004", "name": "RAGE-FUELLED RESPONSE", "detachment": "wrath-of-the-doomed", "cp": 1, "turn": "opponent", "phase": "shooting", "effects": {}},
}

static func _detachment_for(state: Dictionary, player: int) -> String:
	var assignments: Dictionary = state.get("combat_doctrines", {}).get("detachments", {})
	return str(assignments.get(player, assignments.get(str(player), "")))

static func _detachments_for(state: Dictionary, player: int) -> Array[String]:
	return DetachmentStateScript.owner_detachments(state, player, _detachment_for(state, player))

static func _phase_key(host, state: Dictionary) -> String:
	return host.phase_key(state)

static func _phase_matches(state: Dictionary, phase: String) -> bool:
	return phase == "any" or str(state.get("phase", "")) == phase

static func _used_key(host, state: Dictionary, rule: String, squad: int) -> String:
	return "%s:%d:%s" % [rule, squad, _phase_key(host, state)]

static func _used(host, state: Dictionary, rule: String, squad: int) -> bool:
	return bool(state.get("detachment_stratagems", {}).get("chapter_used", {}).get(_used_key(host, state, rule, squad), false))

static func choices(host, state: Dictionary, player: int) -> Array:
	var result: Array = []
	if not host.enabled(state) or not state.has("stratagems") or not host.A.enabled(state):
		return result
	var detachments := _detachments_for(state, player)
	if detachments.is_empty():
		return result
	for rule: String in STRATAGEMS:
		var meta: Dictionary = STRATAGEMS[rule]
		if str(meta.get("detachment", "")) not in detachments:
			continue
		if not _phase_matches(state, str(meta.get("phase", "any"))):
			continue
		var turn := str(meta.get("turn", "either"))
		if turn == "own" and int(state.get("active", -1)) != player:
			continue
		if turn == "opponent" and int(state.get("active", -1)) == player:
			continue
		for squad: int in state.get("squads", {}):
			if int(state.squads[squad].get("owner", -1)) != player:
				continue
			if _used(host, state, rule, squad):
				continue
			result.append({
				"label": "%s: %s (%d CP)" % [str(meta.get("name", rule)), str(state.squads[squad].get("name", "unit")), int(meta.get("cp", 1))],
				"action": "detachment-stratagem",
				"model": -1,
				"target": squad,
				"value": rule,
				"stratagem": rule,
			})
	return result

static func error(host, state: Dictionary, player: int, squad: int, rule: String) -> String:
	if not STRATAGEMS.has(rule):
		return ""
	if not host.enabled(state) or not state.has("stratagems") or not host.A.enabled(state):
		return "Detachment stratagems are disabled."
	var meta: Dictionary = STRATAGEMS[rule]
	if str(meta.get("detachment", "")) not in _detachments_for(state, player):
		return "%s requires its chapter detachment." % str(meta.get("name", rule))
	if not state.get("squads", {}).has(squad) or int(state.squads[squad].get("owner", -1)) != player:
		return "%s requires a friendly unit." % str(meta.get("name", rule))
	if not _phase_matches(state, str(meta.get("phase", "any"))):
		return "%s cannot be used in this phase." % str(meta.get("name", rule))
	var turn := str(meta.get("turn", "either"))
	if turn == "own" and int(state.get("active", -1)) != player:
		return "%s can only be used in your turn." % str(meta.get("name", rule))
	if turn == "opponent" and int(state.get("active", -1)) == player:
		return "%s can only be used in your opponent's turn." % str(meta.get("name", rule))
	if _used(host, state, rule, squad):
		return "%s has already been used by this unit this phase." % str(meta.get("name", rule))
	return ""

static func apply(host, state: Dictionary, player: int, selected: Dictionary, _roller: Callable = Callable()) -> Dictionary:
	var rule := str(selected.get("stratagem", selected.get("value", "")))
	var failure := error(host, state, player, int(selected.get("target", -1)), rule)
	if not failure.is_empty():
		return {"error": failure}
	var squad := int(selected.get("target", -1))
	var meta: Dictionary = STRATAGEMS[rule]
	var cost := maxi(0, int(meta.get("cp", 1)) - host.A.discount(state, player, squad))
	state.cp[player] = int(state.cp.get(player, 0)) - cost
	host.A.consume_discount(state, player, squad)
	if not state.detachment_stratagems.has("chapter_used"):
		state.detachment_stratagems.chapter_used = {}
	state.detachment_stratagems.chapter_used[_used_key(host, state, rule, squad)] = true
	if not state.detachment_stratagems.has("chapter_buffs"):
		state.detachment_stratagems.chapter_buffs = {}
	state.detachment_stratagems.chapter_buffs[squad] = {
		"rule": rule,
		"effects": meta.get("effects", {}).duplicate(true),
		"owner": player,
		"turn": int(state.get("turn", 0)),
		"phase_key": _phase_key(host, state),
		"phase": str(state.get("phase", "")),
	}
	state.stratagems.uses.append({"player": player, "squad": squad, "stratagem": rule, "phase_key": _phase_key(host, state), "turn": int(state.get("turn", 0))})
	return {"error": "", "message": "%s: %s resolves." % [str(meta.get("name", rule)), str(state.squads[squad].get("name", "unit"))]}

static func buff(state: Dictionary, squad: int) -> Dictionary:
	var record: Variant = state.get("detachment_stratagems", {}).get("chapter_buffs", {}).get(squad, {})
	return record if record is Dictionary else {}

static func buff_active(state: Dictionary, squad: int, kind: String = "") -> bool:
	var record := buff(state, squad)
	if record.is_empty():
		return false
	if int(record.get("turn", -1)) != int(state.get("turn", -2)):
		return false
	if str(record.get("phase", "")) != str(state.get("phase", "")):
		return false
	return kind.is_empty() or str(record.get("kind", "")) == kind

static func effect(state: Dictionary, squad: int, key: String, fallback: Variant = 0) -> Variant:
	var record := buff(state, squad)
	if record.is_empty() or int(record.get("turn", -1)) != int(state.get("turn", -2)):
		return fallback
	if str(record.get("phase", "")) != str(state.get("phase", "")):
		return fallback
	var effects: Dictionary = record.get("effects", {})
	return effects.get(key, fallback)

static func hit_modifier(state: Dictionary, squad: int) -> int:
	return int(effect(state, squad, "hit", 0))

static func wound_modifier(state: Dictionary, squad: int) -> int:
	return int(effect(state, squad, "wound", 0))

static func ap_modifier(state: Dictionary, squad: int) -> int:
	return int(effect(state, squad, "ap", 0))

static func charge_modifier(state: Dictionary, squad: int) -> int:
	return int(effect(state, squad, "charge", 0))

static func hit_reroll(state: Dictionary, squad: int) -> String:
	return str(effect(state, squad, "hit_reroll", "none"))

static func wound_reroll(state: Dictionary, squad: int) -> String:
	return str(effect(state, squad, "wound_reroll", "none"))

static func weapon_keywords(state: Dictionary, squad: int, profile: Dictionary) -> void:
	var effects: Dictionary = buff(state, squad).get("effects", {})
	if effects.is_empty():
		return
	var kws: Dictionary = profile.get("keywords", {})
	if bool(effects.get("sustained", false)):
		kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), 1)
	if bool(effects.get("lethal", false)):
		kws["lethal-hits"] = true
	if bool(effects.get("precision", false)):
		kws["precision"] = true
	if bool(effects.get("lance", false)):
		kws["lance"] = true
	profile["keywords"] = kws

static func fallback_override(state: Dictionary, squad: int, mode: String) -> bool:
	return bool(effect(state, squad, mode, false))

