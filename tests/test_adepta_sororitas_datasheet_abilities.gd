extends SceneTree
## Focused checks for the Adepta Sororitas datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/adepta_sororitas_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/adepta_sororitas_rules.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state() -> Dictionary:
	return {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": "shooting",
		"battle_round": 1,
		"active": 1,
		"adepta_sororitas": {"enabled": true},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 1, movement: int = 6) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:adepta-sororitas:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 1.0},
		"keywords": keywords,
		"movement": movement,
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func _leader(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array) -> void:
	_add(state, id, squad, owner, slug, position, keywords)
	state.units[id].attachment_role = "leader"

func _bodyguard(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 1) -> void:
	_add(state, id, squad, owner, slug, position, keywords, wounds)
	state.units[id].attachment_role = "bodyguard"

func run() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "penitent-engines", Vector2.ZERO, ["ADEPTA SORORITAS", "VEHICLE"])
	check(Rules.charge_after_advance(state, 1), "Endless Suffering allows a charge after Advancing")

	state = _state()
	_add(state, 1, 1, 1, "battle-sisters-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	state.units[1]["wargear"] = ["sacred-banner"]
	check(Rules.can_reroll_advance(state, 1) and Rules.can_reroll_charge(state, 1), "Sacred Banner re-rolls Advance and Charge")

	state = _state()
	_add(state, 1, 1, 1, "triumph-of-saint-katherine", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "EPIC HERO"])
	_add(state, 2, 2, 1, "battle-sisters-squad", Vector2(2, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	var relics := Abilities.select_relics_of_the_matriarchs(state, 1, ["the-fiery-heart", "icon-of-the-valorous-heart"])
	check(bool(relics.get("ok", false)), "Relics of the Matriarchs accepts two relics")
	check(is_equal_approx(Rules.move_bonus(state, 2), 2.0), "The Fiery Heart adds 2\" Move in its aura")
	check(Rules.advance_bonus(state, 2) == 1 and Rules.charge_modifier(state, 2) == 1, "The Fiery Heart adds +1 to Advance and Charge")
	var icon := Abilities.feels_no_pain_for_unit(state, state.units[2])
	check(_has_protection(icon, 6, "any"), "Icon of the Valorous Heart grants Feel No Pain 6+")

	state = _state()
	state.phase = "shooting"
	_add(state, 1, 1, 1, "triumph-of-saint-katherine", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "EPIC HERO"])
	_add(state, 2, 2, 1, "battle-sisters-squad", Vector2(2, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	Abilities.select_relics_of_the_matriarchs(state, 1, ["simulacrum-of-the-ebon-chalice"])
	state.adepta_sororitas["miracle_dice"] = {1: [3, 4, 5], 2: []}
	state.adepta_sororitas["acted_this_phase"] = {}
	check(Abilities.acts_of_faith_per_phase(state, 2) == 2, "Simulacrum of the Ebon Chalice allows two Acts of Faith per phase")
	check(Rules.consume_miracle_die(state, 1, 2, 0) == 3 and Rules.consume_miracle_die(state, 1, 2, 0) == 4, "Ebon Chalice permits a second Act of Faith")
	check(Rules.consume_miracle_die(state, 1, 2, 0) == 0, "Ebon Chalice still caps the unit at two Acts of Faith per phase")

	state = _state()
	_add(state, 1, 1, 1, "canoness", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	state.units[1]["wargear"] = ["null-rod", "rod-of-office"]
	var fnp := Rules.feels_no_pain_for_unit(state, state.units[1])
	check(_has_protection(fnp, 4, "mortal") and _has_protection(fnp, 4, "psychic"), "Null Rod grants Feel No Pain 4+ against mortal wounds and Psychic Attacks")
	check(Rules.hit_reroll(state, 1, 1, 9, false, {}) == "ones", "Rod of Office re-rolls Hit rolls of 1")

	state = _state()
	_leader(state, 1, 1, 1, "imagifier", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	_bodyguard(state, 2, 1, 1, "battle-sisters-squad", Vector2(1, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	state.squads[1].attached = true
	check(Abilities.stanchion_of_holy_martyrs_save(state, 1, 3) == 2, "Stanchion of Holy Martyrs improves Save to 2+")
	check(Rules.invulnerable_save_override(state, state.units[2], false) == 4, "Stanchion of Holy Martyrs grants a 4+ invulnerable save")

	state = _state()
	_leader(state, 1, 1, 1, "hospitaller", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	_bodyguard(state, 2, 1, 1, "battle-sisters-squad", Vector2(1, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	state.squads[1].attached = true
	check(_has_protection(Rules.feels_no_pain_for_unit(state, state.units[2]), 5, "any"), "Medicus Ministorum grants Feel No Pain 5+")

	state = _state()
	_add(state, 1, 1, 1, "saint-celestine", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	state.units[1].model_role = "Celestine"
	_add(state, 2, 1, 1, "saint-celestine", Vector2(1, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	state.units[2].model_role = "Geminae Superia"
	check(_has_protection(Rules.feels_no_pain_for_unit(state, state.units[1]), 4, "any"), "Lifewards grants Celestine Feel No Pain 4+ while a Geminae survives")

	state = _state()
	_add(state, 1, 1, 1, "repentia-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	state.units[1].model_role = "Repentia Superior"
	_add(state, 2, 1, 1, "repentia-squad", Vector2(1, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	state.units[2].model_role = "Sisters Repentia"
	check(Rules.hit_reroll(state, 1, 2, 9, true, {}) == "failed", "Overseer of Redemption re-rolls Repentia melee Hit rolls")
	check(Rules.wound_reroll(state, 1, 2, 9, true) == "failed", "Overseer of Redemption re-rolls Repentia melee Wound rolls")

	state = _state()
	_add(state, 1, 1, 1, "retributor-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	_add(state, 2, 2, 2, "sisters-novitiate-squad", Vector2(6, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	check(Rules.hit_reroll(state, 1, 1, 2, false, {}) == "ones", "Storm of Retribution re-rolls ranged Hit rolls of 1")
	check(Rules.wound_reroll(state, 1, 1, 2, false) == "ones", "Storm of Retribution re-rolls ranged Wound rolls of 1")
	Abilities.record_sororitas_unit_destroyed(state, 2)
	check(Rules.hit_bonus(state, 1, 1, 2, false) == 1, "Storm of Retribution adds +1 Hit against a Sororitas-killer")
	check(Rules.attacker_wound_modifier(state, 1, 1, 2, false) == 1, "Storm of Retribution adds +1 Wound against a Sororitas-killer")

	state = _state()
	_leader(state, 1, 1, 1, "canoness", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	_bodyguard(state, 2, 1, 1, "celestian-sacresants", Vector2(1, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	state.squads[1].attached = true
	check(Rules.defender_wound_modifier(state, 1, 4, 3, true) == -1, "Sworn Protectors subtracts 1 from Wound rolls")

	state = _state()
	_add(state, 1, 1, 1, "paragon-warsuits", Vector2.ZERO, ["ADEPTA SORORITAS", "VEHICLE"])
	_add(state, 2, 2, 2, "castigator", Vector2(6, 0), ["ADEPTA SORORITAS", "VEHICLE"])
	check(Rules.hit_bonus(state, 1, 1, 2, true) == 1, "Righteous Paragons adds +1 Hit against VEHICLE")
	check(Rules.attacker_wound_modifier(state, 1, 1, 2, true) == 1, "Righteous Paragons adds +1 Wound against VEHICLE")

	state = _state()
	_add(state, 1, 1, 1, "junith-eruita", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	check(Rules.unit_has_stealth(state, 1), "The Pulpit of Saint Holline's Basilica grants Stealth")
	check(Rules.defender_hit_modifier(state, 1, true) == -1, "The Pulpit penalises melee attacks that target Junith")

	state = _state()
	_add(state, 1, 1, 1, "zephyrim-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	state.phase = "fight"
	Abilities.set_embodied_prophecy(state, 1, "lethal-hits")
	var profile := {"name": "Zephyrim blade", "attacks": 3, "strength": 4, "ap": -1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 9, true, profile)
	check(bool(profile.keywords.get("lethal-hits", false)), "Embodied Prophecy applies the chosen melee ability")
	state.squads[1].charged = true
	profile = {"name": "Zephyrim blade", "attacks": 3, "strength": 4, "ap": -1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 9, true, profile)
	check(bool(profile.keywords.get("lethal-hits", false)) and int(profile.keywords.get("sustained-hits", 0)) == 1, "Embodied Prophecy applies both abilities after a charge")

	state = _state()
	_add(state, 1, 1, 1, "arco-flagellants", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	state.phase = "fight"
	check(bool(Abilities.activate_extremis_trigger_word(state, 1).get("ok", false)), "Arco-flagellants can invoke the Extremis Trigger Word")
	profile = {"name": "Arco-flails", "attacks": 4, "strength": 5, "ap": 0, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 9, true, profile)
	check(int(profile.get("attacks", 0)) == 6 and bool(profile.keywords.get("hazardous", false)), "Extremis Trigger Word sets Attacks 6 and HAZARDOUS")

	state = _state()
	_add(state, 1, 1, 1, "immolator", Vector2.ZERO, ["ADEPTA SORORITAS", "VEHICLE"])
	_add(state, 2, 2, 2, "sisters-novitiate-squad", Vector2(6, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	check(bool(Abilities.purge_and_cleanse(state, 1, 2).get("ok", false)), "Purge and Cleanse marks a unit hit by the Immolator")
	check(Rules.ignores_cover(state, 1, 2, false), "Purge and Cleanse denies the Benefit of Cover")

	state = _state()
	_add(state, 1, 1, 1, "castigator", Vector2.ZERO, ["ADEPTA SORORITAS", "VEHICLE"])
	_add(state, 2, 2, 2, "battle-sisters-squad", Vector2(6, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	_add(state, 3, 3, 2, "castigator", Vector2(12, 0), ["ADEPTA SORORITAS", "VEHICLE"])
	Abilities.mark_rites_of_castigation(state, 1, 2)
	profile = {"name": "Castigator autocannon", "attacks": 4, "strength": 9, "ap": -1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 3, 3, 2, false, profile)
	check(int(profile.get("ap", 0)) == -2, "Rites of Castigation improves AP by 1 for friendly Sororitas ranged attacks")

	state = _state()
	_add(state, 1, 1, 1, "intranzia-fraye", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	_add(state, 2, 2, 2, "battle-sisters-squad", Vector2(6, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	state.phase = "movement"
	check(bool(Abilities.judged_for_execution(state, 1, 2).get("ok", false)), "Judged for Execution marks a visible target at the end of Movement")
	profile = {"name": "Bolter", "attacks": 2, "strength": 4, "ap": 0, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 2, 2, 2, false, profile)
	check(bool(profile.keywords.get("lethal-hits", false)), "Judged for Execution grants LETHAL HITS to friendly Sororitas attacks")

	state = _state()
	_add(state, 1, 1, 1, "celestian-insidiants", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	_add(state, 2, 2, 2, "battle-sisters-squad", Vector2(6, 0), ["ADEPTA SORORITAS", "INFANTRY"])
	Abilities.set_soul_quarry(state, 1, 2)
	check(Rules.hit_reroll(state, 1, 1, 2, false, {}) == "failed", "Virtue of Intolerance re-rolls Hit rolls against the quarry")
	profile = {"name": "Insidiant blade", "attacks": 3, "strength": 4, "ap": -1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(bool(profile.keywords.get("precision", false)), "Virtue of Intolerance grants PRECISION against the quarry")

	state = _state()
	_add(state, 1, 1, 1, "battle-sisters-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	state.adepta_sororitas["miracle_dice"] = {1: [], 2: []}
	state.adepta_sororitas["acted_this_phase"] = {"%d:%s:%d" % [state.turn, state.phase, 1]: true}
	check(Abilities.cherub_available(state, 1), "Cherub is available before its single use")
	var gained := Abilities.cherub_gain(state, 1, func() -> int: return 5)
	check(bool(gained.get("ok", false)) and Abilities.miracle_dice_count(state, 1) == 1, "Cherub grants 1 Miracle die after an Act of Faith")
	check(not Abilities.cherub_available(state, 1), "Cherub cannot be used twice without the Cherubs ability")

	state = _state()
	state.phase = "command"
	state.mission = {"objectives": [{"kind": "marker", "position": Vector2.ZERO, "controller": 1, "elevation": 0}]}
	_add(state, 1, 1, 1, "battle-sisters-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	state.units[1]["wargear"] = ["simulacrum-imperialis"]
	state.adepta_sororitas["miracle_dice"] = {1: [], 2: []}
	var simulacrum := Abilities.simulacrum_command_dice(state, 1, func() -> int: return 4)
	check(bool(simulacrum.get("ok", false)) and Abilities.miracle_dice_count(state, 1) == 1, "Simulacrum Imperialis can gain a Miracle die at the end of Command")

	state = _state()
	_add(state, 1, 1, 1, "canoness", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	check(Rules.stratagem_cp_discount(state, 1, 1, "divine-intervention") == 1, "Sacred Command reduces a Stratagem cost by 1 CP")
	Rules.consume_stratagem_cp_discount(state, 1, 1, "divine-intervention")
	check(Rules.stratagem_cp_discount(state, 1, 1, "divine-intervention") == 0, "Sacred Command is limited to once per battle round")

	state = _state()
	_add(state, 1, 1, 1, "daemonifuge", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	check(Rules.stratagem_cp_discount(state, 1, 1, "heroic-intervention") == 1, "Mysterious Saviours reduces Heroic Intervention by 1 CP")
	check(Abilities.mysterious_saviours_bypasses_limit(state, 1), "Mysterious Saviours bypasses the Heroic Intervention use limit")

	state = _state()
	_add(state, 1, 1, 1, "canoness", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	check(bool(Abilities.activate_the_emperors_grace(state, 1).get("ok", false)), "The Emperor's Grace activates once per battle")
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 2, "The Emperor's Grace grants a 2+ invulnerable save")
	check(not bool(Abilities.activate_the_emperors_grace(state, 1).get("ok", false)), "The Emperor's Grace cannot be used twice")

	state = _state()
	_add(state, 1, 1, 1, "canoness-with-jump-pack", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	state.phase = "fight"
	Abilities.activate_divine_deliverance(state, 1)
	profile = {"name": "Blessed blade", "attacks": 4, "strength": 6, "ap": -2, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 9, true, profile)
	check(int(profile.get("attacks", 0)) == 7 and bool(profile.keywords.get("devastating-wounds", false)), "Divine Deliverance adds 3 Attacks and DEVASTATING WOUNDS")

	state = _state()
	state.phase = "command"
	_add(state, 1, 1, 1, "sororitas-rhino", Vector2.ZERO, ["ADEPTA SORORITAS", "VEHICLE"], 9, 12)
	state.units[1]["wounds"] = 8
	Rules.start_command(state)
	check(int(state.units[1].wounds) == 9, "Self Repair regains 1 lost wound at the start of Command")

	state = _state()
	state.phase = "command"
	_leader(state, 1, 1, 1, "hospitaller", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	state.squads[1].starting_strength = 7
	state.squads[1].attached = true
	_bodyguard(state, 7, 1, 1, "battle-sisters-squad", Vector2(1, 0), ["ADEPTA SORORITAS", "INFANTRY"], 1)
	for id: int in [2, 3, 4, 5, 6]:
		_add(state, id, 1, 1, "battle-sisters-squad", Vector2(1, 0), ["ADEPTA SORORITAS", "INFANTRY"], 0)
		state.units[id].attachment_role = "bodyguard"
		state.units[id]["max_wounds"] = 1
	state.adepta_sororitas["miracle_dice"] = {1: [3], 2: []}
	var healing := Abilities.sacred_healing(state, 1, true, 3)
	check(int(healing.get("returned", 0)) == 4, "Sacred Healing returns D3+1 models when a Miracle die is discarded")
	check(Abilities.miracle_dice_count(state, 1) == 0, "Sacred Healing discards a Miracle die from the pool")

	state = _state()
	_add(state, 1, 1, 1, "saint-celestine", Vector2.ZERO, ["ADEPTA SORORITAS", "CHARACTER", "INFANTRY"])
	state.units[1].model_role = "Celestine"
	state.units[1]["wounds"] = 0
	state.phase = "fight"
	var intervention := Abilities.miraculous_intervention(state, 1, func() -> int: return 6)
	check(bool(intervention.get("restored", false)), "Miraculous Intervention restores Celestine on a 2+")
	check(not bool(Abilities.miraculous_intervention(state, 1, func() -> int: return 6).get("ok", false)), "Miraculous Intervention is limited to the first destruction")

	state = _state()
	_add(state, 1, 1, 1, "seraphim-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	state.squads[1].shot = true
	var ascent := Abilities.angelic_ascent(state, 1)
	check(int(ascent.get("distance", 0)) == 6 and bool(ascent.get("cannot_charge", false)), "Angelic Ascent grants a 6\" move and forbids a charge")

	state = _state()
	_add(state, 1, 1, 1, "battle-sisters-squad", Vector2.ZERO, ["ADEPTA SORORITAS", "INFANTRY"])
	Rules.enable(state, {1: "hallowed-martyrs"})
	check(Capabilities.enabled(state, "self-repair"), "Datasheet abilities are admitted into the capability registry")
	check(Capabilities.enabled(state, "supreme-commander"), "Supreme Commander is admitted for the implemented datasheet")
	check(str(state.capabilities.get("self-repair", {}).get("implementation", "")) == Abilities.ID, "Admission records the datasheet implementation id")
	check("self-repair" in state.squads[1].get("enabled_abilities", []), "Datasheet abilities are admitted on the squad")

	print("Adepta Sororitas datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _has_protection(entries: Array, target: int, against: String) -> bool:
	for entry: Variant in entries:
		if entry is Dictionary and int(entry.get("target", 0)) == target and str(entry.get("against", "")) == against:
			return true
	return false
