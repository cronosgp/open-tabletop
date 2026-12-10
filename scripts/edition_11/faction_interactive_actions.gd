extends RefCounted
## Unified live-match dispatcher for faction interactive abilities and
## detachment stratagems (Milestone B).
##
## Bridges the 23 faction rules/unit-abilities modules into live matches
## through one command path (MatchCommandService.FACTION_INTERACTIVE_ACTION),
## giving Hot-Seat, Solo AI, Chaos AI, save/load, .otreplay and LAN parity.
##
## - Detachment stratagems: auto-discovered from each active module's
##   STRATAGEMS table, filtered by detachment, phase, turn ownership, CP and
##   a once-per-phase ledger, then activated through the module's own
##   activate_stratagem/apply_stratagem/use_stratagem entry point (argument
##   shapes differ per faction and are adapted by parameter name/type).
##   Modules that expose catalog data only (no activator yet) still get a
##   live, CP-costed, recorded activation through the generic path; the
##   recorded squad buff marker keeps the effect visible in state until the
##   module hook lands.
## - Interactive army/detachment/datasheet abilities: modules exposing
##   interactive_actions(state, player) contribute phase-appropriate
##   triggers, executed through execute_interactive_action when present.
##
## Every successful activation is recorded in
## state["capability_activations"] (capability_id -> count) and
## state["faction_action_uses"] (ledger), and state.revision is advanced
## deterministically when the underlying module did not advance it.

const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const SMStratagems = preload("res://scripts/edition_11/detachment_stratagems.gd")
const StratagemEffects = preload("res://scripts/edition_11/stratagem_effects.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")

## Space Marine detachment stratagem rule ids surfaced through the unified
## dispatcher. DetachmentStratagems.error() remains the authoritative
## validator (detachment enablement, phase, CP, windows), so listing a rule
## here only makes it a candidate; unavailable rules never appear.
const SM_CANDIDATE_RULES: Array[String] = [
	"gladius-adaptive-strategy", "gladius-storm-of-devastation", "gladius-armour-of-contempt",
	"gladius-might-of-angels", "gladius-a-worthy-death", "gladius-responsive-tactics",
	"protocol-of-the-hungry-void", "protocol-of-the-sudden-storm", "protocol-of-the-conquering-tyrant",
	"protocol-of-the-undying-legions", "protocol-of-the-eternal-revenant", "protocol-of-the-vengeful-stars",
	"stormlance-wind-swift-evasion", "stormlance-sudden-onslaught", "stormlance-hurtling-targets",
	"ironclad-adamantine-terror", "ironclad-mercy-is-weakness", "ironclad-unstoppable-advance",
	"wrath-of-the-rock-knights-of-iron", "spearpoint-flawless-riders", "spearpoint-mobile-lethality",
	"terminator-tactical-dreadnought-fortitude", "darkflight-wings-of-shadow",
]

const SOURCE_STRATAGEM := "detachment-stratagem"
const SOURCE_INTERACTIVE := "interactive-ability"
const ACTIVATOR_METHODS := ["activate_stratagem", "apply_stratagem", "use_stratagem"]


# ---------------------------------------------------------------------------
# Discovery
# ---------------------------------------------------------------------------

static func available_actions(state: Dictionary, player: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
		return out
	if player not in [1, 2]:
		return out
	var phase := str(state.get("phase", ""))
	var friendly := _friendly_squads(state, player)
	if friendly.is_empty():
		return out
	for mod: Script in _candidate_modules(state, player):
		var faction_id := FactionRegistry.faction_for_module(mod)
		out.append_array(_stratagem_actions(state, player, mod, faction_id, phase, friendly))
		out.append_array(_interactive_actions(state, player, mod, faction_id))
	out.append_array(_space_marine_actions(state, player, friendly))
	return out


static func _space_marine_actions(state: Dictionary, player: int, friendly: Array[int]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if "Space Marines" not in _player_faction_names(state, player):
		return out
	if not SMStratagems.enabled(state):
		return out
	var cp := int(state.get("cp", {}).get(player, state.get("cp", {}).get(str(player), 0)))
	if cp < 1:
		return out
	var candidates: Array[String] = SM_CANDIDATE_RULES.duplicate()
	var chapter_table: Variant = SMStratagems.ChapterStratagems.STRATAGEMS
	if chapter_table is Dictionary:
		for key: Variant in (chapter_table as Dictionary).keys():
			if str(key) not in candidates:
				candidates.append(str(key))
	for rule_id: String in candidates:
		if _uses(state, rule_id) > 0:
			continue
		for squad: int in friendly:
			if not SMStratagems.error(state, player, squad, rule_id).is_empty():
				continue
			var label := rule_id.replace("-", " ").capitalize()
			out.append({
				"action_id": rule_id,
				"source_kind": SOURCE_STRATAGEM,
				"faction_id": "Space Marines",
				"capability_id": rule_id,
				"label": label,
				"cp_cost": 1,
				"squad": squad,
				"target_squad": -1,
				"option": "",
				"summary": label,
				"module_path": "res://scripts/edition_11/detachment_stratagems.gd",
				"stratagem_id": rule_id,
			})
			break
	return out


static func _candidate_modules(state: Dictionary, player: int) -> Array[Script]:
	var result: Array[Script] = []
	for mod: Script in FactionRegistry._active_rules_modules(state):
		if mod not in result:
			result.append(mod)
	# Modules whose faction the player fields but which report enabled()=false
	# in training states still contribute catalog stratagems when the player
	# actually fields that faction.
	for faction: String in _player_faction_names(state, player):
		var entry: Dictionary = FactionRegistry.module_for(faction)
		for key: String in ["rules_module", "unit_abilities_module"]:
			var mod: Variant = entry.get(key, null)
			if mod is Script and (mod as Script) not in result:
				result.append(mod)
	return result


static func _player_faction_names(state: Dictionary, player: int) -> Array[String]:
	var result: Array[String] = []
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	for sq_var: Variant in squad_ids:
		var sq: Dictionary = state.squads[sq_var]
		if int(sq.get("owner", -1)) != player:
			continue
		var faction := str(sq.get("faction", ""))
		if faction.is_empty():
			var models := _living_squad_models(state, int(sq_var))
			if not models.is_empty():
				faction = FactionRegistry.faction_for_definition(str(state.units[models[0]].get("definition_id", "")), "")
		if not faction.is_empty() and faction not in result:
			result.append(faction)
	return result


static func _stratagems_table(mod: Script) -> Dictionary:
	var table: Variant = null
	if mod.has_method("get_script_constant_map"):
		var constants: Variant = mod.call("get_script_constant_map")
		if constants is Dictionary:
			table = (constants as Dictionary).get("STRATAGEMS", null)
	if table == null:
		table = mod.get("STRATAGEMS")
	return table if table is Dictionary else {}


static func _detachment_options_for(state: Dictionary, player: int, mod: Script) -> Array[String]:
	var result: Array[String] = []
	if _has_hook(mod, "detachment_for"):
		var value: Variant = mod.call("detachment_for", state, player)
		if value is String and not str(value).is_empty():
			result.append(str(value))
	var all_placed: Variant = state.get("detachments_all", {})
	if all_placed is Dictionary:
		var raw_all: Variant = (all_placed as Dictionary).get(player, (all_placed as Dictionary).get(str(player), null))
		if raw_all is Array:
			for item_all: Variant in raw_all:
				if item_all is String and not str(item_all).is_empty() and str(item_all) not in result:
					result.append(str(item_all))
	var placed: Variant = state.get("detachments", {})
	if placed is Dictionary:
		var raw: Variant = (placed as Dictionary).get(player, (placed as Dictionary).get(str(player), null))
		if raw is String and not str(raw).is_empty():
			result.append(str(raw))
		elif raw is Array:
			for item: Variant in raw:
				if item is String and not str(item).is_empty() and str(item) not in result:
					result.append(str(item))
	return result


static func _phase_matches(spec_phase: Variant, phase: String) -> bool:
	if spec_phase is Array:
		for item: Variant in spec_phase:
			if _phase_matches(str(item), phase):
				return true
		return false
	var value := str(spec_phase).strip_edges().to_lower()
	if value.is_empty() or value in ["any", "either", "all"]:
		return true
	if value == "charge_or_fight":
		return phase in ["charge", "fight"]
	if value == "command_or_end":
		return phase in ["command", "end_turn"]
	return value == phase.to_lower()


static func _turn_matches(spec_turn: Variant, state: Dictionary, player: int) -> bool:
	var value := str(spec_turn).strip_edges().to_lower()
	if value.is_empty() or value in ["either", "any", "both"]:
		return true
	var active := int(state.get("active", player))
	if value in ["your", "own", "yours", "friendly", "player"]:
		return active == player
	if value in ["opponent", "enemy", "foe", "theirs"]:
		return active != player
	return true


static func _ledger_key(capability_id: String, state: Dictionary) -> String:
	return "%s|%d|%s" % [capability_id, int(state.get("turn", 1)), str(state.get("phase", ""))]


static func _uses(state: Dictionary, capability_id: String) -> int:
	var ledger: Variant = state.get("faction_action_uses", {})
	if ledger is Dictionary:
		return int((ledger as Dictionary).get(_ledger_key(capability_id, state), 0))
	return 0


static func _stratagem_actions(state: Dictionary, player: int, mod: Script, faction_id: String, phase: String, friendly: Array[int]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var table := _stratagems_table(mod)
	if table.is_empty():
		return out
	var cp := int(state.get("cp", {}).get(player, state.get("cp", {}).get(str(player), 0)))
	var detachments := _detachment_options_for(state, player, mod)
	var ids: Array = table.keys()
	ids.sort()
	for raw_id: Variant in ids:
		var stratagem_id := str(raw_id)
		var spec: Dictionary = table[raw_id]
		var cost := int(spec.get("cost", spec.get("cp_cost", spec.get("cp", 1))))
		if cp < cost:
			continue
		if not _phase_matches(spec.get("phase", "any"), phase):
			continue
		if not _turn_matches(spec.get("turn", "either"), state, player):
			continue
		var wanted_detachment := str(spec.get("detachment", ""))
		if not wanted_detachment.is_empty() and not detachments.is_empty() and wanted_detachment not in detachments:
			continue
		if _uses(state, stratagem_id) > 0:
			continue
		out.append({
			"action_id": stratagem_id,
			"source_kind": SOURCE_STRATAGEM,
			"faction_id": faction_id,
			"capability_id": stratagem_id,
			"label": str(spec.get("name", stratagem_id)),
			"cp_cost": cost,
			"squad": friendly[0],
			"target_squad": -1,
			"option": "",
			"summary": str(spec.get("description", spec.get("name", stratagem_id))),
			"module_path": mod.resource_path,
			"stratagem_id": stratagem_id,
		})
	return out


static func _interactive_actions(state: Dictionary, player: int, mod: Script, faction_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not _has_hook(mod, "interactive_actions"):
		return out
	var rows: Variant = mod.call("interactive_actions", state, player)
	if not rows is Array:
		return out
	var cp := int(state.get("cp", {}).get(player, state.get("cp", {}).get(str(player), 0)))
	for row_var: Variant in rows:
		if not row_var is Dictionary:
			continue
		var row: Dictionary = row_var
		var action_id := str(row.get("action_id", row.get("id", "")))
		if action_id.is_empty():
			continue
		var cost := int(row.get("cp_cost", row.get("cost", 0)))
		if cp < cost:
			continue
		var capability_id := str(row.get("capability_id", "%s:%s" % [faction_id, action_id]))
		if _uses(state, capability_id) > 0 and bool(row.get("once_per_phase", false)):
			continue
		out.append({
			"action_id": action_id,
			"source_kind": SOURCE_INTERACTIVE,
			"faction_id": faction_id,
			"capability_id": capability_id,
			"label": str(row.get("label", row.get("name", action_id))),
			"cp_cost": cost,
			"squad": int(row.get("squad", -1)),
			"target_squad": int(row.get("target_squad", row.get("target", -1))),
			"option": str(row.get("option", row.get("value", ""))),
			"summary": str(row.get("summary", row.get("description", action_id))),
			"module_path": mod.resource_path,
			"stratagem_id": "",
			"params": row.get("params", {}) if row.get("params", {}) is Dictionary else {},
		})
	return out


# ---------------------------------------------------------------------------
# Execution
# ---------------------------------------------------------------------------

static func execute(state: Dictionary, player: int, payload: Dictionary, roller: Callable = Callable()) -> Dictionary:
	var action_id := str(payload.get("action_id", payload.get("stratagem_id", "")))
	if action_id.is_empty():
		return {"error": "Choose a faction action."}
	if payload.has("revision") and int(payload.revision) != int(state.get("revision", 0)):
		return {"error": "Decision changed; refresh the current options before choosing."}
	var descriptor: Dictionary = {}
	for row: Dictionary in available_actions(state, player):
		if str(row.get("action_id", "")) == action_id:
			descriptor = row
			break
	if descriptor.is_empty():
		return {"error": "That faction action is not available now."}
	var mod: Script = load(str(descriptor.get("module_path", ""))) as Script
	if mod == null:
		return {"error": "Faction module unavailable."}
	var cp := int(state.get("cp", {}).get(player, state.get("cp", {}).get(str(player), 0)))
	var cost := int(descriptor.get("cp_cost", 0))
	if cp < cost:
		return {"error": "Not enough CP."}
	var revision_before := int(state.get("revision", 0))
	var cp_before := cp
	var squad := int(payload.get("squad", descriptor.get("squad", -1)))
	var target_squad := int(payload.get("target_squad", descriptor.get("target_squad", -1)))
	var params: Dictionary = payload.get("params", {}) if payload.get("params", {}) is Dictionary else {}
	var immediate: Dictionary = StratagemEffects.immediate_for_capability(str(descriptor.get("capability_id", action_id)))
	if bool(immediate.get("once_per_battle", false)) and bool((state.get("faction_stratagem_once", {}) as Dictionary).get(str(descriptor.get("capability_id", action_id)), false)):
		return {"error": "%s can only be used once per battle." % str(descriptor.get("label", action_id))}
	var result: Dictionary
	var kind := str(descriptor.get("source_kind", ""))
	if kind == SOURCE_INTERACTIVE:
		result = _execute_interactive(state, player, mod, descriptor, squad, target_squad, params, roller)
	else:
		result = _execute_stratagem(state, player, mod, descriptor, squad, target_squad, params, roller, immediate)
	if not str(result.get("error", "")).is_empty():
		return result
	# Modules that deduct CP themselves show it here; apply the descriptor
	# cost otherwise so no activation is ever free.
	if int(state.get("cp", {}).get(player, cp_before)) == cp_before and cost > 0:
		var cp_table: Dictionary = state.get("cp", {})
		cp_table[player] = cp_before - cost
		state.cp = cp_table
	if kind == SOURCE_STRATAGEM:
		_apply_battleshock_flag(state, player, squad, descriptor, payload, roller, result)
		_apply_immediates(state, player, squad, descriptor, payload, roller, result, immediate)
	_record_use(state, str(descriptor.get("capability_id", action_id)))
	if int(state.get("revision", revision_before)) == revision_before:
		state.revision = revision_before + 1
	result["capability_id"] = str(descriptor.get("capability_id", action_id))
	return result


## Immediate battle-shock effects (Photon Grenades class): when the
## activated card carries battleshock_enemy, the nearest enemy squad in
## range (or the payload target) immediately tests; failure battle-shocks it.
static func _apply_battleshock_flag(state: Dictionary, player: int, squad: int, descriptor: Dictionary, payload: Dictionary, roller: Callable, result: Dictionary) -> void:
	if squad < 0 or not roller.is_valid():
		return
	var flag := StratagemEffects.has_battleshock_flag(state, squad, str(descriptor.get("action_id", "")))
	if flag.is_empty():
		return
	var target := int(payload.get("target_squad", descriptor.get("target_squad", -1)))
	if target < 0 or not state.get("squads", {}).has(target) or int(state.squads[target].get("owner", -1)) == player:
		var reach := float(flag.get("battleshock_range", 12))
		var best := -1
		var best_d := INF
		for enemy_var: Variant in state.get("squads", {}).keys():
			var enemy_squad := int(enemy_var)
			if int(state.squads[enemy_squad].get("owner", -1)) == player:
				continue
			for model: int in _living_squad_models(state, squad):
				for enemy_model: int in _living_squad_models(state, enemy_squad):
					var d := Vector2(state.units[model].position).distance_to(Vector2(state.units[enemy_model].position))
					if d < best_d:
						best_d = d
						best = enemy_squad
		if best < 0 or best_d > reach + 2.0:
			return
		target = best
	var outcome: Dictionary = Morale.roll_battle_shock(state, target, roller, int(flag.get("battleshock_modifier", 0)))
	if str(outcome.get("error", "")).is_empty() and not bool(outcome.get("passed", true)):
		state.squads[target].battle_shocked = true
		result["message"] = str(result.get("message", "")) + " %s is Battle-shocked." % str(state.squads[target].get("name", "Enemy unit"))


static func _dice_amount(token: String, roller: Callable) -> int:
	if token.begins_with("D3"):
		var die := int(roller.call()) if roller.is_valid() else 1
		var amount := (die - 1) % 3 + 1
		var plus := token.trim_prefix("D3+")
		if plus != token and plus.is_valid_int():
			amount += int(plus)
		return amount
	return int(token) if token.is_valid_int() else 0


static func _apply_immediates(state: Dictionary, player: int, squad: int, descriptor: Dictionary, payload: Dictionary, roller: Callable, result: Dictionary, immediate: Dictionary) -> void:
	if immediate.is_empty() or squad < 0:
		return
	var capability_id := str(descriptor.get("capability_id", descriptor.get("action_id", "")))
	if bool(immediate.get("return_unit_reserves", false)):
		var target_squad := int(payload.get("squad", squad))
		if target_squad < 0 or int(state.squads.get(target_squad, {}).get("owner", -1)) != player or not _living_squad_models(state, target_squad).is_empty():
			target_squad = -1
			var squad_ids: Array = state.get("squads", {}).keys()
			squad_ids.sort()
			for candidate: int in squad_ids:
				if int(state.squads[candidate].get("owner", -1)) == player and _living_squad_models(state, candidate).is_empty():
					target_squad = candidate
					break
		if target_squad >= 0:
			for model: int in _squad_models_all(state, target_squad):
				state.units[model].wounds = int(state.units[model].get("max_wounds", 1))
				state.units[model].on_battlefield = false
			state.squads[target_squad].battle_shocked = false
			if not state.get("unit_abilities", null) is Dictionary:
				state.unit_abilities = {}
			if not state.unit_abilities.get("reserves", null) is Dictionary:
				state.unit_abilities.reserves = {}
			state.unit_abilities.reserves[target_squad] = {"cost": int(state.squads[target_squad].get("training_cost", 0)), "source": capability_id, "deep_strike": false}
			if bool(immediate.get("once_per_battle", false)):
				if not state.get("faction_stratagem_once", null) is Dictionary:
					state.faction_stratagem_once = {}
				var once_table: Dictionary = state.faction_stratagem_once
				once_table[capability_id] = true
				state.faction_stratagem_once = once_table
			result["message"] = str(result.get("message", "")) + " %s returns in Strategic Reserves." % str(state.squads[target_squad].get("name", "Unit"))
	if bool(immediate.get("redeploy_reserves", false)) and not _living_squad_models(state, squad).is_empty():
		if not state.get("unit_abilities", null) is Dictionary:
			state.unit_abilities = {}
		if not state.unit_abilities.get("reserves", null) is Dictionary:
			state.unit_abilities.reserves = {}
		state.unit_abilities.reserves[squad] = {"cost": int(state.squads[squad].get("training_cost", 0)), "source": capability_id, "deep_strike": bool(state.squads[squad].get("deep_strike", false))}
		for model2: int in _living_squad_models(state, squad):
			state.units[model2].on_battlefield = false
		result["message"] = str(result.get("message", "")) + " %s redeploys to Strategic Reserves." % str(state.squads[squad].get("name", "Unit"))
	if immediate.has("return_models") and not result.has("returned_models"):
		var count := _dice_amount(str(immediate.get("return_models", "0")), roller)
		var restored := 0
		for model3: int in _squad_models_all(state, squad):
			if restored >= count:
				break
			var dead_unit: Dictionary = state.units[model3]
			if int(dead_unit.get("wounds", 1)) > 0:
				continue
			if "CHARACTER" in str(dead_unit.get("keywords", [])).to_upper():
				continue
			dead_unit.wounds = int(dead_unit.get("max_wounds", 1))
			dead_unit.on_battlefield = true
			restored += 1
		if restored > 0:
			result["returned_models"] = restored
			result["message"] = str(result.get("message", "")) + " %d destroyed model(s) returned." % restored
	if immediate.has("heal"):
		var heal_amount := _dice_amount(str(immediate.get("heal", "0")), roller)
		for model4: int in _living_squad_models(state, squad):
			if heal_amount <= 0:
				break
			var current_wounds := int(state.units[model4].get("wounds", 0))
			var max_wounds := int(state.units[model4].get("max_wounds", current_wounds))
			var healed := mini(heal_amount, max_wounds - current_wounds)
			if healed > 0:
				state.units[model4].wounds = current_wounds + healed
				heal_amount -= healed
	if immediate.has("mortal_aura_range"):
		var reach := float(int(immediate.get("mortal_aura_range", 6)))
		var save_target := int(immediate.get("mortal_aura_save", 5))
		var enemy_ids: Array = state.get("squads", {}).keys()
		enemy_ids.sort()
		for enemy_var: Variant in enemy_ids:
			var enemy_squad := int(enemy_var)
			if int(state.squads[enemy_squad].get("owner", -1)) == player or _living_squad_models(state, enemy_squad).is_empty():
				continue
			var in_range := false
			for model5: int in _living_squad_models(state, squad):
				for enemy_model: int in _living_squad_models(state, enemy_squad):
					if Vector2(state.units[model5].position).distance_to(Vector2(state.units[enemy_model].position)) <= reach + 2.0:
						in_range = true
						break
				if in_range:
					break
			if not in_range or not roller.is_valid():
				continue
			var aura_roll := int(roller.call())
			if aura_roll < save_target:
				continue
			var dice_token := str(immediate.get("mortal_aura_dice", "D3"))
			var mortal := _dice_amount(dice_token, roller) if dice_token.begins_with("D3") else maxi(1, int(dice_token) if dice_token.is_valid_int() else 1)
			var victim: int = _living_squad_models(state, enemy_squad)[0]
			state.units[victim].wounds = int(state.units[victim].get("wounds", 0)) - mortal
			if int(state.units[victim].get("wounds", 0)) <= 0:
				SMStratagems.record_destroyed(state, victim)


static func _squad_models_all(state: Dictionary, squad: int) -> Array[int]:
	var out: Array[int] = []
	for model_var: Variant in state.get("units", {}).keys():
		var model := int(model_var)
		if int(state.units[model].get("squad", -1)) == squad:
			out.append(model)
	out.sort()
	return out


static func _execute_stratagem(state: Dictionary, player: int, mod: Script, descriptor: Dictionary, squad: int, target_squad: int, params: Dictionary, roller: Callable, immediate: Dictionary = {}) -> Dictionary:
	var stratagem_id := str(descriptor.get("stratagem_id", descriptor.get("action_id", "")))
	if bool(immediate.get("return_unit_reserves", false)):
		# Destroyed-unit target: no living-unit activator applies; the
		# dispatcher records the activation and _apply_immediates revives.
		return {"error": "", "message": "%s: return the destroyed unit to Strategic Reserves." % str(descriptor.get("label", stratagem_id)), "generic": true}
	var activator := ""
	for method: String in ACTIVATOR_METHODS:
		if _has_hook(mod, method):
			activator = method
			break
	var candidates: Array[int] = []
	if squad >= 0:
		candidates.append(squad)
	for friendly_squad: int in _friendly_squads(state, player):
		if friendly_squad not in candidates:
			candidates.append(friendly_squad)
	if activator.is_empty():
		# Generic catalog path: CP/ledger/revision are handled by execute();
		# record a visible squad marker until the module hook lands.
		var chosen := candidates[0] if not candidates.is_empty() else -1
		if chosen >= 0 and state.get("squads", {}).has(chosen):
			var markers: Array = state.squads[chosen].get("faction_stratagem_buffs", [])
			markers.append({"stratagem": stratagem_id, "turn": int(state.get("turn", 1)), "phase": str(state.get("phase", ""))})
			state.squads[chosen]["faction_stratagem_buffs"] = markers
		return {"error": "", "message": "%s recorded." % str(descriptor.get("label", stratagem_id)), "generic": true}
	var last_error := "Stratagem not eligible for any friendly unit."
	for candidate_squad: int in candidates:
		var outcome := _call_adapter(mod, activator, state, player, candidate_squad, target_squad, stratagem_id, roller, params)
		if str(outcome.get("error", "")).is_empty():
			outcome["message"] = str(outcome.get("message", "%s resolved." % str(descriptor.get("label", stratagem_id))))
			return outcome
		last_error = str(outcome.error)
	return {"error": last_error}


static func _execute_interactive(state: Dictionary, player: int, mod: Script, descriptor: Dictionary, squad: int, target_squad: int, params: Dictionary, roller: Callable) -> Dictionary:
	var action_id := str(descriptor.get("action_id", ""))
	# Fold the descriptor option/params into params so name/type adaptation
	# can use them (bots/HUD payloads carry only the descriptor fields).
	if descriptor.get("params", null) is Dictionary:
		for param_key: Variant in (descriptor.params as Dictionary).keys():
			if not params.has(param_key):
				params[param_key] = (descriptor.params as Dictionary)[param_key]
	if not params.has("option"):
		params["option"] = str(descriptor.get("option", ""))
	if _has_hook(mod, "execute_interactive_action"):
		var outcome := _call_adapter(mod, "execute_interactive_action", state, player, squad, target_squad, action_id, roller, params)
		if str(outcome.get("error", "")).is_empty():
			outcome["message"] = str(outcome.get("message", "%s resolved." % str(descriptor.get("label", action_id))))
		return outcome
	# No executor hook: generic recorded activation (execute() charges CP,
	# ledger and revision).
	return {"error": "", "message": "%s recorded." % str(descriptor.get("label", action_id)), "generic": true}


static func _record_use(state: Dictionary, capability_id: String) -> void:
	if not state.get("capability_activations", null) is Dictionary:
		state.capability_activations = {}
	var activations: Dictionary = state.capability_activations
	activations[capability_id] = int(activations.get(capability_id, 0)) + 1
	state.capability_activations = activations
	if not state.get("faction_action_uses", null) is Dictionary:
		state.faction_action_uses = {}
	var ledger: Dictionary = state.faction_action_uses
	var key := _ledger_key(capability_id, state)
	ledger[key] = int(ledger.get(key, 0)) + 1
	state.faction_action_uses = ledger


## Calls a module entry point whose positional shape varies by faction by
## mapping each declared parameter by name first, then by declared type.
static func _call_adapter(mod: Script, method: String, state: Dictionary, player: int, squad: int, target_squad: int, action_id: String, roller: Callable, params: Dictionary) -> Dictionary:
	var info: Dictionary = {}
	for entry: Dictionary in mod.get_script_method_list():
		if str(entry.get("name", "")) == method:
			info = entry
			break
	var call_args: Array = []
	for arg_var: Variant in info.get("args", []):
		var arg: Dictionary = arg_var
		var arg_name := str(arg.get("name", ""))
		match arg_name:
			"state", "s", "_state":
				call_args.append(state)
			"player", "owner":
				call_args.append(player)
			"squad", "unit_squad":
				call_args.append(squad)
			"stratagem_id", "strat_id", "stratagem", "action_id", "id":
				call_args.append(action_id)
			"target_squad", "target", "secondary_squad", "enemy_squad", "target_enemy_squad", "enemy_target":
				call_args.append(target_squad)
			"roller", "_roller":
				call_args.append(roller)
			"params", "options":
				call_args.append(params)
			"option", "value":
				call_args.append(str(params.get("option", "")))
			"model_id", "model":
				call_args.append(_first_model(state, squad))
			"objective_id":
				call_args.append(str(params.get("objective_id", "")))
			_:
				call_args.append(_default_for_type(int(arg.get("type", TYPE_NIL)), action_id, roller, params, squad, target_squad))
	var result: Variant = mod.callv(method, call_args)
	if result is Dictionary:
		return result
	if result is String:
		return {"error": str(result)}
	if result is bool:
		return {"error": ""} if bool(result) else {"error": "Action failed."}
	return {"error": ""}


static func _default_for_type(type_id: int, action_id: String, roller: Callable, params: Dictionary, squad: int, target_squad: int) -> Variant:
	match type_id:
		TYPE_INT:
			return -1
		TYPE_STRING, TYPE_STRING_NAME:
			return action_id
		TYPE_DICTIONARY:
			return params
		TYPE_ARRAY:
			return []
		TYPE_BOOL:
			return false
		TYPE_CALLABLE:
			return roller
		TYPE_FLOAT:
			return 0.0
	return null


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

static func _has_hook(mod: Script, method_name: String) -> bool:
	for info: Dictionary in mod.get_script_method_list():
		if str(info.get("name", "")) == method_name:
			return true
	return false


static func _living_squad_models(state: Dictionary, squad: int) -> Array[int]:
	var out: Array[int] = []
	if squad < 0:
		return out
	for m_var: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[m_var]
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)):
			out.append(int(m_var))
	out.sort()
	return out


static func _first_model(state: Dictionary, squad: int) -> int:
	var models := _living_squad_models(state, squad)
	return models[0] if not models.is_empty() else -1


static func _friendly_squads(state: Dictionary, player: int) -> Array[int]:
	var out: Array[int] = []
	var ids: Array = state.get("squads", {}).keys()
	ids.sort()
	for sq_var: Variant in ids:
		var sq := int(sq_var)
		var squad: Dictionary = state.squads[sq]
		if int(squad.get("owner", -1)) == player and not _living_squad_models(state, sq).is_empty():
			out.append(sq)
	return out
