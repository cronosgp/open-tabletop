extends RefCounted
## Core rules for the Space Marine chapter detachments added after the shared
## Codex detachment table. These helpers expose the detachment rule as state
## queries; the shared Combat Doctrines/Detachment Stratagems system owns the
## full stratagem and enhancement rosters.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "space-marine-chapter-detachments-11e-v1"

const RULES := {
	"black-spear-task-force": "Mission Tactics",
	"deathwatch-support": "Mission Tactics",
	"angelic-inheritors": "Legacy of the Angel",
	"encarmine-speartip": "Wrath of Angels",
	"wrath-of-the-doomed": "Sanguinius' Fury",
	"champions-of-fenris": "The Great Wolf Watches",
	"saga-of-the-great-wolf": "Master of Wolves",
	"saga-of-the-beastslayer": "Legendary Slayers",
	"forgefathers-seekers": "Vulkan's Quest",
	"shadowmark-talon": "Shadow Tactics",
	"ceramite-sentinels": "Adaptive Defence",
	"marshals-household": "Faith-fuelled Resolve",
}

const ROSTER_KEYS := {
	"angelic-inheritors": ["angelic-inheritors-prescient-flash", "angelic-inheritors-blazing-icon", "angelic-inheritors-ordained-sacrifice", "angelic-inheritors-unto-death", "angelic-inheritors-in-the-shadow-of-great-wings", "angelic-inheritors-instant-of-grace", "angelic-inheritors-strike-now-for-glory", "angelic-inheritors-measured-strategist", "angelic-inheritors-focused-fury", "angelic-inheritors-unto-the-burning-skies"],
	"black-spear-task-force": ["black-spear-task-force-the-thief-of-secrets", "black-spear-task-force-the-tome-of-ectoclades", "black-spear-task-force-beacon-angelis", "black-spear-task-force-osseus-key-aura", "black-spear-task-force-armour-of-contempt", "black-spear-task-force-site-to-site-teleportation", "black-spear-task-force-adaptive-tactics", "black-spear-task-force-kraken-rounds", "black-spear-task-force-hellfire-rounds", "black-spear-task-force-dragonfire-rounds"],
	"ceramite-sentinels": ["ceramite-sentinels-castellum-omnivox", "ceramite-sentinels-defensive-mastery", "ceramite-sentinels-spy-skull-data-link", "ceramite-sentinels-honour-indefatigable", "ceramite-sentinels-evasive-repositioning", "ceramite-sentinels-establish-supremacy", "ceramite-sentinels-priority-strike", "ceramite-sentinels-augmented-targeting", "ceramite-sentinels-stand-to-the-end", "ceramite-sentinels-unyielding-might"],
	"champions-of-fenris": ["champions-of-fenris-preyslayer", "champions-of-fenris-a-giant-amongst-giants", "champions-of-fenris-birth-of-a-saga", "champions-of-fenris-heroic-resolve", "champions-of-fenris-champions-guidance"],
	"deathwatch-support": ["deathwatch-support-beacon-angelis", "deathwatch-support-hellfire-rounds", "deathwatch-support-kraken-rounds", "deathwatch-support-dragonfire-rounds", "deathwatch-support-blackstar-extraction"],
	"encarmine-speartip": ["encarmine-speartip-shadow-of-abomination", "encarmine-speartip-angelic-executioner", "encarmine-speartip-inexorable-valour", "encarmine-speartip-judgement-of-the-golden-host", "encarmine-speartip-blinding-blurs-of-vengeance"],
	"forgefathers-seekers": ["forgefathers-seekers-forged-in-battle", "forgefathers-seekers-adamantine-mantle", "forgefathers-seekers-war-tempered-artifice", "forgefathers-seekers-immolator", "forgefathers-seekers-wrath-and-ruin", "forgefathers-seekers-blazing-earth", "forgefathers-seekers-immolation-protocols", "forgefathers-seekers-burning-vengeance", "forgefathers-seekers-crucible-of-battle", "forgefathers-seekers-forged-in-fire"],
	"marshals-household": ["marshals-household-fervent-exemplars", "marshals-household-inheritors-of-sigismund", "marshals-household-slayers-of-abominations", "marshals-household-unsparing-execution", "marshals-household-blade-of-detestation"],
	"saga-of-the-beastslayer": ["saga-of-the-beastslayer-hunters-guile", "saga-of-the-beastslayer-wolf-touched", "saga-of-the-beastslayer-unbridled-feroicity", "saga-of-the-beastslayer-co-ordinated-strike", "saga-of-the-beastslayer-impetuosity"],
	"saga-of-the-great-wolf": ["saga-of-the-great-wolf-chariots-of-the-storm", "saga-of-the-great-wolf-howlmaw", "saga-of-the-great-wolf-skjalds-foretelling", "saga-of-the-great-wolf-grimnars-mark", "saga-of-the-great-wolf-battle-instincts", "saga-of-the-great-wolf-grimnars-command", "saga-of-the-great-wolf-fangs-of-the-pack", "saga-of-the-great-wolf-wolf-totems", "saga-of-the-great-wolf-eye-of-the-pack", "saga-of-the-great-wolf-fenrisian-ferocity"],
	"shadowmark-talon": ["shadowmark-talon-blackwing-shroud", "shadowmark-talon-umbral-raptor", "shadowmark-talon-hunters-instincts", "shadowmark-talon-coronal-susurrant", "shadowmark-talon-lay-low-the-tyrants", "shadowmark-talon-feint-and-thrust", "shadowmark-talon-suppressed-weapons", "shadowmark-talon-murderous-fusillade", "shadowmark-talon-raptorial-vigilance", "shadowmark-talon-into-darkness"],
	"wrath-of-the-doomed": ["wrath-of-the-doomed-instinctive-interception", "wrath-of-the-doomed-on-the-archtraitors-bridge", "wrath-of-the-doomed-death-begets-vengeance", "wrath-of-the-doomed-no-barrier-to-retribution", "wrath-of-the-doomed-rage-fuelled-response"],
}

static func rule_name(detachment: String) -> String:
	return str(RULES.get(detachment, ""))

static func admit_roster(state: Dictionary, detachment: String) -> void:
	for key: Variant in ROSTER_KEYS.get(detachment, []):
		Capabilities.admit(state, str(key), ID)

static func applies(state: Dictionary, squad: int, detachment: String) -> bool:
	var doctrines: Dictionary = state.get("combat_doctrines", {})
	var owner := int(state.get("squads", {}).get(squad, {}).get("owner", -1))
	var selected := str(doctrines.get("detachments", {}).get(owner, doctrines.get("detachments", {}).get(str(owner), "")))
	return DetachmentStateScript.has_detachment(state, owner, detachment, selected)

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	var wanted := keyword.strip_edges().to_upper()
	for unit: Dictionary in _squad_units(state, squad, true):
		for kw: Variant in unit.get("keywords", []):
			if str(kw).replace("’", "'").strip_edges().to_upper() == wanted:
				return true
	return false

static func _squad_units(state: Dictionary, squad: int, alive_only: bool = true) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id_var: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[id_var]
		if int(unit.get("squad", -1)) != squad:
			continue
		if alive_only and int(unit.get("wounds", 0)) <= 0:
			continue
		out.append(unit)
	return out

static func black_spear_tactics(state: Dictionary, squad: int, doctrine: String, target_squad: int) -> bool:
	if not applies(state, squad, "black-spear-task-force") and not applies(state, squad, "deathwatch-support"):
		return false
	if not _squad_has_keyword(state, squad, "KILL TEAM"):
		return false
	match doctrine:
		"devastator":
			return true
		"tactical":
			return true
		"assault":
			return _squad_has_keyword(state, target_squad, "CHARACTER") \
				or _squad_has_keyword(state, target_squad, "INFANTRY") \
				or _squad_has_keyword(state, target_squad, "MONSTER") \
				or _squad_has_keyword(state, target_squad, "VEHICLE")
	return false

static func legacy_of_the_angel_applies(state: Dictionary, squad: int) -> bool:
	return applies(state, squad, "angelic-inheritors") \
		and _squad_has_keyword(state, squad, "BLOOD ANGELS") \
		and _squad_has_keyword(state, squad, "CHARACTER")

static func wrath_of_angels_applies(state: Dictionary, squad: int) -> bool:
	return applies(state, squad, "encarmine-speartip") \
		and _squad_has_keyword(state, squad, "SANGUINARY GUARD")

static func sanguinius_fury_applies(state: Dictionary, squad: int) -> bool:
	return applies(state, squad, "wrath-of-the-doomed") \
		and _squad_has_keyword(state, squad, "DEATH COMPANY")

static func great_wolf_watches_applies(state: Dictionary, squad: int) -> bool:
	return applies(state, squad, "champions-of-fenris") \
		and _squad_has_keyword(state, squad, "ADEPTUS ASTARTES") \
		and _squad_has_keyword(state, squad, "CHARACTER")

static func master_of_wolves_applies(state: Dictionary, squad: int, doctrine: String) -> bool:
	if not applies(state, squad, "saga-of-the-great-wolf"):
		return false
	if not _squad_has_keyword(state, squad, "ADEPTUS ASTARTES"):
		return false
	if _squad_has_keyword(state, squad, "MONSTER") or _squad_has_keyword(state, squad, "VEHICLE"):
		return false
	return doctrine in ["assault", "devastator", "tactical"]

static func legendary_slayers_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not applies(state, squad, "saga-of-the-beastslayer"):
		return false
	if not (_squad_has_keyword(state, squad, "BLOOD CLAWS") \
			or _squad_has_keyword(state, squad, "THUNDERWOLF CAVALRY") \
			or _squad_has_keyword(state, squad, "WULFEN")):
		return false
	return _squad_has_keyword(state, target_squad, "CHARACTER") \
		or _squad_has_keyword(state, target_squad, "MONSTER") \
		or _squad_has_keyword(state, target_squad, "VEHICLE")

static func vulkans_quest_applies(state: Dictionary, squad: int) -> bool:
	return applies(state, squad, "forgefathers-seekers") \
		and _squad_has_keyword(state, squad, "ADEPTUS ASTARTES")

static func shadow_tactics_applies(state: Dictionary, squad: int) -> bool:
	return applies(state, squad, "shadowmark-talon") \
		and _squad_has_keyword(state, squad, "ADEPTUS ASTARTES")

static func shadow_detection_penalty(state: Dictionary, squad: int) -> float:
	if not applies(state, squad, "shadowmark-talon"):
		return 0.0
	if _squad_has_keyword(state, squad, "PHOBOS") or _squad_has_keyword(state, squad, "SCOUT SQUAD"):
		return 3.0
	return 0.0

static func adaptive_defence_applies(state: Dictionary, squad: int) -> bool:
	if not applies(state, squad, "ceramite-sentinels"):
		return false
	if not _squad_has_keyword(state, squad, "ADEPTUS ASTARTES"):
		return false
	return bool(state.get("squads", {}).get(squad, {}).get("entrenched", false))

static func faith_fuelled_resolve_applies(state: Dictionary, squad: int) -> bool:
	return applies(state, squad, "marshals-household") \
		and _squad_has_keyword(state, squad, "SWORD BRETHREN SQUAD")
