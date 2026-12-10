extends RefCounted
## Imperial Knights 11e faction rules (Code Chivalric 000008458, Super-heavy Walker 000008460),
## Valourstrike Lance detachment (000001106), enhancements, stratagems, Bondsman abilities,
## Canis Rex / Sir Hekhtur companion rules, and datasheet ability hooks.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const Profiles = preload("res://scripts/edition_11/current_reference_imperial_knights_profiles.gd")
const SpearheadAtArms = preload("res://scripts/edition_11/spearhead_at_arms.gd")
const Secondary = preload("res://scripts/edition_11/imperial_knights_secondary_detachments.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/imperial_knights_unit_abilities.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const DETACHMENT_ID := "valourstrike-lance"
const SOURCE_DETACHMENT_ID := "000001106"

const DETACHMENTS := Secondary.DETACHMENTS
const ENHANCEMENTS := Secondary.ENHANCEMENTS
const STRATAGEMS := Secondary.STRATAGEMS

## Datasheet unit abilities implemented by imperial_knights_unit_abilities.gd and
## the existing datasheet hooks in this file.
const DATASHEET_CAPABILITIES: Array[String] = DatasheetAbilities.DATASHEET_CAPABILITIES

static func is_faction_player(state: Dictionary, player: int) -> bool:
	return Secondary.is_faction_player(state, player)

static func enable(state: Dictionary, detachments_by_owner: Dictionary = {}) -> Dictionary:
	var result := Secondary.enable(state, detachments_by_owner)
	DatasheetAbilities.ensure_state(state)
	for capability: String in DATASHEET_CAPABILITIES:
		Capabilities.admit(state, capability, DatasheetAbilities.ID)
	return result

static func enabled(state: Dictionary) -> bool:
	return Secondary.enabled(state)

static func active_detachment(state: Dictionary) -> String:
	return Secondary.active_detachment(state)

static func enhancement_allowed_for_unit(enhancement_id: String, definition_id: String, keywords: Array = []) -> bool:
	return Secondary.enhancement_allowed_for_unit(enhancement_id, definition_id, keywords)

const DEEDS := {
	"lay-low-the-tyrants": {
		"name": "We vow to lay low the tyrant...",
		"dice": [1, 2],
		"summary": "At the start of the battle, select one enemy CHARACTER; completed at end of turn if destroyed.",
	},
	"reclaim-the-realm": {
		"name": "We swear to reclaim the realm...",
		"dice": [3, 4],
		"summary": "Completed at the end of your opponent's turn if you control more objective markers than your opponent.",
	},
	"reap-a-great-tally": {
		"name": "We pledge to reap a great tally...",
		"dice": [5, 6],
		"summary": "Completed at the end of the battle round if destroyed enemy units this round exceed the battle round number.",
	},
}

const QUALITIES := {
	"martial-valour": {
		"name": "...with our martial valour risen over all.",
		"dice": [1, 2],
		"summary": "Each time this model is selected to shoot or fight, re-roll one Hit roll and one Wound roll.",
	},
	"eager-for-the-challenge": {
		"name": "...and we are eager for the challenge.",
		"dice": [3, 4],
		"summary": "Add 2\" to Move characteristic and add 1 to Advance and Charge rolls.",
	},
	"legacy-unsullied": {
		"name": "...yet shall our legacy be unsullied.",
		"dice": [5, 6],
		"summary": "Improve Objective Control characteristic by 2 and Leadership characteristic by 1.",
	},
}

const BONDSMAN_BY_SLUG := {
	"knight-paladin": "paladins-duty",
	"knight-errant": "errants-duty",
	"knight-warden": "wardens-duty",
	"knight-gallant": "gallants-duty",
	"knight-crusader": "crusaders-duty",
	"knight-preceptor": "mentor",
	"knight-defender": "defenders-duty",
}

const SIR_HEKHTUR_DEFINITION_ID := "40kdc:11e:imperial-knights:sir-hekhtur"
const CANIS_REX_DEFINITION_ID := "40kdc:11e:imperial-knights:canis-rex"

static func ensure_state(state: Dictionary) -> void:
	if not state.has("imperial_knights") or not state.imperial_knights is Dictionary:
		state.imperial_knights = {}
	var ik: Dictionary = state.imperial_knights
	for key: String in [
		"oaths", "bondsman", "preceptor_quarries", "suppressed_targets",
		"valourstrike_advanced_turns", "evanescent_ion", "judicants_helm",
		"lancers_sigil", "run_them_through", "thunderstomp", "full_tilt",
		"vow_of_retribution", "rotate_ion_shields", "legendary_freeblade_turns",
		"chainbreaker_used", "hekhtur_spawned"
	]:
		if not ik.has(key) or not ik[key] is Dictionary:
			ik[key] = {}

static func _slug(unit: Dictionary) -> String:
	return str(unit.get("definition_id", "")).get_slice(":", 3)

static func _has_keyword(unit: Dictionary, target_kw: String) -> bool:
	var upper := target_kw.to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == upper:
			return true
	return false

static func is_imperial_knights_model(unit: Dictionary) -> bool:
	return _has_keyword(unit, "IMPERIAL KNIGHTS") or str(unit.get("definition_id", "")).begins_with("40kdc:11e:imperial-knights:")

static func is_imperial_knights_squad(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	for id: int in state.get("units", {}):
		var unit: Dictionary = state.units[id]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0:
			continue
		if is_imperial_knights_model(unit):
			return true
	return false

static func has_code_chivalric(unit: Dictionary) -> bool:
	var slug := _slug(unit)
	if slug == "sir-hekhtur":
		return false
	if bool(unit.get("allied_unit", false)):
		return false
	return slug in Profiles.SOURCE_SHEETS or _has_keyword(unit, "IMPERIAL KNIGHTS")

static func _only_allied_ik(state: Dictionary, player: int) -> bool:
	var saw_ik := false
	for u_raw: Variant in state.get("units", {}).values():
		if not u_raw is Dictionary:
			continue
		var u: Dictionary = u_raw
		if int(u.get("owner", -1)) != player or int(u.get("wounds", 0)) <= 0:
			continue
		if is_imperial_knights_model(u):
			saw_ik = true
			if not bool(u.get("allied_unit", false)) and not bool(state.get("squads", {}).get(int(u.get("squad", -1)), {}).get("allied_unit", false)):
				return false
	return saw_ik

static func is_valourstrike_lance(state: Dictionary, player: int) -> bool:
	var det := str(state.get("detachments", {}).get(player, ""))
	if det.is_empty():
		det = str(state.get("combat_doctrines", {}).get("detachments", {}).get(player, ""))
	return det == DETACHMENT_ID

static func deed_from_roll(roll: int) -> String:
	if roll in [1, 2]: return "lay-low-the-tyrants"
	if roll in [3, 4]: return "reclaim-the-realm"
	if roll in [5, 6]: return "reap-a-great-tally"
	return ""

static func quality_from_roll(roll: int) -> String:
	if roll in [1, 2]: return "martial-valour"
	if roll in [3, 4]: return "eager-for-the-challenge"
	if roll in [5, 6]: return "legacy-unsullied"
	return ""

static func select_oath(state: Dictionary, player: int, deed_id: String, quality_id: String, randomly_selected: bool = false, tyrant_target_model: int = -1) -> Dictionary:
	if _only_allied_ik(state, player):
		return {"error": "Code Chivalric applies only to Imperial Knights armies, not allied Freeblades."}
	if not DEEDS.has(deed_id):
		return {"error": "Unsupported Code Chivalric Deed: " + deed_id}
	if not QUALITIES.has(quality_id):
		return {"error": "Unsupported Code Chivalric Quality: " + quality_id}
	var tyrant_squad := -1
	if deed_id == "lay-low-the-tyrants" and tyrant_target_model >= 0:
		if not state.get("units", {}).has(tyrant_target_model):
			return {"error": "Selected Tyrant model does not exist."}
		var t_unit: Dictionary = state.units[tyrant_target_model]
		if int(t_unit.get("owner", -1)) == player or int(t_unit.get("wounds", 0)) <= 0 or not _has_keyword(t_unit, "CHARACTER"):
			return {"error": "Lay Low the Tyrants requires a living enemy CHARACTER model."}
		tyrant_squad = int(t_unit.get("squad", -1))
	ensure_state(state)
	state.imperial_knights.oaths[player] = {
		"deed": deed_id,
		"quality": quality_id,
		"randomly_selected": randomly_selected,
		"honoured": false,
		"cp_awarded": 0,
		"tyrant_target_model": tyrant_target_model,
		"tyrant_target_squad": tyrant_squad,
	}
	return {"error": "", "oath": state.imperial_knights.oaths[player].duplicate(true)}

static func roll_oath(state: Dictionary, player: int, deed_roll: int, quality_roll: int, tyrant_target_model: int = -1) -> Dictionary:
	var deed_id := deed_from_roll(deed_roll)
	var quality_id := quality_from_roll(quality_roll)
	if deed_id.is_empty() or quality_id.is_empty():
		return {"error": "Code Chivalric rolls require D6 results from 1 to 6."}
	return select_oath(state, player, deed_id, quality_id, true, tyrant_target_model)

static func oath_for(state: Dictionary, player: int) -> Dictionary:
	var oath_raw: Variant = state.get("imperial_knights", {}).get("oaths", {}).get(player, {})
	return oath_raw if oath_raw is Dictionary else {}

static func is_honoured(state: Dictionary, player: int) -> bool:
	return bool(oath_for(state, player).get("honoured", false))

static func fulfil_oath(state: Dictionary, player: int) -> Dictionary:
	ensure_state(state)
	var oath := oath_for(state, player)
	if oath.is_empty() or str(oath.get("deed", "")).is_empty():
		return {"error": "No Code Chivalric Oath is active for this player."}
	if bool(oath.get("honoured", false)):
		return {"error": "", "already_honoured": true, "honoured": true, "cp_gained": 0}
	var cp_gain: int = 3 if bool(oath.get("randomly_selected", false)) else 2
	oath["honoured"] = true
	oath["cp_awarded"] = cp_gain
	state.imperial_knights.oaths[player] = oath
	if not state.has("cp") or not state.cp is Dictionary:
		state.cp = {1: 0, 2: 0}
	state.cp[player] = int(state.cp.get(player, 0)) + cp_gain
	return {"error": "", "already_honoured": false, "honoured": true, "cp_gained": cp_gain}

static func check_deed_completion(state: Dictionary, player: int, context: Dictionary = {}) -> Dictionary:
	var oath := oath_for(state, player)
	if oath.is_empty() or bool(oath.get("honoured", false)):
		return {"error": "", "fulfilled": false, "honoured": bool(oath.get("honoured", false)), "cp_gained": 0}
	var deed := str(oath.get("deed", ""))
	var completed := false
	if deed == "lay-low-the-tyrants":
		var target_model := int(oath.get("tyrant_target_model", -1))
		if target_model >= 0:
			if not state.get("units", {}).has(target_model) or int(state.units[target_model].get("wounds", 0)) <= 0:
				var target_squad := int(oath.get("tyrant_target_squad", -1))
				if target_squad >= 0 and state.get("squads", {}).has(target_squad):
					# If the target was Canis Rex and Sir Hekhtur is still alive in the unit, wait until Hekhtur dies too.
					completed = true
					for m_id: int in state.units:
						var u: Dictionary = state.units[m_id]
						if int(u.get("squad", -1)) == target_squad and _slug(u) == "sir-hekhtur" and int(u.get("wounds", 0)) > 0:
							completed = false
							break
				else:
					completed = true
	elif deed == "reclaim-the-realm":
		var is_opponent_turn_end := bool(context.get("opponent_turn_end", int(state.get("active", -1)) != player))
		if is_opponent_turn_end:
			var mine := 0
			var theirs := 0
			for obj: Variant in state.get("mission", {}).get("objectives", []):
				if not obj is Dictionary:
					continue
				var ctrl := int(obj.get("controller", 0))
				if ctrl == player:
					mine += 1
				elif ctrl > 0:
					theirs += 1
			completed = mine > theirs
	elif deed == "reap-a-great-tally":
		var round_num := int(context.get("battle_round", state.get("round", 1)))
		var kills := int(context.get("destroyed_enemy_units", 0))
		completed = kills > round_num
	if not completed:
		return {"error": "", "fulfilled": false, "honoured": false, "cp_gained": 0}
	var res := fulfil_oath(state, player)
	if not res.error.is_empty():
		return res
	return {"error": "", "fulfilled": true, "honoured": true, "cp_gained": int(res.cp_gained)}

static func _model_has_quality(state: Dictionary, model: int, quality_id: String) -> bool:
	if not state.get("units", {}).has(model):
		return false
	var unit: Dictionary = state.units[model]
	if int(unit.get("wounds", 0)) <= 0 or not has_code_chivalric(unit):
		return false
	var owner := int(unit.get("owner", -1))
	if Secondary.quality_active(state, owner, quality_id):
		return true
	return str(oath_for(state, owner).get("quality", "")) == quality_id

static func _squad_has_quality(state: Dictionary, squad: int, quality_id: String) -> bool:
	for m_id: int in Geometry.alive(state, squad):
		if _model_has_quality(state, m_id, quality_id):
			return true
	return false

static func martial_valour_active(state: Dictionary, model: int) -> bool:
	return _model_has_quality(state, model, "martial-valour")

static func move_bonus(state: Dictionary, squad: int) -> float:
	var bonus := 0.0
	if _squad_has_quality(state, squad, "eager-for-the-challenge"):
		bonus += 2.0
	var tilt_raw: Variant = state.get("imperial_knights", {}).get("full_tilt", {}).get(squad, {})
	if tilt_raw is Dictionary and int(tilt_raw.get("turn", -1)) == int(state.get("turn", -2)):
		bonus += 2.0
	return bonus

static func advance_bonus(state: Dictionary, squad: int) -> int:
	var bonus := 0
	if _squad_has_quality(state, squad, "eager-for-the-challenge"):
		bonus += 1
	var tilt_raw: Variant = state.get("imperial_knights", {}).get("full_tilt", {}).get(squad, {})
	if tilt_raw is Dictionary and int(tilt_raw.get("turn", -1)) == int(state.get("turn", -2)):
		bonus += 2
	return bonus

static func charge_bonus(state: Dictionary, squad: int) -> int:
	return 1 if _squad_has_quality(state, squad, "eager-for-the-challenge") else 0

static func oc_bonus(state: Dictionary, model: int) -> int:
	return 2 if _model_has_quality(state, model, "legacy-unsullied") else 0

static func leadership_bonus(state: Dictionary, model: int) -> int:
	## Improves Leadership by 1 (reduces target roll by 1, e.g. 6+ -> 5+).
	return -1 if _model_has_quality(state, model, "legacy-unsullied") else 0

static func record_advance(state: Dictionary, squad: int) -> void:
	if not is_imperial_knights_squad(state, squad):
		return
	var owner := int(state.get("squads", {}).get(squad, {}).get("owner", -1))
	if not is_valourstrike_lance(state, owner):
		return
	ensure_state(state)
	state.imperial_knights.valourstrike_advanced_turns[owner] = int(state.get("turn", 1))

static func bold_gallantry_assault(state: Dictionary, squad: int) -> bool:
	if not is_imperial_knights_squad(state, squad):
		return false
	var owner := int(state.get("squads", {}).get(squad, {}).get("owner", -1))
	if not is_valourstrike_lance(state, owner):
		return false
	var recorded_turn := int(state.get("imperial_knights", {}).get("valourstrike_advanced_turns", {}).get(owner, -99))
	if recorded_turn == int(state.get("turn", 1)):
		return true
	for other_squad: Variant in state.get("squads", {}).keys():
		var sq_id := int(other_squad)
		var sq: Dictionary = state.squads[other_squad]
		if int(sq.get("owner", -1)) == owner and bool(sq.get("advanced", false)) and is_imperial_knights_squad(state, sq_id):
			return true
	return false

static func select_bondsman(state: Dictionary, source_model: int, target_squad: int) -> Dictionary:
	if not state.get("units", {}).has(source_model) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid source model or Armiger target."}
	var source: Dictionary = state.units[source_model]
	if int(source.get("wounds", 0)) <= 0 or not bool(source.get("on_battlefield", true)):
		return {"error": "Source Knight must be alive on the battlefield."}
	var ability_id := str(BONDSMAN_BY_SLUG.get(_slug(source), ""))
	if ability_id.is_empty():
		return {"error": "This Knight does not have a Bondsman ability."}
	var owner := int(source.get("owner", -1))
	if int(state.squads[target_squad].get("owner", -2)) != owner:
		return {"error": "Bondsman must target a friendly Armiger unit."}
	var target_models := Geometry.alive(state, target_squad)
	var is_armiger := false
	for m_id: int in target_models:
		if _has_keyword(state.units[m_id], "ARMIGER"):
			is_armiger = true
			break
	if not is_armiger:
		return {"error": "Bondsman can only target an ARMIGER unit."}
	if Geometry.distance_to_target(state, source, target_squad) > 12.0 + Terrain.EPSILON:
		return {"error": "Target Armiger is outside 12 inches."}
	ensure_state(state)
	var existing: Variant = state.imperial_knights.bondsman.get(target_squad, {})
	if existing is Dictionary and int(existing.get("turn", -1)) == int(state.get("turn", -2)):
		return {"error": "This Armiger is already affected by a Bondsman ability."}
	state.imperial_knights.bondsman[target_squad] = {
		"ability": ability_id,
		"source_model": source_model,
		"owner": owner,
		"turn": int(state.get("turn", 1)),
	}
	return {"error": "", "ability": ability_id, "target_squad": target_squad}

static func select_bondsman_many(state: Dictionary, source_model: int, target_squads: Array) -> Dictionary:
	if not state.get("units", {}).has(source_model):
		return {"error": "Invalid source model."}
	var owner := int(state.units[source_model].get("owner", -1))
	return SpearheadAtArms.select_bondsman_targets(state, source_model, target_squads, is_honoured(state, owner), BONDSMAN_BY_SLUG)

static func active_bondsman(state: Dictionary, squad: int) -> Dictionary:
	var rec: Variant = state.get("imperial_knights", {}).get("bondsman", {}).get(squad, {})
	if not rec is Dictionary or rec.is_empty():
		return {}
	return rec

static func bondsman_has(state: Dictionary, squad: int, ability_id: String) -> bool:
	return str(active_bondsman(state, squad).get("ability", "")) == ability_id

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return bondsman_has(state, squad, "errants-duty")

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if bondsman_has(state, squad, "gallants-duty"):
		return true
	var sigil: Variant = state.get("imperial_knights", {}).get("lancers_sigil", {}).get(squad, {})
	return sigil is Dictionary and int(sigil.get("turn", -1)) == int(state.get("turn", -2))

static func bondsman_damage_reduction(state: Dictionary, model: int) -> int:
	if not state.get("units", {}).has(model):
		return 0
	var squad := int(state.units[model].get("squad", -1))
	return 1 if bondsman_has(state, squad, "defenders-duty") else 0

static func start_command(state: Dictionary, active_player: int) -> void:
	var ik: Variant = state.get("imperial_knights", {})
	if not ik is Dictionary or ik.is_empty():
		return
	var current_turn := int(state.get("turn", 1))
	for squad_key: Variant in ik.get("bondsman", {}).keys():
		var rec: Variant = ik.bondsman[squad_key]
		if rec is Dictionary and int(rec.get("owner", -1)) == active_player:
			ik.bondsman.erase(squad_key)
	for squad_key: Variant in ik.get("suppressed_targets", {}).keys():
		var rec: Variant = ik.suppressed_targets[squad_key]
		if rec is Dictionary and int(rec.get("owner", -1)) == active_player and current_turn >= int(rec.get("expires_turn", 999)):
			ik.suppressed_targets.erase(squad_key)
	for squad_key: Variant in ik.get("evanescent_ion", {}).keys():
		var rec: Variant = ik.evanescent_ion[squad_key]
		if rec is Dictionary and int(rec.get("owner", -1)) == active_player and current_turn >= int(rec.get("expires_turn", 999)):
			ik.evanescent_ion.erase(squad_key)

static func apply_iron_chalice(state: Dictionary, bearer_model: int, target_model: int, d3_roll: int = 0) -> Dictionary:
	if not state.get("units", {}).has(bearer_model) or not state.get("units", {}).has(target_model):
		return {"error": "Invalid Iron Chalice bearer or target model."}
	var bearer: Dictionary = state.units[bearer_model]
	var target: Dictionary = state.units[target_model]
	if bearer_model == target_model or int(bearer.get("owner", -1)) != int(target.get("owner", -2)):
		return {"error": "Iron Chalice must target another friendly model."}
	if str(bearer.get("enhancement", bearer.get("enhancement_id", ""))) != "bearer-of-the-iron-chalice":
		return {"error": "Source model does not carry Bearer of the Iron Chalice."}
	if not is_imperial_knights_model(target) or int(target.get("wounds", 0)) <= 0:
		return {"error": "Target must be a living Imperial Knights model."}
	if Geometry.edge(bearer, target) > 12.0 + Terrain.EPSILON:
		return {"error": "Target is outside 12 inches."}
	var max_w := int(target.get("max_wounds", target.get("wounds", 1)))
	var owner := int(bearer.get("owner", -1))
	var heal := 3 if is_honoured(state, owner) else clampi(d3_roll, 1, 3)
	if not is_honoured(state, owner) and (d3_roll < 1 or d3_roll > 3):
		return {"error": "Iron Chalice requires a D3 roll (1-3) when not Honoured."}
	var before := int(target.get("wounds", 0))
	target.wounds = mini(max_w, before + heal)
	return {"error": "", "healed": int(target.wounds) - before, "wounds": int(target.wounds)}

static func activate_evanescent_ion(state: Dictionary, bearer_model: int, target_squad: int) -> Dictionary:
	if not state.get("units", {}).has(bearer_model) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid Evanescent Ion bearer or target."}
	var bearer: Dictionary = state.units[bearer_model]
	if str(bearer.get("enhancement", bearer.get("enhancement_id", ""))) != "bearer-of-the-evanescent-ion":
		return {"error": "Source model does not carry Bearer of the Evanescent Ion."}
	var owner := int(bearer.get("owner", -1))
	if int(state.squads[target_squad].get("owner", -2)) != owner or int(bearer.get("squad", -1)) == target_squad or not is_imperial_knights_squad(state, target_squad):
		return {"error": "Must target another friendly Imperial Knights unit."}
	if Geometry.distance_to_target(state, bearer, target_squad) > 12.0 + Terrain.EPSILON:
		return {"error": "Target is outside 12 inches."}
	ensure_state(state)
	state.imperial_knights.evanescent_ion[target_squad] = {"owner": owner, "expires_turn": int(state.get("turn", 1)) + 2}
	return {"error": ""}

static func activate_judicants_helm(state: Dictionary, bearer_model: int, target_squad: int) -> Dictionary:
	if not state.get("units", {}).has(bearer_model) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid Judicant's Helm bearer or target."}
	var bearer: Dictionary = state.units[bearer_model]
	if str(bearer.get("enhancement", bearer.get("enhancement_id", ""))) != "bearer-of-the-judicants-helm":
		return {"error": "Source model does not carry Bearer of the Judicant's Helm."}
	var owner := int(bearer.get("owner", -1))
	if int(state.squads[target_squad].get("owner", -2)) != owner or int(bearer.get("squad", -1)) == target_squad or not is_imperial_knights_squad(state, target_squad):
		return {"error": "Must target another friendly Imperial Knights unit."}
	if Geometry.distance_to_target(state, bearer, target_squad) > 12.0 + Terrain.EPSILON:
		return {"error": "Target is outside 12 inches."}
	ensure_state(state)
	state.imperial_knights.judicants_helm[target_squad] = {"turn": int(state.get("turn", 1)), "phase": str(state.get("phase", "shooting"))}
	return {"error": ""}

static func activate_lancers_sigil(state: Dictionary, bearer_model: int, target_squad: int) -> Dictionary:
	if not state.get("units", {}).has(bearer_model) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid Lancer's Sigil bearer or target."}
	var bearer: Dictionary = state.units[bearer_model]
	if str(bearer.get("enhancement", bearer.get("enhancement_id", ""))) != "bearer-of-the-lancers-sigil":
		return {"error": "Source model does not carry Bearer of the Lancer's Sigil."}
	var owner := int(bearer.get("owner", -1))
	if int(state.squads[target_squad].get("owner", -2)) != owner or int(bearer.get("squad", -1)) == target_squad or not is_imperial_knights_squad(state, target_squad):
		return {"error": "Must target another friendly Imperial Knights unit."}
	if Geometry.distance_to_target(state, bearer, target_squad) > 12.0 + Terrain.EPSILON:
		return {"error": "Target is outside 12 inches."}
	ensure_state(state)
	state.imperial_knights.lancers_sigil[target_squad] = {"turn": int(state.get("turn", 1)), "phase": str(state.get("phase", "charge"))}
	return {"error": ""}

static func set_preceptor_quarry(state: Dictionary, source_model: int, target_squad: int) -> Dictionary:
	if not state.get("units", {}).has(source_model) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid Preceptor or quarry target."}
	if _slug(state.units[source_model]) != "knight-preceptor":
		return {"error": "Exemplar of the Code requires a Knight Preceptor."}
	if int(state.units[source_model].get("owner", -1)) == int(state.squads[target_squad].get("owner", -2)):
		return {"error": "Quarry must be an enemy unit."}
	ensure_state(state)
	state.imperial_knights.preceptor_quarries[source_model] = target_squad
	return {"error": ""}

static func legendary_freeblade_discount(state: Dictionary, player: int, squad: int) -> int:
	if not state.get("squads", {}).has(squad):
		return 0
	var used_turn := int(state.get("imperial_knights", {}).get("legendary_freeblade_turns", {}).get(player, -99))
	if used_turn == int(state.get("turn", 1)):
		return 0
	for m_id: int in Geometry.alive(state, squad):
		if _slug(state.units[m_id]) == "canis-rex":
			return 1
	return 0

static func consume_legendary_freeblade(state: Dictionary, player: int, squad: int) -> void:
	if legendary_freeblade_discount(state, player, squad) <= 0:
		return
	ensure_state(state)
	state.imperial_knights.legendary_freeblade_turns[player] = int(state.get("turn", 1))

static func activate_chainbreaker(state: Dictionary, canis_model: int, target_squad: int) -> Dictionary:
	if not state.get("units", {}).has(canis_model) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid Canis Rex model or target squad."}
	var canis: Dictionary = state.units[canis_model]
	if _slug(canis) != "canis-rex" or int(canis.get("wounds", 0)) <= 0 or not bool(canis.get("on_battlefield", true)):
		return {"error": "Chainbreaker requires a living Canis Rex on the battlefield."}
	ensure_state(state)
	if bool(state.imperial_knights.chainbreaker_used.get(canis_model, false)):
		return {"error": "Chainbreaker can only be used once per battle."}
	var owner := int(canis.get("owner", -1))
	if int(state.squads[target_squad].get("owner", -2)) != owner:
		return {"error": "Chainbreaker must target a friendly IMPERIUM unit."}
	var is_imperium := false
	for m_id: int in Geometry.alive(state, target_squad):
		if _has_keyword(state.units[m_id], "IMPERIUM"):
			is_imperium = true
			break
	if not is_imperium or not bool(state.squads[target_squad].get("battle_shocked", false)):
		return {"error": "Target must be a Battle-shocked friendly IMPERIUM unit."}
	if Geometry.distance_to_target(state, canis, target_squad) > 12.0 + Terrain.EPSILON:
		return {"error": "Target unit is outside 12 inches of Canis Rex."}
	state.squads[target_squad].battle_shocked = false
	state.imperial_knights.chainbreaker_used[canis_model] = true
	return {"error": "", "target_squad": target_squad, "battle_shocked": false}

static func handle_canis_rex_destroyed(state: Dictionary, destroyed_models: Array[int]) -> Array[int]:
	var spawned: Array[int] = []
	for model_id: int in destroyed_models:
		if not state.get("units", {}).has(model_id):
			continue
		var unit: Dictionary = state.units[model_id]
		if _slug(unit) == "canis-rex" and int(unit.get("wounds", 0)) <= 0:
			var res := spawn_sir_hekhtur_on_destroy(state, model_id)
			if res.get("spawned", false) and res.has("model_id"):
				spawned.append(int(res.model_id))
	return spawned

static func spawn_sir_hekhtur_on_destroy(state: Dictionary, canis_model: int, spawn_position: Variant = null) -> Dictionary:
	if not state.get("units", {}).has(canis_model):
		return {"error": "Missing Canis Rex model.", "spawned": false}
	var canis: Dictionary = state.units[canis_model]
	if _slug(canis) != "canis-rex" or int(canis.get("wounds", 0)) > 0:
		return {"error": "Sir Hekhtur only deploys when Canis Rex is destroyed.", "spawned": false}
	ensure_state(state)
	if state.imperial_knights.hekhtur_spawned.has(canis_model):
		return {"error": "", "spawned": false, "model_id": int(state.imperial_knights.hekhtur_spawned[canis_model])}
	var hekhtur_profile := Profiles.profile("sir-hekhtur")
	if hekhtur_profile.is_empty():
		return {"error": "Missing Sir Hekhtur companion profile.", "spawned": false}
	var next_id := 1
	for k: Variant in state.units.keys():
		next_id = maxi(next_id, int(k) + 1)
	var squad := int(canis.get("squad", -1))
	var pos: Vector2 = Vector2(spawn_position) if spawn_position is Vector2 else Vector2(canis.get("position", Vector2.ZERO))
	var stats: Dictionary = hekhtur_profile.get("stats", {})
	var unit := {
		"owner": int(canis.get("owner", 1)),
		"squad": squad,
		"position": pos,
		"elevation": float(canis.get("elevation", 0.0)),
		"keywords": hekhtur_profile.get("keywords", []).duplicate(),
		"sight_height": 1.3,
		"moved": false,
		"movement": int(stats.get("movement_inches", 6)),
		"radius": float(hekhtur_profile.get("base_radius_inches", 25.0 / 50.8)),
		"wounds": int(stats.get("wounds", 3)),
		"max_wounds": int(stats.get("wounds", 3)),
		"objective_control": int(stats.get("objective_control", 1)),
		"leadership_target": int(stats.get("leadership_target", 5)),
		"defense": {
			"toughness": int(stats.get("toughness", 3)),
			"save_target": int(stats.get("save_target", 4)),
			"invulnerable_target": int(stats.get("invulnerable_target", 0)),
		},
		"definition_id": SIR_HEKHTUR_DEFINITION_ID,
		"on_battlefield": true,
		"ranged_weapons": hekhtur_profile.get("ranged", []).duplicate(true),
		"melee_weapons": hekhtur_profile.get("melee", []).duplicate(true),
		"companion_of_model": canis_model,
	}
	canis.on_battlefield = false
	state.units[next_id] = unit
	if state.get("squads", {}).has(squad):
		state.squads[squad].canis_rex_hekhtur_spawned = true
	state.imperial_knights.hekhtur_spawned[canis_model] = next_id
	return {"error": "", "spawned": true, "model_id": next_id, "squad": squad}

static func cannot_be_warlord(unit: Dictionary) -> bool:
	return _slug(unit) == "sir-hekhtur"

static func stratagem_target_error(state: Dictionary, squad: int, is_core_stratagem: bool) -> String:
	if is_core_stratagem or not state.get("squads", {}).has(squad):
		return ""
	for m_id: int in Geometry.alive(state, squad):
		if _slug(state.units[m_id]) == "sir-hekhtur":
			return "Sir Hekhtur cannot be selected as the target of stratagems other than Core Stratagems."
	return ""

static func unit_has_stealth(state: Dictionary, squad: int) -> bool:
	var rec: Variant = state.get("imperial_knights", {}).get("evanescent_ion", {}).get(squad, {})
	return rec is Dictionary and int(state.get("turn", 1)) < int(rec.get("expires_turn", -1))

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	if melee:
		return 0
	var squad := int(unit.get("squad", -1))
	var rotate: Variant = state.get("imperial_knights", {}).get("rotate_ion_shields", {}).get(squad, {})
	if rotate is Dictionary and int(rotate.get("turn", -1)) == int(state.get("turn", -2)) and str(rotate.get("phase", "")) == str(state.get("phase", "")):
		return 4
	if is_imperial_knights_model(unit) and _selfless_protector_cover(state, squad):
		return 4
	return 0

static func ion_aegis_or_selfless_cover(state: Dictionary, defender_squad: int) -> bool:
	if not state.get("squads", {}).has(defender_squad):
		return false
	if _ion_aegis_applies(state, defender_squad):
		return true
	return _selfless_protector_cover(state, defender_squad)

static func _ion_aegis_applies(state: Dictionary, defender_squad: int) -> bool:
	var owner := int(state.squads[defender_squad].get("owner", -1))
	var is_armiger := false
	for m_id: int in Geometry.alive(state, defender_squad):
		if _has_keyword(state.units[m_id], "ARMIGER"):
			is_armiger = true
			break
	if not is_armiger:
		return false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) != owner or int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
			continue
		if _slug(unit) in ["knight-castellan", "knight-valiant"] and Geometry.distance_to_target(state, unit, defender_squad) <= 6.0 + Terrain.EPSILON:
			return true
	return false

static func _selfless_protector_cover(state: Dictionary, defender_squad: int) -> bool:
	if not is_imperial_knights_squad(state, defender_squad):
		return false
	var owner := int(state.get("squads", {}).get(defender_squad, {}).get("owner", -1))
	var obstructed_flag := bool(state.get("squads", {}).get(defender_squad, {}).get("selfless_protector_obstructed", false))
	if not obstructed_flag:
		return false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) == owner and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)) and _slug(unit) == "knight-defender":
			if int(unit.get("squad", -1)) != defender_squad:
				return true
	return false

static func ignores_cover(state: Dictionary, squad: int, melee: bool) -> bool:
	if melee:
		return false
	if bondsman_has(state, squad, "wardens-duty"):
		return true
	var helm: Variant = state.get("imperial_knights", {}).get("judicants_helm", {}).get(squad, {})
	return helm is Dictionary and int(helm.get("turn", -1)) == int(state.get("turn", -2)) and str(helm.get("phase", "")) == str(state.get("phase", ""))

static func hit_bonus(state: Dictionary, squad: int, target_squad: int, melee: bool) -> int:
	if not state.get("squads", {}).has(squad) or not state.get("squads", {}).has(target_squad):
		return 0
	var bonus := 0
	var sup: Variant = state.get("imperial_knights", {}).get("suppressed_targets", {}).get(squad, {})
	if sup is Dictionary and int(state.get("turn", 1)) < int(sup.get("expires_turn", -1)):
		bonus -= 1
	if not melee and bondsman_has(state, squad, "crusaders-duty"):
		bonus += 1
	if not melee:
		for m_id: int in Geometry.alive(state, squad):
			var u: Dictionary = state.units[m_id]
			if _slug(u) == "knight-errant" and _is_closest_enemy(state, int(u.get("owner", -1)), u.get("position", Vector2.ZERO), float(u.get("radius", 0.0)), target_squad):
				bonus += 1
				break
	return clampi(bonus, -1, 1)

static func hit_reroll(state: Dictionary, squad: int, melee: bool) -> String:
	if melee and bondsman_has(state, squad, "gallants-duty"):
		return "all"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, target_squad: int) -> String:
	if not state.get("squads", {}).has(squad) or not state.get("squads", {}).has(target_squad):
		return "none"
	var quarries: Variant = state.get("imperial_knights", {}).get("preceptor_quarries", {})
	if quarries is Dictionary:
		for m_id: int in Geometry.alive(state, squad):
			if _slug(state.units[m_id]) == "knight-preceptor" and int(quarries.get(m_id, -1)) == target_squad:
				return "all"
		var b_rec := active_bondsman(state, squad)
		if str(b_rec.get("ability", "")) == "mentor":
			var src := int(b_rec.get("source_model", -1))
			if int(quarries.get(src, -1)) == target_squad:
				return "all"
	return "none"

static func titan_hunter_applies(state: Dictionary, model_id: int, target_squad: int, melee: bool) -> bool:
	if melee or not state.get("units", {}).has(model_id):
		return false
	if _slug(state.units[model_id]) != "knight-castellan":
		return false
	return _target_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"])

static func conversion_critical_applies(state: Dictionary, model_id: int, weapon_id: String, distance: float, melee: bool) -> bool:
	if melee or weapon_id != "conversion-beam-obliterator" or not state.get("units", {}).has(model_id):
		return false
	return _slug(state.units[model_id]) == "knight-defender" and distance > 18.0 + Terrain.EPSILON

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, weapon_id: String, profile_id: String, profile: Dictionary) -> void:
	if not state.get("units", {}).has(model_id) or not state.get("squads", {}).has(squad):
		return
	var unit: Dictionary = state.units[model_id]
	var slug := _slug(unit)
	if not melee:
		if bold_gallantry_assault(state, squad) or bondsman_has(state, squad, "errants-duty"):
			profile.keywords["assault"] = true
		if bondsman_has(state, squad, "paladins-duty"):
			profile.keywords["lethal-hits"] = true
		if bondsman_has(state, squad, "wardens-duty"):
			profile.keywords["sustained-hits"] = maxi(1, int(profile.keywords.get("sustained-hits", 0)))
			profile.keywords["ignores-cover"] = true
		if slug == "knight-paladin" and _is_closest_enemy(state, int(unit.get("owner", -1)), unit.get("position", Vector2.ZERO), float(unit.get("radius", 0.0)), target_squad):
			profile.ap = int(profile.get("ap", 0)) - 1
		if slug == "knight-warden" and not _target_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]):
			profile.keywords["devastating-wounds"] = true
		if slug == "knight-crusader" and str(state.squads[squad].get("move_type", "")) == "stationary":
			profile.keywords["sustained-hits"] = maxi(1, int(profile.keywords.get("sustained-hits", 0)))
		var vow: Variant = state.get("imperial_knights", {}).get("vow_of_retribution", {}).get(squad, {})
		if vow is Dictionary and int(vow.get("turn", -1)) == int(state.get("turn", -2)) and str(vow.get("phase", "")) == str(state.get("phase", "")):
			profile.keywords["lethal-hits"] = true
	else:
		if bondsman_has(state, squad, "paladins-duty"):
			profile.keywords["lethal-hits"] = true
			profile.keywords["lance"] = true
		if bondsman_has(state, squad, "wardens-duty"):
			profile.keywords["sustained-hits"] = maxi(1, int(profile.keywords.get("sustained-hits", 0)))
		if slug == "armiger-warglaive" and weapon_id == "reaper-chain-cleaver" and bool(state.squads[squad].get("charged", false)):
			var bonus_atk := 2 if profile_id == "sweep" else 1
			if profile.get("attacks") is int:
				profile.attacks = int(profile.attacks) + bonus_atk
		var rtt: Variant = state.get("imperial_knights", {}).get("run_them_through", {}).get(squad, {})
		if rtt is Dictionary and int(rtt.get("turn", -1)) == int(state.get("turn", -2)) and str(rtt.get("phase", "")) == str(state.get("phase", "")):
			profile.keywords["lance"] = true
		var stomp: Variant = state.get("imperial_knights", {}).get("thunderstomp", {}).get(model_id, {})
		if stomp is Dictionary and int(stomp.get("turn", -1)) == int(state.get("turn", -2)) and str(stomp.get("phase", "")) == str(state.get("phase", "")) and weapon_id in ["armoured-feet", "titanic-feet"]:
			profile.attacks = 8 if weapon_id == "armoured-feet" else 12
			profile.ap = int(profile.get("ap", 0)) - 1

static func melee_attack_bonus(state: Dictionary, model_id: int, weapon: Dictionary) -> int:
	if not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "armiger-warglaive":
		return 0
	var squad := int(unit.get("squad", -1))
	if not bool(state.get("squads", {}).get(squad, {}).get("charged", false)):
		return 0
	var w_name := str(weapon.get("name", ""))
	if "Reaper chain-cleaver" in w_name:
		return 2 if "sweep" in w_name.to_lower() else 1
	return 0

static func record_suppression_hit(state: Dictionary, attacker_model: int, weapon_id: String, target_squad: int) -> Dictionary:
	if weapon_id != "armiger-autocannon" or not state.get("units", {}).has(attacker_model) or not state.get("squads", {}).has(target_squad):
		return {"error": "Suppression Protocols requires an Armiger Helverin Armiger autocannon hit."}
	if _slug(state.units[attacker_model]) != "armiger-helverin":
		return {"error": "Suppression Protocols belongs to Armiger Helverin."}
	if _target_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]):
		return {"error": "Suppression Protocols cannot affect MONSTER or VEHICLE units."}
	ensure_state(state)
	state.imperial_knights.suppressed_targets[target_squad] = {
		"owner": int(state.units[attacker_model].get("owner", -1)),
		"expires_turn": int(state.get("turn", 1)) + 2,
	}
	return {"error": "", "suppressed_squad": target_squad}

static func resolve_thundershock(state: Dictionary, attacker_model: int, target_squad: int, roller: Callable) -> Dictionary:
	if not state.get("units", {}).has(attacker_model) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid Knight Valiant or target squad."}
	if _slug(state.units[attacker_model]) != "knight-valiant":
		return {"error": "Thundershock requires a Knight Valiant."}
	if not roller.is_valid():
		return {"error": "Thundershock requires host dice."}
	var target_owner := int(state.squads[target_squad].get("owner", -1))
	var affected: Array[int] = [target_squad]
	var target_models := Geometry.alive(state, target_squad)
	for sq_id: Variant in state.squads.keys():
		var other := int(sq_id)
		if other == target_squad or int(state.squads[other].get("owner", -1)) != target_owner:
			continue
		var close := false
		for tm: int in target_models:
			if Geometry.distance_to_target(state, state.units[tm], other) <= 6.0 + Terrain.EPSILON:
				close = true
				break
		if close:
			affected.append(other)
	var hits: Array[Dictionary] = []
	for sq: int in affected:
		var check_roll := int(roller.call())
		if check_roll < 4:
			continue
		var d6 := int(roller.call())
		var mw := ceili(float(d6) / 2.0)
		hits.append({"squad": sq, "trigger_roll": check_roll, "mortal_wounds": mw})
	return {"error": "", "results": hits}

static func activate_stratagem(state: Dictionary, stratagem_id: String, squad: int, model_id: int = -1) -> Dictionary:
	if not STRATAGEMS.has(stratagem_id):
		return {"error": "Unsupported Valourstrike Lance stratagem: " + stratagem_id}
	var err := stratagem_target_error(state, squad, false)
	if not err.is_empty():
		return {"error": err}
	ensure_state(state)
	var turn_num := int(state.get("turn", 1))
	var phase_name := str(state.get("phase", ""))
	if stratagem_id == "run-them-through":
		state.imperial_knights.run_them_through[squad] = {"turn": turn_num, "phase": phase_name}
	elif stratagem_id == "thunderstomp":
		if model_id < 0:
			return {"error": "Thunderstomp requires a target model."}
		state.imperial_knights.thunderstomp[model_id] = {"turn": turn_num, "phase": phase_name}
	elif stratagem_id == "full-tilt":
		state.imperial_knights.full_tilt[squad] = {"turn": turn_num}
	elif stratagem_id == "vow-of-retribution":
		state.imperial_knights.vow_of_retribution[squad] = {"turn": turn_num, "phase": phase_name}
	elif stratagem_id == "rotate-ion-shields":
		state.imperial_knights.rotate_ion_shields[squad] = {"turn": turn_num, "phase": phase_name}
	return {"error": "", "stratagem_id": stratagem_id}

static func _target_has_any_keyword(state: Dictionary, squad: int, wanted: Array) -> bool:
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0:
			continue
		for kw: Variant in wanted:
			if _has_keyword(unit, str(kw)):
				return true
	return false

static func _is_closest_enemy(state: Dictionary, attacker_owner: int, origin: Vector2, origin_rad: float, target_squad: int) -> bool:
	var target_dist := INF
	var min_enemy_dist := INF
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) == attacker_owner or int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
			continue
		var d: float = maxf(0.0, origin.distance_to(Vector2(unit.get("position", Vector2.ZERO))) - origin_rad - float(unit.get("radius", 0.0)))
		min_enemy_dist = minf(min_enemy_dist, d)
		if int(unit.get("squad", -1)) == target_squad:
			target_dist = minf(target_dist, d)
	return target_dist < INF and target_dist <= min_enemy_dist + Terrain.EPSILON
