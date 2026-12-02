extends RefCounted
## Faction-specific detachment stratagem handlers; the facade script is passed as `host`.
## Every `host.` reference calls back into the facade, which re-exports these functions.

static func enable_gauntlet(host,s: Dictionary) -> void:
	if not host.enabled(s): host.enable(s)
	if "gauntlet-task-force" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("gauntlet-task-force")
	if not s.detachment_stratagems.has("gauntlet_assailed"): s.detachment_stratagems.gauntlet_assailed = {}
	if not s.detachment_stratagems.has("gauntlet_pending"): s.detachment_stratagems.gauntlet_pending = {}
	host.Registry.admit(s, host.COMBINED_DEPLOYMENT, host.ID)
	host.Registry.admit(s, "linebreaker-onslaught", host.ID)
	host.Registry.admit(s, "damocles-class-uplink", host.ID)
	host.Registry.admit(s, host.GAUNTLET_STORM_AND_SECURE, host.ID)
	host.Registry.admit(s, host.GAUNTLET_DUTY_IS_NEVER_DONE, host.ID)
	host.Registry.admit(s, host.GAUNTLET_AGGRESSIVE_DISEMBARKATION, host.ID)



static func gauntlet_enabled(host,s: Dictionary, player: int) -> bool:
	return host.enabled(s) and "gauntlet-task-force" in s.detachment_stratagems.get("modes", []) and host.Doctrines.enabled(s) and player in s.get("combat_doctrines", {}).get("owners", []) and host.Doctrines.detachment_for(s, player) == "gauntlet-task-force"



static func gauntlet_duty_cost(host,s: Dictionary, player: int, squad: int) -> int:
	return maxi(0, 1 - host.A.discount(s, player, squad))



static func gauntlet_aggressive_disembarkation_cost(host,s: Dictionary, player: int, squad: int) -> int:
	return maxi(0, 1 - host.A.discount(s, player, squad))



static func gauntlet_assailed(host,s: Dictionary, attacker_squad: int, target_squad: int) -> bool:
	if not s.squads.has(attacker_squad) or not s.squads.has(target_squad): return false
	var owner := int(s.squads[attacker_squad].get("owner", -1))
	if owner not in [1, 2] or not host.gauntlet_enabled(s, owner) or not host.marine_unit(s, attacker_squad): return false
	if int(s.squads[attacker_squad].get("disembarked_turn", -1)) != int(s.get("turn", -2)): return false
	var marks: Dictionary = s.get("detachment_stratagems", {}).get("gauntlet_assailed", {})
	var player_marks: Dictionary = marks.get(owner, marks.get(str(owner), {}))
	var record: Dictionary = player_marks.get(target_squad, player_marks.get(str(target_squad), {}))
	return int(record.get("turn", -1)) == int(s.get("turn", -2)) and int(s.squads[target_squad].get("owner", -1)) != owner



static func gauntlet_combined_actor(host,s: Dictionary) -> int:
	if not host.enabled(s) or str(s.get("phase", "")) != "shooting": return -1
	var pending: Dictionary = s.get("detachment_stratagems", {}).get("gauntlet_pending", {})
	var player := int(pending.get("player", -1))
	if player not in [1, 2] or player != int(s.get("active", -1)) or str(pending.get("phase_key", "")) != host.phase_key(s) or not host.gauntlet_enabled(s, player): return -1
	for target_value: Variant in pending.get("targets", []):
		if target_value is int and s.squads.has(int(target_value)) and int(s.squads[int(target_value)].get("owner", -1)) != player: return player
	return -1



static func gauntlet_combined_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if host.gauntlet_combined_actor(s) != player: return result
	var pending: Dictionary = s.detachment_stratagems.get("gauntlet_pending", {})
	for target_value: Variant in pending.get("targets", []):
		if not target_value is int: continue
		var target := int(target_value)
		if not s.squads.has(target) or int(s.squads[target].get("owner", -1)) == player: continue
		result.append({"label": "Combined Deployment: mark %s Assailed for the rest of this turn" % str(s.squads[target].get("name", "enemy unit")), "action": "combined-deployment-assail", "model": -1, "target": target, "value": target})
	result.append({"label": "Pass Combined Deployment", "action": "combined-deployment-pass", "model": -1, "target": -1, "value": ""})
	return result



static func resolve_gauntlet_combined(host,s: Dictionary, player: int, target: int) -> Dictionary:
	if host.gauntlet_combined_actor(s) != player: return {"error": "No Combined Deployment target choice is pending for this player."}
	var pending: Dictionary = s.detachment_stratagems.get("gauntlet_pending", {})
	if target not in pending.get("targets", []) or not s.squads.has(target) or int(s.squads[target].get("owner", -1)) == player: return {"error": "Choose one enemy unit hit by the transport's shooting attacks."}
	var marks: Dictionary = s.detachment_stratagems.get("gauntlet_assailed", {}).duplicate(true)
	var player_marks: Dictionary = marks.get(player, marks.get(str(player), {})).duplicate(true)
	player_marks[target] = {"turn": int(s.turn), "source_squad": int(pending.get("attacker", -1))}
	marks[player] = player_marks
	s.detachment_stratagems.gauntlet_assailed = marks
	s.detachment_stratagems.gauntlet_pending = {}
	return {"error": "", "message": "Combined Deployment: %s is Assailed until the end of this turn." % str(s.squads[target].get("name", "Enemy unit"))}



static func pass_gauntlet_combined(host,s: Dictionary, player: int) -> String:
	if host.gauntlet_combined_actor(s) != player: return "No Combined Deployment target choice is pending for this player."
	s.detachment_stratagems.gauntlet_pending = {}
	return ""



static func enable_phobos_shock(host,s: Dictionary) -> void:
	if not host.enabled(s): host.enable(s)
	if "phobos-shock-force" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("phobos-shock-force")
	if not s.detachment_stratagems.has("phobos_strike"): s.detachment_stratagems.phobos_strike = {}
	if not s.detachment_stratagems.has("phobos_umbral"): s.detachment_stratagems.phobos_umbral = {}
	host.Registry.admit(s, host.PHOBOS_STRIKE_FROM_SHADOWS, host.ID)
	host.Registry.admit(s, host.PHOBOS_TRANSHUMAN_REACTIONS, host.ID)
	host.Registry.admit(s, host.PHOBOS_UMBRAL_EVASION, host.ID)



static func enable_phobos_shadow(host,s: Dictionary) -> void:
	if not host.enabled(s): host.enable(s)
	if "phobos-shadow-force" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("phobos-shadow-force")
	if not s.detachment_stratagems.has("mortis_snares"): s.detachment_stratagems.mortis_snares = {}
	host.Registry.admit(s, host.PHOBOS_SHADOW_STRIKE_FROM_SHADOWS, host.ID)
	host.Registry.admit(s, host.PHOBOS_SHADOW_TACTICAL_WITHDRAWAL, host.ID)
	host.Registry.admit(s, host.PHOBOS_SHADOW_MORTIS_SNARES, host.ID)
	host.Registry.admit(s, host.PHOBOS_SHADOW_MASTERS, host.ID)



static func enable_ironstorm(host,s: Dictionary) -> void:
	if not host.enabled(s):
		s.detachment_stratagems = {"implementation": host.ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}}
	if "ironstorm" not in s.detachment_stratagems.modes: s.detachment_stratagems.modes.append("ironstorm")
	for key in ["layered_ceramite", "might_machine_spirit", "headhunter"]:
		if not s.detachment_stratagems.has(key): s.detachment_stratagems[key] = {}
	for ability in [host.IRONSTORM_LAYERED_CERAMITE, host.IRONSTORM_MIGHT, host.IRONSTORM_HEADHUNTER]: host.Registry.admit(s, ability, host.ID)



static func enable_medusa_wrath(host,s: Dictionary) -> void:
	if not host.enabled(s): host.enable(s)
	if "medusa-wrath" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("medusa-wrath")
	if not s.detachment_stratagems.has("spirits_of_iron"): s.detachment_stratagems.spirits_of_iron = {}
	if not s.detachment_stratagems.has("medusa_power_pending"): s.detachment_stratagems.medusa_power_pending = {}
	if not s.detachment_stratagems.has("medusa_power_reactive"): s.detachment_stratagems.medusa_power_reactive = {}
	host.Registry.admit(s, host.MEDUSA_SPIRITS_OF_IRON, host.ID)
	host.Registry.admit(s, host.MEDUSA_VENGEFUL_ANIMUS, host.ID)
	host.Registry.admit(s, host.MEDUSA_METHODICAL_BRUTALITY, host.ID)
	host.Registry.admit(s, host.MEDUSA_UNBOWED_CONVICTION, host.ID)
	host.Registry.admit(s, host.MEDUSA_ANCIENT_FURY, host.ID)
	host.Registry.admit(s, host.MEDUSA_POWER_OF_MACHINE_SPIRIT, host.ID)
	host.Registry.admit(s, host.MEDUSA_ARMOURED_WRATH, host.ID)



static func enable_vow_sworn(host,s: Dictionary) -> void:
	if not host.enabled(s): host.enable(s)
	if "vow-sworn-crusaders" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("vow-sworn-crusaders")
	if not s.detachment_stratagems.has("pious_enmity"): s.detachment_stratagems.pious_enmity = {}
	if not s.detachment_stratagems.has("for_emperors_honour"): s.detachment_stratagems.for_emperors_honour = {}
	if not s.detachment_stratagems.has("spoor_of_unholy"): s.detachment_stratagems.spoor_of_unholy = {}
	if not s.has("devout_push_rolls"): s.devout_push_rolls = {}
	host.Registry.admit(s, host.VOW_PIOUS_ENMITY, host.ID)
	host.Registry.admit(s, host.VOW_FOR_THE_EMPERORS_HONOUR, host.ID)
	host.Registry.admit(s, host.VOW_SPOOR_OF_THE_UNHOLY, host.ID)
	host.Registry.admit(s, host.VOW_DREAD_CRUSADERS, host.ID)
	host.Registry.admit(s, host.VOW_DEVOUT_PUSH, host.ID)
	host.Registry.admit(s, host.VOW_HERESY_BEGETS_RETRIBUTION, host.ID)



static func enable_fist(host,s: Dictionary) -> void:
	if not host.enabled(s): host.enable(s)
	if "fist-of-the-god-emperor" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("fist-of-the-god-emperor")
	for key in ["avowed_destruction", "angels_defiant"]:
		if not s.detachment_stratagems.has(key): s.detachment_stratagems[key] = {}
	for rule in [host.FIST_DOCTRINAL_FLEXIBILITY, host.FIST_ANGELS_DEFIANT, host.FIST_AVOWED_DESTRUCTION]: host.Registry.admit(s, rule, host.ID)
	host.Registry.admit(s, host.FIST_PURGE_AND_SANCTIFY, host.ID)
	host.Registry.admit(s, "righteous-fervour", host.ID)
	host.Registry.admit(s, "oathbound-exemplar", host.ID)



static func enable_inner_circle(host,s: Dictionary) -> void:
	if not host.enabled(s): host.enable(s)
	if "inner-circle-task-force" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("inner-circle-task-force")
	host.Registry.admit(s, host.INNER_CIRCLE_DUTY_UNTO_DEATH, host.ID)
	host.Registry.admit(s, host.INNER_CIRCLE_RELIC_TELEPORTARIUM, host.ID)
	host.Registry.admit(s, host.INNER_CIRCLE_WRATH_OF_THE_LION, host.ID)



static func enable_darkflight(host,s: Dictionary) -> void:
	if not host.enabled(s):
		s.detachment_stratagems = {"implementation": host.ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}, "wings_shadow": {}, "darkflight_skyborne_pending": {}, "skyborne_surveillance": {}, "darkflight_vengeance_pending": {}}
	if "darkflight-pursuit" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("darkflight-pursuit")
	if not s.detachment_stratagems.has("wings_shadow"): s.detachment_stratagems.wings_shadow = {}
	if not s.detachment_stratagems.has("darkflight_skyborne_pending"): s.detachment_stratagems.darkflight_skyborne_pending = {}
	if not s.detachment_stratagems.has("skyborne_surveillance"): s.detachment_stratagems.skyborne_surveillance = {}
	if not s.detachment_stratagems.has("darkflight_vengeance_pending"): s.detachment_stratagems.darkflight_vengeance_pending = {}
	host.Registry.admit(s, host.WINGS_OF_SHADOW, host.ID)
	host.Registry.admit(s, host.SKYBORNE_SURVEILLANCE, host.ID)
	host.Registry.admit(s, host.WE_ARE_VENGEANCE, host.ID)



static func ironstorm_enabled(host,s: Dictionary, player: int) -> bool:
	return host.enabled(s) and "ironstorm" in s.detachment_stratagems.get("modes", []) and host.Doctrines.detachment_for(s, player) == "ironstorm-spearhead" and player in s.get("combat_doctrines", {}).get("owners", [])



static func phobos_shock_detachment_enabled(host,s: Dictionary, player: int) -> bool:
	return host.enabled(s) and "phobos-shock-force" in s.detachment_stratagems.get("modes", []) and host.Doctrines.enabled(s) and host.Doctrines.detachment_for(s, player) == "phobos-shock-force" and player in s.get("combat_doctrines", {}).get("owners", [])



static func phobos_shadow_detachment_enabled(host,s: Dictionary, player: int) -> bool:
	return host.enabled(s) and "phobos-shadow-force" in s.detachment_stratagems.get("modes", []) and host.Doctrines.enabled(s) and host.Doctrines.detachment_for(s, player) == "phobos-shadow-force" and player in s.get("combat_doctrines", {}).get("owners", [])



static func phobos_shadow_strike_enabled(host,s: Dictionary, player: int) -> bool:
	return host.phobos_shadow_detachment_enabled(s, player) and host.Registry.enabled(s, host.PHOBOS_SHADOW_STRIKE_FROM_SHADOWS)



static func phobos_tactical_withdrawal_enabled(host,s: Dictionary, player: int) -> bool:
	return host.phobos_shadow_detachment_enabled(s, player) and host.Registry.enabled(s, host.PHOBOS_SHADOW_TACTICAL_WITHDRAWAL)



static func phobos_mortis_snares_enabled(host,s: Dictionary, player: int) -> bool:
	return host.phobos_shadow_detachment_enabled(s, player) and host.Registry.enabled(s, host.PHOBOS_SHADOW_MORTIS_SNARES)



static func phobos_shadow_masters_enabled(host,s: Dictionary, player: int) -> bool:
	return host.phobos_shadow_detachment_enabled(s, player) and host.Registry.enabled(s, host.PHOBOS_SHADOW_MASTERS)



static func phobos_mortis_snares_objectives(host,s: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not s.squads.has(squad) or host.living(s, squad).is_empty(): return result
	var player := int(s.squads[squad].get("owner", -1))
	var objectives: Array = s.get("mission", {}).get("objectives", [])
	for index in range(objectives.size()):
		var objective: Dictionary = objectives[index]
		if int(objective.get("controller", 0)) != player: continue
		if squad in host.Objectives.controlling_squads(s, objective, Callable(host.Morale, "objective_control")): result.append(index)
	return result



static func _phobos_mortis_snares_available(host,s: Dictionary, player: int, squad: int) -> bool:
	if not host.phobos_mortis_snares_enabled(s, player) or not s.has("stratagems") or not host.A.enabled(s): return false
	if s.phase != "movement" or int(s.active) != player or not s.squads.has(squad): return false
	if int(s.squads[squad].get("owner", -1)) != player or bool(s.squads[squad].get("battle_shocked", false)) or host.living(s, squad).is_empty(): return false
	var keywords: Variant = host.unit_keywords(s, squad)
	if "PHOBOS" not in keywords and "SCOUT SQUAD" not in keywords: return false
	if host.Queue.engaged(s, squad) or s.get("unit_abilities", {}).get("reserves", {}).has(squad): return false
	for model: int in host.living(s, squad):
		if not s.units[model].get("on_battlefield", true): return false
	if host.phobos_mortis_snares_objectives(s, squad).is_empty(): return false
	if int(s.cp.get(player, 0)) < maxi(0, 1 - host.A.discount(s, player, squad)): return false
	for use: Dictionary in s.stratagems.get("uses", []):
		if int(use.get("player", -1)) != player or str(use.get("phase_key", "")) != host.phase_key(s): continue
		if str(use.get("stratagem", "")) == host.PHOBOS_SHADOW_MORTIS_SNARES or int(use.get("squad", -1)) == squad: return false
	return true



static func phobos_mortis_snares_squads(host,s: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	if s.phase != "movement" or int(s.active) != player: return result
	for squad: int in s.squads:
		if host._phobos_mortis_snares_available(s, player, squad): result.append(squad)
	result.sort()
	return result



static func open_mortis_snares_after_move(host,s: Dictionary, moved_squad: int, move_type: String) -> bool:
	if move_type in ["ingress", "setup"] or not host.enabled(s) or not s.has("unit_abilities") or not s.squads.has(moved_squad): return false
	var moved_owner := int(s.squads[moved_squad].get("owner", -1))
	if moved_owner not in [1, 2] or host.living(s, moved_squad).is_empty(): return false
	var objectives: Array = s.get("mission", {}).get("objectives", [])
	var snares_value: Variant = s.detachment_stratagems.get("mortis_snares", {})
	if not snares_value is Dictionary or snares_value.is_empty(): return false
	var snares: Dictionary = snares_value.duplicate(true)
	var triggers: Array[Dictionary] = []
	for objective_index in range(objectives.size()):
		var key := str(objective_index)
		if not snares.has(key) or not objectives[objective_index] is Dictionary: continue
		var snare: Variant = snares[key]
		if not snare is Dictionary: continue
		var snare_owner := int(snare.get("owner", -1))
		if snare_owner == moved_owner or not host.phobos_mortis_snares_enabled(s, snare_owner): continue
		if not host._squad_within_objective(s, moved_squad, objectives[objective_index]): continue
		triggers.append({"objective": objective_index, "owner": snare_owner, "moved_squad": moved_squad})
		snares.erase(key)
	if triggers.is_empty(): return false
	s.detachment_stratagems.mortis_snares = snares
	var resume_window: Dictionary = s.unit_abilities.get("window", {}).duplicate(true)
	for index in range(triggers.size() - 1, -1, -1):
		var trigger: Dictionary = triggers[index]
		resume_window = {"kind": host.PHOBOS_SHADOW_MORTIS_TRIGGER_WINDOW, "owners": [int(trigger.owner)], "objective": int(trigger.objective), "moved_squad": moved_squad, "resume_window": resume_window}
	s.unit_abilities.window = resume_window
	return true



static func mortis_snares_trigger_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != host.PHOBOS_SHADOW_MORTIS_TRIGGER_WINDOW or window.get("owners", []) != [player]: return []
	var objective_index := int(window.get("objective", -1))
	var moved_squad := int(window.get("moved_squad", -1))
	var objectives: Array = s.get("mission", {}).get("objectives", [])
	if objective_index < 0 or objective_index >= objectives.size() or not s.squads.has(moved_squad) or host.living(s, moved_squad).is_empty(): return []
	return [{"label": "Mortis Snares: roll D6 for %s at %s" % [str(s.squads[moved_squad].get("name", "the moving enemy unit")), str(objectives[objective_index].get("name", "the snared objective"))], "action": "mortis-snares-trigger-roll", "model": -1, "target": moved_squad, "value": str(objective_index)}]



static func resolve_mortis_snares_trigger(host,s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != host.PHOBOS_SHADOW_MORTIS_TRIGGER_WINDOW or window.get("owners", []) != [player] or selected.get("action", "") != "mortis-snares-trigger-roll": return {"error": "No Mortis Snares trigger roll is pending for this player."}
	var moved_squad := int(window.get("moved_squad", -1))
	var objective_index := int(window.get("objective", -1))
	var objectives: Array = s.get("mission", {}).get("objectives", [])
	if not s.squads.has(moved_squad) or objective_index < 0 or objective_index >= objectives.size() or int(selected.get("target", -1)) != moved_squad or str(selected.get("value", "")) != str(objective_index): return {"error": "The Mortis Snares trigger no longer matches the moving unit and objective."}
	if not roller.is_valid(): return {"error": "Mortis Snares requires the host's D6."}
	var trigger_roll: Variant = roller.call()
	if not trigger_roll is int or trigger_roll < 1 or trigger_roll > 6: return {"error": "Mortis Snares trigger rolls must be integers from 1 to 6."}
	var record := {"objective": objective_index, "snare_owner": player, "target": moved_squad, "trigger_roll": int(trigger_roll), "damage_roll": 0, "mortal_wounds": 0, "remaining": 0, "allocations": [], "discarded": 0, "stage": "complete" if int(trigger_roll) < 2 else "damage_pending"}
	s.last_mortis_snares = record
	var resume_window: Dictionary = window.get("resume_window", {}).duplicate(true)
	if int(trigger_roll) < 2:
		s.unit_abilities.window = resume_window
		return {"error": "", "message": "Mortis Snares at %s triggered on %d; no mortal wounds. The objective is no longer snared." % [str(objectives[objective_index].get("name", "Objective")), int(trigger_roll)]}
	s.unit_abilities.window = {"kind": host.PHOBOS_SHADOW_MORTIS_DAMAGE_WINDOW, "owners": [player], "objective": objective_index, "moved_squad": moved_squad, "trigger_roll": int(trigger_roll), "resume_window": resume_window}
	return {"error": "", "message": "Mortis Snares at %s triggered on %d; roll the D6 mortal-wound amount." % [str(objectives[objective_index].get("name", "Objective")), int(trigger_roll)]}



static func mortis_snares_damage_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != host.PHOBOS_SHADOW_MORTIS_DAMAGE_WINDOW or window.get("owners", []) != [player]: return []
	var moved_squad := int(window.get("moved_squad", -1))
	if not s.squads.has(moved_squad): return []
	return [{"label": "Mortis Snares: roll D6 mortal wounds for %s" % str(s.squads[moved_squad].get("name", "the moving enemy unit")), "action": "mortis-snares-damage-roll", "model": -1, "target": moved_squad, "value": str(int(window.get("objective", -1)))}]



static func resolve_mortis_snares_damage(host,s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != host.PHOBOS_SHADOW_MORTIS_DAMAGE_WINDOW or window.get("owners", []) != [player] or selected.get("action", "") != "mortis-snares-damage-roll": return {"error": "No Mortis Snares damage roll is pending for this player."}
	var moved_squad := int(window.get("moved_squad", -1))
	if not s.squads.has(moved_squad) or int(selected.get("target", -1)) != moved_squad or str(selected.get("value", "")) != str(int(window.get("objective", -1))): return {"error": "The Mortis Snares damage roll no longer matches the moving unit."}
	if not roller.is_valid(): return {"error": "Mortis Snares requires the host's D6."}
	var damage_roll: Variant = roller.call()
	if not damage_roll is int or damage_roll < 1 or damage_roll > 6: return {"error": "Mortis Snares damage rolls must be integers from 1 to 6."}
	var record: Dictionary = s.get("last_mortis_snares", {}).duplicate(true)
	if int(record.get("target", -1)) != moved_squad or int(record.get("objective", -1)) != int(window.get("objective", -2)) or int(record.get("trigger_roll", 0)) < 2: return {"error": "The Mortis Snares trigger result is missing."}
	record.damage_roll = int(damage_roll)
	record.mortal_wounds = int(damage_roll)
	record.remaining = int(damage_roll)
	record.stage = "allocation"
	s.last_mortis_snares = record
	s.unit_abilities.window = {"kind": host.PHOBOS_SHADOW_MORTIS_MORTAL_WINDOW, "owners": [int(s.squads[moved_squad].get("owner", -1))], "target": moved_squad, "moved_squad": moved_squad, "resume_window": window.get("resume_window", {}).duplicate(true)}
	return {"error": "", "message": "Mortis Snares inflicted %d mortal wounds on %s; the objective is no longer snared." % [int(damage_roll), str(s.squads[moved_squad].get("name", "the moving enemy unit"))]}



static func phobos_shock_enabled(host,s: Dictionary, player: int) -> bool:
	return host.phobos_shock_detachment_enabled(s, player) and host.Registry.enabled(s, host.PHOBOS_STRIKE_FROM_SHADOWS)



static func phobos_transhuman_enabled(host,s: Dictionary, player: int) -> bool:
	return host.phobos_shock_detachment_enabled(s, player) and host.Registry.enabled(s, host.PHOBOS_TRANSHUMAN_REACTIONS)



static func phobos_umbral_enabled(host,s: Dictionary, player: int) -> bool:
	return host.phobos_shock_detachment_enabled(s, player) and host.Registry.enabled(s, host.PHOBOS_UMBRAL_EVASION)



static func medusa_wrath_enabled(host,s: Dictionary, player: int) -> bool:
	var chapters: Dictionary = s.get("marine_chapters", {})
	return host.enabled(s) and "medusa-wrath" in s.detachment_stratagems.get("modes", []) and host.Doctrines.enabled(s) and host.Doctrines.detachment_for(s, player) == "medusa-wrath" and player in s.get("combat_doctrines", {}).get("owners", []) and str(chapters.get(player, chapters.get(str(player), ""))) == "IRON HANDS"



static func armoured_wrath_context(host,s: Dictionary, squad: int) -> Dictionary:
	if not s.squads.has(squad): return {}
	var player := int(s.squads[squad].get("owner", -1))
	if not host.Registry.supported(host.MEDUSA_ARMOURED_WRATH) or not host.A.enabled(s) or not host.medusa_wrath_enabled(s, player) or not host.marine_unit(s, squad): return {}
	var feirros_rerolls := false
	for model: int in s.units:
		var source: Dictionary = s.units[model]
		var source_squad := int(source.get("squad", -1))
		if int(source.get("wounds", 0)) <= 0 or not source.get("on_battlefield", true) or not s.squads.has(source_squad) or int(s.squads[source_squad].get("owner", -1)) != player or host.A.identity(source) != "iron-father-feirros": continue
		if host.G.distance_to_target(s, source, squad) <= 6.0:
			feirros_rerolls = true
			break
	return {"active": true, "full_rerolls": feirros_rerolls}



static func medusa_power_actor(host,s: Dictionary) -> int:
	if s.get("phase", "") != "shooting": return -1
	var pending: Dictionary = s.get("detachment_stratagems", {}).get("medusa_power_pending", {})
	if pending.get("phase_key", "") == host.phase_key(s) and int(pending.get("player", -1)) == 3 - int(s.get("active", -1)):
		for squad_value: Variant in pending.get("targets", []):
			if squad_value is int and host.error(s, int(pending.player), int(squad_value), host.MEDUSA_POWER_OF_MACHINE_SPIRIT).is_empty(): return int(pending.player)
	var reactive: Dictionary = s.get("detachment_stratagems", {}).get("medusa_power_reactive", {})
	var squad := int(reactive.get("squad", -1))
	var attacker := int(reactive.get("attacker", -1))
	if reactive.get("phase_key", "") == host.phase_key(s) and int(reactive.get("player", -1)) == 3 - int(s.get("active", -1)) and s.squads.has(squad) and int(reactive.get("player", -1)) == int(s.squads[squad].get("owner", -2)) and not host.living(s, squad).is_empty() and not host.living(s, attacker).is_empty():
		return int(reactive.player)
	return -1



static func medusa_power_snap_shooting(host,s: Dictionary, squad: int) -> bool:
	if not s.squads.has(squad): return false
	var reactive: Dictionary = s.get("detachment_stratagems", {}).get("medusa_power_reactive", {})
	return reactive.get("phase_key", "") == host.phase_key(s) and int(reactive.get("player", -1)) == int(s.squads[squad].get("owner", -2)) and int(reactive.get("squad", -1)) == squad and not host.Morale.at_half_strength(s, squad)



static func vow_sworn_enabled(host,s: Dictionary, player: int) -> bool:
	return host.enabled(s) and "vow-sworn-crusaders" in s.detachment_stratagems.get("modes", []) and host.Registry.enabled(s, host.VOW_PIOUS_ENMITY) and host.TemplarVows.enabled_for(s, player)



static func pious_enmity_record(host,s: Dictionary, squad: int) -> Dictionary:
	if not host.Registry.enabled(s, host.VOW_PIOUS_ENMITY) or not s.squads.has(squad): return {}
	var record: Dictionary = s.get("detachment_stratagems", {}).get("pious_enmity", {}).get(squad, {})
	return record.duplicate(true) if str(record.get("phase_key", "")) == host.phase_key(s) else {}



static func pious_enmity_active(host,s: Dictionary, squad: int) -> bool:
	return not host.pious_enmity_record(s, squad).is_empty()



static func pious_enmity_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var squad := int(window.get("squad", -1))
	if window.get("kind", "") != host.PIOUS_ENMITY_WINDOW or window.get("owners", []) != [player] or not s.squads.has(squad): return result
	if not host.error(s, player, squad, host.VOW_PIOUS_ENMITY).is_empty(): return result
	var name := str(s.squads[squad].get("name", "Chaplain/Judiciar unit"))
	result.append({"label": "Pious Enmity: re-roll melee Hit rolls of 1 for %s (1 CP)" % name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.VOW_PIOUS_ENMITY, "mode": "hit-ones"})
	result.append({"label": "Pious Enmity: against Monsters/Vehicles, re-roll melee Hit and Wound rolls of 1 for %s (1 CP)" % name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.VOW_PIOUS_ENMITY, "mode": "monster-vehicle-ones"})
	return result



static func open_dread_crusaders_reaction(host,s: Dictionary, attacker_squad: int, target_squad: int, charge_frame_id: String) -> bool:
	if charge_frame_id.is_empty() or not s.has("unit_abilities") or not s.get("unit_abilities", {}).get("window", {}).is_empty() or not s.squads.has(target_squad): return false
	var player := int(s.squads[target_squad].get("owner", -1))
	if player not in [1, 2]: return false
	s.unit_abilities.window = {"kind": host.DREAD_CRUSADERS_WINDOW, "owners": [player], "squad": target_squad, "attacker_squad": attacker_squad, "phase_key": host.phase_key(s), "resolution_frame_id": charge_frame_id}
	if not host.error(s, player, target_squad, host.VOW_DREAD_CRUSADERS, -1, -1, attacker_squad).is_empty():
		s.unit_abilities.window = {}
		return false
	return true



static func dread_crusaders_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var target_squad := int(window.get("squad", -1))
	var attacker_squad := int(window.get("attacker_squad", -1))
	if window.get("kind", "") != host.DREAD_CRUSADERS_WINDOW or not s.squads.has(target_squad) or not s.squads.has(attacker_squad): return result
	var current_result: Dictionary = window.get("current_result", {})
	if not current_result.is_empty():
		if window.get("owners", []) != [player] or int(window.get("decision_owner", -1)) != player or int(current_result.get("squad", -1)) != attacker_squad: return result
		result.append({"label": "Keep %s's Dread Crusaders Battle-shock result" % str(s.squads[attacker_squad].get("name", "charging unit")), "action": "dread-crusaders-roll-decision", "model": -1, "target": target_squad, "value": "keep"})
		if host.MarineEnhancements.leadership_reroll_available(s, attacker_squad): result.append({"label": "%s: re-roll both Leadership dice for %s" % [host.MarineEnhancements.leadership_reroll_name(s, attacker_squad), str(s.squads[attacker_squad].get("name", "charging unit"))], "action": "dread-crusaders-roll-decision", "model": -1, "target": target_squad, "value": "tempered-in-battle"})
		return result
	if window.get("owners", []) != [player] or not host.error(s, player, target_squad, host.VOW_DREAD_CRUSADERS, -1, -1, attacker_squad).is_empty(): return result
	result.append({"label": "Dread Crusaders: %s takes Battle-shock at -1 because it targeted %s (1 CP)" % [str(s.squads[attacker_squad].get("name", "The charging unit")), str(s.squads[target_squad].get("name", "the charge target"))], "action": "detachment-stratagem", "model": -1, "target": target_squad, "value": host.VOW_DREAD_CRUSADERS, "details": {"enemy_squad": attacker_squad}})
	return result



static func resolve_dread_crusaders_roll_decision(host,s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var target_squad := int(window.get("squad", -1))
	var attacker_squad := int(window.get("attacker_squad", -1))
	var charge_frame_id := str(window.get("resolution_frame_id", ""))
	var current_result: Dictionary = window.get("current_result", {}).duplicate(true)
	if window.get("kind", "") != host.DREAD_CRUSADERS_WINDOW or window.get("owners", []) != [player] or int(window.get("decision_owner", -1)) != player or not s.squads.has(target_squad) or not s.squads.has(attacker_squad) or current_result.is_empty() or int(current_result.get("squad", -1)) != attacker_squad:
		return {"error": "No matching Dread Crusaders Leadership decision is pending."}
	if charge_frame_id.is_empty(): return {"error": "The saved Charge continuation for Dread Crusaders is missing."}
	if selected not in host.dread_crusaders_choices(s, player): return {"error": "Choose whether to keep or re-roll the Dread Crusaders Battle-shock result."}
	if str(selected.get("value", "")) == "tempered-in-battle":
		if not host.MarineEnhancements.leadership_reroll_available(s, attacker_squad): return {"error": "No eligible Leadership re-roll applies to this roll."}
		var rerolled: Variant = host.Morale.roll_battle_shock(s, attacker_squad, roller, int(current_result.get("modifier", -1)))
		if not str(rerolled.get("error", "")).is_empty(): return rerolled
		rerolled["source"] = "Dread Crusaders"
		rerolled["rerolled_from"] = current_result.get("rolls", []).duplicate()
		rerolled["reroll_source"] = host.MarineEnhancements.leadership_reroll_name(s, attacker_squad)
		current_result = rerolled
	elif str(selected.get("value", "")) != "keep":
		return {"error": "Choose to keep the current result or use the available Leadership re-roll."}
	var remained_battle_shocked := bool(window.get("was_battle_shocked", false))
	s.squads[attacker_squad].battle_shocked = remained_battle_shocked or not bool(current_result.get("passed", false))
	s.last_morale = [current_result.duplicate(true)]
	var outcome := "is Battle-shocked" if s.squads[attacker_squad].battle_shocked else "passes the test"
	var message := "Dread Crusaders: %s rolls %s at -1 (%d vs Leadership %d) and %s." % [str(s.squads[attacker_squad].get("name", "The charging unit")), str(current_result.get("rolls", [])), int(current_result.get("modified_total", 0)), int(current_result.get("target", 0)), outcome]
	s.unit_abilities.window = {}
	return {"error": "", "resume_charge": true, "charge_frame_id": charge_frame_id, "message": message}



static func phobos_strike_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var squad := int(window.get("squad", -1))
	if window.get("kind", "") != host.PHOBOS_STRIKE_WINDOW or window.get("owners", []) != [player] or not s.squads.has(squad): return result
	var rule: Variant = host.phobos_strike_rule(s, player)
	if not rule.is_empty() and host.error(s, player, squad, rule).is_empty():
		var cost: Variant = maxi(0, 1 - host.A.discount(s, player, squad))
		result.append({"label": "Strike from the Shadows: %s gains +1 Strength and Lethal Hits for this attack (%d CP)" % [str(s.squads[squad].get("name", "Phobos unit")), cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": rule})
	return result



static func ironstorm_vehicle_unit(host,s: Dictionary, squad: int, ignore_detachment_exclusions: bool = false) -> bool:
	if not s.squads.has(squad): return false
	var found := false
	for model: int in host.living(s, squad):
		found = true
		var unit: Dictionary = s.units[model]
		var keywords: Array = unit.get("keywords", [])
		var identity := str(unit.get("definition_id", "")).get_slice(":", 3)
		var source_role: Variant = str(unit.get("source_role", host.MarineProfiles.profile(identity).get("source_role", ""))).to_lower()
		var astartes := str(unit.get("definition_id", "")).begins_with("40kdc:11e:adeptus-astartes:") or "ADEPTUS ASTARTES" in keywords
		if not astartes or "VEHICLE" not in keywords: return false
		if not ignore_detachment_exclusions:
			if "FLY" in keywords or "WALKER" in keywords: return false
			if source_role in ["dedicated transport", "transport"] or identity in host.IRONSTORM_TRANSPORT_IDENTITIES or "DEDICATED TRANSPORT" in keywords: return false
	return found



static func _ironstorm_squad_for_model(host,s: Dictionary, model: int) -> int:
	if not s.units.has(model): return -1
	return int(s.units[model].get("squad", -1))



static func fist_enabled(host,s: Dictionary, player: int) -> bool:
	var chapters: Dictionary = s.get("marine_chapters", {})
	return host.enabled(s) and "fist-of-the-god-emperor" in s.detachment_stratagems.get("modes", []) and host.Doctrines.enabled(s) and player in s.get("combat_doctrines", {}).get("owners", []) and host.Doctrines.detachment_for(s, player) == "fist-of-the-god-emperor" and str(chapters.get(player, chapters.get(str(player), ""))) == "BLACK TEMPLARS" and host.Registry.enabled(s, host.FIST_PURGE_AND_SANCTIFY)



static func darkflight_enabled(host,s: Dictionary, player: int) -> bool:
	if not host.enabled(s) or "darkflight-pursuit" not in s.detachment_stratagems.get("modes", []): return false
	if not host.Doctrines.enabled(s) or player not in s.get("combat_doctrines", {}).get("owners", []) or host.Doctrines.detachment_for(s, player) != "darkflight-pursuit": return false
	var chapters: Dictionary = s.get("marine_chapters", {})
	return str(chapters.get(player, chapters.get(str(player), ""))) == "DARK ANGELS"



static func darkflight_ravenwing_unit(host,s: Dictionary, player: int, squad: int) -> bool:
	if not host.darkflight_enabled(s, player) or not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player: return false
	var keywords: Variant = host.unit_keywords(s, squad)
	return "ADEPTUS ASTARTES" in keywords and "RAVENWING" in keywords and ("FLY" in keywords or "MOUNTED" in keywords)



static func darkflight_ravenwing_fly_unit(host,s: Dictionary, player: int, squad: int) -> bool:
	if not host.darkflight_enabled(s, player) or not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player: return false
	var keywords: Variant = host.unit_keywords(s, squad)
	return "ADEPTUS ASTARTES" in keywords and "RAVENWING" in keywords and "FLY" in keywords



static func armour_stratagem(host,s: Dictionary, player: int) -> String:
	if host.blade_ultramar_enabled(s, player): return host.ULTRAMARINES_ARMOUR
	if host.assault_brethren_enabled(s, player): return host.ASSAULT_ARMOUR
	if host.tactical_brethren_enabled(s, player): return host.TACTICAL_ARMOUR
	if host.devastator_brethren_enabled(s, player): return host.DEVASTATOR_ARMOUR
	if host.gladius_enabled(s, player): return host.ARMOUR
	return ""



static func fist_crusader_unit(host,s: Dictionary, squad: int) -> bool:
	return s.squads.has(squad) and host.CrusaderSurge.is_crusader_squad(s, squad)



static func vengeful_animus_triggered(host,s: Dictionary, player: int, squad: int, model: int = -1) -> bool:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var pending: Dictionary = s.get("pending_deadly_demise", {})
	if window.get("kind", "") != host.VENGEFUL_ANIMUS_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad: return false
	if not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player: return false
	if bool(s.squads[squad].get("battle_shocked", false)): return false
	if pending.is_empty() or int(pending.get("queue_cursor", -1)) >= pending.get("queue", []).size(): return false
	var source := int(pending.queue[int(pending.queue_cursor)])
	if source != int(window.get("source_model", -1)) or not s.units.has(source): return false
	if model >= 0 and model != source: return false
	var unit: Dictionary = s.units[source]
	if int(unit.get("wounds", 1)) > 0 or int(unit.get("owner", -1)) != player or int(unit.get("squad", -1)) != squad: return false
	if not host.living(s, squad).is_empty(): return false
	if host.A.deadly_demise_value(s, source) == null: return false
	var keywords: Variant = host._unit_keywords(s, squad, true)
	return "ADEPTUS ASTARTES" in keywords and "VEHICLE" in keywords



static func ravenwing_unit(host,s: Dictionary, squad: int) -> bool:
	var keywords: Variant = host.unit_keywords(s, squad)
	return s.squads.has(squad) and "ADEPTUS ASTARTES" in keywords and ("RAVENWING" in keywords or "MOUNTED" in keywords or ("VEHICLE" in keywords and "FLY" in keywords))



static func deathwing_unit(host,s: Dictionary, squad: int) -> bool:
	if not s.squads.has(squad): return false
	var keywords: Variant = host.unit_keywords(s, squad)
	if "ADEPTUS ASTARTES" not in keywords: return false
	if "DEATHWING" in keywords or "TERMINATOR" in keywords or "DREADNOUGHT" in keywords: return true
	for model: int in host.living(s, squad):
		if host.AbilityCatalog.identity(s.units[model]) in host.DEATHWING_CONDITIONAL_IDENTITIES: return true
	return false



static func deathwing_or_ravenwing_unit(host,s: Dictionary, squad: int) -> bool:
	return host.deathwing_unit(s, squad) or host.ravenwing_unit(s, squad)



static func inner_circle_enabled(host,s: Dictionary, player: int) -> bool:
	if not host.enabled(s) or not host.Doctrines.enabled(s) or player not in s.get("combat_doctrines", {}).get("owners", []) or not host.Marines.marine_army(s, player): return false
	if "inner-circle-task-force" not in s.detachment_stratagems.get("modes", []) or host.Doctrines.detachment_for(s, player) != "inner-circle-task-force": return false
	var chapters: Dictionary = s.get("marine_chapters", {})
	return str(chapters.get(player, chapters.get(str(player), ""))) == "DARK ANGELS"



static func inner_circle_deathwing_unit(host,s: Dictionary, player: int, squad: int) -> bool:
	if not host.inner_circle_enabled(s, player) or not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player: return false
	var keywords: Variant = host.unit_keywords(s, squad)
	return "ADEPTUS ASTARTES" in keywords and "DEATHWING" in keywords



static func inner_circle_deathwing_reserve(host,s: Dictionary, player: int, squad: int) -> bool:
	if not host.inner_circle_enabled(s, player) or not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player: return false
	var found := false
	var keywords: Array[String] = []
	for model: int in s.units:
		var unit: Dictionary = s.units[model]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0: continue
		found = true
		for keyword: Variant in unit.get("keywords", []):
			var normalized := str(keyword).replace("_", " ").replace("-", " ").strip_edges().to_upper()
			if normalized not in keywords: keywords.append(normalized)
	return found and "ADEPTUS ASTARTES" in keywords and "DEATHWING" in keywords



static func phobos_tactical_withdrawal_squads(host,s: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	if s.phase != "fight" or int(s.active) == player or not host.phobos_tactical_withdrawal_enabled(s, player): return result
	for squad: int in s.squads:
		if host._phobos_tactical_withdrawal_available(s, player, squad): result.append(squad)
	return result



static func _phobos_tactical_withdrawal_available(host,s: Dictionary, player: int, squad: int) -> bool:
	if not host.enabled(s) or not s.has("stratagems") or not host.A.enabled(s) or not host.phobos_tactical_withdrawal_enabled(s, player): return false
	if s.phase != "fight" or int(s.active) == player or not s.squads.has(squad): return false
	if int(s.squads[squad].get("owner", -1)) != player or bool(s.squads[squad].get("battle_shocked", false)) or host.living(s, squad).is_empty(): return false
	var keywords: Variant = host.unit_keywords(s, squad)
	if "PHOBOS" not in keywords and "SCOUT SQUAD" not in keywords: return false
	if host.Queue.engaged(s, squad) or s.get("unit_abilities", {}).get("reserves", {}).has(squad): return false
	if int(s.squads[squad].get("training_cost", 0)) <= 0: return false
	for model: int in host.living(s, squad):
		if not s.units[model].get("on_battlefield", true): return false
	if int(s.cp.get(player, 0)) < maxi(0, 1 - host.A.discount(s, player, squad)): return false
	for use: Dictionary in s.stratagems.get("uses", []):
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == host.phase_key(s) and (str(use.get("stratagem", "")) == host.PHOBOS_SHADOW_TACTICAL_WITHDRAWAL or int(use.get("squad", -1)) == squad): return false
	return true



static func layered_ceramite_triggered(host,s: Dictionary, squad: int) -> bool:
	if not s.squads.has(squad) or not host.ironstorm_vehicle_unit(s, squad, true): return false
	return host.mortal_wound_triggered(s, squad)



static func spirits_of_iron_triggered(host,s: Dictionary, squad: int) -> bool:
	return host.marine_unit(s, squad) and host.mortal_wound_triggered(s, squad)



static func layered_ceramite_choices(host,s: Dictionary, player: int) -> Array:
	var result: Array = []
	if not host.ironstorm_enabled(s, player): return result
	for squad: int in s.squads:
		if host.error(s, player, squad, host.IRONSTORM_LAYERED_CERAMITE).is_empty():
			result.append({"label": "Ironstorm Layered Ceramite: %s gains Feel No Pain 5+ against mortal wounds (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.IRONSTORM_LAYERED_CERAMITE})
	return result



static func spirits_of_iron_choices(host,s: Dictionary, player: int) -> Array:
	var result: Array = []
	if not host.medusa_wrath_enabled(s, player): return result
	for squad: int in s.squads:
		if host.error(s, player, squad, host.MEDUSA_SPIRITS_OF_IRON).is_empty():
			result.append({"label": "Medusa's Wrath Spirits of Iron: %s gains Feel No Pain 5+ against mortal wounds (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.MEDUSA_SPIRITS_OF_IRON})
	return result



static func vengeful_animus_choices(host,s: Dictionary, player: int) -> Array:
	var result: Array = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != host.VENGEFUL_ANIMUS_WINDOW or window.get("owners", []) != [player]: return result
	var squad := int(window.get("squad", -1))
	if host.error(s, player, squad, host.MEDUSA_VENGEFUL_ANIMUS).is_empty():
		result.append({"label": "Medusa's Wrath Vengeful Animus: force Deadly Demise rolls for %s to 6 (1 CP)" % str(s.squads[squad].get("name", "the destroyed Vehicle")), "action": "detachment-stratagem", "model": int(window.get("source_model", -1)), "target": squad, "value": host.MEDUSA_VENGEFUL_ANIMUS})
	return result



static func armour_error(host,s: Dictionary, player: int, squad: int, attacker_squad: int, require_window: bool = false) -> String:
	if not host.enabled(s) or not s.has("stratagems") or not host.A.enabled(s): return "Detachment stratagems are disabled."
	if not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player or host.living(s, squad).is_empty(): return "Choose a living friendly unit."
	if s.squads[squad].get("battle_shocked", false): return "Battle-shocked units cannot receive friendly stratagems."
	var doctrine: Dictionary = s.get("combat_doctrines", {})
	var assault_brethren: Variant = host.assault_brethren_enabled(s, player)
	var tactical_brethren: Variant = host.tactical_brethren_enabled(s, player)
	var devastator_brethren: Variant = host.devastator_brethren_enabled(s, player)
	var gladius: Variant = host.gladius_enabled(s, player)
	var blade_ultramar: Variant = host.blade_ultramar_enabled(s, player)
	if not assault_brethren and not tactical_brethren and not devastator_brethren and not gladius and not blade_ultramar: return "Armour of Contempt requires a supported Adeptus Astartes detachment."
	if s.phase == "shooting":
		if int(s.active) == player: return "Armour of Contempt is used in your opponent's Shooting phase."
	elif s.phase != "fight": return "Armour of Contempt requires the opponent's Shooting phase or the Fight phase."
	for unit_model: int in host.living(s, squad):
		if "ADEPTUS ASTARTES" not in s.units[unit_model].get("keywords", []): return "Armour of Contempt targets a friendly ADEPTUS ASTARTES unit."
	if attacker_squad < 0 or not s.squads.has(attacker_squad) or int(s.squads[attacker_squad].get("owner", -1)) == player or host.living(s, attacker_squad).is_empty(): return "An enemy unit must target this unit."
	if require_window:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != host.ARMOUR_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or int(window.get("attacker_squad", -1)) != attacker_squad: return "No matching Armour of Contempt target decision is pending."
		var declaration: Dictionary = window.get("declaration", {})
		if int(declaration.get("squad", -1)) != attacker_squad or int(declaration.get("player", -1)) != int(s.squads[attacker_squad].owner): return "The enemy attack declaration no longer matches this target."
		var declared_target := false
		for row: Variant in declaration.get("entries", []):
			if row is Dictionary and int(row.get("target", -1)) == squad: declared_target = true
		if not declared_target: return "The declared enemy attack does not target this unit."
	if int(s.cp.get(player, 0)) < maxi(0, 1 - host.A.discount(s, player, squad)): return "This stratagem costs 1 CP; arm an eligible discount first."
	for use: Dictionary in s.stratagems.uses:
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == host.phase_key(s):
			if str(use.get("stratagem", "")) in [host.ARMOUR, host.ASSAULT_ARMOUR, host.TACTICAL_ARMOUR, host.DEVASTATOR_ARMOUR, host.ULTRAMARINES_ARMOUR]: return "Armour of Contempt has already been used this phase."
			if int(use.get("squad", -1)) == squad: return "This unit already received a stratagem this phase."
	return ""



static func use_armour(host,s: Dictionary, player: int, squad: int, attacker_squad: int, roller: Callable = Callable()) -> String:
	var failure: Variant = host.armour_error(s, player, squad, attacker_squad, true)
	if not failure.is_empty(): return failure
	s.cp[player] -= maxi(0, 1 - host.A.discount(s, player, squad))
	host.A.consume_discount(s, player, squad)
	var source_rule: Variant = host.armour_stratagem(s, player)
	s.stratagems.uses.append({"player": player, "squad": squad, "stratagem": source_rule, "phase_key": host.phase_key(s), "turn": s.turn})
	var orbital_error: Variant = host.A.resolve_orbital_comms_array(s, player, squad, source_rule, roller)
	if not orbital_error.is_empty(): return orbital_error
	s.detachment_stratagems.armour[squad] = {"phase_key": host.phase_key(s), "attacker": attacker_squad, "source": source_rule}
	return ""



static func use_umbral_evasion(host,s: Dictionary, player: int, squad: int, roller: Callable = Callable()) -> String:
	var failure: Variant = host.error(s, player, squad, host.PHOBOS_UMBRAL_EVASION)
	if not failure.is_empty(): return failure
	s.cp[player] -= maxi(0, 1 - host.A.discount(s, player, squad))
	host.A.consume_discount(s, player, squad)
	s.stratagems.uses.append({"player": player, "squad": squad, "stratagem": host.PHOBOS_UMBRAL_EVASION, "phase_key": host.phase_key(s), "turn": s.turn})
	var orbital_error: Variant = host.A.resolve_orbital_comms_array(s, player, squad, host.PHOBOS_UMBRAL_EVASION, roller)
	if not orbital_error.is_empty(): return orbital_error
	if not s.detachment_stratagems.has("phobos_umbral"): s.detachment_stratagems.phobos_umbral = {}
	s.detachment_stratagems.phobos_umbral[squad] = {"phase_key": host.phase_key(s)}
	return ""



static func avowed_destruction_active(host,s: Dictionary, squad: int) -> bool:
	if not host.enabled(s) or not s.squads.has(squad) or not host.Registry.enabled(s, host.FIST_AVOWED_DESTRUCTION): return false
	var record: Dictionary = s.get("detachment_stratagems", {}).get("avowed_destruction", {}).get(squad, {})
	return host.fist_enabled(s, int(s.squads[squad].get("owner", -1))) and str(record.get("phase_key", "")) == host.phase_key(s)



static func umbral_evasion_active(host,s: Dictionary, squad: int) -> bool:
	if not s.squads.has(squad): return false
	var player := int(s.squads[squad].get("owner", -1))
	return host.phobos_umbral_enabled(s, player) and s.detachment_stratagems.get("phobos_umbral", {}).get(squad, {}).get("phase_key", "") == host.phase_key(s)



static func in_sacrifice_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not host._in_sacrifice_reaction_safe(s): return result
	for record_value: Variant in s.get("detachment_stratagems", {}).get("wrath_destroyed", []):
		if not record_value is Dictionary: continue
		var record: Dictionary = record_value
		if int(record.get("owner", -1)) != player or str(record.get("phase_key", "")) != host.phase_key(s): continue
		var squad := int(record.get("squad", -1))
		var model := int(record.get("model", -1))
		for objective in host._in_sacrifice_objectives(s, record, player):
			if not host.error(s, player, squad, host.IN_SACRIFICE, model, objective).is_empty(): continue
			var marker_name := str(s.get("mission", {}).get("objectives", [])[objective].get("name", "Objective %d" % (objective + 1)))
			result.append({"label": "Wrath of the Rock In Sacrifice, Victory: %s secures %s (1 CP)" % [str(s.squads[squad].get("name", "Destroyed unit")), marker_name],
				"action": "detachment-stratagem", "model": model, "target": squad, "value": host.IN_SACRIFICE, "details": {"objective": objective}})
	return result



static func darkflight_vengeance_actor(host,s: Dictionary) -> int:
	if not host.enabled(s) or s.phase != "shooting": return -1
	var pending: Dictionary = s.detachment_stratagems.get("darkflight_vengeance_pending", {})
	if str(pending.get("phase_key", "")) != host.phase_key(s): return -1
	var player := int(pending.get("player", -1))
	if player not in [1, 2] or player == int(s.active): return -1
	for squad_value: Variant in pending.get("targets", []):
		if squad_value is int and s.squads.has(int(squad_value)) and host.error(s, player, int(squad_value), host.WE_ARE_VENGEANCE).is_empty(): return player
	return -1



static func darkflight_skyborne_actor(host,s: Dictionary) -> int:
	if not host.enabled(s) or s.phase != "shooting": return -1
	var pending: Dictionary = s.detachment_stratagems.get("darkflight_skyborne_pending", {})
	if str(pending.get("phase_key", "")) != host.phase_key(s): return -1
	var player := int(pending.get("player", -1))
	if player not in [1, 2] or player != int(s.active): return -1
	return player



static func darkflight_skyborne_targets(host,s: Dictionary, player: int, source_squad: int) -> Array[int]:
	var result: Array[int] = []
	if not s.squads.has(source_squad) or not host.darkflight_ravenwing_fly_unit(s, player, source_squad): return result
	var observers: Variant = host.G.alive(s, source_squad)
	for enemy_squad_value: Variant in s.squads.keys():
		if not enemy_squad_value is int: continue
		var enemy_squad := int(enemy_squad_value)
		if int(s.squads[enemy_squad].get("owner", -1)) == player or host.G.alive(s, enemy_squad).is_empty(): continue
		for observer: int in observers:
			var sight: Variant = host.Terrain.targeting(s, observer, enemy_squad)
			if bool(sight.get("visible", false)) and float(sight.get("distance", INF)) <= 6.001:
				result.append(enemy_squad)
				break
	return result



static func darkflight_skyborne_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if host.darkflight_skyborne_actor(s) != player: return result
	var pending: Dictionary = s.detachment_stratagems.get("darkflight_skyborne_pending", {})
	var squad := int(pending.get("squad", -1))
	if not s.squads.has(squad): return result
	if not host.error(s, player, squad, host.SKYBORNE_SURVEILLANCE).is_empty(): return result
	var targets: Variant = host.darkflight_skyborne_targets(s, player, squad)
	var names: Array[String] = []
	for enemy: int in targets: names.append(str(s.squads[enemy].get("name", "enemy unit")))
	var affected := ", ".join(names) if not names.is_empty() else "no visible enemy units within 6 inches"
	result.append({"label": "Skyborne Surveillance: %s marks %s (+3 detection this phase; %d CP)" % [str(s.squads[squad].get("name", "Ravenwing unit")), affected, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.SKYBORNE_SURVEILLANCE})
	return result



static func decline_darkflight_skyborne(host,s: Dictionary, player: int) -> String:
	if host.darkflight_skyborne_actor(s) != player: return "No Skyborne Surveillance decision is pending for this player."
	s.detachment_stratagems.darkflight_skyborne_pending = {}
	return ""



static func darkflight_vengeance_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if host.darkflight_vengeance_actor(s) != player: return result
	var pending: Dictionary = s.detachment_stratagems.get("darkflight_vengeance_pending", {})
	for squad_value: Variant in pending.get("targets", []):
		if not squad_value is int: continue
		var squad := int(squad_value)
		if not host.error(s, player, squad, host.WE_ARE_VENGEANCE).is_empty(): continue
		result.append({"label": "We Are Vengeance: move %s up to D3+3 inches (%d CP)" % [str(s.squads[squad].get("name", "Ravenwing unit")), maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.WE_ARE_VENGEANCE})
	return result



static func decline_darkflight_vengeance(host,s: Dictionary, player: int) -> String:
	if host.darkflight_vengeance_actor(s) != player: return "No We Are Vengeance decision is pending for this player."
	s.detachment_stratagems.darkflight_vengeance_pending = {}
	return ""



static func decline_in_sacrifice(host,s: Dictionary, player: int, squad: int, model: int) -> String:
	if not host._in_sacrifice_reaction_safe(s): return "Resolve the current destruction and reaction choices first."
	var record: Variant = host._in_sacrifice_record(s, player, squad, model)
	if record.is_empty(): return "No In Sacrifice, Victory decision is pending for this destroyed unit."
	host._remove_in_sacrifice_record(s, record)
	return ""



static func clear_expired_in_sacrifice(host,s: Dictionary) -> void:
	if not host.enabled(s): return
	var records: Array = s.detachment_stratagems.get("wrath_destroyed", [])
	var current_phase: Variant = host.phase_key(s)
	for index in range(records.size() - 1, -1, -1):
		var record: Variant = records[index]
		if not record is Dictionary or str(record.get("phase_key", "")) != current_phase: records.remove_at(index)
	s.detachment_stratagems.wrath_destroyed = records



static func transhuman_swiftness_choices(host,s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if not host.enabled(s) or window.get("kind", "") != "counter" or window.get("owners", []) != [player]: return result
	for squad: int in s.squads:
		if host.error(s, player, squad, host.TRANSHUMAN_SWIFTNESS).is_empty():
			var cost: Variant = maxi(0, 1 - host.A.discount(s, player, squad))
			result.append({"label": "Transhuman Swiftness: %s gains Fights First and must fight next (%d CP)" % [str(s.squads[squad].get("name", "Tacticus unit")), cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.TRANSHUMAN_SWIFTNESS})
	return result



static func inner_circle_duty_modifier(host,s: Dictionary, squad: int, destroyed_model: int = -1) -> int:
	if not s.squads.has(squad): return 0
	var player := int(s.squads[squad].get("owner", -1))
	var objective_index: Variant = host.VowedTarget.selected_objective(s, player)
	var objectives: Array = s.get("mission", {}).get("objectives", [])
	if objective_index < 0 or objective_index >= objectives.size() or not objectives[objective_index] is Dictionary: return 0
	var objective: Dictionary = objectives[objective_index]
	var friendly_models: Variant = host.living(s, squad)
	if s.units.has(destroyed_model) and int(s.units[destroyed_model].get("squad", -1)) == squad and s.units[destroyed_model].get("on_battlefield", true) and destroyed_model not in friendly_models:
		friendly_models.append(destroyed_model)
	if friendly_models.is_empty(): return 0
	for enemy_squad: int in s.squads:
		if int(s.squads[enemy_squad].get("owner", -1)) == player: continue
		for enemy_model: int in host.living(s, enemy_squad):
			if not host.Objectives.in_range(s.units[enemy_model], objective): continue
			for friendly_model: int in friendly_models:
				if host.G.within_engagement(s.units[friendly_model], s.units[enemy_model]): return 1
	return 0



static func _record_medusa_power_trigger(host,s: Dictionary, attacker: int, prepared: Dictionary) -> void:
	if s.phase != "shooting" or not s.squads.has(attacker): return
	var firing_player := int(s.squads[attacker].get("owner", -1))
	if int(s.active) != firing_player or not bool(s.squads[attacker].get("shot", false)): return
	var reacting_player := 3 - firing_player
	if not host.A.enabled(s) or not host.medusa_wrath_enabled(s, reacting_player) or not host.Registry.supported(host.MEDUSA_POWER_OF_MACHINE_SPIRIT): return
	var eligible_targets: Array[int] = []
	var batches: Array = prepared.get("batches", [])
	for batch_value: Variant in batches:
		if not batch_value is Dictionary: continue
		var batch: Dictionary = batch_value
		var target := int(batch.get("target", -1))
		var context: Variant = batch.get("context", {})
		if not context is Dictionary or not context.get("target_engaged", true): continue
		if not s.squads.has(target) or int(s.squads[target].get("owner", -1)) != reacting_player or host.living(s, target).is_empty(): continue
		if not host.marine_unit(s, target) or "VEHICLE" not in host.unit_keywords(s, target) or target in eligible_targets: continue
		eligible_targets.append(target)
	if not eligible_targets.is_empty():
		s.detachment_stratagems.medusa_power_pending = {"phase_key": host.phase_key(s), "player": reacting_player, "attacker": attacker, "targets": eligible_targets}



static func _dark_angels_unit(host,s: Dictionary, player: int, squad: int) -> bool:
	if not s.get("squads", {}).has(squad) or int(s.squads[squad].get("owner", -1)) != player: return false
	var adeptus_astartes := false
	var explicit_dark_angels := false
	for model: int in s.get("units", {}):
		var unit: Dictionary = s.units[model]
		if int(unit.get("squad", -1)) != squad or int(unit.get("owner", -1)) != player: continue
		var model_keywords: Array = unit.get("keywords", [])
		if "ADEPTUS ASTARTES" in model_keywords: adeptus_astartes = true
		if "DARK ANGELS" in model_keywords: explicit_dark_angels = true
	if not adeptus_astartes: return false
	if explicit_dark_angels: return true
	var chapters: Dictionary = s.get("marine_chapters", {})
	if str(chapters.get(player, chapters.get(str(player), ""))) == "DARK ANGELS": return true
	for model: int in s.units:
		if int(s.units[model].get("owner", -1)) == player and "DARK ANGELS" in s.units[model].get("keywords", []): return true
	return false



static func _destroyed_deathwing_or_ravenwing_unit(host,s: Dictionary, squad: int, model: int) -> bool:
	if not s.squads.has(squad) or not s.units.has(model): return false
	var unit: Dictionary = s.units[model]
	if not host._has_keyword(unit, "ADEPTUS ASTARTES"): return false
	var ravenwing: Variant = host._has_keyword(unit, "RAVENWING") or host._has_keyword(unit, "MOUNTED") or (host._has_keyword(unit, "VEHICLE") and host._has_keyword(unit, "FLY"))
	var deathwing: Variant = host._has_keyword(unit, "DEATHWING") or host._has_keyword(unit, "TERMINATOR") or host._has_keyword(unit, "DREADNOUGHT") or host.AbilityCatalog.identity(unit) in host.DEATHWING_CONDITIONAL_IDENTITIES
	return ravenwing or deathwing



static func _in_sacrifice_record(host,s: Dictionary, player: int, squad: int, model: int) -> Dictionary:
	var raw_records: Variant = s.get("detachment_stratagems", {}).get("wrath_destroyed", [])
	if not raw_records is Array: return {}
	for record_value: Variant in raw_records:
		if not record_value is Dictionary: continue
		var record: Dictionary = record_value
		if int(record.get("owner", -1)) != player or int(record.get("squad", -1)) != squad or int(record.get("model", -1)) != model or str(record.get("phase_key", "")) != host.phase_key(s): continue
		return record
	return {}



static func _in_sacrifice_objectives(host,s: Dictionary, record: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	var in_range_value: Variant = record.get("objectives_in_range", [])
	var previous_value: Variant = record.get("previously_controlled", [])
	if not in_range_value is Array or not previous_value is Array: return result
	var objectives: Array = s.get("mission", {}).get("objectives", [])
	for index in range(objectives.size()):
		# The unit must be near an objective when destroyed, but the marker it
		# secures can be a different one it controlled at the end of the prior phase.
		if index in previous_value or (index in in_range_value and not host._enemy_non_aircraft_in_range(s, player, objectives[index])): result.append(index)
	return result



static func _in_sacrifice_reaction_safe(host,s: Dictionary) -> bool:
	if not host.enabled(s) or not s.has("stratagems") or s.get("phase", "") not in ["command", "movement", "shooting", "charge", "fight"]: return false
	for field: String in ["pending_attack", "pending_hazard", "pending_deadly_demise", "pending_move", "pending_contact"]:
		var pending_value: Variant = s.get(field, {})
		if typeof(pending_value) != TYPE_DICTIONARY or not pending_value.is_empty(): return false
	var abilities_value: Variant = s.get("unit_abilities", {})
	if typeof(abilities_value) != TYPE_DICTIONARY: return false
	var abilities: Dictionary = abilities_value
	if typeof(abilities.get("window", {})) != TYPE_DICTIONARY or not abilities.get("window", {}).is_empty(): return false
	if typeof(abilities.get("transport_window", {})) != TYPE_DICTIONARY or not abilities.get("transport_window", {}).is_empty(): return false
	var core_value: Variant = s.get("core_reactions", {})
	if typeof(core_value) != TYPE_DICTIONARY: return false
	for field: String in ["overwatch", "heroic"]:
		if typeof(core_value.get(field, {})) != TYPE_DICTIONARY or not core_value.get(field, {}).is_empty(): return false
	var stratagem_value: Variant = s.get("stratagems", {})
	if typeof(stratagem_value) != TYPE_DICTIONARY or typeof(stratagem_value.get("pending", {})) != TYPE_DICTIONARY or not stratagem_value.get("pending", {}).is_empty(): return false
	var reanimation_value: Variant = s.get("reanimation", {})
	if typeof(reanimation_value) != TYPE_DICTIONARY or typeof(reanimation_value.get("pending", {})) != TYPE_DICTIONARY or not reanimation_value.get("pending", {}).is_empty(): return false
	var morale_value: Variant = s.get("command_battle_shock", {})
	if typeof(morale_value) != TYPE_DICTIONARY or typeof(morale_value.get("pending", {})) != TYPE_DICTIONARY or not morale_value.get("pending", {}).is_empty(): return false
	return true



static func _remove_in_sacrifice_record(host,s: Dictionary, record_to_remove: Dictionary) -> void:
	var records: Array = s.get("detachment_stratagems", {}).get("wrath_destroyed", [])
	for index in range(records.size()):
		var record: Variant = records[index]
		if record is Dictionary and int(record.get("model", -1)) == int(record_to_remove.get("model", -1)) and int(record.get("squad", -1)) == int(record_to_remove.get("squad", -1)) and str(record.get("phase_key", "")) == str(record_to_remove.get("phase_key", "")):
			records.remove_at(index)
			break
	s.detachment_stratagems.wrath_destroyed = records



static func decline_medusa_power(host,s: Dictionary, player: int) -> String:
	var pending: Dictionary = s.get("detachment_stratagems", {}).get("medusa_power_pending", {})
	if pending.get("phase_key", "") != host.phase_key(s) or int(pending.get("player", -1)) != player: return "No Power of the Machine Spirit reaction is pending."
	s.detachment_stratagems.medusa_power_pending = {}
	return ""



static func phobos_strike_rule(host,s: Dictionary, player: int) -> String:
	if host.phobos_shock_enabled(s, player): return host.PHOBOS_STRIKE_FROM_SHADOWS
	if host.phobos_shadow_strike_enabled(s, player): return host.PHOBOS_SHADOW_STRIKE_FROM_SHADOWS
	return ""



static func phobos_unit_hidden(host,s: Dictionary, squad: int) -> bool:
	var models: Variant = host.living(s, squad)
	if models.is_empty(): return false
	for model: int in models:
		if not host.Terrain.hidden(s, model): return false
	return true



static func phobos_strike_active(host,s: Dictionary, squad: int) -> bool:
	if not s.get("squads", {}).has(squad): return false
	var record: Dictionary = s.get("detachment_stratagems", {}).get("phobos_strike", {}).get(squad, {})
	var owner := int(s.squads[squad].get("owner", -1))
	return not host.phobos_strike_rule(s, owner).is_empty() and record.get("phase_key", "") == host.phase_key(s)



static func gauntlet_storm_and_secure_objectives(host,s: Dictionary, transport_squad: int) -> Array[int]:
	var result: Array[int] = []
	if not s.squads.has(transport_squad) or host.living(s, transport_squad).is_empty(): return result
	var player := int(s.squads[transport_squad].get("owner", -1))
	var carries_battleline := false
	for transport_model: int in host.living(s, transport_squad):
		var transport: Dictionary = s.units[transport_model]
		if not transport.get("on_battlefield", true) or not host._has_keyword(transport, "TRANSPORT"): continue
		var transport_profile_value: Variant = transport.get("transport_profile", {})
		if not transport_profile_value is Dictionary: continue
		var transport_profile: Dictionary = transport_profile_value
		if transport_profile.is_empty(): continue
		if not host._has_keyword(transport, "ADEPTUS ASTARTES"): continue
		for passenger_squad: int in s.squads:
			var passenger: Dictionary = s.squads[passenger_squad]
			if int(passenger.get("owner", -1)) != player or int(passenger.get("embarked_in", -1)) != transport_model: continue
			if host.living(s, passenger_squad).is_empty() or not host.marine_unit(s, passenger_squad): continue
			if "BATTLELINE" in host.unit_keywords(s, passenger_squad):
				carries_battleline = true
				break
		if carries_battleline: break
	if carries_battleline:
		result = host.stand_unyielding_objectives(s, transport_squad)
	return result



static func gauntlet_storm_and_secure_squads(host,s: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	if not host.gauntlet_enabled(s, player) or not host.Registry.supported(host.GAUNTLET_STORM_AND_SECURE) or not s.has("stratagems") or s.phase != "movement" or int(s.active) != player: return result
	var phase_used := false
	for use: Dictionary in s.stratagems.get("uses", []):
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == host.phase_key(s):
			if str(use.get("stratagem", "")) == host.GAUNTLET_STORM_AND_SECURE:
				phase_used = true
				break
	if phase_used: return result
	for squad: int in s.squads:
		if int(s.squads[squad].get("owner", -1)) != player or bool(s.squads[squad].get("battle_shocked", false)) or host.living(s, squad).is_empty(): continue
		if int(s.cp.get(player, 0)) < maxi(0, 1 - host.A.discount(s, player, squad)): continue
		var unit_used := false
		for use: Dictionary in s.stratagems.get("uses", []):
			if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == host.phase_key(s) and int(use.get("squad", -1)) == squad:
				unit_used = true
				break
		if unit_used: continue
		if host.gauntlet_storm_and_secure_objectives(s, squad).is_empty(): continue
		result.append(squad)
	result.sort()
	return result
