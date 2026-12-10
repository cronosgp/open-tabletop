extends RefCounted
## Reaction, movement-trigger, destroyed/revive, and placement handlers extracted from detachment_stratagems.gd; facade passed as `host`.

static func adamantine_targets(host, s: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not s.squads.has(squad): return result
	for enemy: int in s.squads:
		if s.squads[enemy].owner == s.squads[squad].owner: continue
		var engaged := false
		for source: int in host.G.alive(s, squad):
			for target: int in host.G.alive(s, enemy):
				if host.G.within_engagement(s.units[source], s.units[target]):
					engaged = true
					break
			if engaged: break
		if engaged: result.append(enemy)
	result.sort()
	return result

static func adamantine_pending(host, s: Dictionary) -> Dictionary:
	return s.get("detachment_stratagems", {}).get("adamantine_pending", {})

static func adamantine_decision_choices(host, s: Dictionary, player: int) -> Array[Dictionary]:
	var pending: Dictionary = host.adamantine_pending(s)
	var result: Array[Dictionary] = []
	var current: Dictionary = pending.get("current_result", {})
	var target := int(current.get("squad", -1))
	if pending.is_empty() or current.is_empty() or int(pending.get("decision_owner", -1)) != player or not s.squads.has(target): return result
	var source: String = str(pending.get("source", host.ADAMANTINE_TERROR))
	var source_name: String = "Suppression Volleys" if source == host.GRAVIS_SIEGE_SUPPRESSION_VOLLEYS else "Adamantine Terror"
	result.append({"label": "Keep %s's current result for %s" % [source_name, s.squads[target].name], "action": "adamantine-terror-decision", "model": -1, "target": target, "value": "keep"})
	if host.MarineEnhancements.leadership_reroll_available(s, target):
		result.append({"label": "%s: re-roll both Leadership dice for %s (free)" % [host.MarineEnhancements.leadership_reroll_name(s, target), s.squads[target].name], "action": "adamantine-terror-decision", "model": -1, "target": target, "value": "tempered-in-battle"})
	return result

static func _apply_adamantine_result(host, s: Dictionary, pending: Dictionary, result: Dictionary, was_battle_shocked: bool) -> void:
	var target := int(result.get("squad", -1))
	s.squads[target].battle_shocked = was_battle_shocked or not bool(result.get("passed", false))
	result["source"] = str(pending.get("source", host.ADAMANTINE_TERROR))
	result["modifier"] = -1
	result["modified_total"] = int(result.rolls[0]) + int(result.rolls[1]) - 1
	result["phase_key"] = host.phase_key(s)
	pending.results.append(result.duplicate(true))
	var targets: Array = pending.get("targets", [])
	if not targets.is_empty() and int(targets[0]) == target: targets.pop_front()
	pending.targets = targets
	pending.erase("current_result")
	pending.erase("was_battle_shocked")
	pending.erase("decision_owner")

static func _pump_adamantine(host, s: Dictionary, roller: Callable) -> Dictionary:
	var pending: Dictionary = host.adamantine_pending(s)
	while not pending.is_empty() and not pending.get("targets", []).is_empty():
		var target := int(pending.targets[0])
		var result: Variant = host.Morale.roll_battle_shock(s, target, roller, -1)
		if not result.error.is_empty(): return result
		if host.MarineEnhancements.leadership_reroll_available(s, target):
			result["source"] = str(pending.get("source", host.ADAMANTINE_TERROR))
			result["modified_total"] = int(result.rolls[0]) + int(result.rolls[1]) - 1
			pending.current_result = result.duplicate(true)
			pending.was_battle_shocked = bool(s.squads[target].battle_shocked)
			pending.decision_owner = int(s.squads[target].owner)
			var source_name: String = "Suppression Volleys" if str(pending.get("source", host.ADAMANTINE_TERROR)) == host.GRAVIS_SIEGE_SUPPRESSION_VOLLEYS else "Adamantine Terror"
			return {"error": "", "pending_reroll": true, "message": "%s Leadership result is waiting for the target unit's controller." % source_name}
		host._apply_adamantine_result(s, pending, result, bool(s.squads[target].battle_shocked))
	var completed_results: Array = []
	if not pending.is_empty():
		completed_results = pending.get("results", []).duplicate(true)
		var source: String = str(pending.get("source", host.ADAMANTINE_TERROR))
		if source == host.ADAMANTINE_TERROR:
			s.detachment_stratagems.last_adamantine_terror = completed_results.duplicate(true)
			s.last_adamantine_terror = completed_results.duplicate(true)
		else:
			s.detachment_stratagems.last_suppression_volleys = completed_results.duplicate(true)
		s.last_morale = completed_results.duplicate(true)
		s.detachment_stratagems.erase("adamantine_pending")
	var messages: Array[String] = []
	for result: Dictionary in completed_results:
		messages.append("%s %s (-1 = %d vs Leadership %d): %s" % [s.squads[int(result.squad)].name, str(result.rolls), int(result.modified_total), int(result.target), "passed" if result.passed else "Battle-shocked"])
	var source_name: String = "Suppression Volleys" if not completed_results.is_empty() and str(completed_results[0].get("source", "")) == host.GRAVIS_SIEGE_SUPPRESSION_VOLLEYS else "Adamantine Terror"
	return {"error": "", "message": source_name + ": " + "; ".join(messages) + "."}

static func resolve_adamantine_decision(host, s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	var choices: Array[Dictionary] = host.adamantine_decision_choices(s, player)
	if selected not in choices: return {"error": "Choose a current detachment Battle-shock result decision."}
	var pending: Dictionary = host.adamantine_pending(s)
	var current: Dictionary = pending.get("current_result", {}).duplicate(true)
	var target := int(current.get("squad", -1))
	var was_battle_shocked := bool(pending.get("was_battle_shocked", false))
	var result: Dictionary
	if selected.value == "tempered-in-battle":
		if not host.MarineEnhancements.leadership_reroll_available(s, target): return {"error": "No eligible Leadership re-roll applies to this Battle-shock roll."}
		result = host.Morale.roll_battle_shock(s, target, roller, -1)
		if not result.error.is_empty(): return result
		result["rerolled_from"] = current.get("rolls", []).duplicate()
	else:
		result = current
	host._apply_adamantine_result(s, pending, result, was_battle_shocked)
	return host._pump_adamantine(s, roller)

static func adamantine_squads(host, s: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	if not host.enabled(s) or not s.has("stratagems") or not host.A.enabled(s) or s.phase != "fight": return result
	if "ironclad-champions" not in s.detachment_stratagems.get("modes", []) or not s.get("combat_doctrines", {}).get("ironclad_champions", false) or player not in s.get("combat_doctrines", {}).get("owners", []): return result
	for squad: int in s.squads:
		if s.squads[squad].owner != player or s.squads[squad].battle_shocked or not host.Doctrines.enduring_vengeance(s, squad): continue
		if host.adamantine_targets(s, squad).is_empty(): continue
		if s.cp.get(player, 0) < maxi(0, 1 - host.A.discount(s, player, squad)): continue
		var available := true
		for use: Dictionary in s.stratagems.uses:
			if use.player == player and use.phase_key == host.phase_key(s) and (use.stratagem == host.ADAMANTINE_TERROR or use.squad == squad): available = false
		if available: result.append(squad)
	return result


static func hold_destroyed(host, s: Dictionary, model: int, roller: Callable) -> Dictionary:
	if not s.units.has(model): return {"error": "", "held": false}
	var unit: Dictionary = s.units[model]
	if unit.wounds > 0 or unit.get("lingering", false): return {"error": "", "held": false}
	var current_abilities: Dictionary = s.get("unit_abilities", {})
	var identity := str(unit.get("definition_id", "")).get_slice(":", 3)
	var squad := int(unit.get("squad", -1))
	var Cryptothralls = load("res://scripts/edition_11/necron_cryptothralls.gd")
	var systematic: Dictionary = Cryptothralls.hold_destroyed(s, model, roller)
	if not str(systematic.get("error", "")).is_empty() or bool(systematic.get("held", false)) or systematic.has("roll"): return systematic
	if current_abilities.get("implementation", "") == host.A.ID and host._has_keyword(unit, "WULFEN") and unit.get("on_battlefield", true) and not unit.get("murder_maker_used", false) and s.phase == "fight" and s.squads.has(squad) and not s.squads[squad].fought and int(s.get("fight_selected", -1)) != squad:
		var murderfang_nearby := false
		for source_squad: int in s.squads:
			if int(s.squads[source_squad].get("owner", -1)) != int(unit.get("owner", -2)) or not host.A.has(s, source_squad, "murder-maker"): continue
			for source_model: int in host.living(s, source_squad):
				if str(s.units[source_model].get("definition_id", "")).get_slice(":", 3) != "murderfang" or not s.units[source_model].get("on_battlefield", true): continue
				if host.G.edge(unit, s.units[source_model]) <= 6.001: murderfang_nearby = true
		if murderfang_nearby:
			if not roller.is_valid(): return {"error": "Murder-maker requires the host's D6."}
			var murder_maker_roll: Variant = roller.call()
			if not murder_maker_roll is int or murder_maker_roll < 1 or murder_maker_roll > 6: return {"error": "Murder-maker dice must be 1–6."}
			unit.murder_maker_used = true
			if murder_maker_roll >= 4:
				unit.wounds = 1
				unit.lingering = true
				unit.murder_maker_lingering = true
				return {"error": "", "held": true, "rule": "murder-maker", "rule_name": "Murder-maker", "roll": murder_maker_roll, "modifier": 0}
			host.record_destroyed(s, model)
			return {"error": "", "held": false, "rule": "murder-maker", "rule_name": "Murder-maker", "roll": murder_maker_roll, "modifier": 0}
	if current_abilities.get("implementation", "") == host.A.ID and host._arjac_anvil_source_active(s, squad, model) and s.phase == "fight" and s.squads.has(squad) and not s.squads[squad].fought and int(s.get("fight_selected", -1)) != squad:
		if not roller.is_valid(): return {"error": "Anvil of Endurance requires the host's D6."}
		var anvil_roll: Variant = roller.call()
		if not anvil_roll is int or anvil_roll < 1 or anvil_roll > 6: return {"error": "Anvil of Endurance dice must be 1–6."}
		if anvil_roll >= 4:
			unit.wounds = 1
			unit.lingering = true
			unit.arjac_anvil_lingering = true
			return {"error": "", "held": true, "rule": "anvil-of-endurance", "rule_name": "Anvil of Endurance", "roll": anvil_roll, "modifier": 0}
		host.record_destroyed(s, model)
		return {"error": "", "held": false, "rule": "anvil-of-endurance", "rule_name": "Anvil of Endurance", "roll": anvil_roll, "modifier": 0}
	if current_abilities.get("implementation", "") == host.A.ID and identity == "astorath" and unit.get("on_battlefield", true) and s.phase == "fight" and s.squads.has(squad) and not s.squads[squad].fought and int(s.get("fight_selected", -1)) != squad:
		if not roller.is_valid(): return {"error": "Redeemer of the Lost requires the host's D6."}
		var modifier := 0
		var own_toughness := int(s.squads[squad].get("stats", {}).get("toughness", 0))
		for enemy_squad: int in s.squads:
			if int(s.squads[enemy_squad].get("owner", -1)) == int(unit.get("owner", -2)) or int(s.squads[enemy_squad].get("stats", {}).get("toughness", 0)) < own_toughness: continue
			for enemy_model: int in host.living(s, enemy_squad):
				if host.G.within_engagement(unit, s.units[enemy_model]):
					modifier = 1
					break
			if modifier > 0: break
		var redeemer_roll: Variant = roller.call()
		if not redeemer_roll is int or redeemer_roll < 1 or redeemer_roll > 6: return {"error": "Redeemer of the Lost dice must be 1–6."}
		if int(redeemer_roll) + modifier >= 4:
			unit.wounds = 1
			unit.lingering = true
			unit.astorath_redeemer_lingering = true
			return {"error": "", "held": true, "rule": "redeemer-of-the-lost", "rule_name": "Redeemer of the Lost", "roll": redeemer_roll, "modifier": modifier}
		host.record_destroyed(s, model)
		return {"error": "", "held": false, "rule": "redeemer-of-the-lost", "rule_name": "Redeemer of the Lost", "roll": redeemer_roll, "modifier": modifier}
	if current_abilities.get("implementation", "") == host.A.ID and identity == "wolf-guard-battle-leader" and unit.get("on_battlefield", true) and s.phase == "fight" and s.squads.has(squad) and not s.squads[squad].fought and int(s.get("fight_selected", -1)) != squad:
		if not roller.is_valid(): return {"error": "Heroic Last Stand requires the host's D6."}
		var last_stand_roll: Variant = roller.call()
		if not last_stand_roll is int or last_stand_roll < 1 or last_stand_roll > 6: return {"error": "Heroic Last Stand dice must be 1–6."}
		if last_stand_roll >= 2:
			unit.wounds = 1
			unit.lingering = true
			unit.wolf_guard_battle_leader_lingering = true
			return {"error": "", "held": true, "rule": "heroic-last-stand", "rule_name": "Heroic Last Stand", "roll": last_stand_roll, "modifier": 0}
		host.record_destroyed(s, model)
		return {"error": "", "held": false, "rule": "heroic-last-stand", "rule_name": "Heroic Last Stand", "roll": last_stand_roll, "modifier": 0}
	if current_abilities.get("implementation", "") == host.A.ID and identity == "belial" and unit.get("on_battlefield", true) and s.phase == "fight" and s.squads.has(squad) and not s.squads[squad].fought:
		if not roller.is_valid(): return {"error": "Strikes of Retribution requires the host's D6."}
		var retribution_roll: Variant = roller.call()
		if not retribution_roll is int or retribution_roll < 1 or retribution_roll > 6: return {"error": "Strikes of Retribution dice must be 1–6."}
		if retribution_roll >= 2:
			unit.wounds = 1
			unit.lingering = true
			unit.belial_strikes_lingering = true
			return {"error": "", "held": true, "rule": "strikes-of-retribution", "rule_name": "Strikes of Retribution", "roll": retribution_roll, "modifier": 0}
		host.record_destroyed(s, model)
		return {"error": "", "held": false, "rule": "strikes-of-retribution", "rule_name": "Strikes of Retribution", "roll": retribution_roll, "modifier": 0}
	if current_abilities.get("implementation", "") == host.A.ID and s.phase == "fight" and s.squads.has(squad) and not s.squads[squad].fought and host._lazarus_source_active(s, squad, model):
		if not roller.is_valid(): return {"error": "Intractable Will requires the host's D6."}
		var intractable_roll: Variant = roller.call()
		if not intractable_roll is int or intractable_roll < 1 or intractable_roll > 6: return {"error": "Intractable Will dice must be 1–6."}
		if intractable_roll >= 4:
			unit.wounds = 1
			unit.lingering = true
			unit.lazarus_intractable_lingering = true
			return {"error": "", "held": true, "rule": "intractable-will", "rule_name": "Intractable Will", "roll": intractable_roll, "modifier": 0}
		host.record_destroyed(s, model)
		return {"error": "", "held": false, "rule": "intractable-will", "rule_name": "Intractable Will", "roll": intractable_roll, "modifier": 0}
	if current_abilities.get("implementation", "") == host.A.ID and identity == "captain-titus" and s.phase == "fight" and not s.squads[unit.squad].fought:
		if not roller.is_valid(): return {"error": "Honour of Ultramar requires the host's D6."}
		var honour_roll: Variant = roller.call()
		if not honour_roll is int or honour_roll < 1 or honour_roll > 6: return {"error": "Honour of Ultramar dice must be 1–6."}
		if honour_roll >= 2:
			unit.wounds = 1
			unit.lingering = true
			unit.titus_honour_lingering = true
			return {"error": "", "held": true, "rule": "honour-of-ultramar", "rule_name": "Honour of Ultramar", "roll": honour_roll}
	if current_abilities.get("implementation", "") == host.A.ID and s.phase == "fight" and s.squads.has(squad) and not s.squads[squad].fought and int(s.get("fight_selected", -1)) != squad and host.CrusadeAncient.vengeful_exhortation_active(s, squad):
		if not roller.is_valid(): return {"error": "Vengeful Exhortation requires the host's D6."}
		var exhortation_roll: Variant = roller.call()
		if not exhortation_roll is int or exhortation_roll < 1 or exhortation_roll > 6: return {"error": "Vengeful Exhortation dice must be 1–6."}
		if exhortation_roll >= 4:
			unit.wounds = 1
			unit.lingering = true
			return {"error": "", "held": true, "rule": "vengeful-exhortation", "rule_name": "Vengeful Exhortation", "roll": exhortation_roll, "modifier": 0}
		host.record_destroyed(s, model)
		return {"error": "", "held": false, "rule": "vengeful-exhortation", "rule_name": "Vengeful Exhortation", "roll": exhortation_roll, "modifier": 0}
	if not host.enabled(s): return {"error": "", "held": false}
	if host.worthy_active(s, unit.squad):
		var worthy: Dictionary = s.detachment_stratagems.worthy.get(unit.squad, {})
		var source_rule := str(worthy.get("source", ""))
		var card_name: String = "Duty Unto Death" if source_rule == host.INNER_CIRCLE_DUTY_UNTO_DEATH else "Duty in Death" if source_rule == host.DUTY_IN_DEATH else "A Worthy Death"
		if not roller.is_valid(): return {"error": "%s requires the host's D6." % card_name}
		var rolled: Variant = roller.call()
		if not rolled is int or rolled < 1 or rolled > 6: return {"error": "%s dice must be 1–6." % card_name}
		var modifier := 0
		if source_rule == host.DUTY_IN_DEATH and host.Doctrines.has_doctrine(s, unit.squad, "assault"):
			modifier = 1
		elif source_rule == host.INNER_CIRCLE_DUTY_UNTO_DEATH:
			modifier = host.inner_circle_duty_modifier(s, int(unit.squad), model)
		if int(rolled) + modifier >= 4:
			unit.wounds = 1
			unit.lingering = true
			return {"error": "", "held": true, "rule_name": card_name, "roll": rolled, "modifier": modifier}
		host.record_destroyed(s, model)
		return {"error": "", "held": false, "rule_name": card_name, "roll": rolled, "modifier": modifier}
	host.record_destroyed(s, model)
	return {"error": "", "held": false}

static func remove_lingering(host, s: Dictionary, squad: int = -1) -> void:
	for model: int in s.units:
		var unit: Dictionary = s.units[model]
		if unit.get("murder_maker_lingering", false) and (squad == -1 or unit.squad == squad):
			unit.wounds = 0
			unit.erase("murder_maker_lingering")
			unit.erase("lingering")
			host.record_destroyed(s, model)
		if unit.get("wolf_guard_battle_leader_lingering", false) and (squad == -1 or unit.squad == squad):
			unit.wounds = 0
			unit.erase("wolf_guard_battle_leader_lingering")
			unit.erase("lingering")
			host.record_destroyed(s, model)
		if unit.get("arjac_anvil_lingering", false) and (squad == -1 or unit.squad == squad):
			unit.wounds = 0
			unit.erase("arjac_anvil_lingering")
			unit.erase("lingering")
			host.record_destroyed(s, model)
		if unit.get("astorath_redeemer_lingering", false) and (squad == -1 or unit.squad == squad):
			unit.wounds = 0
			unit.erase("astorath_redeemer_lingering")
			unit.erase("lingering")
			host.record_destroyed(s, model)
		if unit.get("belial_strikes_lingering", false) and (squad == -1 or unit.squad == squad):
			unit.wounds = 0
			unit.erase("belial_strikes_lingering")
			unit.erase("lingering")
			host.record_destroyed(s, model)
		if unit.get("lazarus_intractable_lingering", false) and (squad == -1 or unit.squad == squad):
			unit.wounds = 0
			unit.erase("lazarus_intractable_lingering")
			unit.erase("lingering")
			host.record_destroyed(s, model)
		if unit.get("titus_honour_lingering", false) and (squad == -1 or unit.squad == squad):
			unit.wounds = 0
			unit.erase("titus_honour_lingering")
			unit.erase("lingering")
			host.record_destroyed(s, model)
		if unit.get("systematic_vigour_lingering", false) and (squad == -1 or unit.squad == squad):
			unit.wounds = 0
			unit.erase("systematic_vigour_lingering")
			unit.erase("lingering")
			host.record_destroyed(s, model)
	for model: int in s.units:
		if (squad == -1 or int(s.units[model].get("squad", -1)) == squad) and s.units[model].wounds <= 0 and str(s.units[model].get("definition_id", "")).get_slice(":", 3) == "chaplain-grimaldus":
			for cenobyte: int in host.ChaplainGrimaldus.destroy_cenobytes(s, model): host.record_destroyed(s, cenobyte)
	if not host.enabled(s): return
	for model: int in s.units:
		if s.units[model].get("lingering", false) and (squad == -1 or s.units[model].squad == squad):
			s.units[model].wounds = 0
			s.units[model].erase("lingering")
			host.record_destroyed(s, model)
			for cenobyte: int in host.ChaplainGrimaldus.destroy_cenobytes(s, model): host.record_destroyed(s, cenobyte)

static func _lazarus_source_active(host, s: Dictionary, squad: int, destroyed_model: int) -> bool:
	for source_model: int in s.units:
		var source: Dictionary = s.units[source_model]
		if int(source.get("squad", -1)) != squad or str(source.get("definition_id", "")).get_slice(":", 3) != "lazarus": continue
		if source_model == destroyed_model and source.get("on_battlefield", true): return true
		if int(source.get("wounds", 0)) > 0 and source.get("on_battlefield", true): return true
	return false

static func _arjac_anvil_source_active(host, s: Dictionary, squad: int, destroyed_model: int) -> bool:
	for source_model: int in s.units:
		var source: Dictionary = s.units[source_model]
		if int(source.get("squad", -1)) != squad or str(source.get("definition_id", "")).get_slice(":", 3) != "arjac-rockfist": continue
		if source.get("on_battlefield", true) and (int(source.get("wounds", 0)) > 0 or source_model == destroyed_model): return true
	return false

static func record_move(host, s: Dictionary, squad: int) -> void:
	if host.enabled(s) and s.squads.has(squad): s.detachment_stratagems.last_move = {"squad": squad, "owner": s.squads[squad].owner, "phase_key": host.phase_key(s)}

static func open_movement_reaction(host, s: Dictionary, moved_squad: int) -> bool:
	if not host.enabled(s) or s.phase != "movement" or not s.squads.has(moved_squad) or int(s.squads[moved_squad].owner) != int(s.active): return false
	var player := 3 - int(s.active)
	var previous: Dictionary = s.get("unit_abilities", {}).get("window", {}).duplicate(true)
	s.unit_abilities.window = {"kind": host.MOVEMENT_REACTION_WINDOW, "owners": [player], "squad": moved_squad,
		"phase_key": host.phase_key(s), "resume_window": previous}
	var has_reaction := false
	for option: Dictionary in host.choices(s, player):
		if str(option.get("value", "")) in [host.TACTICS, host.MASTERFUL_TACTICS, host.HUNTERS_INSTINCTS, host.PHOBOS_TRANSHUMAN_REACTIONS, host.ULTRAMARIAN_PRACTICAL_TACTICS, host.VOW_HERESY_BEGETS_RETRIBUTION]:
			has_reaction = true
			break
	if not has_reaction:
		s.unit_abilities.window = previous
		return false
	return true

static func heresy_closest_enemy_targets(host, s: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not s.squads.has(squad) or host.living(s, squad).is_empty(): return result
	var owner := int(s.squads[squad].get("owner", -1))
	var closest := INF
	for enemy_squad: int in s.squads:
		if int(s.squads[enemy_squad].get("owner", -1)) == owner or host.living(s, enemy_squad).is_empty(): continue
		var distance := INF
		for model: int in host.living(s, squad): distance = minf(distance, host.G.distance_to_target(s, s.units[model], enemy_squad))
		if distance < closest - 0.001:
			closest = distance
			result = [enemy_squad]
		elif absf(distance - closest) <= 0.001:
			result.append(enemy_squad)
	return result

static func movement_reaction_choices(host, s: Dictionary, player: int) -> Array[Dictionary]:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != host.MOVEMENT_REACTION_WINDOW or window.get("owners", []) != [player] or window.get("phase_key", "") != host.phase_key(s): return []
	var result: Array[Dictionary] = []
	for option: Dictionary in host.choices(s, player):
		if str(option.get("value", "")) in [host.TACTICS, host.MASTERFUL_TACTICS, host.HUNTERS_INSTINCTS, host.PHOBOS_TRANSHUMAN_REACTIONS, host.ULTRAMARIAN_PRACTICAL_TACTICS, host.VOW_HERESY_BEGETS_RETRIBUTION]: result.append(option)
	result.append({"label": "Pass post-move reaction", "action": "detachment-movement-pass", "model": -1, "target": int(window.get("squad", -1)), "value": ""})
	return result

static func after_attacks(host, s: Dictionary, attacker: int, targets: Array, killed: int, prepared: Dictionary = {}, resolved: Dictionary = {}, melee: bool = false) -> void:
	if not host.enabled(s): return
	if not melee: host._record_medusa_power_trigger(s, attacker, prepared)
	if s.squads.has(attacker):
		var owner := int(s.squads[attacker].get("owner", -1))
		if not melee and s.phase == "shooting" and int(s.active) == owner and bool(s.squads[attacker].get("shot", false)):
			if host.gauntlet_enabled(s, owner) and host.marine_unit(s, attacker) and "TRANSPORT" in host.unit_keywords(s, attacker):
				var gauntlet_targets: Array[int] = []
				var gauntlet_batches: Array = prepared.get("batches", [])
				var gauntlet_pools: Array = resolved.get("pools", [])
				for index in range(mini(gauntlet_batches.size(), gauntlet_pools.size())):
					var gauntlet_target := int(gauntlet_batches[index].get("target", -1)) if gauntlet_batches[index] is Dictionary else -1
					if gauntlet_target in gauntlet_targets or int(gauntlet_pools[index].get("hits", 0)) <= 0 or not s.squads.has(gauntlet_target) or int(s.squads[gauntlet_target].get("owner", -1)) == owner: continue
					gauntlet_targets.append(gauntlet_target)
				if not gauntlet_targets.is_empty() and s.detachment_stratagems.get("gauntlet_pending", {}).is_empty():
					s.detachment_stratagems.gauntlet_pending = {"phase_key": host.phase_key(s), "player": owner, "attacker": attacker, "targets": gauntlet_targets}
			if host.darkflight_ravenwing_fly_unit(s, owner, attacker):
				if not s.detachment_stratagems.has("darkflight_skyborne_pending"): s.detachment_stratagems.darkflight_skyborne_pending = {}
				s.detachment_stratagems.darkflight_skyborne_pending = {"phase_key": host.phase_key(s), "player": owner, "squad": attacker}
				if not host.error(s, owner, attacker, host.SKYBORNE_SURVEILLANCE).is_empty(): s.detachment_stratagems.darkflight_skyborne_pending = {}
			var eligible_targets: Array[int] = []
			var defender := 3 - owner
			for target_value: Variant in targets:
				if not target_value is int: continue
				var target := int(target_value)
				if target in eligible_targets or not s.squads.has(target) or int(s.squads[target].get("owner", -1)) != defender or host.living(s, target).is_empty(): continue
				if not host.darkflight_ravenwing_fly_unit(s, defender, target) or host.Queue.engaged(s, target): continue
				eligible_targets.append(target)
			if not eligible_targets.is_empty():
				s.detachment_stratagems.darkflight_vengeance_pending = {"phase_key": host.phase_key(s), "player": defender, "attacker": attacker, "targets": eligible_targets}
		if s.phase == "shooting" and int(s.active) == owner and bool(s.squads[attacker].get("shot", false)) and host.gravis_suppression_enabled(s, owner) and host.gravis_unit(s, attacker):
			var suppression_targets: Array[int] = []
			var shot_batches: Array = prepared.get("batches", [])
			var shot_pools: Array = resolved.get("pools", [])
			for index in range(mini(shot_batches.size(), shot_pools.size())):
				var target := int(shot_batches[index].get("target", -1)) if shot_batches[index] is Dictionary else -1
				if target in suppression_targets or int(shot_pools[index].get("hits", 0)) <= 0 or not s.squads.has(target) or int(s.squads[target].get("owner", -1)) == owner or host.living(s, target).is_empty(): continue
				suppression_targets.append(target)
			if not s.detachment_stratagems.has("gravis_suppression_pending"): s.detachment_stratagems.gravis_suppression_pending = {}
			s.detachment_stratagems.gravis_suppression_pending.erase(attacker)
			if not suppression_targets.is_empty():
				s.detachment_stratagems.gravis_suppression_pending[attacker] = {"owner": owner, "phase_key": host.phase_key(s), "targets": suppression_targets}
	if s.squads.has(attacker) and host.Doctrines.detachment_for(s, int(s.squads[attacker].get("owner", -1))) == "tactical-brethren" and "tactical-brethren" in s.detachment_stratagems.get("modes", []) and s.phase == "shooting" and int(s.active) == int(s.squads[attacker].owner):
		var hit_targets: Array[int] = []
		var batches: Array = prepared.get("batches", [])
		var pools: Array = resolved.get("pools", [])
		for index in range(mini(batches.size(), pools.size())):
			var target := int(batches[index].get("target", -1)) if batches[index] is Dictionary else -1
			if target in hit_targets or int(pools[index].get("hits", 0)) <= 0 or not s.squads.has(target) or host.living(s, target).is_empty(): continue
			hit_targets.append(target)
		if not hit_targets.is_empty(): s.detachment_stratagems.domination_pending[attacker] = {"owner": int(s.squads[attacker].owner), "phase_key": host.phase_key(s), "targets": hit_targets}
	if s.squads.has(attacker) and not melee and s.phase == "shooting" and int(s.active) == int(s.squads[attacker].get("owner", -1)) and bool(s.squads[attacker].get("shot", false)) and killed > 0:
		var defender := 3 - int(s.squads[attacker].owner)
		var destroyed_dark_angels: Array[int] = []
		for target_value: Variant in targets:
			if not target_value is int: continue
			var target := int(target_value)
			if not s.squads.has(target) or int(s.squads[target].get("owner", -1)) != defender or not host.living(s, target).is_empty(): continue
			if not host._dark_angels_unit(s, defender, target): continue
			if target not in destroyed_dark_angels: destroyed_dark_angels.append(target)
		if not destroyed_dark_angels.is_empty() and not host.living(s, attacker).is_empty():
			var candidates: Array[int] = []
			var used: Dictionary = s.detachment_stratagems.get("storm_of_vengeance_used", {})
			for vengeance_squad: int in s.squads:
				if int(s.squads[vengeance_squad].get("owner", -1)) != defender or not host.A.has(s, vengeance_squad, host.STORM_OF_VENGEANCE): continue
				if int(used.get(str(vengeance_squad), -1)) == int(s.turn): continue
				var near_destroyed_unit := false
				for destroyed_squad: int in destroyed_dark_angels:
					if host._unit_within_destroyed_unit(s, vengeance_squad, destroyed_squad, 6.0):
						near_destroyed_unit = true
						break
				if near_destroyed_unit: candidates.append(vengeance_squad)
			if not candidates.is_empty():
				s.detachment_stratagems.storm_of_vengeance_pending = {"phase_key": host.phase_key(s), "player": defender, "attacker": attacker, "squads": candidates}
	var cleared_armour: Array[int] = []
	for target: int in s.detachment_stratagems.get("armour", {}):
		var armour_record: Dictionary = s.detachment_stratagems.armour[target]
		if int(armour_record.get("attacker", -1)) == attacker: cleared_armour.append(target)
	for target: int in cleared_armour: s.detachment_stratagems.armour.erase(target)
	var cleared_foresight: Array[int] = []
	for target: int in s.detachment_stratagems.get("tactical_foresight", {}):
		var foresight_record: Dictionary = s.detachment_stratagems.tactical_foresight[target]
		if int(foresight_record.get("attacker", -1)) == attacker: cleared_foresight.append(target)
	for target: int in cleared_foresight: s.detachment_stratagems.tactical_foresight.erase(target)
	if killed <= 0: return
	var victims: Array = []
	var wiped: Array = []
	var devastator_victims: Array[int] = []
	for target: Variant in targets:
		if not target is int or not s.squads.has(target): continue
		var lost := false
		var origin := Vector2.ZERO
		var count := 0
		for model: int in s.units:
			if s.units[model].squad != target: continue
			origin += s.units[model].position
			count += 1
			if s.units[model].wounds <= 0: lost = true
		if count > 0: origin /= float(count)
		if not lost: continue
		if s.phase == "shooting" and s.squads.has(attacker) and int(s.squads[attacker].owner) == int(s.active) and not host.living(s, target).is_empty() and host.devastator_brethren_enabled(s, int(s.squads[target].owner)):
			var is_astartes := false
			for target_model: int in host.living(s, target):
				if "ADEPTUS ASTARTES" not in s.units[target_model].get("keywords", []): is_astartes = false; break
				is_astartes = true
			if is_astartes and int(target) not in devastator_victims: devastator_victims.append(int(target))
		if host.living(s, target).is_empty(): wiped.append({"squad": target, "origin": origin, "attacker": attacker})
		else: victims.append(target)
	if not victims.is_empty() or not wiped.is_empty(): s.detachment_stratagems.after = {"phase_key": host.phase_key(s), "attacker": attacker, "victims": victims, "wiped": wiped, "undying_closed": false}
	if not devastator_victims.is_empty(): s.detachment_stratagems.hail_of_vengeance_pending = {"phase_key": host.phase_key(s), "player": int(s.squads[devastator_victims[0]].owner), "attacker": attacker, "victims": devastator_victims}

static func _record_medusa_power_trigger(host, s: Dictionary, attacker: int, prepared: Dictionary) -> void:
	host.Families._record_medusa_power_trigger(host._facade(), s, attacker, prepared)

static func _dark_angels_unit(host, s: Dictionary, player: int, squad: int) -> bool:
	return host.Families._dark_angels_unit(host._facade(), s, player, squad)

static func _unit_within_destroyed_unit(host, s: Dictionary, source_squad: int, destroyed_squad: int, inches: float) -> bool:
	var sources: Variant = host.G.alive(s, source_squad)
	if sources.is_empty(): return false
	for source: int in sources:
		for model: int in s.units:
			if int(s.units[model].get("squad", -1)) != destroyed_squad: continue
			if host.G.edge(s.units[source], s.units[model]) <= inches + 0.001: return true
	return false

static func supported_reanimation_unit(host, s: Dictionary, squad: int) -> bool:
	if not s.squads.has(squad) or not host.Reanimation.enabled(s): return false
	for model: int in s.units:
		if int(s.units[model].get("squad", -1)) == squad and str(s.units[model].get("definition_id", "")).begins_with("40kdc:11e:necrons:"):
			return host.Reanimation.supported_unit(s, squad)
	return false

static func undying_actor(host, s: Dictionary) -> int:
	if not host.enabled(s) or s.phase not in ["shooting", "fight"]: return -1
	if not s.get("unit_abilities", {}).get("window", {}).is_empty() or not s.get("reanimation", {}).get("pending", {}).is_empty(): return -1
	var after: Dictionary = s.get("detachment_stratagems", {}).get("after", {})
	if after.get("phase_key", "") != host.phase_key(s) or bool(after.get("undying_closed", false)): return -1
	var attacker := int(after.get("attacker", -1))
	if not s.squads.has(attacker): return -1
	var player := 3 - int(s.squads[attacker].get("owner", -1))
	if player not in s.get("awakened_dynasty", {}).get("owners", []): return -1
	for squad_value: Variant in after.get("victims", []):
		if host.error(s, player, int(squad_value), host.UNDYING).is_empty(): return player
	return -1

static func record_destroyed(host, s: Dictionary, model: int) -> void:
	# Destruction ledger (Chapter Approved attribution): record every wiped
	# squad once per turn/killer, including non-attack deaths that reach this
	# common hook (Deadly Demise, hazard, stratagem mortal wounds). Killer is
	# taken from the pending attack when present, else unattributed (-1).
	if s.units.has(model):
		var dead_unit: Dictionary = s.units[model]
		var dead_squad := int(dead_unit.get("squad", -1))
		var dead_owner := int(dead_unit.get("owner", -1))
		if dead_squad >= 0 and int(dead_unit.get("wounds", 1)) <= 0 and s.squads.has(dead_squad) and host.living(s, dead_squad).is_empty():
			var killer_squad := -1
			var killer_owner := -1
			var pending: Dictionary = s.get("pending_attack", {})
			if pending is Dictionary and not pending.is_empty():
				killer_squad = int(pending.get("squad", -1))
				killer_owner = int(pending.get("player", -1))
			var dedup_key := "%d:%d:%d" % [int(s.get("turn", 1)), dead_squad, killer_squad]
			if not s.get("destruction_ledger", null) is Array:
				s.destruction_ledger = []
			var exists := false
			for existing: Dictionary in s.destruction_ledger:
				if str(existing.get("dedup_key", "")) == dedup_key:
					exists = true
					break
			if not exists:
				var victim_objectives: Array[int] = []
				for obj_idx in range((s.get("mission", {}).get("objectives", []) as Array).size()):
					if host.Objectives.in_range(dead_unit, s.mission.objectives[obj_idx]):
						victim_objectives.append(obj_idx)
				s.destruction_ledger.append({
					"dedup_key": dedup_key,
					"turn": int(s.get("turn", 1)),
					"round": int(s.get("round", 1)),
					"phase": str(s.get("phase", "")),
					"victim_squad": dead_squad,
					"victim_owner": dead_owner,
					"killer_squad": killer_squad,
					"killer_owner": killer_owner,
					"killer_objectives": [],
					"victim_objectives": victim_objectives,
				})
	if not host.A.enabled(s) or not s.units.has(model): return
	var unit: Dictionary = s.units[model]
	if unit.wounds > 0 or unit.get("lingering", false): return
	host.WatchCaptainArtemis.record_destroyed(s, model)
	if not host.enabled(s): return
	var squad := int(unit.get("squad", -1))
	var owner := int(unit.get("owner", -1))
	if s.squads.has(squad) and host.living(s, squad).is_empty() and host.wrath_of_the_rock_enabled(s, owner) and host._destroyed_deathwing_or_ravenwing_unit(s, squad, model):
		var model_at_destruction := unit.duplicate(true)
		model_at_destruction.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		var within_range: Array[int] = []
		var previously_controlled: Array[int] = []
		var objectives: Array = s.get("mission", {}).get("objectives", [])
		for index in range(objectives.size()):
			var objective: Dictionary = objectives[index]
			if host.Objectives.in_range(model_at_destruction, objective): within_range.append(index)
			var previous_squads: Variant = objective.get("previous_phase_controlled_squads", [])
			if previous_squads is Array and squad in previous_squads: previously_controlled.append(index)
		if not within_range.is_empty():
			var records: Array = s.detachment_stratagems.get("wrath_destroyed", [])
			var already_recorded := false
			for record: Variant in records:
				if record is Dictionary and int(record.get("squad", -1)) == squad and str(record.get("phase_key", "")) == host.phase_key(s):
					already_recorded = true
					break
			if not already_recorded:
				records.append({"model": model, "squad": squad, "owner": owner, "phase_key": host.phase_key(s), "objectives_in_range": within_range, "previously_controlled": previously_controlled})
				s.detachment_stratagems.wrath_destroyed = records
	if not host._has_keyword(unit, "CHARACTER") or not host._has_keyword(unit, "INFANTRY"): return
	if owner not in s.get("awakened_dynasty", {}).get("owners", []): return
	if s.detachment_stratagems.revived.has(model): return
	for record: Dictionary in s.detachment_stratagems.destroyed:
		if int(record.model) == model and record.phase_key == host.phase_key(s): return
	s.detachment_stratagems.destroyed.append({"model": model, "squad": squad, "owner": owner, "position": unit.position, "max_wounds": int(unit.get("max_wounds", 1)), "phase_key": host.phase_key(s)})

static func _destroyed_deathwing_or_ravenwing_unit(host, s: Dictionary, squad: int, model: int) -> bool:
	return host.Families._destroyed_deathwing_or_ravenwing_unit(host._facade(), s, squad, model)

static func _in_sacrifice_record(host, s: Dictionary, player: int, squad: int, model: int) -> Dictionary:
	return host.Families._in_sacrifice_record(host._facade(), s, player, squad, model)

static func _in_sacrifice_objectives(host, s: Dictionary, record: Dictionary, player: int) -> Array[int]:
	return host.Families._in_sacrifice_objectives(host._facade(), s, record, player)

static func _enemy_non_aircraft_in_range(host, s: Dictionary, player: int, objective: Dictionary) -> bool:
	for model: int in s.get("units", {}):
		var unit: Dictionary = s.units[model]
		if int(unit.get("owner", -1)) == player or int(unit.get("wounds", 0)) <= 0 or not unit.get("on_battlefield", true): continue
		if host._has_keyword(unit, "AIRCRAFT"): continue
		if host.Objectives.in_range(unit, objective): return true
	return false

static func _in_sacrifice_reaction_safe(host, s: Dictionary) -> bool:
	return host.Families._in_sacrifice_reaction_safe(host._facade(), s)

static func _remove_in_sacrifice_record(host, s: Dictionary, record_to_remove: Dictionary) -> void:
	host.Families._remove_in_sacrifice_record(host._facade(), s, record_to_remove)

static func eternal_pending(host, s: Dictionary, owner: int) -> bool:
	if not host.enabled(s): return false
	for record: Dictionary in s.detachment_stratagems.get("destroyed", []):
		if int(record.get("owner", -1)) == owner and record.get("phase_key", "") == host.phase_key(s) and not s.detachment_stratagems.revived.has(record.model): return true
	return false

static func vengeful_actor(host, s: Dictionary) -> int:
	if not host.enabled(s): return -1
	var shot: Dictionary = s.detachment_stratagems.get("vengeful", {})
	if shot.get("phase_key", "") == host.phase_key(s) and int(shot.get("player", -1)) > 0: return int(shot.player)
	var hail: Dictionary = s.detachment_stratagems.get("hail_of_vengeance", {})
	if hail.get("phase_key", "") == host.phase_key(s) and int(hail.get("player", -1)) > 0: return int(hail.player)
	var pending_hail: Dictionary = s.detachment_stratagems.get("hail_of_vengeance_pending", {})
	if pending_hail.get("phase_key", "") == host.phase_key(s) and int(pending_hail.get("player", -1)) > 0: return int(pending_hail.player)
	var pending_storm: Dictionary = s.detachment_stratagems.get("storm_of_vengeance_pending", {})
	if pending_storm.get("phase_key", "") == host.phase_key(s) and int(pending_storm.get("player", -1)) > 0: return int(pending_storm.player)
	var after: Dictionary = s.detachment_stratagems.get("after", {})
	var player := 3 - int(s.get("active", -1))
	if s.phase == "shooting" and after.get("phase_key", "") == host.phase_key(s) and not after.get("wiped", []).is_empty() and player in s.get("awakened_dynasty", {}).get("owners", []):
		for squad: int in s.squads:
			if host.error(s, player, squad, host.VENGEFUL).is_empty(): return player
	return -1

static func vengeful_shooter(host, s: Dictionary, squad: int) -> bool:
	if host.vengeful_actor(s) <= 0: return false
	var vengeful: Dictionary = s.detachment_stratagems.get("vengeful", {})
	if vengeful.get("phase_key", "") == host.phase_key(s) and int(vengeful.get("squad", -1)) == squad: return true
	var hail: Dictionary = s.detachment_stratagems.get("hail_of_vengeance", {})
	return hail.get("phase_key", "") == host.phase_key(s) and int(hail.get("squad", -1)) == squad

static func reactive_shooting_shooter(host, s: Dictionary, squad: int) -> bool:
	if host.vengeful_shooter(s, squad): return true
	if not s.squads.has(squad): return false
	var reactive: Dictionary = s.get("detachment_stratagems", {}).get("medusa_power_reactive", {})
	var player := int(reactive.get("player", -1))
	return reactive.get("phase_key", "") == host.phase_key(s) and player == 3 - int(s.get("active", -1)) and player == int(s.squads[squad].get("owner", -2)) and int(reactive.get("squad", -1)) == squad and not host.living(s, squad).is_empty() and not host.living(s, int(reactive.get("attacker", -1))).is_empty()

static func reactive_shooting_target(host, s: Dictionary, squad: int) -> int:
	if host.vengeful_shooter(s, squad):
		var vengeful: Dictionary = s.detachment_stratagems.get("vengeful", {})
		if vengeful.get("phase_key", "") == host.phase_key(s) and int(vengeful.get("squad", -1)) == squad: return int(vengeful.get("attacker", -1))
		var hail: Dictionary = s.detachment_stratagems.get("hail_of_vengeance", {})
		if hail.get("phase_key", "") == host.phase_key(s) and int(hail.get("squad", -1)) == squad: return int(hail.get("attacker", -1))
	var reactive: Dictionary = s.get("detachment_stratagems", {}).get("medusa_power_reactive", {})
	if reactive.get("phase_key", "") == host.phase_key(s) and int(reactive.get("squad", -1)) == squad: return int(reactive.get("attacker", -1))
	return -1

static func clear_reactive_shooting(host, s: Dictionary, squad: int) -> void:
	var reactive: Dictionary = s.get("detachment_stratagems", {}).get("medusa_power_reactive", {})
	if reactive.get("phase_key", "") == host.phase_key(s) and int(reactive.get("squad", -1)) == squad:
		s.detachment_stratagems.medusa_power_reactive = {}
	if host.vengeful_shooter(s, squad): host.clear_vengeful(s)

static func decline_medusa_power(host, s: Dictionary, player: int) -> String:
	return host.Families.decline_medusa_power(host._facade(), s, player)

static func clear_vengeful(host, s: Dictionary) -> void:
	if host.enabled(s):
		var active_reaction: Dictionary = s.detachment_stratagems.get("vengeful", {}).duplicate(true)
		var pending_storm: Dictionary = s.detachment_stratagems.get("storm_of_vengeance_pending", {}).duplicate(true)
		var next_storm: Dictionary = pending_storm
		var other_reaction_pending: bool = not active_reaction.is_empty() or not s.detachment_stratagems.get("hail_of_vengeance", {}).is_empty() or not s.detachment_stratagems.get("hail_of_vengeance_pending", {}).is_empty()
		if str(active_reaction.get("source", "")) == host.STORM_OF_VENGEANCE and active_reaction.get("phase_key", "") == host.phase_key(s):
			var remaining: Array = active_reaction.get("remaining_squads", [])
			next_storm = {"phase_key": host.phase_key(s), "player": int(active_reaction.get("player", -1)), "attacker": int(active_reaction.get("attacker", -1)), "squads": remaining.duplicate()} if not remaining.is_empty() else {}
		elif pending_storm.get("phase_key", "") == host.phase_key(s) and not other_reaction_pending:
			next_storm = {}
		if not s.detachment_stratagems.get("after", {}).is_empty(): s.detachment_stratagems.after.vengeful_closed = true
		s.detachment_stratagems.vengeful = {}
		s.detachment_stratagems.hail_of_vengeance = {}
		s.detachment_stratagems.hail_of_vengeance_pending = {}
		s.detachment_stratagems.storm_of_vengeance_pending = next_storm


static func tactics_position_error(host, s: Dictionary, model: int, point: Vector2) -> String:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var record: Dictionary = s.detachment_stratagems.get("tactics", {}).get(window.get("squad", -1), {})
	var movement_source: String = "Practical Tactics" if record.get("source", "") == host.ULTRAMARIAN_PRACTICAL_TACTICS else "We Are Vengeance" if record.get("source", "") == host.WE_ARE_VENGEANCE else "Transhuman Reactions" if record.get("source", "") == host.PHOBOS_TRANSHUMAN_REACTIONS else "Hunter's Instincts" if record.get("source", "") == host.HUNTERS_INSTINCTS else "Masterful Tactics" if record.get("source", "") == host.MASTERFUL_TACTICS else "Responsive Tactics"
	if window.get("kind", "") != "tactics" or not s.units.has(model) or s.units[model].squad != window.squad: return "This is not a %s placement." % movement_source
	if not record.has("origins") or not record.origins.has(model): return "This model cannot make the reaction move."
	if not point.is_finite(): return "Choose a finite reaction destination."
	if record.origins[model].distance_to(point) > float(record.inches) + 0.001: return "%s is a normal move of up to %s inches." % [movement_source, "D6 or 6" if movement_source in ["Masterful Tactics", "Transhuman Reactions"] else "D6" if movement_source == "Responsive Tactics" else "D3+3"]
	var moved_model: Dictionary = s.units[model].duplicate(true)
	moved_model.position = point
	if not host.BaseGeometry.fits_inside_rect(moved_model, Rect2(-s.board_size * 0.5, s.board_size), 0.0): return "The whole base must fit on the battlefield."
	for other: int in s.units:
		if other == model or s.units[other].wounds <= 0 or not s.units[other].get("on_battlefield", true): continue
		var position: Vector2 = window.positions.get(other, s.units[other].position)
		var other_model: Dictionary = s.units[other].duplicate(true)
		other_model.position = position
		if host.BaseGeometry.overlaps(moved_model, other_model, 0.001): return "Reaction move bases cannot overlap."
		if s.units[other].owner != s.units[model].owner and host.G.within_engagement(moved_model, other_model): return "The reaction move must end unengaged."
	return ""

static func confirm_tactics(host, s: Dictionary) -> Dictionary:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var record: Dictionary = s.get("detachment_stratagems", {}).get("tactics", {}).get(window.get("squad", -1), {})
	var movement_source: String = "Practical Tactics" if record.get("source", "") == host.ULTRAMARIAN_PRACTICAL_TACTICS else "We Are Vengeance" if record.get("source", "") == host.WE_ARE_VENGEANCE else "Transhuman Reactions" if record.get("source", "") == host.PHOBOS_TRANSHUMAN_REACTIONS else "Hunter's Instincts" if record.get("source", "") == host.HUNTERS_INSTINCTS else "Masterful Tactics" if record.get("source", "") == host.MASTERFUL_TACTICS else "Responsive Tactics"
	if window.get("kind", "") != "tactics": return {"error": "No %s move is pending." % movement_source}
	var projected := s.duplicate(true)
	for model: int in host.living(s, window.squad):
		var point: Vector2 = window.positions.get(model, s.units[model].position)
		var error: String = host.tactics_position_error(s, model, point)
		if not error.is_empty(): return {"error": error}
		projected.units[model].position = point
	if host.Queue.engaged(projected, window.squad): return {"error": "The reaction move must end unengaged."}
	for model: int in host.living(s, window.squad): s.units[model].position = window.positions.get(model, s.units[model].position)
	s.unit_abilities.window = window.get("resume_window", {})
	return {"error": ""}

static func eternal_position_error(host, s: Dictionary, model: int, point: Vector2) -> String:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != "eternal" or int(window.get("model", -1)) != model: return "This is not an Eternal Revenant placement."
	if not s.units.has(model): return "Choose the destroyed Infantry Character."
	if not point.is_finite(): return "Choose a finite set-up position."
	var returned_model: Dictionary = s.units[model].duplicate(true)
	returned_model.position = point
	if not host.BaseGeometry.fits_inside_rect(returned_model, Rect2(-s.board_size * 0.5, s.board_size), 0.0): return "The whole base must fit on the battlefield."
	for other: int in s.units:
		if other == model or s.units[other].wounds <= 0 or not s.units[other].get("on_battlefield", true): continue
		var position: Vector2 = window.positions.get(other, s.units[other].position)
		var other_model: Dictionary = s.units[other].duplicate(true)
		other_model.position = position
		if host.BaseGeometry.overlaps(returned_model, other_model, 0.001): return "Returned bases cannot overlap."
		if s.units[other].owner != s.units[model].owner and host.G.within_engagement(returned_model, other_model): return "Eternal Revenant must set up unengaged."
	return ""

static func confirm_eternal(host, s: Dictionary) -> Dictionary:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != "eternal": return {"error": "No Eternal Revenant set-up is pending."}
	var model: int = int(window.model)
	if not window.positions.has(model): return {"error": "Preview the returned model's position before confirming."}
	var point: Vector2 = window.positions[model]
	var error: String = host.eternal_position_error(s, model, point)
	if not error.is_empty(): return {"error": error}
	host._detach_revived(s, model)
	s.units[model].position = point
	s.units[model].on_battlefield = true
	s.units[model].wounds = maxi(1, ceili(float(window.max_wounds) / 2.0))
	s.units[model].erase("lingering")
	s.squads[s.units[model].squad].starting_strength = 1
	s.squads[s.units[model].squad].set_up_this_turn = true
	s.squads[s.units[model].squad].moved = true
	s.squads[s.units[model].squad].shot = true
	s.squads[s.units[model].squad].fought = true
	s.unit_abilities.window = window.get("resume_window", {})
	return {"error": ""}

static func _has_keyword(host, unit: Dictionary, word: String) -> bool:
	for keyword: Variant in unit.get("keywords", []):
		if str(keyword).strip_edges().to_upper() == word: return true
	return false

static func _character_unit(host, s: Dictionary, squad: int) -> bool:
	for model: int in host.living(s, squad):
		if host._has_keyword(s.units[model], "CHARACTER"): return true
	return false

static func _near_wiped(host, s: Dictionary, squad: int, wiped: Array, inches: float) -> bool:
	for record: Variant in wiped:
		if not record is Dictionary: continue
		var origin: Vector2 = record.origin
		for model: int in host.living(s, squad):
			if host.BaseGeometry.distance_to_point(s.units[model], origin) <= inches + 0.001: return true
	return false

static func _destroyed_record(host, s: Dictionary, player: int, squad: int, model: int) -> Dictionary:
	for record: Dictionary in s.detachment_stratagems.get("destroyed", []):
		if record.get("phase_key", "") != host.phase_key(s) or int(record.owner) != player: continue
		if int(record.squad) != squad: continue
		if model != -1 and int(record.model) != model: continue
		return record
	return {}

static func _free_squad(host, s: Dictionary) -> int:
	var highest := 0
	for squad: int in s.squads: highest = maxi(highest, squad)
	return highest + 1

static func _detach_revived(host, s: Dictionary, model: int) -> void:
	var unit: Dictionary = s.units[model]
	if not unit.has("attachment_role") or unit.attachment_role == "bodyguard": return
	var body: int = unit.squad
	var origin: int = int(unit.get("component_squad", -1))
	if origin <= 0 or s.squads.has(origin): origin = host._free_squad(s)
	var template: Dictionary = s.squads[body].duplicate(true)
	template.attached = false
	template.erase("components")
	template.starting_strength = 1
	s.squads[origin] = template
	if s.squads.has(body):
		s.squads[body].starting_strength = maxi(1, int(s.squads[body].starting_strength) - 1)
		var kept: Array = []
		for component: Dictionary in s.squads[body].get("components", []):
			if int(component.get("squad", -1)) != int(unit.get("component_squad", origin)): kept.append(component)
		s.squads[body].components = kept
		if kept.size() <= 1: s.squads[body].attached = false
	unit.squad = origin
	unit.erase("attachment_role")
	unit.erase("component_squad")
