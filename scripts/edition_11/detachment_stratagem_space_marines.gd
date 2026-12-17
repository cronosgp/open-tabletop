extends RefCounted
## Space Marines error/choices/apply/weapon handlers extracted from detachment_stratagems.gd; facade passed as `host`.

static func error(host, s: Dictionary, player: int, squad: int, rule: String, model: int = -1, objective: int = -1, enemy_squad: int = -1, enemy_target: int = -1, require_end_window: bool = true) -> String:
	if not host.enabled(s) or not s.has("stratagems") or not host.A.enabled(s): return "Detachment stratagems are disabled."
	var source_rule := rule
	rule = host.rule_of(rule)
	if rule not in [host.ETERNAL, host.IN_SACRIFICE, host.INNER_CIRCLE_RELIC_TELEPORTARIUM, host.MEDUSA_VENGEFUL_ANIMUS]:
		if not s.squads.has(squad) or s.squads[squad].owner != player or host.living(s, squad).is_empty(): return "Choose a living friendly unit."
		if rule != host.STORM_OF_VENGEANCE and bool(s.squads[squad].get("battle_shocked", false)): return "Battle-shocked units cannot receive friendly stratagems."
	if rule == host.IN_SACRIFICE:
		if not host.wrath_of_the_rock_enabled(s, player): return "In Sacrifice, Victory requires your Wrath of the Rock detachment."
		if not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player: return "Choose the destroyed friendly Deathwing or Ravenwing unit."
		if not host._in_sacrifice_reaction_safe(s): return "Resolve the current destruction and reaction choices first."
		var destroyed_record: Dictionary = host._in_sacrifice_record(s, player, squad, model)
		if destroyed_record.is_empty(): return "In Sacrifice, Victory requires a Deathwing or Ravenwing unit destroyed this phase within objective range."
		if objective not in host._in_sacrifice_objectives(s, destroyed_record, player): return "Choose an objective with no enemy non-Aircraft units in range, or one this unit controlled at the end of the previous phase."
	elif rule == host.FIST_DOCTRINAL_FLEXIBILITY:
		if not host.Registry.supported(rule) or not host.Registry.enabled(s, rule) or not host.A.enabled(s) or not host.fist_enabled(s, player): return "Doctrinal Flexibility requires current unit abilities, Fist of the God-Emperor and Black Templars Chapter context."
		if s.phase != "command" or int(s.active) != player: return "Doctrinal Flexibility is used in your Command phase."
		if not host.fist_crusader_unit(s, squad): return "Doctrinal Flexibility requires a friendly Crusader Squad."
		if host.Doctrines.available(s, player).is_empty(): return "No unused Combat Doctrine is available for this army."
	elif rule == host.FIST_ANGELS_DEFIANT:
		if not host.Registry.supported(rule) or not host.Registry.enabled(s, rule) or not host.A.enabled(s) or not host.fist_enabled(s, player): return "Angels Defiant requires current unit abilities, Fist of the God-Emperor and Black Templars Chapter context."
		if not host.fist_crusader_unit(s, squad): return "Angels Defiant requires the targeted friendly Crusader Squad."
		var reaction: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = reaction.get("declaration", {})
		if reaction.get("kind", "") not in [host.SHOOTING_REACTION_WINDOW, "mounted-shooting-reaction", "stormlance-hurtling"] or reaction.get("owners", []) != [player] or int(reaction.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("player", player)) == player: return "Angels Defiant requires the enemy unit's current attack declaration against this Crusader Squad."
		if s.phase == "shooting":
			if int(s.active) == player or bool(declaration.get("melee", false)): return "Angels Defiant is used against an enemy attack in the opponent's Shooting phase."
		elif s.phase == "fight":
			if not bool(declaration.get("melee", false)): return "Angels Defiant is used against an enemy attack in the Fight phase."
		else: return "Angels Defiant is used in the opponent's Shooting phase or either Fight turn."
		var is_targeted := false
		for row: Variant in declaration.get("entries", []):
			if row is Dictionary and int(row.get("target", -1)) == squad: is_targeted = true
		if not is_targeted: return "The pending enemy attack does not target this Crusader Squad."
	elif rule == host.FIST_AVOWED_DESTRUCTION:
		if not host.Registry.supported(rule) or not host.Registry.enabled(s, rule) or not host.A.enabled(s) or not host.fist_enabled(s, player): return "Avowed Destruction requires current unit abilities, Fist of the God-Emperor and Black Templars Chapter context."
		if not host.fist_crusader_unit(s, squad): return "Avowed Destruction requires a friendly Crusader Squad."
		if s.phase != "fight" or int(s.get("fight_actor", -1)) != player or s.get("fight_step", "") not in ["attacks", "consolidation_reaction"] or squad not in host.Queue.choices(s, player) or bool(s.squads[squad].get("fought", false)): return "Avowed Destruction is used when your Crusader Squad is selected to fight."
	elif rule == host.ADAPTIVE:
		if source_rule == host.ULTRAMARIAN_ADAPTIVITY:
			if not host.blade_ultramar_enabled(s, player) or s.phase != "command" or s.active != player: return "Ultramarian Adaptivity requires your Blade of Ultramar Command phase."
			if not host.marine_unit(s, squad): return "Ultramarian Adaptivity requires a friendly Adeptus Astartes unit."
		elif s.phase != "command" or s.active != player or not host.gladius_enabled(s, player): return "Adaptive Strategy requires your Gladius Command phase."
	elif rule == host.LIONS_WILL:
		if not host.wrath_of_the_rock_enabled(s, player) or s.phase != "command" or int(s.active) != player: return "Lion's Will requires your Wrath of the Rock Command phase."
		if not host.marine_unit(s, squad) or not host.unit_within_objective_range(s, squad): return "Lion's Will requires a friendly Adeptus Astartes unit within range of an objective."
	elif rule == host.FOR_THE_EMPEROR:
		if not host.firestorm_enabled(s, player) or s.phase != "command" or int(s.active) != player: return "For the Emperor! requires your Tacticus Firestorm Force Command phase."
		if not host.Doctrines.codex_fire_patterns(s, squad) or not host.unit_within_objective_range(s, squad): return "For the Emperor! requires a friendly Tacticus unit within range of an objective."
	elif rule == host.TACTICAL_MASTERY:
		if not host.wrath_of_the_rock_enabled(s, player) or s.phase != "command" or s.active != player or player not in s.get("combat_doctrines", {}).get("owners", []): return "Tactical Mastery requires your Wrath of the Rock Command phase."
		if not host.deathwing_or_ravenwing_unit(s, squad): return "Tactical Mastery requires a friendly Deathwing or Ravenwing unit."
	elif rule == host.INESCAPABLE_JUSTICE:
		if not host.wrath_of_the_rock_enabled(s, player) or s.phase != "fight" or int(s.get("fight_actor", -1)) != player or s.get("fight_step", "") != "attacks" or squad not in host.Queue.choices(s, player) or s.squads[squad].fought: return "Inescapable Justice is used when your eligible unit is selected to fight."
		if not host.marine_unit(s, squad): return "Inescapable Justice requires a friendly Adeptus Astartes unit."
	elif rule == host.TACTICAL_FOCUS:
		if not host.Registry.supported(rule) or not host.Doctrines.wrath_of_the_chapter(s, squad): return "Tactical Focus requires your Tacticus Attack Force and a friendly TACTICUS unit."
		if s.phase != "fight" or s.get("fight_step", "") != "consolidate" or int(s.get("fight_actor", -1)) != player or squad not in host.Queue.choices(s, player): return "Tactical Focus is used when your eligible TACTICUS unit is selected to consolidate."
	elif rule == host.TRANSHUMAN_SWIFTNESS:
		if not host.Registry.supported(rule) or not host.Doctrines.wrath_of_the_chapter(s, squad): return "Transhuman Swiftness requires your Tacticus Attack Force and a friendly TACTICUS unit."
		var fight_window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var fighter := int(fight_window.get("fighter", -1))
		var resume_step := str(fight_window.get("resume_step", "attacks"))
		if s.phase != "fight" or s.get("fight_step", "") not in ["attacks", "consolidation_reaction"] or s.get("fight_step", "") != resume_step or fight_window.get("kind", "") != "counter" or fight_window.get("owners", []) != [player] or str(fight_window.get("phase_key", "")) != host.phase_key(s): return "Transhuman Swiftness requires the immediate post-fight reaction window."
		if not s.squads.has(fighter) or int(s.squads[fighter].get("owner", -1)) == player or not bool(s.squads[fighter].get("fought", false)): return "Transhuman Swiftness requires an enemy unit that has just fought."
		if int(s.get("fight_actor", -1)) != int(s.squads[fighter].get("owner", -2)): return "Transhuman Swiftness requires the unit that just fought to own the current Fight action."
		if not host.Queue.eligible(s, squad): return "Transhuman Swiftness requires a friendly unit eligible to fight."
		if not host.unit_within_objective_range(s, squad): return "Transhuman Swiftness requires the unit to be within range of an objective."
		if resume_step == "consolidation_reaction" and typeof(s.get("reaction_queue", null)) != TYPE_ARRAY: return "The forced consolidation reaction queue is malformed."
		if resume_step == "consolidation_reaction" and fighter not in s.get("reaction_queue", []): return "Transhuman Swiftness's trigger is no longer in the forced consolidation reaction queue."
	elif rule == host.RELENTLESS_ASSAULT:
		if source_rule == host.FIRESTORM_RELENTLESS_ASSAULT:
			if not host.firestorm_enabled(s, player) or not host.Registry.enabled(s, host.FIRESTORM_RELENTLESS_ASSAULT) or not host.Doctrines.codex_fire_patterns(s, squad): return "Relentless Assault requires your Tacticus Firestorm Force and a friendly TACTICUS unit."
		elif not host.Registry.enabled(s, host.RELENTLESS_ASSAULT) or not host.Doctrines.wrath_of_the_chapter(s, squad): return "Relentless Assault requires your Tacticus Attack Force and a friendly TACTICUS unit."
		var attack_window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = attack_window.get("declaration", {})
		var is_fight: bool = s.phase == "fight"
		if s.phase not in ["shooting", "fight"] or (s.phase == "shooting" and int(s.active) != player): return "Relentless Assault is used in your Shooting phase or Fight phase."
		if is_fight and (int(s.get("fight_actor", -1)) != player or s.get("fight_step", "") != "attacks"): return "Relentless Assault requires your selected unit's Fight-phase attack activation."
		if attack_window.get("kind", "") != host.RELENTLESS_ASSAULT_WINDOW or attack_window.get("owners", []) != [player] or int(attack_window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad or int(declaration.get("player", -1)) != player or bool(declaration.get("melee", false)) != is_fight: return "Relentless Assault requires the selected unit's immediate attack declaration window."
	elif rule == host.FIRESTORM_POINT_BLANK_BRUTALITY:
		var attack_window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = attack_window.get("declaration", {})
		if not host.firestorm_enabled(s, player) or not host.Registry.enabled(s, host.FIRESTORM_POINT_BLANK_BRUTALITY): return "Point-Blank Brutality requires your Tacticus Firestorm Force."
		if s.phase != "shooting" or int(s.active) != player or s.squads[squad].shot: return "Point-Blank Brutality is used when this unit is selected to shoot in your Shooting phase."
		if "TACTICUS" not in host.unit_keywords(s, squad): return "Point-Blank Brutality requires a friendly TACTICUS unit."
		if not host.Queue.engaged(s, squad): return "Point-Blank Brutality requires the selected unit to be engaged."
		if attack_window.get("kind", "") != host.POINT_BLANK_BRUTALITY_WINDOW or attack_window.get("owners", []) != [player] or int(attack_window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad or int(declaration.get("player", -1)) != player or bool(declaration.get("melee", false)): return "Point-Blank Brutality requires this unit's immediate Shooting attack declaration."
	elif rule == host.RELICS_OF_THE_DARK_AGE:
		var keywords: Array[String] = host.unit_keywords(s, squad)
		if not host.wrath_of_the_rock_enabled(s, player) or s.phase != "shooting" or int(s.active) != player or s.squads[squad].shot: return "Relics of the Dark Age is used when your eligible unit is selected to shoot."
		if "ADEPTUS ASTARTES" not in keywords or ("INFANTRY" not in keywords and "MOUNTED" not in keywords): return "Relics of the Dark Age requires a friendly Adeptus Astartes Infantry or Mounted unit."
	elif rule == host.STORM:
		if source_rule == host.ULTRAMARINES_EXEMPLARY_VIGILANCE:
			if not host.blade_ultramar_enabled(s, player) or s.phase != "shooting" or s.active != player or s.squads[squad].shot or not host.marine_unit(s, squad): return "Exemplary Vigilance requires your Blade of Ultramar Shooting phase and a friendly Adeptus Astartes unit selected to shoot."
		elif s.phase != "shooting" or s.active != player or not host.gladius_enabled(s, player) or s.squads[squad].shot: return "Storm of Devastation requires your Gladius Shooting phase and a unit that has not shot."
	elif rule == host.STORM_OF_FIRE:
		if not host.devastator_brethren_enabled(s, player) or s.phase != "shooting" or s.active != player or s.squads[squad].shot: return "Storm of Fire requires your Devastator Brethren Shooting phase and a unit that has not shot."
	elif rule == host.ARMOUR:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		return host.armour_error(s, player, squad, int(window.get("attacker_squad", -1)), true)
	elif rule == host.ULTRAMARINES_TACTICAL_FORESIGHT:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		return host.tactical_foresight_error(s, player, squad, int(window.get("attacker_squad", -1)), true)
	elif rule == host.MIGHT:
		if source_rule == host.ULTRAMARINES_COURAGE:
			if not host.blade_ultramar_enabled(s, player) or s.phase != "fight" or s.fight_actor != player or s.fight_step not in ["attacks", "consolidation_reaction"] or squad not in host.Queue.choices(s, player) or s.squads[squad].fought: return "Courage and Honour! requires your eligible Blade of Ultramar unit when it is selected to fight."
		else:
			if s.phase != "fight" or not host.gladius_enabled(s, player) or s.squads[squad].fought: return "Might of Angels requires a Gladius unit selected to fight."
			if s.fight_selected != squad and s.fight_actor != player: return "Might of Angels requires a Gladius unit selected to fight."
		if not host.marine_unit(s, squad): return "Courage and Honour! requires a friendly Adeptus Astartes unit." if source_rule == host.ULTRAMARINES_COURAGE else "Might of Angels requires a friendly Adeptus Astartes unit."
	elif rule == host.HUNGRY:
		if s.phase != "fight" or player not in s.get("awakened_dynasty", {}).get("owners", []) or s.squads[squad].fought or s.get("fight_selected", -1) == squad: return "Hungry Void requires an Awakened unit not yet selected to fight."
	elif rule == host.SUDDEN:
		if s.phase != "movement" or s.active != player or player not in s.get("awakened_dynasty", {}).get("owners", []): return "Sudden Storm requires your Awakened Movement phase."
	elif rule == host.TYRANT:
		if s.phase != "shooting" or s.active != player or player not in s.get("awakened_dynasty", {}).get("owners", []) or s.squads[squad].shot: return "Conquering Tyrant requires your Awakened Shooting phase and a unit that has not shot."
	elif rule == host.WORTHY:
		var available_worthy: String = host.worthy_stratagem(s, player)
		if s.phase != "fight" or s.squads[squad].fought or available_worthy.is_empty() or source_rule != available_worthy: return "The selected reaction requires its eligible unit in the Fight phase."
		if source_rule == host.INNER_CIRCLE_DUTY_UNTO_DEATH and (not host.Registry.enabled(s, host.INNER_CIRCLE_DUTY_UNTO_DEATH) or not host.inner_circle_deathwing_unit(s, player, squad)): return "Duty Unto Death requires your Inner Circle Task Force and a friendly Deathwing unit not yet selected to fight."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = window.get("declaration", {})
		if window.get("kind", "") != host.WORTHY_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or int(declaration.get("player", -1)) == player: return "An enemy attack must target this unit before it can use this stratagem."
		var declared_target := false
		for row: Variant in declaration.get("entries", []):
			if row is Dictionary and int(row.get("target", -1)) == squad: declared_target = true
		if not declared_target: return "The pending enemy attack does not target this unit."
	elif rule == host.TACTICS:
		if s.phase != "movement" or s.active == player or not host.gladius_enabled(s, player): return "Responsive Tactics is used in your opponent's Movement phase with Gladius."
		if host.Queue.engaged(s, squad) or not host._infantry_or_mounted(s, squad): return "Responsive Tactics requires an unengaged Adeptus Astartes Infantry or Mounted unit."
		var moved: Dictionary = s.detachment_stratagems.get("last_move", {})
		if moved.get("phase_key", "") != host.phase_key(s) or int(moved.get("owner", player)) == player: return "An enemy unit must have just ended a move."
		if not host._within(s, squad, int(moved.squad), 8.0): return "Responsive Tactics requires the enemy move to end within 8 inches."
	elif rule == host.PHOBOS_TRANSHUMAN_REACTIONS:
		if not host.phobos_transhuman_enabled(s, player) or s.phase != "movement" or int(s.active) == player: return "Transhuman Reactions is used in your opponent's Movement phase with Phobos Shock Force."
		if host.G.alive(s, squad).is_empty() or host.Queue.engaged(s, squad) or "PHOBOS" not in host.unit_keywords(s, squad): return "Transhuman Reactions requires an unengaged friendly PHOBOS unit on the battlefield."
		var moved: Dictionary = s.detachment_stratagems.get("last_move", {})
		var moved_squad := int(moved.get("squad", -1))
		if moved.get("phase_key", "") != host.phase_key(s) or moved_squad < 0 or not s.squads.has(moved_squad) or int(moved.get("owner", player)) != int(s.active) or host.G.alive(s, moved_squad).is_empty(): return "An enemy unit must have just ended a move."
		if not host._within(s, squad, moved_squad, 8.0): return "Transhuman Reactions requires the enemy move to end within 8 inches."
	elif rule == host.MASTERFUL_TACTICS:
		if not host.tactical_brethren_enabled(s, player) or s.phase != "movement" or s.active == player: return "Masterful Tactics is used in the opponent's Movement phase with Tactical Brethren."
		if host.Queue.engaged(s, squad) or not host._marine_infantry_or_mounted(s, squad): return "Masterful Tactics requires an unengaged Adeptus Astartes Infantry or Mounted unit."
		var moved: Dictionary = s.detachment_stratagems.get("last_move", {})
		if moved.get("phase_key", "") != host.phase_key(s) or int(moved.get("owner", player)) == player: return "An enemy unit must have just ended a move."
		if not host._within(s, squad, int(moved.squad), 8.0): return "Masterful Tactics requires the enemy move to end within 8 inches."
	elif rule == host.DOMINATION_FIRE:
		if not host.tactical_brethren_enabled(s, player) or s.phase != "shooting" or s.active != player: return "Domination Fire requires your Tactical Brethren Shooting phase."
		var pending: Dictionary = s.detachment_stratagems.get("domination_pending", {}).get(squad, {})
		if pending.get("phase_key", "") != host.phase_key(s) or int(pending.get("owner", -1)) != player or not s.squads[squad].shot: return "Domination Fire requires a Tactical Brethren unit that has just shot and hit a target."
	elif rule == host.GRAVIS_SIEGE_SUPPRESSION_VOLLEYS:
		if not host.Registry.supported(rule) or not host.gravis_suppression_enabled(s, player): return "Suppression Volleys requires your Gravis Siege Force detachment."
		if s.phase != "shooting" or int(s.active) != player or not host.gravis_unit(s, squad) or not bool(s.squads[squad].get("shot", false)): return "Suppression Volleys requires your GRAVIS unit after it has shot in your Shooting phase."
		var pending: Dictionary = s.detachment_stratagems.get("gravis_suppression_pending", {}).get(squad, {})
		if pending.get("phase_key", "") != host.phase_key(s) or int(pending.get("owner", -1)) != player or enemy_target not in pending.get("targets", []): return "Choose an enemy unit hit by this GRAVIS unit's attacks."
		if not s.squads.has(enemy_target) or int(s.squads[enemy_target].get("owner", -1)) == player or host.living(s, enemy_target).is_empty(): return "Choose a living enemy unit hit by this GRAVIS unit's attacks."
	elif rule == host.HAIL_OF_VENGEANCE:
		var pending: Dictionary = s.detachment_stratagems.get("hail_of_vengeance_pending", {})
		if not host.devastator_brethren_enabled(s, player) or s.phase != "shooting" or s.active == player or pending.get("phase_key", "") != host.phase_key(s) or int(pending.get("player", -1)) != player: return "Hail of Vengeance requires a Devastator Brethren unit destroyed by an enemy Shooting attack."
		if squad not in pending.get("victims", []) or host.living(s, squad).is_empty(): return "Hail of Vengeance targets a friendly unit that lost a model to the pending enemy shooting attack."
		if host.living(s, int(pending.get("attacker", -1))).is_empty(): return "The enemy shooting unit must still be on the battlefield."
	elif rule == host.STORM_OF_VENGEANCE:
		var pending: Dictionary = s.detachment_stratagems.get("storm_of_vengeance_pending", {})
		var selected_reaction: Dictionary = s.detachment_stratagems.get("vengeful", {})
		if s.phase != "shooting" or int(s.active) == player or pending.get("phase_key", "") != host.phase_key(s) or int(pending.get("player", -1)) != player: return "Storm of Vengeance requires a friendly Land Speeder Vengeance after an enemy Shooting activation destroys a nearby Dark Angels unit."
		if str(selected_reaction.get("source", "")) == host.STORM_OF_VENGEANCE: return "Resolve the selected Storm of Vengeance shooter before choosing another."
		if squad not in pending.get("squads", []) or not host.A.has(s, squad, host.STORM_OF_VENGEANCE): return "Choose a Land Speeder Vengeance in the pending Storm of Vengeance reaction."
		if int(s.detachment_stratagems.get("storm_of_vengeance_used", {}).get(str(squad), -1)) == int(s.turn): return "This Land Speeder Vengeance has already used Storm of Vengeance this turn."
		if host.living(s, int(pending.get("attacker", -1))).is_empty(): return "The enemy shooting unit must still be on the battlefield."
	elif rule == host.HUNTERS_INSTINCTS:
		var practical_tactics: bool = source_rule == host.ULTRAMARIAN_PRACTICAL_TACTICS
		if practical_tactics:
			if not host.blade_ultramar_enabled(s, player) or s.phase != "movement" or int(s.active) == player: return "Practical Tactics is used in your opponent's Movement phase with Blade of Ultramar."
			if host.Queue.engaged(s, squad) or not host._marine_infantry_or_mounted(s, squad): return "Practical Tactics requires an unengaged friendly Adeptus Astartes Infantry or Mounted unit."
		else:
			if not host.spearpoint_enabled(s, player) or s.phase != "movement" or int(s.active) == player: return "Hunter's Instincts is used in your opponent's Movement phase."
			if host.Queue.engaged(s, squad) or not host._spearpoint_reactive_unit(s, squad): return "Hunter's Instincts requires an unengaged Adeptus Astartes Infantry, Mounted or Speeder unit."
		var moved: Dictionary = s.detachment_stratagems.get("last_move", {})
		var moved_squad := int(moved.get("squad", -1))
		if moved.get("phase_key", "") != host.phase_key(s) or moved_squad < 0 or not s.squads.has(moved_squad) or int(moved.get("owner", -1)) != int(s.active) or host.living(s, moved_squad).is_empty(): return "An enemy unit must have just ended a move."
		if not host._within(s, squad, moved_squad, 8.0): return "Practical Tactics requires the enemy move to end within 8 inches." if practical_tactics else "Hunter's Instincts requires the enemy move to end within 8 inches."
	elif rule == host.WIND_SWIFT:
		if not host.stormlance_enabled(s, player) or s.phase != "fight" or not s.squads[squad].get("fight_eligible", false) or not host.stormlance_unit(s, squad, true): return "Wind-Swift Evasion requires a Stormlance Mounted unit that was eligible to fight this phase."
	elif rule == host.SUDDEN_ONSLAUGHT:
		if not host.stormlance_enabled(s, player) or s.phase != "movement" or s.active != player or s.squads[squad].moved or not host.stormlance_unit(s, squad): return "Sudden Onslaught requires your unmoved Stormlance Mounted or Speeder unit in the Movement phase."
		if s.get("unit_abilities", {}).get("veil_of_time_pending", {}).has(squad): return "Sudden Onslaught cannot replace an Advance already fixed to 6."
	elif rule == host.HURTLING_TARGETS:
		if not host.stormlance_enabled(s, player) or s.phase != "shooting" or s.active == player or not host.stormlance_unit(s, squad): return "Hurtling Targets requires an enemy Shooting attack targeting your Stormlance Mounted or Speeder unit."
	elif rule == host.EVASIVE_MANOEUVRES:
		if not host.spearpoint_enabled(s, player) or s.phase != "shooting" or s.active == player or not host._mounted_or_speeder(s, squad): return "Evasive Manoeuvres requires an enemy Shooting attack targeting your Spearpoint Mounted or Speeder unit."
		var reaction: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if reaction.get("kind", "") not in [host.SHOOTING_REACTION_WINDOW, "mounted-shooting-reaction", "stormlance-hurtling"] or reaction.get("owners", []) != [player] or int(reaction.get("squad", -1)) != squad: return "No matching detachment shooting reaction is pending."
		var declaration: Dictionary = reaction.get("declaration", {})
		var targeted := false
		for row: Variant in declaration.get("entries", []):
			if row is Dictionary and int(row.get("target", -1)) == squad: targeted = true
		if not targeted or int(declaration.get("player", player)) == player: return "The pending enemy shooting declaration does not target this unit."
	elif rule == host.PHOBOS_UMBRAL_EVASION:
		if not host.phobos_umbral_enabled(s, player) or s.phase != "shooting" or int(s.active) == player or "PHOBOS" not in host.unit_keywords(s, squad): return "Umbral Evasion requires a friendly PHOBOS unit targeted during the opponent's Shooting phase."
		var reaction: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var umbral_targets: Array = reaction.get("umbral_targets", [int(reaction.get("squad", -1))])
		if reaction.get("kind", "") not in [host.SHOOTING_REACTION_WINDOW, "mounted-shooting-reaction", "stormlance-hurtling"] or reaction.get("owners", []) != [player] or squad not in umbral_targets: return "No matching Umbral Evasion shooting reaction is pending."
		var declaration: Dictionary = reaction.get("declaration", {})
		if declaration.get("kind", "") != "attack" or bool(declaration.get("melee", false)) or int(declaration.get("player", player)) == player: return "Umbral Evasion requires a pending enemy ranged attack declaration."
		var targeted := false
		for row: Variant in declaration.get("entries", []):
			if row is Dictionary and int(row.get("target", -1)) == squad: targeted = true
		if not targeted: return "The pending enemy shooting declaration does not target this PHOBOS unit."
	elif rule == host.SKYBORNE_SURVEILLANCE:
		if not host.Registry.supported(rule) or not host.darkflight_enabled(s, player) or s.phase != "shooting" or int(s.active) != player: return "Skyborne Surveillance requires your Darkflight Pursuit Shooting phase."
		var pending: Dictionary = s.detachment_stratagems.get("darkflight_skyborne_pending", {})
		if pending.get("phase_key", "") != host.phase_key(s) or int(pending.get("player", -1)) != player or int(pending.get("squad", -1)) != squad: return "Skyborne Surveillance is only available after this Ravenwing Fly unit has shot."
		if not host.darkflight_ravenwing_fly_unit(s, player, squad) or not bool(s.squads[squad].get("shot", false)): return "Skyborne Surveillance requires the Ravenwing Fly unit that just shot."
	elif rule == host.WINGS_OF_SHADOW:
		if not host.Registry.supported(rule) or not host.darkflight_enabled(s, player) or s.phase != "shooting" or int(s.active) == player: return "Wings of Shadow requires a Darkflight Pursuit unit targeted during your opponent's Shooting phase."
		var reaction: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = reaction.get("declaration", {})
		if reaction.get("kind", "") != host.DARKFLIGHT_WINDOW or reaction.get("owners", []) != [player] or int(reaction.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or bool(declaration.get("melee", false)) or int(declaration.get("player", player)) == player: return "No matching Wings of Shadow attack declaration is pending."
		var targeted := false
		for row: Variant in declaration.get("entries", []):
			if row is Dictionary and int(row.get("target", -1)) == squad: targeted = true
		if not targeted or not host.darkflight_ravenwing_unit(s, player, squad): return "Wings of Shadow requires the pending enemy attack to target a Ravenwing Fly or Mounted unit."
	elif rule == host.WE_ARE_VENGEANCE:
		if not host.Registry.supported(rule) or not host.darkflight_enabled(s, player) or s.phase != "shooting" or int(s.active) == player: return "We Are Vengeance requires Darkflight Pursuit during your opponent's Shooting phase."
		if host.Queue.engaged(s, squad) or not host.darkflight_ravenwing_fly_unit(s, player, squad): return "We Are Vengeance requires an unengaged Ravenwing Fly unit."
		var pending: Dictionary = s.detachment_stratagems.get("darkflight_vengeance_pending", {})
		if pending.get("phase_key", "") != host.phase_key(s) or int(pending.get("player", -1)) != player or squad not in pending.get("targets", []): return "An enemy unit must have just shot after targeting this Ravenwing Fly unit."
		var attacker := int(pending.get("attacker", -1))
		if not s.squads.has(attacker) or int(s.squads[attacker].get("owner", -1)) != int(s.active) or not bool(s.squads[attacker].get("shot", false)): return "The triggering enemy shooting activation is no longer available."
		for use: Dictionary in s.get("stratagems", {}).get("uses", []):
			if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == host.phase_key(s) and str(use.get("stratagem", "")) == host.WE_ARE_VENGEANCE: return "We Are Vengeance has already been used this phase."
	elif rule == host.SPEAR_THRUST:
		if not host.spearpoint_enabled(s, player) or s.phase != "fight" or s.fight_actor != player or s.fight_step not in ["attacks", "consolidation_reaction"] or squad not in host.Queue.choices(s, player) or not host.spearpoint_unit(s, squad): return "Spear Thrust and Sabre Swing requires your eligible Adeptus Astartes unit when it is selected to fight."
	elif rule == host.GENE_WROUGHT_MIGHT:
		if not host.assault_brethren_enabled(s, player) or s.phase != "fight" or s.fight_actor != player or s.fight_step not in ["attacks", "consolidation_reaction"] or squad not in host.Queue.choices(s, player) or not host.spearpoint_unit(s, squad): return "Gene-Wrought Might requires your eligible Adeptus Astartes unit when it is selected to fight."
	elif rule == host.FLAWLESS_RIDERS:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if not host.mobile_declaration_available(s, player, squad, rule): return "Flawless Riders requires an eligible mounted Spearpoint unit selected to move or charge, with 1 CP available."
		if window.get("kind", "") != host.UNSTOPPABLE_WINDOW or int(window.get("squad", -1)) != squad or window.get("owners", []) != [player] or str(window.get("trigger", "")) != s.phase: return "Flawless Riders is used when this mounted unit is selected to move or declares a charge."
	elif rule == host.MOBILE_LETHALITY:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var move_type := str(window.get("move_type", ""))
		if not host.mobile_declaration_available(s, player, squad, rule, move_type): return "Mobile Lethality requires your eligible Spearpoint Adeptus Astartes unit to be selected to Advance or Fall Back in your Movement phase, with 1 CP available."
		if window.get("kind", "") != host.UNSTOPPABLE_WINDOW or int(window.get("squad", -1)) != squad or window.get("owners", []) != [player] or str(window.get("trigger", "")) != "movement": return "Mobile Lethality is used when this unit is selected to Advance or Fall Back."
	elif rule == host.WITHDRAW_AND_REGROUP:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if s.phase != "fight" or int(s.active) == player or window.get("kind", "") != "end" or player not in window.get("owners", []): return "Withdraw and Regroup is used at the end of your opponent's Fight phase."
		if not host._withdraw_and_regroup_available(s, player, squad): return "Withdraw and Regroup requires an eligible, unengaged Adeptus Astartes Mounted or Speeder unit on the battlefield, with 1 CP available."
	elif rule == host.TERMINATOR_GUNSHIP_EXTRACTION:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if s.phase != "fight" or int(s.active) == player or window.get("kind", "") != "end" or player not in window.get("owners", []): return "Gunship Extraction is used at the end of your opponent's Fight phase."
		if squad not in host.gunship_extraction_squads(s, player): return "Gunship Extraction requires an unengaged friendly Adeptus Astartes Terminator unit on the battlefield, with 1 CP available."
	elif rule == host.PHOBOS_SHADOW_TACTICAL_WITHDRAWAL:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if not host.Registry.supported(rule) or not host.phobos_tactical_withdrawal_enabled(s, player): return "Tactical Withdrawal requires your Phobos Shadow Force detachment."
		if s.phase != "fight" or int(s.active) == player or window.get("kind", "") != "end" or player not in window.get("owners", []): return "Tactical Withdrawal is used at the end of your opponent's Fight phase."
		if squad not in host.phobos_tactical_withdrawal_squads(s, player): return "Tactical Withdrawal requires an unengaged friendly PHOBOS or SCOUT SQUAD unit on the battlefield, with 1 CP available."
	elif rule == host.PHOBOS_SHADOW_MORTIS_SNARES:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if not host.Registry.supported(rule) or not host.phobos_mortis_snares_enabled(s, player): return "Mortis Snares requires your Phobos Shadow Force detachment."
		if s.phase != "movement" or int(s.active) != player or window.get("kind", "") != "end" or player not in window.get("owners", []): return "Mortis Snares is used at the end of your Movement phase."
		if not host._phobos_mortis_snares_available(s, player, squad): return "Mortis Snares requires an eligible unengaged friendly PHOBOS or SCOUT SQUAD unit controlling an objective, with 1 CP available."
	elif rule == host.MERCY_IS_WEAKNESS:
		if "ironclad-champions" not in s.detachment_stratagems.get("modes", []) or not s.get("combat_doctrines", {}).get("ironclad_champions", false) or player not in s.get("combat_doctrines", {}).get("owners", []) or not host.Doctrines.enduring_vengeance(s, squad): return "Mercy is Weakness requires your Ironclad Champions Dreadnought unit."
		var selected_to_attack: bool = s.phase == "shooting" and s.active == player and not s.squads[squad].shot
		selected_to_attack = selected_to_attack or (s.phase == "fight" and s.fight_actor == player and s.fight_step == "attacks" and (s.fight_selected == squad or squad in host.Queue.choices(s, player)))
		if not selected_to_attack: return "Mercy is Weakness is used when your Dreadnought is selected to attack."
	elif rule in [host.GRAVIS_LINEBREAKER_ANNIHILATING_FORCE, host.GRAVIS_SIEGE_ANNIHILATING_FORCE]:
		if not host.Registry.supported(rule) or host.gravis_annihilating_rule(s, player) != rule: return "Annihilating Force requires your Gravis Linebreaker or Gravis Siege Force detachment."
		if not host.gravis_unit(s, squad): return "Annihilating Force requires a friendly GRAVIS unit."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = window.get("declaration", {})
		var selected_to_attack: bool = s.phase == "shooting" and s.active == player and not s.squads[squad].shot
		selected_to_attack = selected_to_attack or (s.phase == "fight" and s.fight_actor == player and s.fight_step == "attacks" and (s.fight_selected == squad or squad in host.Queue.choices(s, player)) and not s.squads[squad].fought)
		if not selected_to_attack or window.get("kind", "") != host.GRAVIS_ANNIHILATING_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad or int(declaration.get("player", -1)) != player or bool(declaration.get("melee", false)) != (s.phase == "fight"):
			return "Annihilating Force is used when your GRAVIS unit is selected to attack."
	elif rule == host.TERMINATOR_MERCILESS_VETERANS:
		if host.terminator_merciless_rule(s, player).is_empty(): return "Merciless Veterans requires your Terminator Storm Force detachment."
		if s.phase != "shooting" or int(s.active) != player or s.squads[squad].shot: return "Merciless Veterans is used when your Terminator unit is selected to shoot."
		var keywords: Array[String] = host.unit_keywords(s, squad)
		if "ADEPTUS ASTARTES" not in keywords or "TERMINATOR" not in keywords: return "Merciless Veterans requires a friendly Adeptus Astartes Terminator unit."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = window.get("declaration", {})
		if window.get("kind", "") != host.TERMINATOR_MERCILESS_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad or int(declaration.get("player", -1)) != player or bool(declaration.get("melee", true)):
			return "Merciless Veterans is used when your Terminator unit is selected to shoot."
	elif rule in [host.PHOBOS_STRIKE_FROM_SHADOWS, host.PHOBOS_SHADOW_STRIKE_FROM_SHADOWS]:
		if rule == host.PHOBOS_STRIKE_FROM_SHADOWS and not host.phobos_shock_enabled(s, player): return "Strike from the Shadows requires your Phobos Shock Force detachment."
		if rule == host.PHOBOS_SHADOW_STRIKE_FROM_SHADOWS and not host.phobos_shadow_strike_enabled(s, player): return "Strike from the Shadows requires your Phobos Shadow Force detachment."
		if "PHOBOS" not in host.unit_keywords(s, squad): return "Strike from the Shadows requires a friendly PHOBOS unit."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = window.get("declaration", {})
		var is_fight: bool = s.phase == "fight"
		var selected_to_attack: bool = s.phase == "shooting" and int(s.active) == player and not bool(s.squads[squad].get("shot", false))
		selected_to_attack = selected_to_attack or (is_fight and int(s.get("fight_actor", -1)) == player and s.get("fight_step", "") == "attacks" and (int(s.get("fight_selected", -1)) == squad or squad in host.Queue.choices(s, player)) and not bool(s.squads[squad].get("fought", false)))
		if not selected_to_attack or s.phase not in ["shooting", "fight"]: return "Strike from the Shadows is used when your hidden PHOBOS unit is selected to attack in your Shooting or Fight phase."
		if not host.phobos_unit_hidden(s, squad): return "Strike from the Shadows requires every living model in the PHOBOS unit to be hidden."
		if window.get("kind", "") != host.PHOBOS_STRIKE_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad or int(declaration.get("player", -1)) != player or bool(declaration.get("melee", false)) != is_fight:
			return "Strike from the Shadows requires the selected unit's immediate attack declaration window."
	elif rule == host.MEDUSA_METHODICAL_BRUTALITY:
		if not host.Registry.supported(rule): return "Methodical Brutality is blocked pending local validation."
		if not host.A.enabled(s) or not host.medusa_wrath_enabled(s, player): return "Methodical Brutality requires current unit abilities, Medusa's Wrath and Iron Hands Chapter context."
		if not host.marine_unit(s, squad): return "Methodical Brutality requires a friendly Adeptus Astartes unit."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = window.get("declaration", {})
		var selected_to_attack: bool = s.phase == "shooting" and int(s.active) == player and not bool(s.squads[squad].get("shot", false))
		selected_to_attack = selected_to_attack or (s.phase == "fight" and int(s.fight_actor) == player and s.fight_step == "attacks" and (int(s.fight_selected) == squad or squad in host.Queue.choices(s, player)) and not bool(s.squads[squad].get("fought", false)))
		if not selected_to_attack or window.get("kind", "") != host.METHODICAL_BRUTALITY_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad or int(declaration.get("player", -1)) != player or bool(declaration.get("melee", false)) != (s.phase == "fight"):
			return "Methodical Brutality is used when your Adeptus Astartes unit is selected to attack."
	elif rule == host.VOW_PIOUS_ENMITY:
		if not host.Registry.supported(rule) or not host.A.enabled(s) or not host.vow_sworn_enabled(s, player): return "Pious Enmity requires current unit abilities, Vow-sworn Crusaders and Black Templars Chapter context."
		if not host.chaplain_or_judiciar_unit(s, squad): return "Pious Enmity requires a friendly Chaplain or Judiciar unit."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = window.get("declaration", {})
		var selected_to_fight: bool = s.phase == "fight" and int(s.get("fight_actor", -1)) == player and s.get("fight_step", "") == "attacks" and (int(s.get("fight_selected", -1)) == squad or squad in host.Queue.choices(s, player)) and not bool(s.squads[squad].get("fought", false))
		if not selected_to_fight or window.get("kind", "") != host.PIOUS_ENMITY_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad or int(declaration.get("player", -1)) != player or not bool(declaration.get("melee", false)):
			return "Pious Enmity is used when your Chaplain or Judiciar unit is selected to fight."
	elif rule == host.VOW_FOR_THE_EMPERORS_HONOUR:
		if not host.Registry.supported(rule) or not host.A.enabled(s) or not host.vow_sworn_enabled(s, player): return "For the Emperor's Honour! requires current unit abilities, Vow-sworn Crusaders and Black Templars Chapter context."
		if not host.marine_infantry_unit(s, squad): return "For the Emperor's Honour! requires a friendly Adeptus Astartes Infantry unit."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = window.get("declaration", {})
		var selected_to_fight: bool = s.phase == "fight" and int(s.get("fight_actor", -1)) == player and s.get("fight_step", "") == "attacks" and (int(s.get("fight_selected", -1)) == squad or squad in host.Queue.choices(s, player)) and not bool(s.squads[squad].get("fought", false))
		if not selected_to_fight or window.get("kind", "") != host.FOR_THE_EMPERORS_HONOUR_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad or int(declaration.get("player", -1)) != player or not bool(declaration.get("melee", false)):
			return "For the Emperor's Honour! is used when your Adeptus Astartes Infantry unit is selected to fight."
	elif rule == host.VOW_SPOOR_OF_THE_UNHOLY:
		if not host.Registry.supported(rule) or not host.A.enabled(s) or not host.vow_sworn_enabled(s, player): return "Spoor of the Unholy requires current unit abilities, Vow-sworn Crusaders and Black Templars Chapter context."
		if not host.marine_unit(s, squad): return "Spoor of the Unholy requires a friendly Adeptus Astartes unit."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = window.get("declaration", {})
		var selected_to_attack := false
		if s.phase == "shooting": selected_to_attack = int(s.get("active", -1)) == player and not bool(s.squads[squad].get("shot", false))
		elif s.phase == "fight": selected_to_attack = int(s.get("fight_actor", -1)) == player and s.get("fight_step", "") == "attacks" and (int(s.get("fight_selected", -1)) == squad or squad in host.Queue.choices(s, player)) and not bool(s.squads[squad].get("fought", false))
		var expected_melee: bool = s.phase == "fight"
		if not selected_to_attack or window.get("kind", "") != host.SPOOR_OF_THE_UNHOLY_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad or int(declaration.get("player", -1)) != player or bool(declaration.get("melee", false)) != expected_melee:
			return "Spoor of the Unholy is used when your Adeptus Astartes unit is selected to attack in your Shooting phase or the Fight phase."
	elif rule == host.VOW_DREAD_CRUSADERS:
		if not host.Registry.supported(rule) or not host.Registry.enabled(s, rule) or not host.A.enabled(s) or not host.vow_sworn_enabled(s, player): return "Dread Crusaders requires current unit abilities, Vow-sworn Crusaders and Black Templars Chapter context."
		if not host.marine_infantry_unit(s, squad): return "Dread Crusaders requires the selected charge target to be a friendly Adeptus Astartes Infantry unit."
		if s.phase != "charge" or int(s.get("active", -1)) == player: return "Dread Crusaders is used in your opponent's Charge phase."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != host.DREAD_CRUSADERS_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or int(window.get("attacker_squad", -1)) != enemy_squad or window.get("phase_key", "") != host.phase_key(s) or str(window.get("resolution_frame_id", "")).is_empty(): return "Dread Crusaders requires the current charge-target reaction."
		var pending_charge: Dictionary = s.get("pending_charge", {})
		if pending_charge.is_empty() or int(pending_charge.get("squad", -1)) != enemy_squad or not s.squads.has(enemy_squad) or int(s.squads[enemy_squad].get("owner", -1)) != int(s.active): return "The charging unit that selected this target is no longer resolving its Charge."
		if squad not in pending_charge.get("targets", []): return "Dread Crusaders can target only a unit currently selected as a charge target."
	elif rule == host.VOW_DEVOUT_PUSH:
		if not host.Registry.supported(rule) or not host.Registry.enabled(s, rule) or not host.A.enabled(s) or not host.vow_sworn_enabled(s, player): return "Devout Push requires current unit abilities, Vow-sworn Crusaders and Black Templars Chapter context."
		if not host.marine_infantry_unit(s, squad): return "Devout Push requires a friendly Adeptus Astartes Infantry unit."
		if s.phase != "fight" or int(s.get("fight_actor", -1)) != player or s.get("fight_step", "") not in ["pile_in", "consolidate"] or squad not in host.Queue.choices(s, player): return "Devout Push is used when your eligible Infantry unit is selected for a pile-in or consolidation move."
	elif rule == host.VOW_HERESY_BEGETS_RETRIBUTION:
		if not host.Registry.supported(rule) or not host.Registry.enabled(s, rule) or not host.A.enabled(s) or not host.vow_sworn_enabled(s, player): return "Heresy Begets Retribution requires current unit abilities, Vow-sworn Crusaders and Black Templars Chapter context."
		if not host.marine_infantry_unit(s, squad): return "Heresy Begets Retribution requires a friendly Adeptus Astartes Infantry unit."
		if s.phase != "movement" or int(s.get("active", -1)) == player: return "Heresy Begets Retribution is used during your opponent's Movement phase."
		var reaction_window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var trigger_squad := int(reaction_window.get("squad", -1))
		if reaction_window.get("kind", "") != host.MOVEMENT_REACTION_WINDOW or reaction_window.get("owners", []) != [player] or reaction_window.get("phase_key", "") != host.phase_key(s): return "Heresy Begets Retribution requires the current post-move reaction."
		if not s.squads.has(trigger_squad) or int(s.squads[trigger_squad].get("owner", -1)) != int(s.active) or host.living(s, trigger_squad).is_empty(): return "The enemy unit that ended its move is no longer a valid trigger."
		if bool(s.squads[squad].get("moved", false)): return "Heresy Begets Retribution requires a unit that has not moved this phase."
		if host.Queue.engaged(s, squad): return "Heresy Begets Retribution requires an unengaged unit."
		var within_trigger_range := false
		for unit_model: int in host.living(s, squad):
			if host.G.distance_to_target(s, s.units[unit_model], trigger_squad) <= 8.001: within_trigger_range = true
		if not within_trigger_range: return "Heresy Begets Retribution requires the friendly unit to be within 8 inches of the enemy unit that just moved."
		if enemy_squad not in host.heresy_closest_enemy_targets(s, squad): return "Choose one of the closest enemy units as the Surge target."
	elif rule == host.MEDUSA_UNBOWED_CONVICTION:
		if not host.Registry.supported(rule): return "Unbowed Conviction is blocked pending local validation."
		if not host.A.enabled(s) or not host.medusa_wrath_enabled(s, player): return "Unbowed Conviction requires current unit abilities, Medusa's Wrath and Iron Hands Chapter context."
		if not host.marine_unit(s, squad): return "Unbowed Conviction requires a friendly Adeptus Astartes unit."
		if s.phase != "command" or int(s.active) != player: return "Unbowed Conviction is used in your Command phase."
		if not host.below_starting_strength(s, squad): return "Unbowed Conviction requires a friendly unit below Starting Strength."
	elif rule == host.MEDUSA_ANCIENT_FURY:
		if not host.Registry.supported(rule): return "Ancient Fury is blocked pending local validation."
		if not host.A.enabled(s) or not host.medusa_wrath_enabled(s, player): return "Ancient Fury requires current unit abilities, Medusa's Wrath and Iron Hands Chapter context."
		if not host.marine_unit(s, squad) or "DREADNOUGHT" not in host.unit_keywords(s, squad): return "Ancient Fury requires a friendly Adeptus Astartes Dreadnought unit."
		if s.phase != "command" or int(s.active) != player: return "Ancient Fury is used in your Command phase."
	elif rule == host.MEDUSA_POWER_OF_MACHINE_SPIRIT:
		if not host.Registry.supported(rule): return "Power of the Machine Spirit is blocked pending local validation."
		if not host.A.enabled(s) or not host.medusa_wrath_enabled(s, player): return "Power of the Machine Spirit requires current unit abilities, Medusa's Wrath and Iron Hands Chapter context."
		if s.phase != "shooting" or int(s.active) == player: return "Power of the Machine Spirit is used in your opponent's Shooting phase."
		var pending: Dictionary = s.get("detachment_stratagems", {}).get("medusa_power_pending", {})
		if pending.get("phase_key", "") != host.phase_key(s) or int(pending.get("player", -1)) != player or squad not in pending.get("targets", []): return "Power of the Machine Spirit requires this Vehicle to have been targeted while unengaged by the enemy unit that just shot."
		if host.living(s, int(pending.get("attacker", -1))).is_empty(): return "The enemy unit that triggered Power of the Machine Spirit must still be on the battlefield."
		if not host.marine_unit(s, squad) or "VEHICLE" not in host.unit_keywords(s, squad): return "Power of the Machine Spirit requires a friendly Adeptus Astartes Vehicle."
	elif rule == host.TERMINATOR_TACTICAL_DREADNOUGHT_FORTITUDE:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		return host.terminator_fortitude_error(s, player, squad, int(window.get("attacker_squad", -1)), true)
	elif rule == host.GRAVIS_LINEBREAKER_ARMOURED_IMPACT:
		if not host.Registry.supported(rule) or not host.Doctrines.has_detachment(s, player, "gravis-linebreaker-force") or "gravis-linebreaker-force" not in s.detachment_stratagems.get("modes", []): return "Armoured Impact requires your Gravis Linebreaker Force detachment."
		if not host.gravis_unit(s, squad) or s.phase != "charge" or int(s.active) != player or not bool(s.squads[squad].get("charged", false)): return "Armoured Impact requires your GRAVIS unit after it ends a charge move."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != "hammer-of-wrath" or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad: return "Armoured Impact requires the current post-charge choice."
		if not s.squads.has(enemy_squad) or int(s.squads[enemy_squad].get("owner", -1)) == player or host.living(s, enemy_squad).is_empty(): return "Choose a living enemy unit engaged with your charging unit."
		var engaged := false
		for friendly_model: int in host.living(s, squad):
			for enemy_model: int in host.living(s, enemy_squad):
				if host.G.within_engagement(s.units[friendly_model], s.units[enemy_model]):
					engaged = true
					break
			if engaged: break
		if not engaged: return "Choose a living enemy unit engaged with your charging unit."
	elif rule == host.INNER_CIRCLE_WRATH_OF_THE_LION:
		if not host.Registry.supported(rule) or not host.inner_circle_deathwing_unit(s, player, squad): return "Wrath of the Lion requires your Inner Circle Task Force and a friendly Deathwing unit."
		if s.phase != "charge" or int(s.active) != player or not bool(s.squads[squad].get("charged", false)): return "Wrath of the Lion is used when your Deathwing unit ends a Charge move."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != "hammer-of-wrath" or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad: return "Wrath of the Lion requires the current post-charge choice."
		if not s.squads.has(enemy_squad) or int(s.squads[enemy_squad].get("owner", -1)) == player or host.living(s, enemy_squad).is_empty(): return "Choose a living enemy unit engaged with your charging Deathwing unit."
		var engaged := false
		for friendly_model: int in host.G.alive(s, squad):
			for enemy_model: int in host.G.alive(s, enemy_squad):
				if host.G.within_engagement(s.units[friendly_model], s.units[enemy_model]):
					engaged = true
					break
			if engaged: break
		if not engaged: return "Choose a living enemy unit engaged with your charging Deathwing unit."
	elif rule == host.INNER_CIRCLE_RELIC_TELEPORTARIUM:
		if not host.Registry.enabled(s, host.INNER_CIRCLE_RELIC_TELEPORTARIUM) or not host.inner_circle_deathwing_reserve(s, player, squad): return "Relic Teleportarium requires your Inner Circle Task Force and a friendly Deathwing unit in reserves."
		if s.phase != "movement" or int(s.active) != player: return "Relic Teleportarium is used in your Movement phase."
		var reserves: Variant = s.get("unit_abilities", {}).get("reserves", {})
		if not reserves is Dictionary or not reserves.has(squad): return "Relic Teleportarium requires this Deathwing unit to be in Strategic Reserves."
		if not host.reserve_unit_has_deep_strike(s, squad): return "Relic Teleportarium requires every model in the unit to have Deep Strike."
		if not host.MarineEnhancements.ingress_round_allowed(s, squad): return "This unit cannot make an ingress move in this battle round."
	elif rule == host.GRAVIS_LINEBREAKER_PURGATION_PUSH:
		if not host.Registry.supported(rule) or not host.Doctrines.has_detachment(s, player, "gravis-linebreaker-force") or "gravis-linebreaker-force" not in s.detachment_stratagems.get("modes", []): return "Purgation Push requires your Gravis Linebreaker Force detachment."
		if not host.gravis_unit(s, squad): return "Purgation Push requires a friendly GRAVIS unit."
		if not host.TacticalFluidity.purgation_push_eligible(s, squad, player): return "Purgation Push requires your unengaged GRAVIS unit after it shoots in your Shooting phase."
	elif rule == host.GRAVIS_SIEGE_STAND_UNYIELDING:
		if not host.Registry.supported(rule) or not host.gravis_siege_enabled(s, player): return "Stand Unyielding requires your Gravis Siege Force detachment."
		if s.phase != "movement" or int(s.active) != player or squad not in host.stand_unyielding_squads(s, player): return "Stand Unyielding requires your GRAVIS unit controlling an objective at the end of your Movement phase."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != "end" or player not in window.get("owners", []): return "Stand Unyielding is chosen in your Movement phase end window."
		if objective not in host.stand_unyielding_objectives(s, squad): return "Choose one objective controlled by this GRAVIS unit."
	elif rule == host.GAUNTLET_STORM_AND_SECURE:
		if not host.Registry.supported(rule) or not host.gauntlet_enabled(s, player): return "Storm and Secure requires your Gauntlet Task Force detachment."
		if s.phase != "movement" or int(s.active) != player or squad not in host.gauntlet_storm_and_secure_squads(s, player): return "Storm and Secure requires your eligible Astartes Transport at the end of your Movement phase."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != "end" or player not in window.get("owners", []): return "Storm and Secure is chosen in your Movement phase end window."
		if objective not in host.gauntlet_storm_and_secure_objectives(s, squad): return "Choose one objective controlled by this Transport while it carries an Astartes Battleline unit."
	elif rule == host.GAUNTLET_DUTY_IS_NEVER_DONE:
		if not host.Registry.supported(rule) or not host.gauntlet_enabled(s, player): return "Duty is Never Done requires your Gauntlet Task Force detachment."
		if s.phase != "fight": return "Duty is Never Done is used at the end of the Fight phase."
		if not host._marine_infantry(s, squad): return "Duty is Never Done requires a friendly ADEPTUS ASTARTES INFANTRY unit."
		if not bool(s.squads[squad].get("fight_eligible", false)): return "Duty is Never Done requires a unit that was eligible to fight this phase."
		if host.Queue.engaged(s, squad): return "Duty is Never Done requires the unit to be unengaged."
		if require_end_window:
			var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
			if window.get("kind", "") != "end" or player not in window.get("owners", []): return "Duty is Never Done is chosen in the Fight phase end window."
	elif rule == host.GAUNTLET_AGGRESSIVE_DISEMBARKATION:
		if not host.Registry.supported(rule) or not host.gauntlet_enabled(s, player): return "Aggressive Disembarkation requires your Gauntlet Task Force detachment."
	elif rule == host.ADAMANTINE_TERROR:
		if "ironclad-champions" not in s.detachment_stratagems.get("modes", []) or not s.get("combat_doctrines", {}).get("ironclad_champions", false) or player not in s.get("combat_doctrines", {}).get("owners", []) or not host.Doctrines.enduring_vengeance(s, squad): return "Adamantine Terror requires your Ironclad Champions Dreadnought unit."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if s.phase != "fight" or window.get("kind", "") != "start" or window.get("owners", []).is_empty() or int(window.owners[0]) != player: return "Adamantine Terror is used at the start of the Fight phase."
		if host.adamantine_targets(s, squad).is_empty(): return "Adamantine Terror requires at least one enemy unit engaged with this Dreadnought."
	elif rule == host.UNSTOPPABLE_ADVANCE:
		if not host.mobile_declaration_available(s, player, squad, rule): return "Unstoppable Advance requires your eligible Ironclad Champions Dreadnought to be selected to move or charge, with 1 CP available."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != host.UNSTOPPABLE_WINDOW or int(window.get("squad", -1)) != squad or window.get("owners", []) != [player]: return "Unstoppable Advance is used when this Dreadnought is selected to move or declares a charge."
		if str(window.get("trigger", "")) != str(s.phase): return "Unstoppable Advance is only available for the selected Movement or Charge phase action."
	elif rule == host.KNIGHTS_OF_IRON:
		if not host.mobile_declaration_available(s, player, squad, rule): return "Knights of Iron requires an eligible Ravenwing unit selected to move or charge in your Wrath of the Rock detachment, with 1 CP available."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != host.UNSTOPPABLE_WINDOW or int(window.get("squad", -1)) != squad or window.get("owners", []) != [player]: return "Knights of Iron is used when this Ravenwing unit is selected to move or declares a charge."
		if str(window.get("trigger", "")) != str(s.phase): return "Knights of Iron is only available for the selected Movement or Charge phase action."
	elif rule == host.IRONSTORM_MIGHT:
		if not host.Registry.supported(rule): return "Might of the Machine Spirit is blocked pending local validation."
		if not host.ironstorm_enabled(s, player) or s.phase != "command" or int(s.active) != player or not host.ironstorm_vehicle_unit(s, squad): return "Might of the Machine Spirit requires your Command phase and an eligible Ironstorm Vehicle unit."
	elif rule == host.IRONSTORM_HEADHUNTER:
		if not host.Registry.supported(rule): return "Headhunter Doctrine is blocked pending local validation."
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var declaration: Dictionary = window.get("declaration", {})
		if not host.ironstorm_enabled(s, player) or s.phase != "shooting" or int(s.active) != player or s.squads[squad].shot or not host.ironstorm_vehicle_unit(s, squad): return "Headhunter Doctrine requires an eligible Ironstorm Vehicle selected to shoot in your Shooting phase."
		if window.get("kind", "") != host.HEADHUNTER_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != squad: return "Headhunter Doctrine is used when the Vehicle is selected to shoot."
	elif rule == host.IRONSTORM_LAYERED_CERAMITE:
		if not host.Registry.supported(rule): return "Layered Ceramite is blocked pending local validation."
		if not host.ironstorm_enabled(s, player) or not host.layered_ceramite_triggered(s, squad): return "Layered Ceramite is available when this friendly Ironstorm Vehicle suffers a mortal wound."
	elif rule == host.MEDUSA_SPIRITS_OF_IRON:
		if not host.Registry.supported(rule): return "Spirits of Iron is blocked pending local validation."
		if not host.medusa_wrath_enabled(s, player): return "Spirits of Iron requires Medusa's Wrath and Iron Hands Chapter context."
		if not host.spirits_of_iron_triggered(s, squad): return "Spirits of Iron is available when this friendly Adeptus Astartes unit suffers a mortal wound."
	elif rule == host.MEDUSA_VENGEFUL_ANIMUS:
		if not host.Registry.supported(rule): return "Vengeful Animus is blocked pending local validation."
		if not host.medusa_wrath_enabled(s, player): return "Vengeful Animus requires Medusa's Wrath and Iron Hands Chapter context."
		if not host.vengeful_animus_triggered(s, player, squad, model): return "Vengeful Animus is used after this friendly Adeptus Astartes Vehicle is destroyed and before its Deadly Demise roll."
	elif rule == host.UNDYING:
		var after: Dictionary = s.detachment_stratagems.get("after", {})
		if player not in s.get("awakened_dynasty", {}).get("owners", []): return "Undying Legions requires an Awakened unit."
		if s.phase not in ["shooting", "fight"] or not host.Reanimation.enabled(s) or not host.supported_reanimation_unit(s, squad): return "Undying Legions requires a supported Necron unit in the opponent's Shooting or Fight phase."
		if after.get("phase_key", "") != host.phase_key(s) or squad not in after.get("victims", []): return "Undying Legions is used just after an enemy unit destroys models in your unit."
		if bool(after.get("undying_closed", false)): return "The Undying Legions reaction for this attack has already been resolved."
	elif rule == host.ETERNAL:
		if player not in s.get("awakened_dynasty", {}).get("owners", []): return "Eternal Revenant requires an Awakened Infantry Character."
		if s.get("unit_abilities", {}).get("window", {}).get("kind", "") != "end": return "Eternal Revenant is used at the end of the phase."
		var destroyed: Dictionary = host._destroyed_record(s, player, squad, model)
		if destroyed.is_empty(): return "Eternal Revenant requires a Necron Infantry Character destroyed this phase."
		if s.detachment_stratagems.revived.has(destroyed.model): return "Each model can return with Eternal Revenant only once per battle."
	elif rule == host.VENGEFUL:
		if s.phase != "shooting" or s.active == player or player not in s.get("awakened_dynasty", {}).get("owners", []): return "Vengeful Stars is used in your opponent's Shooting phase."
		if not s.detachment_stratagems.get("vengeful", {}).is_empty() and s.detachment_stratagems.vengeful.get("phase_key", "") == host.phase_key(s): return "A Vengeful Stars shooting is already waiting."
		if not host._character_unit(s, squad): return "Vengeful Stars requires a living Necron Character unit."
		var after: Dictionary = s.detachment_stratagems.get("after", {})
		if after.get("phase_key", "") != host.phase_key(s) or after.get("wiped", []).is_empty(): return "Vengeful Stars is used just after an enemy unit destroys a nearby Necron unit."
		if bool(after.get("vengeful_closed", false)): return "The Vengeful Stars reaction for this attack has already been resolved."
		if host.living(s, int(after.get("attacker", -1))).is_empty(): return "The destroying unit must still be on the battlefield."
		if not host._near_wiped(s, squad, after.wiped, 6.0): return "Vengeful Stars requires a Character within 6 inches of the destroyed unit."
	else: return "Unknown detachment stratagem."
	if rule != host.STORM_OF_VENGEANCE:
		var resuming_tactical_focus: bool = rule == host.TACTICAL_FOCUS and not host.tactical_focus_roll(s, player, squad).is_empty()
		var resuming_devout_push: bool = rule == host.VOW_DEVOUT_PUSH and not host.devout_push_roll(s, player, squad).is_empty()
		var stratagem_cost: int = 2 if rule in [host.HAIL_OF_VENGEANCE, host.TERMINATOR_TACTICAL_DREADNOUGHT_FORTITUDE] else 1
		if not resuming_tactical_focus and not resuming_devout_push and s.cp.get(player, 0) < maxi(0, stratagem_cost - host.A.discount(s, player, squad)): return "This stratagem costs %d CP; arm an eligible discount first." % stratagem_cost
		for use: Dictionary in s.stratagems.uses:
			if use.player == player and use.phase_key == host.phase_key(s):
				if resuming_tactical_focus and int(use.get("squad", -1)) == squad and str(use.get("stratagem", "")) == host.TACTICAL_FOCUS: continue
				if resuming_devout_push and int(use.get("squad", -1)) == squad and str(use.get("stratagem", "")) == host.VOW_DEVOUT_PUSH: continue
				if use.stratagem == rule or (rule == host.RELENTLESS_ASSAULT and use.stratagem in [host.RELENTLESS_ASSAULT, host.FIRESTORM_RELENTLESS_ASSAULT]) or (rule == host.ARMOUR and use.stratagem in [host.ASSAULT_ARMOUR, host.TACTICAL_ARMOUR, host.DEVASTATOR_ARMOUR, host.ULTRAMARINES_ARMOUR]) or (rule == host.MIGHT and use.stratagem in [host.MIGHT, host.ULTRAMARINES_COURAGE]) or (rule == host.STORM and use.stratagem in [host.STORM, host.ULTRAMARINES_EXEMPLARY_VIGILANCE]) or (rule == host.ADAPTIVE and use.stratagem in [host.ADAPTIVE, host.ULTRAMARIAN_ADAPTIVITY]) or (rule == host.HUNTERS_INSTINCTS and use.stratagem in [host.HUNTERS_INSTINCTS, host.ULTRAMARIAN_PRACTICAL_TACTICS]) or (rule == host.WORTHY and use.stratagem in [host.DUTY_IN_DEATH, host.INNER_CIRCLE_DUTY_UNTO_DEATH]): return "This stratagem has already been used this phase."
				if use.squad == squad: return "This unit already received a stratagem this phase."
	return ""

static func choices(host, s: Dictionary, player: int) -> Array:
	var result: Array = []
	if not host.enabled(s): return result
	result.append_array(host.in_sacrifice_choices(s, player))
	var stand_squads: Array[int] = host.stand_unyielding_squads(s, player)
	var gauntlet_storm_squads: Array[int] = host.gauntlet_storm_and_secure_squads(s, player)
	for squad: int in s.squads:
		if host.error(s, player, squad, host.FIST_DOCTRINAL_FLEXIBILITY).is_empty():
			for doctrine: String in host.Doctrines.available(s, player):
				result.append({"label": "Doctrinal Flexibility: %s gains %s Doctrine until your next Command phase (1 CP)" % [s.squads[squad].name, host.Doctrines.NAMES[doctrine]], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.FIST_DOCTRINAL_FLEXIBILITY, "stratagem": host.FIST_DOCTRINAL_FLEXIBILITY, "details": {"doctrine": doctrine}})
		if host.error(s, player, squad, host.FIST_AVOWED_DESTRUCTION).is_empty():
			var avowed_cost: int = maxi(0, 1 - host.A.discount(s, player, squad))
			result.append({"label": "Avowed Destruction: %s gains Lethal Hits in melee (%d CP)" % [s.squads[squad].name, avowed_cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.FIST_AVOWED_DESTRUCTION, "stratagem": host.FIST_AVOWED_DESTRUCTION, "mode": "lethal"})
			result.append({"label": "Avowed Destruction: %s gains Sustained Hits 1 in melee (%d CP)" % [s.squads[squad].name, avowed_cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.FIST_AVOWED_DESTRUCTION, "stratagem": host.FIST_AVOWED_DESTRUCTION, "mode": "sustained"})
		if host.error(s, player, squad, host.ADAPTIVE).is_empty():
			for doctrine in ["devastator", "tactical", "assault"]:
				result.append({"label": "Gladius Adaptive Strategy: %s / %s (%d CP, replaces doctrine)" % [s.squads[squad].name, doctrine, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": doctrine})
		if host.error(s, player, squad, host.ULTRAMARIAN_ADAPTIVITY).is_empty():
			for doctrine: String in host.Doctrines.ORDER:
				result.append({"label": "Blade of Ultramar Ultramarian Adaptivity: %s / %s (%d CP)" % [s.squads[squad].name, doctrine, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": doctrine, "stratagem": host.ULTRAMARIAN_ADAPTIVITY})
		if host.error(s, player, squad, host.LIONS_WILL).is_empty(): result.append({"label": "Wrath of the Rock Lion's Will: %s gains +1 OC until end of turn (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.LIONS_WILL})
		if host.error(s, player, squad, host.FOR_THE_EMPEROR).is_empty(): result.append({"label": "For the Emperor!: %s gains +1 OC until end of turn (%d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.FOR_THE_EMPEROR})
		if host.error(s, player, squad, host.TACTICAL_MASTERY).is_empty():
			for doctrine: String in host.Doctrines.ORDER:
				result.append({"label": "Wrath of the Rock Tactical Mastery: %s / %s (%d CP)" % [s.squads[squad].name, doctrine, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": doctrine, "stratagem": host.TACTICAL_MASTERY})
		var gravis_rule: String = host.gravis_annihilating_rule(s, player)
		if not gravis_rule.is_empty() and host.error(s, player, squad, gravis_rule).is_empty():
			result.append({"label": "Annihilating Force: %s gains Lethal Hits for this phase (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": gravis_rule})
		if host.error(s, player, squad, host.TERMINATOR_MERCILESS_VETERANS).is_empty():
			var merciless_cost: int = maxi(0, 1 - host.A.discount(s, player, squad))
			result.append({"label": "Merciless Veterans: %s gains Lethal Hits and Sustained Hits 1 for ranged attacks (%d CP)" % [s.squads[squad].name, merciless_cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.TERMINATOR_MERCILESS_VETERANS})
		if host.error(s, player, squad, host.MEDUSA_UNBOWED_CONVICTION).is_empty():
			result.append({"label": "Medusa's Wrath Unbowed Conviction: %s ignores BS/WS, Hit and Wound modifiers until your next Command phase (1 CP)" % str(s.squads[squad].get("name", "Astartes unit")), "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.MEDUSA_UNBOWED_CONVICTION})
		if host.error(s, player, squad, host.MEDUSA_ANCIENT_FURY).is_empty():
			result.append({"label": "Medusa's Wrath Ancient Fury: %s gains +1 M, T, Ld, OC and Hit rolls until your next Command phase (1 CP)" % str(s.squads[squad].get("name", "Dreadnought")), "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.MEDUSA_ANCIENT_FURY})
		if host.error(s, player, squad, host.MEDUSA_POWER_OF_MACHINE_SPIRIT).is_empty():
			var pending_power: Dictionary = s.detachment_stratagems.medusa_power_pending
			var shooting_mode: String = "normal shooting" if host.Morale.at_half_strength(s, squad) else "Snap shooting"
			result.append({"label": "Medusa's Wrath Power of the Machine Spirit: %s shoots %s using %s (1 CP)" % [s.squads[squad].name, s.squads[int(pending_power.attacker)].name, shooting_mode], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.MEDUSA_POWER_OF_MACHINE_SPIRIT})
		if host.error(s, player, squad, host.GRAVIS_LINEBREAKER_PURGATION_PUSH).is_empty():
			var purgation_cost: int = maxi(0, 1 - host.A.discount(s, player, squad))
			result.append({"label": "Gravis Linebreaker Purgation Push: move %s up to 5 inches and end within objective range; no Charge or embark this turn (%d CP)" % [s.squads[squad].name, purgation_cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.GRAVIS_LINEBREAKER_PURGATION_PUSH})
		if squad in stand_squads:
			for objective_index: int in host.stand_unyielding_objectives(s, squad):
				if host.error(s, player, squad, host.GRAVIS_SIEGE_STAND_UNYIELDING, -1, objective_index).is_empty():
					var marker_name := str(s.get("mission", {}).get("objectives", [])[objective_index].get("name", "Objective %d" % (objective_index + 1)))
					var cost: int = maxi(0, 1 - host.A.discount(s, player, squad))
					result.append({"label": "Stand Unyielding: %s secures %s (%d CP)" % [s.squads[squad].name, marker_name, cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.GRAVIS_SIEGE_STAND_UNYIELDING, "details": {"objective": objective_index}})
		if squad in gauntlet_storm_squads:
			for objective_index: int in host.gauntlet_storm_and_secure_objectives(s, squad):
				if host.error(s, player, squad, host.GAUNTLET_STORM_AND_SECURE, -1, objective_index).is_empty():
					var marker_name := str(s.get("mission", {}).get("objectives", [])[objective_index].get("name", "Objective %d" % (objective_index + 1)))
					var cost: int = maxi(0, 1 - host.A.discount(s, player, squad))
					result.append({"label": "Gauntlet Storm and Secure: %s secures %s (%d CP)" % [s.squads[squad].name, marker_name, cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.GAUNTLET_STORM_AND_SECURE, "details": {"objective": objective_index}})
		if host.error(s, player, squad, host.INESCAPABLE_JUSTICE).is_empty(): result.append({"label": "Wrath of the Rock Inescapable Justice: %s gains Precision in melee (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.INESCAPABLE_JUSTICE})
		if host.error(s, player, squad, host.RELICS_OF_THE_DARK_AGE).is_empty(): result.append({"label": "Wrath of the Rock Relics of the Dark Age: %s gains +2 ranged Strength (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.RELICS_OF_THE_DARK_AGE})
		if host.error(s, player, squad, host.STORM).is_empty(): result.append({"label": "Gladius Storm of Devastation: %s (ranged Ignores Cover; %d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.STORM})
		if host.error(s, player, squad, host.ULTRAMARINES_EXEMPLARY_VIGILANCE).is_empty(): result.append({"label": "Blade of Ultramar Exemplary Vigilance: %s (ranged Ignores Cover; %d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.ULTRAMARINES_EXEMPLARY_VIGILANCE})
		if host.error(s, player, squad, host.STORM_OF_FIRE).is_empty():
			var bonus_text: String = "Ignores Cover and +1 AP" if host.Doctrines.has_doctrine(s, squad, "devastator") else "Ignores Cover"
			result.append({"label": "Devastator Brethren Storm of Fire: %s (%s; %d CP)" % [s.squads[squad].name, bonus_text, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.STORM_OF_FIRE})
		if host.error(s, player, squad, host.HAIL_OF_VENGEANCE).is_empty():
			var pending_hail_choice: Dictionary = s.detachment_stratagems.hail_of_vengeance_pending
			result.append({"label": "Devastator Brethren Hail of Vengeance: %s shoots %s (2 CP)" % [s.squads[squad].name, s.squads[int(pending_hail_choice.attacker)].name], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.HAIL_OF_VENGEANCE})
		if host.error(s, player, squad, host.STORM_OF_VENGEANCE).is_empty():
			var storm_pending: Dictionary = s.detachment_stratagems.get("storm_of_vengeance_pending", {})
			result.append({"label": "Storm of Vengeance: %s shoots %s" % [s.squads[squad].name, s.squads[int(storm_pending.attacker)].name], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.STORM_OF_VENGEANCE})
		var might_rule: Variant = host.ULTRAMARINES_COURAGE if host.blade_ultramar_enabled(s, player) else host.MIGHT
		if host.error(s, player, squad, might_rule).is_empty():
			var might_name: String = "Courage and Honour!" if might_rule == host.ULTRAMARINES_COURAGE else "Gladius Might of Angels"
			result.append({"label": "%s: %s (melee Lance; %d CP)" % [might_name, s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": might_rule})
		if host.error(s, player, squad, host.HUNGRY).is_empty(): result.append({"label": "Hungry Void: %s (+1 melee S; led: +1 AP; %d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.HUNGRY})
		if host.error(s, player, squad, host.SUDDEN).is_empty(): result.append({"label": "Sudden Storm: %s (ranged Assault this turn%s; %d CP)" % [s.squads[squad].name, "; led: re-roll Advance" if host.led(s, squad) else "", maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.SUDDEN})
		if host.error(s, player, squad, host.TYRANT).is_empty(): result.append({"label": "Conquering Tyrant: %s (half range hit re-roll; %d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.TYRANT})
		if host.error(s, player, squad, host.TACTICS).is_empty(): result.append({"label": "Gladius Responsive Tactics: %s (D6 inch reaction move; %d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.TACTICS})
		if host.error(s, player, squad, host.MASTERFUL_TACTICS).is_empty():
			var movement_distance: String = "6 inches (Tactical Doctrine)" if host.Doctrines.has_doctrine(s, squad, "tactical") else "D6 inches"
			result.append({"label": "Tactical Brethren Masterful Tactics: %s (Normal Move up to %s; %d CP)" % [s.squads[squad].name, movement_distance, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.MASTERFUL_TACTICS})
		if host.error(s, player, squad, host.DOMINATION_FIRE).is_empty():
			var pending: Dictionary = s.detachment_stratagems.domination_pending.get(squad, {})
			for enemy: int in pending.get("targets", []):
				if not s.squads.has(enemy) or s.squads[enemy].owner == player or host.living(s, enemy).is_empty(): continue
				result.append({"label": "Tactical Brethren Domination Fire: suppress %s (-1 to Hit until your next turn; %d CP)" % [s.squads[enemy].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "enemy_target": enemy, "value": host.DOMINATION_FIRE})
		var suppression_pending: Dictionary = s.detachment_stratagems.get("gravis_suppression_pending", {}).get(squad, {})
		for enemy: int in suppression_pending.get("targets", []):
			if host.error(s, player, squad, host.GRAVIS_SIEGE_SUPPRESSION_VOLLEYS, -1, -1, -1, enemy).is_empty():
				result.append({"label": "Gravis Siege Suppression Volleys: test %s at -1 (%d CP)" % [s.squads[enemy].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "enemy_target": enemy, "value": host.GRAVIS_SIEGE_SUPPRESSION_VOLLEYS, "details": {"enemy_target": enemy}})
		if host.error(s, player, squad, host.HUNTERS_INSTINCTS).is_empty(): result.append({"label": "Spearpoint Hunter's Instincts: %s (Normal Move up to D3+3 inches; 1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.HUNTERS_INSTINCTS})
		if host.error(s, player, squad, host.ULTRAMARIAN_PRACTICAL_TACTICS).is_empty(): result.append({"label": "Blade of Ultramar Practical Tactics: %s (Normal Move up to D3+3 inches; %d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.ULTRAMARIAN_PRACTICAL_TACTICS})
		for enemy_target: int in host.heresy_closest_enemy_targets(s, squad):
			if host.error(s, player, squad, host.VOW_HERESY_BEGETS_RETRIBUTION, -1, -1, enemy_target).is_empty():
				result.append({"label": "Heresy Begets Retribution: %s Surge move toward %s (D6 inches; %d CP)" % [str(s.squads[squad].get("name", "Astartes Infantry")), str(s.squads[enemy_target].get("name", "the closest enemy")), maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "enemy_target": enemy_target, "details": {"enemy_target": enemy_target}, "stratagem": host.VOW_HERESY_BEGETS_RETRIBUTION, "value": host.VOW_HERESY_BEGETS_RETRIBUTION})
		if host.error(s, player, squad, host.PHOBOS_TRANSHUMAN_REACTIONS).is_empty():
			var reaction_distance: String = "6 inches (Tactical Doctrine)" if host.Doctrines.has_doctrine(s, squad, "tactical") else "D6 inches"
			result.append({"label": "Phobos Shock Force Transhuman Reactions: %s (Normal Move up to %s; %d CP)" % [s.squads[squad].name, reaction_distance, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.PHOBOS_TRANSHUMAN_REACTIONS})
		if host.error(s, player, squad, host.WIND_SWIFT).is_empty(): result.append({"label": "Stormlance Wind-Swift Evasion: %s (move up to 6 inches; %d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.WIND_SWIFT})
		if host.error(s, player, squad, host.SPEAR_THRUST).is_empty():
			var cost: int = maxi(0, 1 - host.A.discount(s, player, squad))
			if host.spearpoint_mounted(s, squad): result.append({"label": "Spearpoint Spear Thrust and Sabre Swing: %s (Lethal Hits + Lance; %d CP)" % [s.squads[squad].name, cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.SPEAR_THRUST, "mode": "both"})
			else:
				result.append({"label": "Spearpoint Spear Thrust and Sabre Swing: %s (Lethal Hits; %d CP)" % [s.squads[squad].name, cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.SPEAR_THRUST, "mode": "lethal"})
				result.append({"label": "Spearpoint Spear Thrust and Sabre Swing: %s (Lance; %d CP)" % [s.squads[squad].name, cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.SPEAR_THRUST, "mode": "lance"})
		if host.error(s, player, squad, host.GENE_WROUGHT_MIGHT).is_empty(): result.append({"label": "Assault Brethren Gene-Wrought Might: %s gains Lance%s (%d CP)" % [s.squads[squad].name, " and +1 AP with Assault Doctrine" if host.Doctrines.has_doctrine(s, squad, "assault") else "", maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.GENE_WROUGHT_MIGHT})
		if host.error(s, player, squad, host.MERCY_IS_WEAKNESS).is_empty():
			result.append({"label": "Ironclad Mercy is Weakness: %s — Lethal Hits (%d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.MERCY_IS_WEAKNESS, "mode": "lethal"})
			result.append({"label": "Ironclad Mercy is Weakness: %s — Sustained Hits 1 (%d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.MERCY_IS_WEAKNESS, "mode": "sustained"})
		if host.error(s, player, squad, host.ADAMANTINE_TERROR).is_empty(): result.append({"label": "Ironclad Adamantine Terror: %s forces engaged enemies to take Battle-shock at -1 (%d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.ADAMANTINE_TERROR})
		if host.error(s, player, squad, host.UNSTOPPABLE_ADVANCE).is_empty(): result.append({"label": "Ironclad Unstoppable Advance: %s gains Mobile (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.UNSTOPPABLE_ADVANCE})
		if host.error(s, player, squad, host.KNIGHTS_OF_IRON).is_empty(): result.append({"label": "Wrath of the Rock Knights of Iron: %s gains Mobile (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.KNIGHTS_OF_IRON})
		if host.error(s, player, squad, host.IRONSTORM_MIGHT).is_empty(): result.append({"label": "Ironstorm Might of the Machine Spirit: %s ignores Move/BS/Hit/Wound modifiers until your next Command phase (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.IRONSTORM_MIGHT})
		if host.error(s, player, squad, host.IRONSTORM_HEADHUNTER).is_empty(): result.append({"label": "Ironstorm Headhunter Doctrine: %s gains Lethal Hits against Monster/Vehicle targets this phase (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.IRONSTORM_HEADHUNTER})
		if host.error(s, player, squad, host.FLAWLESS_RIDERS).is_empty(): result.append({"label": "Spearpoint Flawless Riders: %s gains Mobile (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.FLAWLESS_RIDERS})
		if host.error(s, player, squad, host.WITHDRAW_AND_REGROUP).is_empty(): result.append({"label": "Spearpoint Withdraw and Regroup: place %s in Strategic Reserves (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.WITHDRAW_AND_REGROUP})
		if host.error(s, player, squad, host.TERMINATOR_GUNSHIP_EXTRACTION).is_empty(): result.append({"label": "Gunship Extraction: place %s in Strategic Reserves (1 CP)" % s.squads[squad].name, "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.TERMINATOR_GUNSHIP_EXTRACTION})
		if host.error(s, player, squad, host.PHOBOS_SHADOW_TACTICAL_WITHDRAWAL).is_empty(): result.append({"label": "Tactical Withdrawal: place %s in Strategic Reserves (%d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.PHOBOS_SHADOW_TACTICAL_WITHDRAWAL})
		if host.error(s, player, squad, host.PHOBOS_SHADOW_MORTIS_SNARES).is_empty():
			var marker_names := PackedStringArray()
			for objective_index: int in host.phobos_mortis_snares_objectives(s, squad):
				marker_names.append(str(s.get("mission", {}).get("objectives", [])[objective_index].get("name", "Objective %d" % (objective_index + 1))))
			result.append({"label": "Mortis Snares: trap %s (%s) (%d CP)" % [str(s.squads[squad].get("name", "Phobos unit")), ", ".join(marker_names), maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.PHOBOS_SHADOW_MORTIS_SNARES})
		if host.error(s, player, squad, host.UNDYING).is_empty(): result.append({"label": "Undying Legions: %s (Reanimation D3%s; %d CP)" % [s.squads[squad].name, "+1 if led" if host.led(s, squad) else "", maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.UNDYING})
		if host.error(s, player, squad, host.VENGEFUL).is_empty(): result.append({"label": "Vengeful Stars: %s shoots the destroying unit (%d CP)" % [s.squads[squad].name, maxi(0, 1 - host.A.discount(s, player, squad))], "action": "detachment-stratagem", "model": -1, "target": squad, "value": host.VENGEFUL})
		for record: Dictionary in s.detachment_stratagems.get("destroyed", []):
			if int(record.get("owner", -1)) != player or record.get("phase_key", "") != host.phase_key(s): continue
			if host.error(s, player, int(record.squad), host.ETERNAL, int(record.model)).is_empty():
				result.append({"label": "Eternal Revenant: return model %d (%d CP, half wounds, unattached)" % [int(record.model), maxi(0, 1 - host.A.discount(s, player, int(record.squad)))], "action": "detachment-stratagem", "model": int(record.model), "target": int(record.squad), "value": host.ETERNAL})
	var vengeful: Dictionary = s.detachment_stratagems.get("vengeful", {})
	if vengeful.get("phase_key", "") == host.phase_key(s) and int(vengeful.get("player", -1)) == player:
		var reaction_name: String = "Storm of Vengeance" if str(vengeful.get("source", "")) == host.STORM_OF_VENGEANCE else "Vengeful Stars"
		result.append({"label": "Decline %s shooting" % reaction_name, "action": "vengeful-pass", "model": -1, "target": int(vengeful.squad), "value": ""})
	var pending_hail: Dictionary = s.detachment_stratagems.get("hail_of_vengeance_pending", {})
	if pending_hail.get("phase_key", "") == host.phase_key(s) and int(pending_hail.get("player", -1)) == player:
		result.append({"label": "Decline Hail of Vengeance shooting", "action": "vengeful-pass", "model": -1, "target": -1, "value": ""})
	var pending_storm: Dictionary = s.detachment_stratagems.get("storm_of_vengeance_pending", {})
	if pending_storm.get("phase_key", "") == host.phase_key(s) and int(pending_storm.get("player", -1)) == player:
		result.append({"label": "Decline Storm of Vengeance", "action": "vengeful-pass", "model": -1, "target": -1, "value": ""})
	var medusa_power_pending: Dictionary = s.detachment_stratagems.get("medusa_power_pending", {})
	if medusa_power_pending.get("phase_key", "") == host.phase_key(s) and int(medusa_power_pending.get("player", -1)) == player:
		result.append({"label": "Decline Power of the Machine Spirit", "action": "medusa-power-pass", "model": -1, "target": -1, "value": ""})
	return result


static func apply(host, s: Dictionary, player: int, selected: Dictionary, roller: Callable = Callable()) -> Dictionary:
	var source_rule := str(selected.get("stratagem", selected.value))
	var rule: String = host.rule_of(source_rule)
	var details_value: Variant = selected.get("details", {})
	if typeof(details_value) != TYPE_DICTIONARY: return {"error": "Invalid detachment stratagem choice details."}
	if rule == host.VOW_PIOUS_ENMITY and str(selected.get("mode", "")) not in ["hit-ones", "monster-vehicle-ones"]: return {"error": "Choose one of the available Pious Enmity effects."}
	var objective: int = int(details_value.get("objective", -1)) if rule in [host.IN_SACRIFICE, host.GRAVIS_SIEGE_STAND_UNYIELDING, host.GAUNTLET_STORM_AND_SECURE] else -1
	var enemy_squad: int = int(selected.get("enemy_target", details_value.get("enemy_target", details_value.get("enemy_squad", -1)))) if rule in [host.GRAVIS_LINEBREAKER_ARMOURED_IMPACT, host.INNER_CIRCLE_WRATH_OF_THE_LION, host.VOW_DREAD_CRUSADERS, host.VOW_HERESY_BEGETS_RETRIBUTION] else -1
	var suppression_target: int = int(selected.get("enemy_target", details_value.get("enemy_target", -1))) if rule == host.GRAVIS_SIEGE_SUPPRESSION_VOLLEYS else -1
	var failure: String = host.error(s, player, selected.target, source_rule, selected.model, objective, enemy_squad, suppression_target)
	if not failure.is_empty(): return {"error": failure}
	var fist_doctrine: String = str(details_value.get("doctrine", "")) if rule == host.FIST_DOCTRINAL_FLEXIBILITY else ""
	if rule == host.FIST_DOCTRINAL_FLEXIBILITY and fist_doctrine not in host.Doctrines.available(s, player): return {"error": "Choose an unused Combat Doctrine for Doctrinal Flexibility."}
	if rule == host.FIST_AVOWED_DESTRUCTION and str(selected.get("mode", "")) not in ["lethal", "sustained"]: return {"error": "Choose Lethal Hits or Sustained Hits 1 for Avowed Destruction."}
	if rule == host.TACTICAL_FOCUS and not host.tactical_focus_roll(s, player, int(selected.target)).is_empty(): return {"error": "Tactical Focus has already been spent; resume its saved consolidation move."}
	if rule == host.VOW_DEVOUT_PUSH and not host.devout_push_roll(s, player, int(selected.target)).is_empty(): return {"error": "Devout Push has already been paid; resume its saved contact placement."}
	var dread_result: Dictionary = {}
	var dread_was_battle_shocked := false
	var heresy_roll: Dictionary = {}
	if rule == host.VOW_DREAD_CRUSADERS:
		dread_was_battle_shocked = bool(s.squads[enemy_squad].get("battle_shocked", false))
		dread_result = host.Morale.roll_battle_shock(s, enemy_squad, roller, -1)
		if not str(dread_result.get("error", "")).is_empty(): return dread_result
	elif rule == host.VOW_HERESY_BEGETS_RETRIBUTION:
		var heresy_result: Variant = host.RandomStat.roll("D6", roller)
		if not str(heresy_result.get("error", "")).is_empty(): return heresy_result
		heresy_roll = heresy_result.duplicate(true)
		var preflight_error: Variant = host.HeresyRetribution.preflight_error(s, int(selected.target), enemy_squad, float(heresy_roll.get("value", 0)))
		if not preflight_error.is_empty(): return {"error": preflight_error}
	if rule == host.STORM_OF_VENGEANCE:
		var pending_storm: Dictionary = s.detachment_stratagems.get("storm_of_vengeance_pending", {})
		var remaining_squads: Array = pending_storm.get("squads", []).duplicate()
		remaining_squads.erase(int(selected.target))
		var used: Dictionary = s.detachment_stratagems.get("storm_of_vengeance_used", {}).duplicate(true)
		used[str(selected.target)] = int(s.turn)
		s.detachment_stratagems.storm_of_vengeance_used = used
		s.detachment_stratagems.storm_of_vengeance_pending = {}
		s.detachment_stratagems.vengeful = {"player": player, "squad": int(selected.target), "attacker": int(pending_storm.attacker), "phase_key": host.phase_key(s), "source": host.STORM_OF_VENGEANCE, "remaining_squads": remaining_squads}
		return {"error": "", "message": "Storm of Vengeance: %s may shoot the enemy unit that just destroyed a nearby Dark Angels unit." % str(s.squads[int(selected.target)].get("name", "Land Speeder Vengeance"))}
	if rule in [host.ADAPTIVE, host.TACTICAL_MASTERY] and selected.value not in host.Doctrines.ORDER: return {"error": "Invalid doctrine."}
	if rule == host.FIST_DOCTRINAL_FLEXIBILITY and fist_doctrine not in host.Doctrines.ORDER: return {"error": "Invalid Combat Doctrine."}
	if rule == host.MERCY_IS_WEAKNESS and selected.get("mode", "") not in ["lethal", "sustained"]: return {"error": "Choose Lethal Hits or Sustained Hits 1."}
	if rule == host.SPEAR_THRUST:
		var allowed_modes: Array = ["both"] if host.spearpoint_mounted(s, int(selected.target)) else ["lethal", "lance"]
		if selected.get("mode", "") not in allowed_modes: return {"error": "Choose Lethal Hits, Lance, or the combined Mounted effect."}
	if rule == host.WIND_SWIFT:
		s.cp[player] -= maxi(0, 1 - host.A.discount(s, player, selected.target))
		host.A.consume_discount(s, player, selected.target)
		s.stratagems.uses.append({"player": player, "squad": selected.target, "stratagem": rule, "phase_key": host.phase_key(s), "turn": s.turn})
		var orbital_error: Variant = host.A.resolve_orbital_comms_array(s, player, int(selected.target), rule, roller)
		if not orbital_error.is_empty(): return {"error": orbital_error}
		s.detachment_stratagems.wind_swift[selected.target] = {"phase_key": host.phase_key(s)}
		host.TacticalFluidity.start_wind(s, player, int(selected.target), host.TacticalFluidity.wind_mode(s, int(selected.target)))
		return {"error": "", "message": "Wind-Swift Evasion: move up to 6 inches."}
	var inches := 0
	if rule in [host.TACTICS, host.HUNTERS_INSTINCTS, host.MASTERFUL_TACTICS, host.PHOBOS_TRANSHUMAN_REACTIONS, host.WE_ARE_VENGEANCE]:
		if rule == host.WE_ARE_VENGEANCE:
			var rolled_move: Variant = host.RandomStat.roll("D3+3", roller)
			if not rolled_move.get("error", "").is_empty(): return rolled_move
			inches = int(rolled_move.value)
		elif rule in [host.MASTERFUL_TACTICS, host.PHOBOS_TRANSHUMAN_REACTIONS] and host.Doctrines.has_doctrine(s, int(selected.target), "tactical"):
			inches = 6
		else:
			var movement_name: String = "Practical Tactics" if source_rule == host.ULTRAMARIAN_PRACTICAL_TACTICS else "Transhuman Reactions" if rule == host.PHOBOS_TRANSHUMAN_REACTIONS else "Hunter's Instincts" if rule == host.HUNTERS_INSTINCTS else "Masterful Tactics" if rule == host.MASTERFUL_TACTICS else "Responsive Tactics"
			if not roller.is_valid(): return {"error": "%s requires the host's die." % movement_name}
			var rolled: Variant = roller.call()
			var maximum: int = 3 if rule == host.HUNTERS_INSTINCTS else 6
			if not rolled is int or rolled < 1 or rolled > maximum: return {"error": "%s die result is outside its legal range." % ("Practical Tactics" if source_rule == host.ULTRAMARIAN_PRACTICAL_TACTICS else "Hunter's Instincts" if rule == host.HUNTERS_INSTINCTS else "D6" if rule in [host.MASTERFUL_TACTICS, host.PHOBOS_TRANSHUMAN_REACTIONS] else "Responsive Tactics")}
			inches = int(rolled) + 3 if rule == host.HUNTERS_INSTINCTS else int(rolled)
	var terror_targets: Array = host.adamantine_targets(s, int(selected.target)) if rule == host.ADAMANTINE_TERROR else []
	var stratagem_cost: int = 2 if rule in [host.HAIL_OF_VENGEANCE, host.TERMINATOR_TACTICAL_DREADNOUGHT_FORTITUDE] else 1
	s.cp[player] -= maxi(0, stratagem_cost - host.A.discount(s, player, selected.target))
	host.A.consume_discount(s, player, selected.target)
	var used_rule: Variant = source_rule if source_rule in [host.ASSAULT_ARMOUR, host.TACTICAL_ARMOUR, host.DEVASTATOR_ARMOUR, host.ULTRAMARINES_ARMOUR, host.ULTRAMARINES_COURAGE, host.ULTRAMARINES_EXEMPLARY_VIGILANCE, host.ULTRAMARIAN_ADAPTIVITY, host.ULTRAMARIAN_PRACTICAL_TACTICS, host.DUTY_IN_DEATH, host.INNER_CIRCLE_DUTY_UNTO_DEATH, host.HAIL_OF_VENGEANCE, host.STORM_OF_FIRE, host.FIRESTORM_RELENTLESS_ASSAULT] else rule
	s.stratagems.uses.append({"player": player, "squad": selected.target, "stratagem": used_rule, "phase_key": host.phase_key(s), "turn": s.turn})
	var orbital_error: Variant = host.A.resolve_orbital_comms_array(s, player, int(selected.target), used_rule, roller)
	if not orbital_error.is_empty(): return {"error": orbital_error}
	if rule == host.FIST_DOCTRINAL_FLEXIBILITY:
		s.unit_abilities.doctrines[selected.target] = {"doctrine": fist_doctrine}
		host.Doctrines.record_selection(s, player, fist_doctrine)
		return {"error": "", "message": "Doctrinal Flexibility: %s gains %s Doctrine until the start of your next Command phase." % [str(s.squads[int(selected.target)].get("name", "Crusader Squad")), host.Doctrines.NAMES[fist_doctrine]]}
	elif rule == host.FIST_AVOWED_DESTRUCTION:
		s.detachment_stratagems.avowed_destruction[selected.target] = {"phase_key": host.phase_key(s), "mode": str(selected.mode)}
		return {"error": "", "message": "Avowed Destruction: %s's melee attacks have %s until the end of this Fight phase." % [str(s.squads[int(selected.target)].get("name", "Crusader Squad")), "Lethal Hits" if selected.mode == "lethal" else "Sustained Hits 1"]}
	elif rule == host.FIST_ANGELS_DEFIANT:
		var angels_window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var angels_declaration: Dictionary = angels_window.get("declaration", {})
		s.detachment_stratagems.angels_defiant[selected.target] = {"phase_key": host.phase_key(s), "attacker": int(angels_declaration.get("squad", -1))}
		return {"error": "", "message": "Angels Defiant: attacks from %s with Strength greater than this Crusader Squad's Toughness have -1 to Wound for this attack sequence." % str(s.squads[int(angels_declaration.get("squad", -1))].get("name", "the enemy unit"))}
	elif rule in [host.ADAPTIVE, host.TACTICAL_MASTERY]: s.unit_abilities.doctrines[selected.target] = {"doctrine": selected.value}
	elif rule == host.LIONS_WILL: s.detachment_stratagems.lion_will[selected.target] = {"turn": int(s.turn), "owner": player}
	elif rule == host.FOR_THE_EMPEROR: s.detachment_stratagems.for_the_emperor[selected.target] = {"turn": int(s.turn), "owner": player}
	elif rule == host.INESCAPABLE_JUSTICE: s.detachment_stratagems.inescapable[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule == host.RELICS_OF_THE_DARK_AGE: s.detachment_stratagems.relics[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule == host.STORM: s.detachment_stratagems.storm[selected.target] = {"phase_key": host.phase_key(s), "source": source_rule}
	elif rule == host.STORM_OF_FIRE: s.detachment_stratagems.storm[selected.target] = {"phase_key": host.phase_key(s), "source": host.STORM_OF_FIRE, "devastator_bonus": host.Doctrines.has_doctrine(s, int(selected.target), "devastator")}
	elif rule == host.ARMOUR:
		var armour_window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		s.detachment_stratagems.armour[selected.target] = {"phase_key": host.phase_key(s), "attacker": int(armour_window.get("attacker_squad", -1))}
	elif rule == host.ULTRAMARINES_TACTICAL_FORESIGHT:
		var foresight_window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if not s.detachment_stratagems.has("tactical_foresight"): s.detachment_stratagems.tactical_foresight = {}
		s.detachment_stratagems.tactical_foresight[selected.target] = {"phase_key": host.phase_key(s), "attacker": int(foresight_window.get("attacker_squad", -1))}
		return {"error": "", "message": "Tactical Foresight: attacks by %s against %s with Strength greater than Toughness have -1 to Wound during this attack sequence." % [str(s.squads[int(foresight_window.get("attacker_squad", -1))].get("name", "the enemy unit")), str(s.squads[int(selected.target)].get("name", "the selected unit"))]}
	elif rule == host.MIGHT: s.detachment_stratagems.might[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule == host.WORTHY:
		s.detachment_stratagems.worthy[selected.target] = {"phase_key": host.phase_key(s), "source": source_rule}
	elif rule == host.INNER_CIRCLE_RELIC_TELEPORTARIUM:
		s.squads[selected.target].cannot_charge_until_turn = int(s.turn)
	elif rule == host.HUNGRY: s.detachment_stratagems.hungry[selected.target] = {"phase_key": host.phase_key(s), "led": host.led(s, selected.target)}
	elif rule == host.SUDDEN: s.detachment_stratagems.sudden[selected.target] = {"turn": s.turn, "phase_key": host.phase_key(s), "led": host.led(s, selected.target)}
	elif rule == host.TYRANT: s.detachment_stratagems.tyrant[selected.target] = {"phase_key": host.phase_key(s), "led": host.led(s, selected.target)}
	elif rule == host.SPEAR_THRUST:
		if not s.detachment_stratagems.has("spearpoint_melee"): s.detachment_stratagems.spearpoint_melee = {}
		s.detachment_stratagems.spearpoint_melee[selected.target] = {"phase_key": host.phase_key(s), "mode": str(selected.mode)}
	elif rule == host.GENE_WROUGHT_MIGHT:
		if not s.detachment_stratagems.has("gene_wrought"): s.detachment_stratagems.gene_wrought = {}
		s.detachment_stratagems.gene_wrought[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule == host.WE_ARE_VENGEANCE:
		s.detachment_stratagems.darkflight_vengeance_pending = {}
		var movement_error: Variant = host.TacticalFluidity.start_we_are_vengeance(s, player, int(selected.target), inches)
		if not movement_error.is_empty(): return {"error": movement_error}
		return {"error": "", "message": "We Are Vengeance: Normal Move up to %d inches; preview every model and confirm." % inches}
	elif rule in [host.TACTICS, host.HUNTERS_INSTINCTS, host.MASTERFUL_TACTICS, host.PHOBOS_TRANSHUMAN_REACTIONS]:
		var origins := {}
		for model: int in host.living(s, selected.target): origins[model] = s.units[model].position
		s.detachment_stratagems.tactics[selected.target] = {"inches": inches, "origins": origins, "phase_key": host.phase_key(s), "source": source_rule}
		var reaction_window: Dictionary = s.get("unit_abilities", {}).get("window", {}).duplicate(true)
		var trigger: int = int(reaction_window.get("squad", s.detachment_stratagems.get("last_move", {}).get("squad", -1))) if reaction_window.get("kind", "") == host.MOVEMENT_REACTION_WINDOW else int(s.detachment_stratagems.get("last_move", {}).get("squad", -1))
		s.unit_abilities.window = {"kind": "tactics", "owners": [player], "squad": selected.target, "positions": {}, "source": source_rule,
			"trigger": trigger, "resume_window": reaction_window}
		var move_name: String = "Practical Tactics" if source_rule == host.ULTRAMARIAN_PRACTICAL_TACTICS else "Transhuman Reactions" if rule == host.PHOBOS_TRANSHUMAN_REACTIONS else "Hunter's Instincts" if rule == host.HUNTERS_INSTINCTS else "Masterful Tactics" if rule == host.MASTERFUL_TACTICS else "Responsive Tactics"
		return {"error": "", "message": "%s: Normal Move up to %d inches; preview every model and confirm." % [move_name, inches]}
	elif rule == host.DOMINATION_FIRE:
		var enemy_target := int(selected.get("enemy_target", -1))
		var pending: Dictionary = s.detachment_stratagems.domination_pending.get(selected.target, {})
		if enemy_target not in pending.get("targets", []): return {"error": "Choose an enemy unit hit by this unit's attack."}
		s.detachment_stratagems.suppressed[enemy_target] = {"owner": player, "turn": s.turn, "source": host.DOMINATION_FIRE}
		s.detachment_stratagems.domination_pending.erase(selected.target)
	elif rule == host.GRAVIS_SIEGE_SUPPRESSION_VOLLEYS:
		var pending: Dictionary = s.detachment_stratagems.get("gravis_suppression_pending", {}).get(selected.target, {})
		if suppression_target not in pending.get("targets", []): return {"error": "Choose an enemy unit hit by this GRAVIS unit's attacks."}
		s.detachment_stratagems.gravis_suppression_pending.erase(selected.target)
		s.detachment_stratagems.adamantine_pending = {"owner": player, "source": host.GRAVIS_SIEGE_SUPPRESSION_VOLLEYS, "source_squad": int(selected.target), "phase_key": host.phase_key(s), "targets": [suppression_target], "results": []}
		return host._pump_adamantine(s, roller)
	elif rule == host.UNDYING:
		var victims: Array = s.detachment_stratagems.after.get("victims", [])
		victims.erase(selected.target)
		s.detachment_stratagems.after.victims = victims
		s.detachment_stratagems.after.undying_closed = true
		return {"error": "", "undying": selected.target, "led": host.led(s, selected.target)}
	elif rule == host.VENGEFUL:
		s.detachment_stratagems.vengeful = {"player": player, "squad": selected.target, "attacker": int(s.detachment_stratagems.after.attacker), "phase_key": host.phase_key(s)}
	elif rule == host.MEDUSA_POWER_OF_MACHINE_SPIRIT:
		var pending_power: Dictionary = s.detachment_stratagems.get("medusa_power_pending", {})
		s.detachment_stratagems.medusa_power_reactive = {"player": player, "squad": int(selected.target), "attacker": int(pending_power.attacker), "phase_key": host.phase_key(s)}
		s.detachment_stratagems.medusa_power_pending = {}
	elif rule == host.HAIL_OF_VENGEANCE:
		var pending_hail: Dictionary = s.detachment_stratagems.hail_of_vengeance_pending
		s.detachment_stratagems.hail_of_vengeance = {"player": player, "squad": selected.target, "attacker": int(pending_hail.attacker), "phase_key": host.phase_key(s)}
		s.detachment_stratagems.hail_of_vengeance_pending = {}
	elif rule == host.MERCY_IS_WEAKNESS: s.detachment_stratagems.mercy[selected.target] = {"phase_key": host.phase_key(s), "mode": str(selected.mode)}
	elif rule in [host.GRAVIS_LINEBREAKER_ANNIHILATING_FORCE, host.GRAVIS_SIEGE_ANNIHILATING_FORCE]:
		if not s.detachment_stratagems.has("gravis_annihilating"): s.detachment_stratagems.gravis_annihilating = {}
		s.detachment_stratagems.gravis_annihilating[selected.target] = {"phase_key": host.phase_key(s), "source": rule}
	elif rule == host.TERMINATOR_MERCILESS_VETERANS:
		if not s.detachment_stratagems.has("terminator_merciless"): s.detachment_stratagems.terminator_merciless = {}
		s.detachment_stratagems.terminator_merciless[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule in [host.PHOBOS_STRIKE_FROM_SHADOWS, host.PHOBOS_SHADOW_STRIKE_FROM_SHADOWS]:
		if not s.detachment_stratagems.has("phobos_strike"): s.detachment_stratagems.phobos_strike = {}
		s.detachment_stratagems.phobos_strike[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule == host.TERMINATOR_TACTICAL_DREADNOUGHT_FORTITUDE: pass
	elif rule == host.TACTICAL_FOCUS: pass
	elif rule == host.VOW_DEVOUT_PUSH: pass
	elif rule == host.GAUNTLET_DUTY_IS_NEVER_DONE: pass
	elif rule == host.GAUNTLET_AGGRESSIVE_DISEMBARKATION: pass
	elif rule == host.RELENTLESS_ASSAULT:
		if not s.detachment_stratagems.has("relentless_assault"): s.detachment_stratagems.relentless_assault = {}
		s.detachment_stratagems.relentless_assault[selected.target] = {"phase_key": host.phase_key(s), "source": source_rule}
	elif rule == host.FIRESTORM_POINT_BLANK_BRUTALITY:
		if not s.detachment_stratagems.has("point_blank_brutality"): s.detachment_stratagems.point_blank_brutality = {}
		s.detachment_stratagems.point_blank_brutality[selected.target] = {"phase_key": host.phase_key(s), "source": source_rule}
	elif rule == host.TRANSHUMAN_SWIFTNESS:
		s.squads[selected.target].fights_first = true
		if str(s.get("fight_step", "")) == "consolidation_reaction":
			var reaction_queue: Array = s.get("reaction_queue", []).duplicate()
			if selected.target not in reaction_queue: reaction_queue.append(selected.target)
			s.reaction_queue = reaction_queue
		s.fight_selected = int(selected.target)
		s.fight_actor = player
		s.unit_abilities.window = {}
		return {"error": "", "message": "Transhuman Swiftness: %s must be selected to fight next." % str(s.squads[selected.target].get("name", "Tacticus unit"))}
	elif rule == host.GRAVIS_LINEBREAKER_ARMOURED_IMPACT:
		return {"error": "", "gravis_armoured_impact": enemy_squad}
	elif rule == host.INNER_CIRCLE_WRATH_OF_THE_LION:
		return {"error": "", "wrath_of_the_lion": enemy_squad}
	elif rule == host.GRAVIS_LINEBREAKER_PURGATION_PUSH:
		var movement_error: Variant = host.TacticalFluidity.start_purgation_push(s, player, int(selected.target))
		if not movement_error.is_empty(): return {"error": movement_error}
		return {"error": "", "message": "Purgation Push: Normal Move up to 5 inches; the unit must end within range of an objective."}
	elif rule == host.ADAMANTINE_TERROR:
		s.detachment_stratagems.adamantine_pending = {"owner": player, "source_squad": int(selected.target), "phase_key": host.phase_key(s), "targets": terror_targets.duplicate(), "results": []}
		return host._pump_adamantine(s, roller)
	elif rule == host.IRONSTORM_MIGHT:
		s.detachment_stratagems.might_machine_spirit[selected.target] = {"owner": player, "expires_turn": int(s.turn) + 2}
	elif rule == host.IRONSTORM_HEADHUNTER:
		s.detachment_stratagems.headhunter[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule == host.IRONSTORM_LAYERED_CERAMITE:
		s.detachment_stratagems.layered_ceramite[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule == host.MEDUSA_SPIRITS_OF_IRON:
		s.detachment_stratagems.spirits_of_iron[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule == host.MEDUSA_METHODICAL_BRUTALITY:
		if not s.detachment_stratagems.has("methodical_brutality"): s.detachment_stratagems.methodical_brutality = {}
		s.detachment_stratagems.methodical_brutality[selected.target] = {"phase_key": host.phase_key(s)}
	elif rule == host.VOW_PIOUS_ENMITY:
		if not s.detachment_stratagems.has("pious_enmity"): s.detachment_stratagems.pious_enmity = {}
		s.detachment_stratagems.pious_enmity[selected.target] = {"phase_key": host.phase_key(s), "mode": str(selected.get("mode", ""))}
		var mode_text := "melee Hit rolls of 1" if selected.mode == "hit-ones" else "melee Hit and Wound rolls of 1 against MONSTER/VEHICLE units"
		return {"error": "", "message": "Pious Enmity: %s can re-roll %s for this Fight phase." % [str(s.squads[int(selected.target)].get("name", "The selected unit")), mode_text]}
	elif rule == host.VOW_FOR_THE_EMPERORS_HONOUR:
		if not s.detachment_stratagems.has("for_emperors_honour"): s.detachment_stratagems.for_emperors_honour = {}
		s.detachment_stratagems.for_emperors_honour[selected.target] = {"phase_key": host.phase_key(s)}
		return {"error": "", "message": "For the Emperor's Honour!: %s gains Precision on melee attacks for this Fight phase." % str(s.squads[int(selected.target)].get("name", "The selected unit"))}
	elif rule == host.VOW_SPOOR_OF_THE_UNHOLY:
		if not s.detachment_stratagems.has("spoor_of_unholy"): s.detachment_stratagems.spoor_of_unholy = {}
		s.detachment_stratagems.spoor_of_unholy[selected.target] = {"phase_key": host.phase_key(s)}
		return {"error": "", "message": "Spoor of the Unholy: %s ignores BS/WS and Hit modifiers for this phase." % str(s.squads[int(selected.target)].get("name", "The selected unit"))}
	elif rule == host.VOW_DREAD_CRUSADERS:
		dread_result["source"] = "Dread Crusaders"
		s.last_morale = [dread_result.duplicate(true)]
		if host.MarineEnhancements.leadership_reroll_available(s, enemy_squad):
			var dread_window: Dictionary = s.unit_abilities.window
			dread_window["current_result"] = dread_result.duplicate(true)
			dread_window["was_battle_shocked"] = dread_was_battle_shocked
			dread_window["decision_owner"] = int(s.squads[enemy_squad].get("owner", -1))
			dread_window["owners"] = [int(s.squads[enemy_squad].get("owner", -1))]
			s.unit_abilities.window = dread_window
			return {"error": "", "pending_reroll": true, "message": "Dread Crusaders: %s rolled %s at -1 (%d vs Leadership %d). Its controller can keep the result or use an available Leadership re-roll." % [str(s.squads[enemy_squad].get("name", "The charging unit")), str(dread_result.get("rolls", [])), int(dread_result.get("modified_total", 0)), int(dread_result.get("target", 0))]}
		s.squads[enemy_squad].battle_shocked = dread_was_battle_shocked or not bool(dread_result.get("passed", false))
		var outcome := "is Battle-shocked" if s.squads[enemy_squad].battle_shocked else "passes the test"
		var message := "Dread Crusaders: %s rolls %s at -1 (%d vs Leadership %d) and %s." % [str(s.squads[enemy_squad].get("name", "The charging unit")), str(dread_result.get("rolls", [])), int(dread_result.get("modified_total", 0)), int(dread_result.get("target", 0)), outcome]
		return {"error": "", "message": message}
	elif rule == host.VOW_HERESY_BEGETS_RETRIBUTION:
		var reaction_window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		var trigger_squad := int(reaction_window.get("squad", -1))
		var surge_result: Variant = host.HeresyRetribution.begin(s, player, int(selected.target), trigger_squad, enemy_squad, heresy_roll)
		if not str(surge_result.get("error", "")).is_empty(): return surge_result
		s.last_command_roll = {"kind": "heresy-begets-retribution", "source": "Heresy Begets Retribution", "squad": int(selected.target), "target": enemy_squad, "expression": "D6", "original_rolls": heresy_roll.get("rolls", []).duplicate(), "rolls": heresy_roll.get("rolls", []).duplicate(), "value": int(heresy_roll.get("value", 0)), "rerolled": false}
		return surge_result
	elif rule == host.MEDUSA_UNBOWED_CONVICTION:
		if not s.detachment_stratagems.has("unbowed_conviction"): s.detachment_stratagems.unbowed_conviction = {}
		s.detachment_stratagems.unbowed_conviction[selected.target] = {"owner": player, "expires_turn": int(s.turn) + 2}
		return {"error": "", "message": "Unbowed Conviction: %s ignores BS/WS, Hit and Wound modifiers until the start of your next Command phase." % str(s.squads[int(selected.target)].get("name", "The selected unit"))}
	elif rule == host.MEDUSA_ANCIENT_FURY:
		if not s.detachment_stratagems.has("ancient_fury"): s.detachment_stratagems.ancient_fury = {}
		s.detachment_stratagems.ancient_fury[selected.target] = {"owner": player, "expires_turn": int(s.turn) + 2}
		return {"error": "", "message": "Ancient Fury: %s gains +1 M, T, Ld, OC and Hit rolls until the start of your next Command phase." % str(s.squads[int(selected.target)].get("name", "The selected unit"))}
	elif rule == host.MEDUSA_VENGEFUL_ANIMUS:
		var pending: Dictionary = s.get("pending_deadly_demise", {})
		var forced_squads: Dictionary = pending.get("vengeful_animus_squads", {}).duplicate(true)
		forced_squads[str(selected.target)] = true
		pending.vengeful_animus_squads = forced_squads
	elif rule == host.SKYBORNE_SURVEILLANCE:
		var marked_targets: Array[int] = host.darkflight_skyborne_targets(s, player, int(selected.target))
		if not s.detachment_stratagems.has("skyborne_surveillance"): s.detachment_stratagems.skyborne_surveillance = {}
		for enemy: int in marked_targets:
			s.detachment_stratagems.skyborne_surveillance[enemy] = {"phase_key": host.phase_key(s), "owner": player, "source": int(selected.target)}
		if not s.detachment_stratagems.has("darkflight_skyborne_pending"): s.detachment_stratagems.darkflight_skyborne_pending = {}
		s.detachment_stratagems.darkflight_skyborne_pending = {}
		var marked_text := "%d visible enemy unit(s)" % [marked_targets.size()]
		return {"error": "", "message": "Skyborne Surveillance: %s gain +3 detection until the end of this Shooting phase." % marked_text}
	elif rule == host.WINGS_OF_SHADOW:
		s.detachment_stratagems.wings_shadow[selected.target] = {"phase_key": host.phase_key(s), "owner": player}
		return {"error": "", "message": "Wings of Shadow: %s has Stealth for this Shooting phase." % str(s.squads[int(selected.target)].get("name", "The selected unit"))}
	elif rule == host.IN_SACRIFICE:
		var destroyed_record: Dictionary = host._in_sacrifice_record(s, player, int(selected.target), int(selected.model))
		var objectives: Array = s.get("mission", {}).get("objectives", [])
		var secure_error: Variant = host.Objectives.secure_by_stratagem(s, objective, player)
		if not secure_error.is_empty(): return {"error": secure_error}
		host._remove_in_sacrifice_record(s, destroyed_record)
		return {"error": "", "message": "In Sacrifice, Victory: %s secures %s." % [str(s.squads[int(selected.target)].get("name", "The destroyed unit")), str(objectives[objective].get("name", "Objective"))]}
	elif rule == host.GRAVIS_SIEGE_STAND_UNYIELDING:
		var objectives: Array = s.get("mission", {}).get("objectives", [])
		var secure_error: Variant = host.Objectives.secure(s, objective, player)
		if not secure_error.is_empty(): return {"error": secure_error}
		return {"error": "", "message": "Stand Unyielding: %s secures %s." % [str(s.squads[int(selected.target)].get("name", "Gravis unit")), str(objectives[objective].get("name", "Objective"))]}
	elif rule == host.GAUNTLET_STORM_AND_SECURE:
		var objectives: Array = s.get("mission", {}).get("objectives", [])
		var secure_error: Variant = host.Objectives.secure(s, objective, player)
		if not secure_error.is_empty(): return {"error": secure_error}
		return {"error": "", "message": "Storm and Secure: %s secures %s." % [str(s.squads[int(selected.target)].get("name", "Astartes Transport")), str(objectives[objective].get("name", "Objective"))]}
	elif rule in [host.UNSTOPPABLE_ADVANCE, host.KNIGHTS_OF_IRON, host.FLAWLESS_RIDERS, host.MOBILE_LETHALITY]:
		var mobile_window: Dictionary = s.unit_abilities.window.duplicate(true)
		if rule == host.MOBILE_LETHALITY: s.detachment_stratagems.mobile_lethality[selected.target] = {"turn": s.turn}
		else: s.detachment_stratagems.mobile[selected.target] = {"phase_key": host.phase_key(s)}
		s.unit_abilities.window = {}
		return {"error": "", "resume_mobile_declaration": mobile_window}
	elif rule == host.WITHDRAW_AND_REGROUP:
		var cost := int(s.squads[selected.target].get("training_cost", 0))
		if cost <= 0: return {"error": "This unit has no admitted reserve cost."}
		s.unit_abilities.reserves[selected.target] = {"cost": cost, "source": host.WITHDRAW_AND_REGROUP, "deep_strike": host.A.every_model_has(s, int(selected.target), "deep-strike")}
		for model: int in host.living(s, selected.target): s.units[model].on_battlefield = false
		s.deployment.order.erase(selected.target)
	elif rule == host.TERMINATOR_GUNSHIP_EXTRACTION:
		var reserve_cost := int(s.squads[selected.target].get("training_cost", 0))
		if reserve_cost <= 0: return {"error": "This Terminator unit has no admitted reserve cost."}
		s.unit_abilities.reserves[selected.target] = {"cost": reserve_cost, "source": host.TERMINATOR_GUNSHIP_EXTRACTION, "deep_strike": host.A.every_model_has(s, int(selected.target), "deep-strike")}
		for model: int in host.living(s, selected.target): s.units[model].on_battlefield = false
		s.deployment.order.erase(selected.target)
	elif rule == host.PHOBOS_SHADOW_TACTICAL_WITHDRAWAL:
		var reserve_cost := int(s.squads[selected.target].get("training_cost", 0))
		if reserve_cost <= 0: return {"error": "This Phobos/Scout unit has no admitted reserve cost."}
		s.unit_abilities.reserves[selected.target] = {"cost": reserve_cost, "source": host.PHOBOS_SHADOW_TACTICAL_WITHDRAWAL, "deep_strike": host.A.every_model_has(s, int(selected.target), "deep-strike")}
		for model: int in host.living(s, selected.target): s.units[model].on_battlefield = false
		s.deployment.order.erase(selected.target)
	elif rule == host.PHOBOS_SHADOW_MORTIS_SNARES:
		var objectives_to_snare: Array[int] = host.phobos_mortis_snares_objectives(s, int(selected.target))
		if objectives_to_snare.is_empty(): return {"error": "The selected unit no longer controls an objective."}
		var snares: Dictionary = s.detachment_stratagems.get("mortis_snares", {}).duplicate(true)
		var marker_names := PackedStringArray()
		var objectives: Array = s.get("mission", {}).get("objectives", [])
		for objective_index: int in objectives_to_snare:
			snares[str(objective_index)] = {"owner": player, "source_squad": int(selected.target), "armed_turn": int(s.turn), "armed_phase_key": host.phase_key(s)}
			marker_names.append(str(objectives[objective_index].get("name", "Objective %d" % (objective_index + 1))))
		s.detachment_stratagems.mortis_snares = snares
		return {"error": "", "message": "Mortis Snares armed on %s." % ", ".join(marker_names)}
	elif rule == host.ETERNAL:
		var destroyed: Dictionary = host._destroyed_record(s, player, selected.target, selected.model)
		s.detachment_stratagems.revived[destroyed.model] = true
		var resume_window: Dictionary = s.unit_abilities.get("window", {}).duplicate(true)
		s.unit_abilities.window = {"kind": "eternal", "owners": [player], "model": destroyed.model, "squad": destroyed.squad, "origin": destroyed.position, "max_wounds": destroyed.max_wounds, "positions": {}, "resume_window": resume_window}
	else: return {"error": "Unknown detachment stratagem."}
	return {"error": ""}

static func weapon(host, s: Dictionary, squad: int, original: Dictionary, profile: Dictionary, melee: bool, target_squad: int = -1) -> Dictionary:
	var copy := profile
	if host.gauntlet_assailed(s, squad, target_squad):
		copy = copy.duplicate(true)
		copy.keywords["sustained-hits"] = maxi(1, int(copy.keywords.get("sustained-hits", 0)))
	if host.methodical_brutality_active(s, squad):
		copy = copy.duplicate(true)
		copy.keywords["sustained-hits"] = maxi(1, int(copy.keywords.get("sustained-hits", 0)))
	var gravis_record: Dictionary = s.get("detachment_stratagems", {}).get("gravis_annihilating", {}).get(squad, {})
	if host.enabled(s) and s.squads.has(squad) and gravis_record.get("phase_key", "") == host.phase_key(s) and host.gravis_annihilating_rule(s, int(s.squads[squad].get("owner", -1))) == str(gravis_record.get("source", "")):
		copy = copy.duplicate(true)
		copy.keywords["lethal-hits"] = true
	if not melee and host.terminator_merciless_active(s, squad):
		copy = copy.duplicate(true)
		copy.keywords["lethal-hits"] = true
		copy.keywords["sustained-hits"] = maxi(1, int(copy.keywords.get("sustained-hits", 0)))
	if host.phobos_strike_active(s, squad):
		copy = copy.duplicate(true)
		copy.strength = int(copy.get("strength", 0)) + 1
		copy.keywords["lethal-hits"] = true
	var mercy: Dictionary = s.get("detachment_stratagems", {}).get("mercy", {}).get(squad, {})
	var mercy_active: bool = host.enabled(s) and mercy.get("phase_key", "") == host.phase_key(s)
	if mercy_active:
		copy = copy.duplicate(true)
		if mercy.get("mode", "") == "lethal": copy.keywords["lethal-hits"] = true
		elif mercy.get("mode", "") == "sustained": copy.keywords["sustained-hits"] = maxi(1, int(copy.keywords.get("sustained-hits", 0)))
	var spearpoint: Dictionary = s.get("detachment_stratagems", {}).get("spearpoint_melee", {}).get(squad, {})
	if melee and spearpoint.get("phase_key", "") == host.phase_key(s):
		copy = copy.duplicate(true)
		if spearpoint.get("mode", "") in ["lethal", "both"]: copy.keywords["lethal-hits"] = true
		if spearpoint.get("mode", "") in ["lance", "both"]: copy.keywords["lance"] = true
	if melee and host.inescapable_justice_active(s, squad):
		copy = copy.duplicate(true)
		copy.keywords["precision"] = true
	if not melee and host.relics_of_the_dark_age_active(s, squad):
		copy = copy.duplicate(true)
		copy.strength = int(copy.get("strength", 0)) + 2
	if not melee and host.storm_active(s, squad):
		copy = copy.duplicate(true)
		copy.keywords["ignores-cover"] = true
		var storm_record: Dictionary = s.detachment_stratagems.storm.get(squad, {})
		if storm_record.get("source", "") == host.STORM_OF_FIRE and storm_record.get("devastator_bonus", false): copy.ap = int(copy.ap) - 1
	if not melee and host.point_blank_brutality_active(s, squad) and not copy.keywords.get("blast", false):
		copy = copy.duplicate(true)
		copy.keywords["close-quarters"] = true
		copy.keywords["ignores-cover"] = true
	if not melee and host.Registry.enabled(s, host.IRONSTORM_HEADHUNTER) and s.get("detachment_stratagems", {}).get("headhunter", {}).get(squad, {}).get("phase_key", "") == host.phase_key(s):
		var monster_or_vehicle := false
		for target_model: int in host.living(s, target_squad):
			var target_keywords: Array = s.units[target_model].get("keywords", [])
			if "MONSTER" in target_keywords or "VEHICLE" in target_keywords:
				monster_or_vehicle = true
				break
		if monster_or_vehicle:
			copy = copy.duplicate(true)
			copy.keywords["lethal-hits"] = true

	if not melee and host.mobile_lethality_active(s, squad):
		copy = copy.duplicate(true)
		copy.keywords["assault"] = true
	if not melee and host.sudden_active(s, squad):
		copy = copy.duplicate(true)
		copy.keywords["assault"] = true
	if melee and host.might_active(s, squad):
		copy = copy.duplicate(true)
		copy.keywords["lance"] = true
	var gene_wrought: Dictionary = s.get("detachment_stratagems", {}).get("gene_wrought", {}).get(squad, {})
	if melee and gene_wrought.get("phase_key", "") == host.phase_key(s):
		copy = copy.duplicate(true)
		copy.keywords["lance"] = true
		if host.Doctrines.has_doctrine(s, squad, "assault"): copy.ap -= 1
	if melee and host.hungry_active(s, squad):
		copy = copy.duplicate(true)
		copy.strength += 1
		if s.detachment_stratagems.hungry[squad].led and int(copy.ap) >= int(original.ap): copy.ap -= 1
	if host.relentless_assault_active(s, squad) and s.squads.has(target_squad):
		var target_keywords: Array[String] = host.unit_keywords(s, target_squad)
		copy = copy.duplicate(true)
		if "MONSTER" in target_keywords or "VEHICLE" in target_keywords: copy.keywords["lethal-hits"] = true
		else: copy.keywords["sustained-hits"] = maxi(1, int(copy.keywords.get("sustained-hits", 0)))
	if melee and host.avowed_destruction_active(s, squad):
		copy = copy.duplicate(true)
		var avowed_record: Dictionary = s.detachment_stratagems.avowed_destruction.get(squad, {})
		if str(avowed_record.get("mode", "")) == "lethal": copy.keywords["lethal-hits"] = true
		elif str(avowed_record.get("mode", "")) == "sustained": copy.keywords["sustained-hits"] = maxi(1, int(copy.keywords.get("sustained-hits", 0)))
	return copy
