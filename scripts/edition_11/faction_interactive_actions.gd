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
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")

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
const BESPOKE_CONSUMED_STRATAGEMS := {
	"res://scripts/edition_11/tyranids_rules.gd": ["rapid-regeneration", "adrenal-surge", "endless-swarm"],
	"res://scripts/edition_11/death_guard_rules.gd": ["disgustingly-resilient"],
	"res://scripts/edition_11/world_eaters_rules.gd": ["hack-and-slash"],
	"res://scripts/edition_11/chaos_daemons_rules.gd": ["draught-of-terror", "warp-surge", "blood-begets-skulls", "corrupt-realspace"],
	"res://scripts/edition_11/imperial_agents_rules.gd": ["displacer-field"],
}


static func _has_activator(mod: Script) -> bool:
	if mod == null:
		return false
	for method: String in ACTIVATOR_METHODS:
		if _has_hook(mod, method):
			return true
	return false


static func _is_stratagem_automated(mod: Script, stratagem_id: String) -> bool:
	if mod == null:
		return false
	var mod_path := mod.resource_path
	if StratagemEffects.has_entry(mod_path, stratagem_id):
		return true
	var bespoke: Variant = BESPOKE_CONSUMED_STRATAGEMS.get(mod_path, [])
	if bespoke is Array and stratagem_id in (bespoke as Array):
		return true
	if StratagemEffects.is_generic_bucket_module(mod_path):
		return false
	return _has_activator(mod)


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
				"automated_effect": true,
			})
			out[out.size() - 1] = _annotate_placement(out[out.size() - 1])
			break
	return out


## Annotates stratagem descriptors whose immediate honors an explicit human
## placement (payload.position / payload.direction). Bots ignore these
## fields and submit params-free, preserving deterministic auto-placement.
## Fields are always emitted uniformly so UI/AI consumers never guess.
static func _annotate_placement(descriptor: Dictionary) -> Dictionary:
	descriptor["placement_mode"] = ""
	descriptor["placement_hint"] = ""
	descriptor["placement_range"] = 0.0
	descriptor["placement_exclusion"] = 0.0
	if str(descriptor.get("source_kind", "")) != SOURCE_STRATAGEM:
		return descriptor
	var immediate := StratagemEffects.immediate_for_capability(str(descriptor.get("capability_id", "")))
	if immediate.is_empty():
		return descriptor
	if immediate.has("setup_anywhere") or immediate.has("setup_anchor_range"):
		descriptor["placement_mode"] = "point"
		descriptor["placement_range"] = float(immediate.get("setup_anchor_range", 0.0))
		descriptor["placement_exclusion"] = float(immediate.get("setup_exclusion", 6.0))
	elif immediate.has("disembark_range"):
		descriptor["placement_mode"] = "point"
		descriptor["placement_range"] = float(immediate.get("disembark_range", 0.0))
	elif immediate.has("move_allowance"):
		descriptor["placement_mode"] = "direction"
	if not str(descriptor["placement_mode"]).is_empty():
		descriptor["placement_hint"] = "Right-click destination or click Auto-place"
	return descriptor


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
		# Some faction registries expose only a rules_handler path (for example
		# Drukhari, whose rules module is intentionally not auto-hooked through
		# FactionRegistry to avoid double weapon bonuses). Load it explicitly
		# so its STRATAGEMS table and disclosures still reach this dispatcher.
		var handler_path := str(entry.get("rules_handler", ""))
		if not handler_path.is_empty():
			var loaded: Variant = load("res://" + handler_path if not handler_path.begins_with("res://") else handler_path)
			if loaded is Script and (loaded as Script) not in result:
				result.append(loaded)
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
			"automated_effect": _is_stratagem_automated(mod, stratagem_id),
		})
		out[out.size() - 1] = _annotate_placement(out[out.size() - 1])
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
			"automated_effect": _has_hook(mod, "execute_interactive_action"),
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
	if bool(immediate.get("once_per_round", false)) and int((state.get("faction_stratagem_once_round", {}) as Dictionary).get(str(descriptor.get("capability_id", action_id)), -1)) == int(state.get("round", 1)):
		return {"error": "%s can only be used once per battle round." % str(descriptor.get("label", action_id))}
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
	if immediate.has("setup_anywhere") or immediate.has("setup_anchor_range"):
		_apply_setup_placement(state, player, squad, descriptor, payload, result, immediate)
	var move_squad := squad
	if immediate.has("disembark_range"):
		move_squad = _apply_disembark_immediate(state, player, squad, descriptor, payload, result, immediate)
	if immediate.has("move_allowance"):
		_apply_move_immediate(state, player, move_squad if move_squad >= 0 else squad, descriptor, payload, roller, result, immediate)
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


## Setup-positioning immediates (Twisted Mirage / Summoned by Slaughter
## class): a unit in Reserves is set up on the battlefield at a legal
## placement. An explicit payload position (params.position / position,
## Vector2 or [x, y]) is tried first; otherwise a deterministic scan picks
## the legal formation centre maximising the minimum base-edge distance to
## enemy models. Legality: whole bases on the board, no base overlap,
## every model more than the exclusion from every enemy model, and (anchor
## cards) wholly within range of the destroyed anchor model. Charge
## restrictions use the shared cannot_charge_until_turn squad flag.
static func _apply_setup_placement(state: Dictionary, player: int, squad: int, descriptor: Dictionary, payload: Dictionary, result: Dictionary, immediate: Dictionary) -> void:
	var target_squad := _resolve_reserves_squad(state, player, squad, immediate)
	if target_squad < 0:
		result["message"] = str(result.get("message", "")) + " No unit in Reserves could be set up."
		return
	var models := _living_reserves_models(state, target_squad)
	if models.is_empty():
		result["message"] = str(result.get("message", "")) + " No arriving unit in Reserves could be set up."
		return
	var exclusion := float(immediate.get("setup_exclusion", 6))
	if immediate.has("setup_exclusion_monster") and _squad_has_keyword_any(state, target_squad, "MONSTER"):
		exclusion = float(immediate.get("setup_exclusion_monster", exclusion))
	var anchor_model := _setup_anchor_model(state, player, payload, immediate) if immediate.has("setup_anchor_range") else {}
	var anchor_range := float(immediate.get("setup_anchor_range", 0))
	var offsets := _formation_offsets(state, models)
	var enemy_models: Array[int] = []
	for enemy_var: Variant in state.get("units", {}).keys():
		var enemy_id := int(enemy_var)
		var enemy_unit: Dictionary = state.units[enemy_id]
		if int(enemy_unit.get("owner", -1)) != player and int(enemy_unit.get("wounds", 0)) > 0 and bool(enemy_unit.get("on_battlefield", true)):
			enemy_models.append(enemy_id)
	enemy_models.sort()
	var board_size := Vector2(state.get("board_size", Vector2(60, 44)))
	var half := board_size * 0.5
	var board_rect := Rect2(-half, board_size)
	var explicit := _payload_point(payload)
	var center := explicit
	var best_score := -1.0
	if not explicit.is_finite() or _setup_center_score(state, models, offsets, explicit, exclusion, anchor_model, anchor_range, enemy_models, board_rect, true) < 0.0 and _setup_center_score(state, models, offsets, explicit, exclusion, anchor_model, anchor_range, enemy_models, board_rect, false) < 0.0:
		var scan := _setup_scan_centers(half, anchor_model, anchor_range)
		for candidate: Vector2 in scan:
			for strict_mutual: bool in [true, false]:
				var score := _setup_center_score(state, models, offsets, candidate, exclusion, anchor_model, anchor_range, enemy_models, board_rect, strict_mutual)
				if score > best_score:
					best_score = score
					center = candidate
				if score >= 0.0:
					break
	else:
		best_score = _setup_center_score(state, models, offsets, explicit, exclusion, anchor_model, anchor_range, enemy_models, board_rect, true)
		if best_score < 0.0:
			best_score = _setup_center_score(state, models, offsets, explicit, exclusion, anchor_model, anchor_range, enemy_models, board_rect, false)
	if best_score < 0.0 or not center.is_finite():
		result["message"] = str(result.get("message", "")) + " No legal placement was found for %s." % str(state.squads[target_squad].get("name", "the arriving unit"))
		return
	for idx in range(models.size()):
		var model_id: int = models[idx]
		state.units[model_id].position = center + offsets[idx]
		state.units[model_id].on_battlefield = true
	if state.get("unit_abilities", null) is Dictionary and state.unit_abilities.get("reserves", null) is Dictionary:
		var reserves_table: Dictionary = state.unit_abilities.reserves
		reserves_table.erase(target_squad)
		state.unit_abilities.reserves = reserves_table
	var no_charge := bool(immediate.get("setup_no_charge", false))
	if immediate.has("setup_no_charge_within") and best_score <= float(immediate.get("setup_no_charge_within", 8)):
		no_charge = true
	if no_charge:
		state.squads[target_squad].cannot_charge_until_turn = int(state.get("turn", 1))
	if bool(immediate.get("once_per_round", false)):
		if not state.get("faction_stratagem_once_round", null) is Dictionary:
			state.faction_stratagem_once_round = {}
		var round_table: Dictionary = state.faction_stratagem_once_round
		round_table[str(descriptor.get("capability_id", descriptor.get("action_id", "")))] = int(state.get("round", 1))
		state.faction_stratagem_once_round = round_table
	result["message"] = str(result.get("message", "")) + " %s is set up on the battlefield." % str(state.squads[target_squad].get("name", "The arriving unit"))


## Move immediates (surge / Normal-move-after-fighting class): the formation
## is translated by the rolled allowance toward or away from the nearest
## enemy model (explicit payload direction wins). Only steps whose bases
## stay on the board without overlapping other models are applied (full,
## then two-thirds, then one-third). Away moves must end out of engagement.
## Path/terrain traversal is not modelled (bounded, like other
## auto-placements); per-card trigger conditions beyond the dispatcher's
## phase/turn gating are not re-validated.
static func _move_amount(token: String, roller: Callable) -> int:
	if token.begins_with("D6"):
		var die := int(roller.call()) if roller.is_valid() else 6
		var amount := clampi(die, 1, 6)
		var plus := token.trim_prefix("D6+")
		if plus != token and plus.is_valid_int():
			amount += int(plus)
		return amount
	return _dice_amount(token, roller)


static func _apply_move_immediate(state: Dictionary, player: int, squad: int, descriptor: Dictionary, payload: Dictionary, roller: Callable, result: Dictionary, immediate: Dictionary) -> void:
	if squad < 0 or not state.get("squads", {}).has(squad):
		return
	var models: Array[int] = []
	for model_id: int in _living_squad_models(state, squad):
		models.append(model_id)
	if models.is_empty():
		return
	var allowance := float(_move_amount(str(immediate.get("move_allowance", "6")), roller))
	if allowance <= 0.0:
		return
	var centroid := Vector2.ZERO
	for model_id2: int in models:
		centroid += Vector2(state.units[model_id2].get("position", Vector2.ZERO))
	centroid /= float(models.size())
	var direction := _payload_direction(payload)
	var enemy_models: Array[int] = []
	for enemy_var: Variant in state.get("units", {}).keys():
		var enemy_id := int(enemy_var)
		var enemy_unit: Dictionary = state.units[enemy_id]
		if int(enemy_unit.get("owner", -1)) != player and int(enemy_unit.get("wounds", 0)) > 0 and bool(enemy_unit.get("on_battlefield", true)):
			enemy_models.append(enemy_id)
	enemy_models.sort()
	var nearest_enemy_pos := Vector2.INF
	var nearest_d := INF
	for enemy_id2: int in enemy_models:
		var d := centroid.distance_to(Vector2(state.units[enemy_id2].get("position", Vector2.ZERO)))
		if d < nearest_d:
			nearest_d = d
			nearest_enemy_pos = Vector2(state.units[enemy_id2].get("position", Vector2.ZERO))
	if not direction.is_finite():
		if not nearest_enemy_pos.is_finite():
			result["message"] = str(result.get("message", "")) + " No enemy model could be moved toward or away from."
			return
		direction = (nearest_enemy_pos - centroid).normalized()
		if str(immediate.get("move_direction", "toward_enemy")) == "away_enemy":
			direction = -direction
	if direction.length_squared() < 0.001:
		return
	direction = direction.normalized()
	var away := str(immediate.get("move_direction", "toward_enemy")) == "away_enemy" and not _payload_direction(payload).is_finite()
	var board_size := Vector2(state.get("board_size", Vector2(60, 44)))
	var board_rect := Rect2(-board_size * 0.5, board_size)
	var scales: Array[float] = []
	if away:
		scales.append(1.0)
	else:
		scales.append_array([1.0, 0.66, 0.33])
	for scale: float in scales:
		var new_positions: Array[Vector2] = []
		for model_id3: int in models:
			new_positions.append(Vector2(state.units[model_id3].get("position", Vector2.ZERO)) + direction * allowance * scale)
		if not _move_positions_legal(state, models, new_positions, board_rect):
			continue
		if away and _min_enemy_edge(state, new_positions, models, enemy_models) <= 1.0:
			result["message"] = str(result.get("message", "")) + " The unit could not end its move out of Engagement Range."
			return
		for idx in range(models.size()):
			state.units[models[idx]].position = new_positions[idx]
			state.units[models[idx]].moved = true
		if bool(immediate.get("move_no_charge", false)):
			state.squads[squad].cannot_charge_until_turn = int(state.get("turn", 1))
		result["message"] = str(result.get("message", "")) + " %s makes a %.0f-inch move (%s)." % [str(state.squads[squad].get("name", "The unit")), allowance * scale, str(descriptor.get("label", descriptor.get("action_id", "")))]
		return
	result["message"] = str(result.get("message", "")) + " %s could not complete its move." % str(state.squads[squad].get("name", "The unit"))


static func _payload_direction(payload: Dictionary) -> Vector2:
	var params: Dictionary = payload.get("params", {}) if payload.get("params", {}) is Dictionary else {}
	var raw: Variant = params.get("direction", payload.get("direction", null))
	if raw is Vector2 and (raw as Vector2).length_squared() > 0.001:
		return (raw as Vector2).normalized()
	if raw is Array and (raw as Array).size() >= 2:
		var vec := Vector2(float((raw as Array)[0]), float((raw as Array)[1]))
		if vec.length_squared() > 0.001:
			return vec.normalized()
	return Vector2(NAN, NAN)


static func _move_positions_legal(state: Dictionary, models: Array[int], new_positions: Array[Vector2], board_rect: Rect2) -> bool:
	for idx in range(models.size()):
		var model_id := models[idx]
		var unit: Dictionary = state.units[model_id]
		var placed: Dictionary = unit.duplicate(true)
		placed.position = new_positions[idx]
		if not BaseGeometry.fits_inside_rect(placed, board_rect, 0.0):
			return false
		# Respect terrain walls and impenetrable ground-level blockers: the
		# straight path from the unit's current position to the translated
		# point is validated through the same rules path check used by moves.
		var elevation := float(unit.get("elevation", 0.0))
		if state.has("terrain") and not Terrain.path_error(state, model_id, new_positions[idx], elevation, float(unit.get("facing", 0.0))).is_empty():
			return false
		for other_var: Variant in state.get("units", {}).keys():
			var other_id := int(other_var)
			if other_id in models:
				continue
			var other: Dictionary = state.units[other_id]
			if int(other.get("wounds", 0)) <= 0 or not bool(other.get("on_battlefield", true)):
				continue
			if new_positions[idx].distance_to(Vector2(other.get("position", Vector2.ZERO))) < BaseGeometry.bounding_radius(placed) + BaseGeometry.bounding_radius(other) + 2.0 and BaseGeometry.overlaps(placed, other, 0.001):
				return false
	return true


static func _min_enemy_edge(state: Dictionary, new_positions: Array[Vector2], models: Array[int], enemy_models: Array[int]) -> float:
	var best := INF
	for idx in range(models.size()):
		var placed: Dictionary = (state.units[models[idx]] as Dictionary).duplicate(true)
		placed.position = new_positions[idx]
		for enemy_id: int in enemy_models:
			best = minf(best, BaseGeometry.edge_distance(placed, state.units[enemy_id]))
	return best


## Disembark immediates (Aggressive Disembarkation / Fury Unleashed class):
## the embarked passenger squad is set up wholly within range of the
## transport model (engagement allowed), reusing the setup-placement
## legality/scan helpers. Bounded: placement is auto-resolved to the
## safest legal spot toward the nearest enemy instead of opening the
## transport placement window; the embarked state is cleared identically.
## Returns the disembarked passenger squad (for a following surge move).
static func _apply_disembark_immediate(state: Dictionary, player: int, squad: int, descriptor: Dictionary, payload: Dictionary, result: Dictionary, immediate: Dictionary) -> int:
	var transport_model := -1
	for model_id: int in _living_squad_models(state, squad):
		transport_model = model_id
		break
	if transport_model < 0:
		result["message"] = str(result.get("message", "")) + " No living transport model could disembark its passengers."
		return squad
	var passengers: Array[int] = []
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	for squad_var: Variant in squad_ids:
		var candidate := int(squad_var)
		if int(state.squads[candidate].get("embarked_in", -1)) == transport_model:
			passengers.append(candidate)
	if passengers.is_empty():
		result["message"] = str(result.get("message", "")) + " No unit is embarked within the transport."
		return squad
	var passenger_squad := int(payload.get("target_squad", -1))
	if passenger_squad not in passengers:
		passenger_squad = passengers[0]
		var prefer := str(immediate.get("disembark_prefer_keyword", ""))
		if not prefer.is_empty():
			for candidate2: int in passengers:
				if _squad_has_keyword_any(state, candidate2, prefer):
					passenger_squad = candidate2
					break
	var models := _living_reserves_models(state, passenger_squad)
	if models.is_empty():
		result["message"] = str(result.get("message", "")) + " The embarked unit could not disembark."
		return squad
	var anchor_model: Dictionary = (state.units[transport_model] as Dictionary).duplicate(true)
	var reach := float(immediate.get("disembark_range", 6))
	var offsets := _formation_offsets(state, models)
	var enemy_models: Array[int] = []
	for enemy_var2: Variant in state.get("units", {}).keys():
		var enemy_id2 := int(enemy_var2)
		var enemy_unit2: Dictionary = state.units[enemy_id2]
		if int(enemy_unit2.get("owner", -1)) != player and int(enemy_unit2.get("wounds", 0)) > 0 and bool(enemy_unit2.get("on_battlefield", true)):
			enemy_models.append(enemy_id2)
	enemy_models.sort()
	var board_size := Vector2(state.get("board_size", Vector2(60, 44)))
	var board_rect := Rect2(-board_size * 0.5, board_size)
	var center := _payload_point(payload)
	var best_score := -1.0
	if center.is_finite():
		best_score = _setup_center_score(state, models, offsets, center, 0.0, anchor_model, reach, enemy_models, board_rect, false)
	if best_score < 0.0:
		center = Vector2(NAN, NAN)
		for candidate3: Vector2 in _setup_scan_centers(board_size * 0.5, anchor_model, reach):
			var score := _setup_center_score(state, models, offsets, candidate3, 0.0, anchor_model, reach, enemy_models, board_rect, false)
			if score > best_score:
				best_score = score
				center = candidate3
	if best_score < 0.0 or not center.is_finite():
		result["message"] = str(result.get("message", "")) + " The embarked unit could not disembark within range of the transport."
		return squad
	for idx in range(models.size()):
		state.units[models[idx]].position = center + offsets[idx]
		state.units[models[idx]].on_battlefield = true
	state.squads[passenger_squad].erase("embarked_in")
	result["message"] = str(result.get("message", "")) + " %s disembarks and is set up within %.0f inches of the transport." % [str(state.squads[passenger_squad].get("name", "The embarked unit")), reach]
	return passenger_squad


static func _resolve_reserves_squad(state: Dictionary, player: int, preferred: int, immediate: Dictionary) -> int:
	var reserves: Dictionary = {}
	if state.get("unit_abilities", null) is Dictionary and state.unit_abilities.get("reserves", null) is Dictionary:
		reserves = state.unit_abilities.reserves
	var candidates: Array[int] = []
	if preferred >= 0:
		candidates.append(preferred)
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	for squad_var: Variant in squad_ids:
		var candidate := int(squad_var)
		if candidate not in candidates:
			candidates.append(candidate)
	var prefer_keyword := str(immediate.get("setup_prefer_keyword", ""))
	var fallback := -1
	for candidate2: int in candidates:
		if int(state.squads.get(candidate2, {}).get("owner", -1)) != player:
			continue
		var living := _living_reserves_models(state, candidate2)
		if living.is_empty():
			continue
		var any_on_battlefield := false
		for model_id: int in living:
			if bool(state.units[model_id].get("on_battlefield", true)):
				any_on_battlefield = true
				break
		if any_on_battlefield and not reserves.has(candidate2):
		# Partially arrived squads (some models already placed by an
			# ingress window) still count when a reserves record exists.
			if fallback < 0:
				fallback = candidate2
			continue
		if prefer_keyword.is_empty() or _squad_has_keyword_any(state, candidate2, prefer_keyword):
			return candidate2
		if fallback < 0:
			fallback = candidate2
	return fallback


static func _living_reserves_models(state: Dictionary, squad: int) -> Array[int]:
	var out: Array[int] = []
	for model_id: int in _squad_models_all(state, squad):
		var unit: Dictionary = state.units[model_id]
		if int(unit.get("wounds", 0)) > 0:
			out.append(model_id)
	return out


static func _squad_has_keyword_any(state: Dictionary, squad: int, keyword: String) -> bool:
	for model_id: int in _squad_models_all(state, squad):
		if keyword in str(state.units[model_id].get("keywords", [])).to_upper():
			return true
	return false


static func _setup_anchor_model(state: Dictionary, player: int, payload: Dictionary, immediate: Dictionary) -> Dictionary:
	var wanted_squads: Array[int] = []
	var target_squad := int(payload.get("target_squad", -1))
	if target_squad >= 0:
		wanted_squads.append(target_squad)
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	for squad_var2: Variant in squad_ids:
		var candidate := int(squad_var2)
		if candidate not in wanted_squads:
			wanted_squads.append(candidate)
	for wanted: int in wanted_squads:
		for model_id: int in _squad_models_all(state, wanted):
			var unit: Dictionary = state.units[model_id]
			if int(unit.get("owner", -1)) == player and int(unit.get("wounds", 0)) <= 0 and unit.get("position", null) is Vector2:
				return unit.duplicate(true)
	for wanted2: int in wanted_squads:
		for model_id2: int in _squad_models_all(state, wanted2):
			var unit2: Dictionary = state.units[model_id2]
			if int(unit2.get("wounds", 0)) <= 0 and unit2.get("position", null) is Vector2:
				return unit2.duplicate(true)
	return {}


static func _formation_offsets(state: Dictionary, models: Array[int]) -> Array[Vector2]:
	var offsets: Array[Vector2] = []
	if models.is_empty():
		return offsets
	var origin := Vector2(state.units[models[0]].get("position", Vector2.ZERO))
	var spread := 0.0
	for model_id: int in models:
		var offset := Vector2(state.units[model_id].get("position", Vector2.ZERO)) - origin
		offsets.append(offset)
		spread = maxf(spread, offset.length())
	if spread >= 1.0:
		return offsets
	offsets.clear()
	var count := models.size()
	var cols := int(ceil(sqrt(float(count))))
	var spacing := 2.0
	for idx in range(count):
		var col := idx % cols
		var row := idx / cols
		var rows := int(ceil(float(count) / float(cols)))
		offsets.append(Vector2((float(col) - float(cols - 1) * 0.5) * spacing, (float(row) - float(rows - 1) * 0.5) * spacing))
	return offsets


static func _payload_point(payload: Dictionary) -> Vector2:
	var raw: Variant = payload.get("position", null)
	if raw == null and payload.get("params", null) is Dictionary:
		raw = (payload.params as Dictionary).get("position", null)
	if raw is Vector2:
		return raw
	if raw is Array and (raw as Array).size() >= 2:
		return Vector2(float((raw as Array)[0]), float((raw as Array)[1]))
	if raw is Dictionary:
		var raw_dict: Dictionary = raw
		if raw_dict.has("x") and raw_dict.has("y"):
			return Vector2(float(raw_dict.x), float(raw_dict.y))
	var params: Dictionary = payload.get("params", {}) if payload.get("params", {}) is Dictionary else {}
	if params.has("x") and params.has("y"):
		return Vector2(float(params.x), float(params.y))
	return Vector2(NAN, NAN)


static func _setup_scan_centers(half: Vector2, anchor_model: Dictionary, anchor_range: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var min_x := -half.x + 3.0
	var max_x := half.x - 3.0
	var min_y := -half.y + 3.0
	var max_y := half.y - 3.0
	if anchor_range > 0.0 and anchor_model.get("position", null) is Vector2:
		var anchor_point := Vector2(anchor_model.position)
		min_x = maxf(min_x, anchor_point.x - anchor_range)
		max_x = minf(max_x, anchor_point.x + anchor_range)
		min_y = maxf(min_y, anchor_point.y - anchor_range)
		max_y = minf(max_y, anchor_point.y + anchor_range)
	var step := 3.0
	var y := min_y
	while y <= max_y + 0.001:
		var x := min_x
		while x <= max_x + 0.001:
			out.append(Vector2(x, y))
			x += step
		y += step
	return out


## Public preview score for hover tinting: returns the minimum enemy
## base-edge distance when the reserves formation centered at `center`
## would be a legal setup placement, else -1.0. Read-only; mirrors the
## scorer `_apply_setup_placement` uses for explicit points.
static func setup_placement_score(state: Dictionary, player: int, squad: int, capability_id: String, center: Vector2) -> float:
	var immediate := StratagemEffects.immediate_for_capability(capability_id)
	if immediate.is_empty() or not (immediate.has("setup_anywhere") or immediate.has("setup_anchor_range")):
		return -1.0
	var target_squad := _resolve_reserves_squad(state, player, squad, immediate)
	if target_squad < 0:
		return -1.0
	var models := _living_reserves_models(state, target_squad)
	if models.is_empty():
		return -1.0
	var exclusion := float(immediate.get("setup_exclusion", 6.0))
	if immediate.has("setup_exclusion_monster") and _squad_has_keyword_any(state, target_squad, "MONSTER"):
		exclusion = float(immediate.get("setup_exclusion_monster", exclusion))
	var anchor_model := _setup_anchor_model(state, player, {}, immediate) if immediate.has("setup_anchor_range") else {}
	var anchor_range := float(immediate.get("setup_anchor_range", 0.0))
	var offsets := _formation_offsets(state, models)
	var enemy_models: Array[int] = []
	for enemy_var: Variant in state.get("units", {}).keys():
		var enemy_id := int(enemy_var)
		var enemy_unit: Dictionary = state.units[enemy_id]
		if int(enemy_unit.get("owner", -1)) != player and int(enemy_unit.get("wounds", 0)) > 0 and bool(enemy_unit.get("on_battlefield", true)):
			enemy_models.append(enemy_id)
	enemy_models.sort()
	var board_size := Vector2(state.get("board_size", Vector2(60, 44)))
	var half := board_size * 0.5
	var board_rect := Rect2(-half, board_size)
	var score := _setup_center_score(state, models, offsets, center, exclusion, anchor_model, anchor_range, enemy_models, board_rect, true)
	if score < 0.0:
		score = _setup_center_score(state, models, offsets, center, exclusion, anchor_model, anchor_range, enemy_models, board_rect, false)
	return score


## Returns the minimum enemy base-edge distance when the formation at
## `center` is legal, else -1.0. Exclusion is strict (more than `exclusion`).
static func _setup_center_score(state: Dictionary, models: Array[int], offsets: Array[Vector2], center: Vector2, exclusion: float, anchor_model: Dictionary, anchor_range: float, enemy_models: Array[int], board_rect: Rect2, strict_mutual: bool) -> float:
	if not center.is_finite():
		return -1.0
	var placed_models: Array[Dictionary] = []
	for idx in range(models.size()):
		var placed: Dictionary = (state.units[models[idx]] as Dictionary).duplicate(true)
		placed.position = center + offsets[idx]
		if not BaseGeometry.fits_inside_rect(placed, board_rect, 0.0):
			return -1.0
		if not _setup_terrain_legal(state, placed):
			return -1.0
		if anchor_range > 0.0 and not anchor_model.is_empty() and not BaseGeometry.wholly_within_distance(placed, anchor_model, anchor_range, 0.001):
			return -1.0
		placed_models.append(placed)
	var min_enemy_edge := INF
	for placed2: Dictionary in placed_models:
		for enemy_id: int in enemy_models:
			var edge := BaseGeometry.edge_distance(placed2, state.units[enemy_id])
			if edge <= exclusion + 0.001:
				return -1.0
			min_enemy_edge = minf(min_enemy_edge, edge)
	for unit_var: Variant in state.get("units", {}).keys():
		var other_id := int(unit_var)
		if other_id in models:
			continue
		var other: Dictionary = state.units[other_id]
		if int(other.get("wounds", 0)) <= 0 or not bool(other.get("on_battlefield", true)):
			continue
		for placed3: Dictionary in placed_models:
			if Vector2(placed3.position).distance_to(Vector2(other.get("position", Vector2.ZERO))) < BaseGeometry.bounding_radius(placed3) + BaseGeometry.bounding_radius(other) + 2.0 and BaseGeometry.overlaps(placed3, other, 0.001):
				return -1.0
	if strict_mutual:
		for i in range(placed_models.size()):
			for j in range(i + 1, placed_models.size()):
				if Vector2(placed_models[i].position).distance_to(Vector2(placed_models[j].position)) < BaseGeometry.bounding_radius(placed_models[i]) + BaseGeometry.bounding_radius(placed_models[j]) + 2.0 and BaseGeometry.overlaps(placed_models[i], placed_models[j], 0.001):
					return -1.0
	return min_enemy_edge


## Setup / disembark placement terrain legality: the whole base must not
## finish inside a blocking wall/barricade, and an elevated placement must
## resolve to a supported surface the model may occupy.
static func _setup_terrain_legal(state: Dictionary, placed: Dictionary) -> bool:
	var elevation := float(placed.get("elevation", 0.0))
	var position: Vector2 = placed.get("position", Vector2.ZERO)
	if not position.is_finite():
		return false
	if not state.has("terrain"):
		return true
	if absf(elevation) > Terrain.EPSILON:
		if Terrain.surface_at(state, placed, position, elevation).is_empty():
			return false
	for area: Dictionary in Terrain.areas(state):
		for feature: Dictionary in area.get("features", []):
			if not bool(feature.get("blocks_end", true)):
				continue
			if elevation > float(feature.get("height", 0.0)) + 0.001:
				continue
			if BaseGeometry.overlaps_rect(placed, feature.get("bounds", Rect2()), 0.001):
				return false
	return true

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
	if immediate.has("setup_anywhere") or immediate.has("setup_anchor_range"):
		# Reserves-arrival target: bucket activators require a living
		# on-battlefield unit, so the dispatcher records the activation and
		# _apply_setup_placement sets the unit up on the battlefield.
		return {"error": "", "message": "%s: set the unit up on the battlefield." % str(descriptor.get("label", stratagem_id)), "generic": true}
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
