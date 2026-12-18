extends RefCounted
## A2 selected mission, CA 2026-27. No army/points certification.
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")
const T = preload("res://scripts/edition_11/terrain.gd")
const G = preload("res://scripts/edition_11/contact_movement.gd")
const Groups = preload("res://scripts/edition_11/defender_groups.gd")
const Registry = preload("res://scripts/edition_11/capabilities.gd")
const ScoutMoves = preload("res://scripts/edition_11/scout_moves.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const PendingDecision = preload("res://scripts/edition_11/pending_decision.gd")
const MissionDeck = preload("res://scripts/edition_11/mission_deck.gd")
const MissionTwists = preload("res://scripts/edition_11/mission_twists.gd")
const ID := "ca-2026-27-dominance-hammer-fixed-v1"
const DEFAULT_DEPLOYMENT_MAP := "hammer-and-anvil"
const DEFAULT_TERRAIN_LAYOUT := "ca-2026-27-take-and-hold-mirror-a-v2"
const DEFAULT_SECONDARY_PAIR := "engage-assassination"
const DEPLOYMENT_MAPS := {
	"hammer-and-anvil": {
		"id": "hammer-and-anvil",
		"name": "Hammer and Anvil",
		"axis": "x",
		"attacker_label": "left zone",
		"defender_label": "right zone",
		"attacker_zone": Rect2(-30, -22, 18, 44),
		"defender_zone": Rect2(12, -22, 18, 44),
		"default_terrain_layout": "ca-2026-27-hammer-and-anvil-official-v2",
		"territory_line": {"a": Vector2(0, -22), "b": Vector2(0, 22), "attacker_side": -1.0},
		"fixed_objectives": [
			{"name": "Attacker home", "point": Vector2(-16, -12), "role": "attacker"},
			{"name": "Defender home", "point": Vector2(16, 12), "role": "defender"},
			{"name": "North expansion", "point": Vector2(-6, 14), "role": "expansion"},
			{"name": "South expansion", "point": Vector2(6, -14), "role": "expansion"},
		],
		"central_single": [Vector2(0, 0)],
		"central_two": [Vector2(0, -6), Vector2(0, 6)],
	},
	"dawn-of-war": {
		"id": "dawn-of-war",
		"name": "Dawn of War",
		"axis": "y",
		"attacker_label": "south zone",
		"defender_label": "north zone",
		"attacker_zone": Rect2(-30, -22, 60, 12),
		"defender_zone": Rect2(-30, 10, 60, 12),
		"default_terrain_layout": "ca-2026-27-dawn-of-war-official-v2",
		"territory_line": {"a": Vector2(-30, 0), "b": Vector2(30, 0), "attacker_side": 1.0},
		"fixed_objectives": [
			{"name": "Attacker home", "point": Vector2(0, -12), "role": "attacker"},
			{"name": "Defender home", "point": Vector2(0, 12), "role": "defender"},
			{"name": "West expansion", "point": Vector2(-20, 3), "role": "expansion"},
			{"name": "East expansion", "point": Vector2(20, -3), "role": "expansion"},
		],
		"central_single": [Vector2(0, 0)],
		"central_two": [Vector2(-6, 0), Vector2(6, 0)],
	},
	"search-and-destroy": {
		"id": "search-and-destroy",
		"name": "Search and Destroy",
		"axis": "diagonal",
		"attacker_label": "southwest corner",
		"defender_label": "northeast corner",
		"attacker_zone": {
			"kind": "polygon",
			"points": [Vector2(-30, -22), Vector2(0, -22), Vector2(0, 0), Vector2(-30, 0)],
			"exclude_circle": {"center": Vector2.ZERO, "radius": 9.0},
		},
		"defender_zone": {
			"kind": "polygon",
			"points": [Vector2(0, 0), Vector2(30, 0), Vector2(30, 22), Vector2(0, 22)],
			"exclude_circle": {"center": Vector2.ZERO, "radius": 9.0},
		},
		"default_terrain_layout": "ca-2026-27-search-and-destroy-official-v2",
		"territory_line": {"a": Vector2(-30, 22), "b": Vector2(30, -22), "attacker_side": 1.0},
		"fixed_objectives": [
			{"name": "Attacker home", "point": Vector2(-16, -12), "role": "attacker"},
			{"name": "Defender home", "point": Vector2(16, 12), "role": "defender"},
			{"name": "Northwest expansion", "point": Vector2(-16, 12), "role": "expansion"},
			{"name": "Southeast expansion", "point": Vector2(16, -12), "role": "expansion"},
		],
		"central_single": [Vector2(0, 0)],
		"central_two": [Vector2(-6, 6), Vector2(6, -6)],
	},
	"crucible-of-battle": {
		"id": "crucible-of-battle",
		"name": "Crucible of Battle",
		"axis": "diagonal",
		"attacker_label": "northwest/southwest diagonal",
		"defender_label": "northeast/southeast diagonal",
		"attacker_zone": {
			"kind": "polygon",
			"points": [Vector2(-30, -22), Vector2(0, -22), Vector2(-30, 22)],
		},
		"defender_zone": {
			"kind": "polygon",
			"points": [Vector2(30, 22), Vector2(0, 22), Vector2(30, -22)],
		},
		"default_terrain_layout": "ca-2026-27-crucible-of-battle-official-v2",
		"territory_line": {"a": Vector2(-15, 22), "b": Vector2(15, -22), "attacker_side": 1.0},
		"fixed_objectives": [
			{"name": "Attacker home", "point": Vector2(-18, -12), "role": "attacker"},
			{"name": "Defender home", "point": Vector2(18, 12), "role": "defender"},
			{"name": "North expansion", "point": Vector2(-15, 12), "role": "expansion"},
			{"name": "South expansion", "point": Vector2(15, -12), "role": "expansion"},
		],
		"central_single": [Vector2(0, 0)],
		"central_two": [Vector2(-5, 5), Vector2(5, -5)],
	},
	"sweeping-engagement": {
		"id": "sweeping-engagement",
		"name": "Sweeping Engagement",
		"axis": "y",
		"attacker_label": "south staggered zone",
		"defender_label": "north staggered zone",
		"attacker_zone": {
			"kind": "polygon",
			"points": [Vector2(-30, -22), Vector2(30, -22), Vector2(30, -14), Vector2(0, -14), Vector2(0, -8), Vector2(-30, -8)],
		},
		"defender_zone": {
			"kind": "polygon",
			"points": [Vector2(30, 22), Vector2(-30, 22), Vector2(-30, 14), Vector2(0, 14), Vector2(0, 8), Vector2(30, 8)],
		},
		"default_terrain_layout": "ca-2026-27-sweeping-engagement-official-v2",
		"territory_line": {"a": Vector2(-30, 3), "b": Vector2(30, -3), "attacker_side": 1.0},
		"fixed_objectives": [
			{"name": "Attacker home", "point": Vector2(-16, -12), "role": "attacker"},
			{"name": "Defender home", "point": Vector2(16, 12), "role": "defender"},
			{"name": "West expansion", "point": Vector2(-20, 8), "role": "expansion"},
			{"name": "East expansion", "point": Vector2(20, -8), "role": "expansion"},
		],
		"central_single": [Vector2(0, 0)],
		"central_two": [Vector2(-6, 0), Vector2(6, 0)],
	},
	"tipping-point": {
		"id": "tipping-point",
		"name": "Tipping Point",
		"axis": "x",
		"attacker_label": "west stepped zone",
		"defender_label": "east stepped zone",
		"attacker_zone": {
			"kind": "polygon",
			"points": [Vector2(-30, -22), Vector2(-10, -22), Vector2(-10, 0), Vector2(-18, 0), Vector2(-18, 22), Vector2(-30, 22)],
		},
		"defender_zone": {
			"kind": "polygon",
			"points": [Vector2(30, 22), Vector2(10, 22), Vector2(10, 0), Vector2(18, 0), Vector2(18, -22), Vector2(30, -22)],
		},
		"default_terrain_layout": "ca-2026-27-tipping-point-official-v2",
		"territory_line": {"a": Vector2(-4, 22), "b": Vector2(4, -22), "attacker_side": 1.0},
		"fixed_objectives": [
			{"name": "Attacker home", "point": Vector2(-16, -11), "role": "attacker"},
			{"name": "Defender home", "point": Vector2(16, 11), "role": "defender"},
			{"name": "North expansion", "point": Vector2(-6, 16), "role": "expansion"},
			{"name": "South expansion", "point": Vector2(6, -16), "role": "expansion"},
		],
		"central_single": [Vector2(0, 0)],
		"central_two": [Vector2(0, -6), Vector2(0, 6)],
	},
}
const FORCE_DISPOSITIONS := {
	"take-and-hold": "Take and Hold",
	"purge-the-foe": "Purge the Foe",
	"reconnaissance": "Reconnaissance",
	"disruption": "Disruption",
	"priority-assets": "Priority Assets",
}
# Exact 5x5 Force Disposition matrix (Chapter Approved 2026-27 Mission Deck,
# Wahapedia live page retrieved 2026-12-10; Faction Pack books App 2.8.1 /
# Faction Pack 1.4, October 2026). Opponent columns in card order:
# Take and Hold, Purge the Foe, Reconnaissance, Disruption, Priority Assets.
const FORCE_DISPOSITION_PRIMARY_DEFAULTS := {
	"take-and-hold": {
		"take-and-hold": "battlefield-dominance",
		"purge-the-foe": "immovable-object",
		"reconnaissance": "determined-acquisition",
		"disruption": "purge-and-secure",
		"priority-assets": "inescapable-dominion",
	},
	"purge-the-foe": {
		"take-and-hold": "unstoppable-force",
		"purge-the-foe": "meatgrinder",
		"reconnaissance": "punishment",
		"disruption": "consecrate",
		"priority-assets": "destroyers-wrath",
	},
	"reconnaissance": {
		"take-and-hold": "reconnaissance-sweep",
		"purge-the-foe": "triangulation",
		"reconnaissance": "surveil-the-foe",
		"disruption": "gather-intel",
		"priority-assets": "search-and-scour",
	},
	"disruption": {
		"take-and-hold": "death-trap",
		"purge-the-foe": "delaying-action",
		"reconnaissance": "smoke-and-mirrors",
		"disruption": "outmanoeuvre",
		"priority-assets": "locate-and-deny",
	},
	"priority-assets": {
		"take-and-hold": "secure-asset",
		"purge-the-foe": "vital-link",
		"reconnaissance": "extract-relic",
		"disruption": "vanguard-operation",
		"priority-assets": "sabotage",
	},
}
const FORCE_DISPOSITION_PROVENANCE := {
	"take-and-hold:take-and-hold": "exact",
	"take-and-hold:purge-the-foe": "exact",
	"take-and-hold:reconnaissance": "exact",
	"take-and-hold:disruption": "exact",
	"take-and-hold:priority-assets": "exact",
	"purge-the-foe:take-and-hold": "exact",
	"purge-the-foe:purge-the-foe": "exact",
	"purge-the-foe:reconnaissance": "exact",
	"purge-the-foe:disruption": "exact",
	"purge-the-foe:priority-assets": "exact",
	"reconnaissance:take-and-hold": "exact",
	"reconnaissance:purge-the-foe": "exact",
	"reconnaissance:reconnaissance": "exact",
	"reconnaissance:disruption": "exact",
	"reconnaissance:priority-assets": "exact",
	"disruption:take-and-hold": "exact",
	"disruption:purge-the-foe": "exact",
	"disruption:reconnaissance": "exact",
	"disruption:disruption": "exact",
	"disruption:priority-assets": "exact",
	"priority-assets:take-and-hold": "exact",
	"priority-assets:purge-the-foe": "exact",
	"priority-assets:reconnaissance": "exact",
	"priority-assets:disruption": "exact",
	"priority-assets:priority-assets": "exact",
}
const SECONDARY_PAIRS := {
	"engage-assassination": {"label": "Engage on All Fronts + Assassination", "cards": ["engage-on-all-fronts", "assassination"]},
	"engage-bring-it-down": {"label": "Engage on All Fronts + Bring It Down", "cards": ["engage-on-all-fronts", "bring-it-down"]},
	"engage-grievous-blow": {"label": "Engage on All Fronts + A Grievous Blow", "cards": ["engage-on-all-fronts", "a-grievous-blow"]},
	"engage-secure-no-mans-land": {"label": "Engage on All Fronts + Secure No Man's Land", "cards": ["engage-on-all-fronts", "secure-no-mans-land"]},
	"engage-no-prisoners": {"label": "Engage on All Fronts + No Prisoners", "cards": ["engage-on-all-fronts", "no-prisoners"]},
	"engage-behind-enemy-lines": {"label": "Engage on All Fronts + Behind Enemy Lines", "cards": ["engage-on-all-fronts", "behind-enemy-lines"]},
	"engage-centre-ground": {"label": "Engage on All Fronts + Centre Ground", "cards": ["engage-on-all-fronts", "centre-ground"]},
	"engage-display-of-might": {"label": "Engage on All Fronts + Display of Might", "cards": ["engage-on-all-fronts", "display-of-might"]},
	"engage-overwhelming-force": {"label": "Engage on All Fronts + Overwhelming Force", "cards": ["engage-on-all-fronts", "overwhelming-force"]},
	"engage-outflank": {"label": "Engage on All Fronts + Outflank", "cards": ["engage-on-all-fronts", "outflank"]},
	"engage-forward-position": {"label": "Engage on All Fronts + Forward Position", "cards": ["engage-on-all-fronts", "forward-position"]},
	"engage-defend-stronghold": {"label": "Engage on All Fronts + Defend Stronghold", "cards": ["engage-on-all-fronts", "defend-stronghold"]},
	"engage-tempting-target": {"label": "Engage on All Fronts + A Tempting Target", "cards": ["engage-on-all-fronts", "a-tempting-target"]}
}
const SECONDARY_CARD_NAMES := {
	"engage-on-all-fronts": "Engage on All Fronts",
	"assassination": "Assassination",
	"bring-it-down": "Bring It Down",
	"a-grievous-blow": "A Grievous Blow",
	"secure-no-mans-land": "Secure No Man's Land",
	"no-prisoners": "No Prisoners",
	"behind-enemy-lines": "Behind Enemy Lines",
	"centre-ground": "Centre Ground",
	"display-of-might": "Display of Might",
	"overwhelming-force": "Overwhelming Force",
	"outflank": "Outflank",
	"forward-position": "Forward Position",
	"defend-stronghold": "Defend Stronghold",
	"a-tempting-target": "A Tempting Target"
}
const SIZE := Vector2(60, 44)
const PRIMARY_MISSIONS := {
	"battlefield-dominance": {"name": "Battlefield Dominance"},
	"unstoppable-force": {"name": "Unstoppable Force"},
	"meatgrinder": {"name": "Meatgrinder"},
	"reconnaissance-sweep": {"name": "Reconnaissance Sweep"},
	"secure-asset": {"name": "Secure Asset"},
	"destroyers-wrath": {"name": "Destroyer's Wrath"},
	"outmanoeuvre": {"name": "Outmanoeuvre"},
	"immovable-object": {"name": "Immovable Object"},
	"delaying-action": {"name": "Delaying Action"},
	"inescapable-dominion": {"name": "Inescapable Dominion"},
	"sabotage": {"name": "Sabotage"},
	"determined-acquisition": {"name": "Determined Acquisition"},
	"purge-and-secure": {"name": "Purge and Secure"},
	"punishment": {"name": "Punishment"},
	"consecrate": {"name": "Consecrate"},
	"death-trap": {"name": "Death Trap"},
	"smoke-and-mirrors": {"name": "Smoke and Mirrors"},
	"locate-and-deny": {"name": "Locate and Deny"},
	"triangulation": {"name": "Triangulation"},
	"surveil-the-foe": {"name": "Surveil the Foe"},
	"gather-intel": {"name": "Gather Intel"},
	"search-and-scour": {"name": "Search and Scour"},
	"vital-link": {"name": "Vital Link"},
	"extract-relic": {"name": "Extract Relic"},
	"vanguard-operation": {"name": "Vanguard Operation"}
}

## Mission actions offered to a player whose primary card carries one.
static func actions_for_primary(primary_id: String) -> Array[String]:
	match primary_id:
		"secure-asset": return ["secure-asset"]
		"sabotage": return ["sabotage"]
		"death-trap": return ["booby-trap"]
		"smoke-and-mirrors": return ["decoy"]
		"locate-and-deny": return ["sensor-sweep"]
		"triangulation": return ["triangulate"]
		"surveil-the-foe": return ["surveil-the-foe"]
		"gather-intel": return ["extract-intelligence"]
		"vital-link": return ["maintain-control"]
		"extract-relic": return ["sensor-sweep"]
		"vanguard-operation": return ["vanguard-operation"]
	return []

static func enabled(s: Dictionary) -> bool:
	return s.get("mission", {}).get("id", "") == ID

static func default_primary_mission(force_disposition: String, opponent_force_disposition: String) -> String:
	var row: Dictionary = FORCE_DISPOSITION_PRIMARY_DEFAULTS.get(force_disposition, {})
	return str(row.get(opponent_force_disposition, ""))

static func available_force_dispositions(s: Dictionary, player: int) -> Array:
	var DetachmentCatalog = load("res://scripts/edition_11/detachment_catalog.gd")
	var validation: Variant = s.get("roster_validation", {})
	var armies: Variant = {}
	if validation is Dictionary:
		var validation_dict: Dictionary = validation
		armies = validation_dict.get("armies", {})
	var detachments: Array = []
	if armies is Dictionary:
		var armies_dict: Dictionary = armies
		if not armies_dict.is_empty():
			var army: Variant = armies_dict.get(player, armies_dict.get(str(player), null))
			if army is Dictionary:
				var army_dict: Dictionary = army
				var construction: Variant = army_dict.get("construction", army_dict)
				if construction is Dictionary:
					var construction_dict: Dictionary = construction
					var construction_detachments: Variant = construction_dict.get("detachments", [])
					if construction_detachments is Array:
						var construction_detachment_list: Array = construction_detachments
						detachments = construction_detachment_list.duplicate()
					if detachments.is_empty():
						var selection: Variant = construction_dict.get("selection", army_dict.get("selection", {}))
						if selection is Dictionary:
							var selection_dict: Dictionary = selection
							var selected_detachments: Variant = selection_dict.get("detachments", null)
							if selected_detachments is Array:
								var selection_list: Array = selected_detachments
								var selection_faction := str(selection_dict.get("faction", army_dict.get("faction", "")))
								for det_id_variant: Variant in selection_list:
									if det_id_variant is Dictionary:
										detachments.append(det_id_variant)
									elif det_id_variant is String and DetachmentCatalog != null:
										var resolved: Dictionary = DetachmentCatalog.detachment_for(selection_faction, str(det_id_variant))
										if not resolved.is_empty(): detachments.append(resolved)
	var saved_army_value: Variant = s.get("saved_army_setup", {})
	if detachments.is_empty() and saved_army_value is Dictionary:
		var saved_army_dict: Dictionary = saved_army_value
		var saved_armies: Variant = saved_army_dict.get("armies", {})
		if saved_armies is Dictionary:
			var saved_armies_dict: Dictionary = saved_armies
			var saved_selection: Variant = saved_armies_dict.get(player, saved_armies_dict.get(str(player), null))
			if saved_selection is Dictionary:
				var saved_selection_dict: Dictionary = saved_selection
				var saved_detachments: Variant = saved_selection_dict.get("detachments", null)
				if saved_detachments is Array:
					var saved_list: Array = saved_detachments
					var saved_faction := str(saved_selection_dict.get("faction", ""))
					for det_id_variant2: Variant in saved_list:
						if det_id_variant2 is Dictionary:
							detachments.append(det_id_variant2)
						elif det_id_variant2 is String and DetachmentCatalog != null:
							var resolved2: Dictionary = DetachmentCatalog.detachment_for(saved_faction, str(det_id_variant2))
							if not resolved2.is_empty(): detachments.append(resolved2)
	if not detachments.is_empty():
		var available: Array = []
		for detachment: Variant in detachments:
			if not detachment is Dictionary: continue
			var detachment_dict: Dictionary = detachment
			var dispositions_value: Variant = detachment_dict.get("force_dispositions", [])
			var dispositions_list: Array = dispositions_value if dispositions_value is Array else []
			for disposition: Variant in dispositions_list:
				if FORCE_DISPOSITIONS.has(str(disposition)) and str(disposition) not in available: available.append(str(disposition))
		if not available.is_empty(): return available
	return FORCE_DISPOSITIONS.keys()

static func deployment_map_id(s: Dictionary) -> String:
	var raw := str(s.get("mission", {}).get("deployment_map_id", ""))
	if DEPLOYMENT_MAPS.has(raw): return raw
	var custom_map: Variant = s.get("terrain", {}).get("battlefield_map", {})
	return T.deployment_map_for_layout(str(s.get("mission", {}).get("terrain_layout", DEFAULT_TERRAIN_LAYOUT)), custom_map if custom_map is Dictionary else {})

static func deployment_map_spec(map_id: String) -> Dictionary:
	return DEPLOYMENT_MAPS.get(map_id, DEPLOYMENT_MAPS[DEFAULT_DEPLOYMENT_MAP])

static func enable(s: Dictionary, terrain_layout: String = DEFAULT_TERRAIN_LAYOUT, primary_id: String = "battlefield-dominance", secondary_pair_id: String = DEFAULT_SECONDARY_PAIR, primary_ids: Dictionary = {}, force_disposition_ids: Dictionary = {}, primary_overrides: Dictionary = {}, sealed_force_disposition_reveal: bool = false, deployment_map_id_param: String = "", custom_battlefield: Dictionary = {}, extra: Dictionary = {}) -> void:
	var is_custom := T.is_custom_layout_id(terrain_layout) and not custom_battlefield.is_empty()
	var resolved_map_id := deployment_map_id_param.strip_edges().to_lower()
	if resolved_map_id.is_empty() or not DEPLOYMENT_MAPS.has(resolved_map_id):
		resolved_map_id = T.deployment_map_for_layout(terrain_layout, custom_battlefield)
	var map_spec: Dictionary = deployment_map_spec(resolved_map_id)
	if not is_custom:
		if not T.is_event_layout(terrain_layout):
			terrain_layout = str(map_spec.get("default_terrain_layout", DEFAULT_TERRAIN_LAYOUT))
		elif resolved_map_id != "hammer-and-anvil" and T.deployment_map_for_layout(terrain_layout) != resolved_map_id:
			terrain_layout = str(map_spec.get("default_terrain_layout", DEFAULT_TERRAIN_LAYOUT))
	if not PRIMARY_MISSIONS.has(primary_id): primary_id = "battlefield-dominance"
	var requested_secondary_mode := str(extra.get("secondary_mode", MissionDeck.MODE_FIXED))
	var sec_mode := MissionDeck.MODE_TACTICAL if requested_secondary_mode == MissionDeck.MODE_TACTICAL else MissionDeck.MODE_FIXED
	var resolved_pair_id := secondary_pair_id
	var parsed_custom_cards: Array = []
	if secondary_pair_id.begins_with(MissionDeck.CUSTOM_PAIR_PREFIX):
		var parts := secondary_pair_id.substr(MissionDeck.CUSTOM_PAIR_PREFIX.length()).split("+", false)
		if parts.size() == 2 and MissionDeck.validate_fixed_cards([parts[0], parts[1]], SECONDARY_CARD_NAMES).is_empty():
			parsed_custom_cards = [str(parts[0]), str(parts[1])]
	if parsed_custom_cards.is_empty() and not SECONDARY_PAIRS.has(resolved_pair_id):
		resolved_pair_id = DEFAULT_SECONDARY_PAIR
	var fixed_cards_by_player := {1: [], 2: []}
	if sec_mode == MissionDeck.MODE_FIXED:
		var default_cards: Array = parsed_custom_cards if not parsed_custom_cards.is_empty() else SECONDARY_PAIRS[resolved_pair_id].cards.duplicate()
		var raw_cards: Variant = extra.get("secondary_cards", null)
		if raw_cards is Array and MissionDeck.validate_fixed_cards(raw_cards, SECONDARY_CARD_NAMES).is_empty():
			fixed_cards_by_player = {1: [str(raw_cards[0]), str(raw_cards[1])], 2: [str(raw_cards[0]), str(raw_cards[1])]}
			resolved_pair_id = MissionDeck.canonical_pair_id(str(raw_cards[0]), str(raw_cards[1]), SECONDARY_PAIRS)
		elif raw_cards is Dictionary:
			for owner in [1, 2]:
				var owner_cards: Variant = raw_cards.get(owner, raw_cards.get(str(owner), default_cards))
				if owner_cards is Array and MissionDeck.validate_fixed_cards(owner_cards, SECONDARY_CARD_NAMES).is_empty():
					fixed_cards_by_player[owner] = [str(owner_cards[0]), str(owner_cards[1])]
				else:
					fixed_cards_by_player[owner] = default_cards.duplicate()
			if fixed_cards_by_player[1] == fixed_cards_by_player[2]:
				resolved_pair_id = MissionDeck.canonical_pair_id(str(fixed_cards_by_player[1][0]), str(fixed_cards_by_player[1][1]), SECONDARY_PAIRS)
			else:
				resolved_pair_id = "custom:per-player"
		else:
			fixed_cards_by_player = {1: default_cards.duplicate(), 2: default_cards.duplicate()}
	var secondary_cards: Array = fixed_cards_by_player[1].duplicate() if sec_mode == MissionDeck.MODE_FIXED else []
	var tactical_seed := int(extra.get("tactical_deck_seed", 1))
	var tactical_decks: Dictionary = MissionDeck.init_tactical_decks(tactical_seed, MissionDeck.ALL_SECONDARY_CARDS) if sec_mode == MissionDeck.MODE_TACTICAL else {}
	var cards_ledger := {1: {}, 2: {}}
	if sec_mode == MissionDeck.MODE_TACTICAL:
		for owner in [1, 2]:
			for card_id: String in SECONDARY_CARD_NAMES:
				cards_ledger[owner][card_id] = 0
	else:
		for owner in [1, 2]:
			for card_id: String in fixed_cards_by_player[owner]:
				cards_ledger[owner][card_id] = 0
	var twist_id := str(extra.get("mission_twist", MissionTwists.DEFAULT_TWIST))
	if not MissionTwists.is_valid(twist_id): twist_id = MissionTwists.DEFAULT_TWIST
	var underdog_bonus := bool(extra.get("underdog_bonus", false))
	var simultaneous_sealed := bool(extra.get("simultaneous_sealed_disposition", false))
	var selected_primaries := {1: primary_id, 2: primary_id}
	for raw_owner: Variant in primary_ids:
		var owner := int(raw_owner)
		var selected_id := str(primary_ids[raw_owner])
		if owner in [1, 2] and PRIMARY_MISSIONS.has(selected_id): selected_primaries[owner] = selected_id
	var selected_force_dispositions: Dictionary = {}
	var selected_force_disposition_names: Dictionary = {}
	for owner in [1, 2]:
		var force_disposition_id := str(force_disposition_ids.get(owner, force_disposition_ids.get(str(owner), "")))
		if FORCE_DISPOSITIONS.has(force_disposition_id):
			selected_force_dispositions[owner] = force_disposition_id
			selected_force_disposition_names[owner] = str(FORCE_DISPOSITIONS[force_disposition_id])
	var derived_primaries := {1: "", 2: ""}
	if selected_force_dispositions.size() == 2:
		for owner in [1, 2]:
			var opponent_disposition := str(selected_force_dispositions[3 - owner])
			derived_primaries[owner] = default_primary_mission(str(selected_force_dispositions[owner]), opponent_disposition)
	var reveal_pending := sealed_force_disposition_reveal and selected_force_dispositions.is_empty()
	var effective_primary_overrides := {1: true, 2: true}
	for owner in [1, 2]:
		var raw_override: Variant = primary_overrides.get(owner, primary_overrides.get(str(owner), true))
		if typeof(raw_override) == TYPE_BOOL: effective_primary_overrides[owner] = raw_override
		if derived_primaries[owner] != "" and not effective_primary_overrides[owner]:
			selected_primaries[owner] = derived_primaries[owner]
		elif reveal_pending:
			selected_primaries[owner] = "battlefield-dominance"
			effective_primary_overrides[owner] = false
		else:
			effective_primary_overrides[owner] = true
	var selection_modes := {}
	for owner in [1, 2]:
		selection_modes[owner] = "sealed-force-disposition-default-pending" if reveal_pending else "force-disposition-default" if derived_primaries[owner] != "" and not effective_primary_overrides[owner] else "direct-selection-override" if not selected_force_dispositions.is_empty() else "direct-selection"
	primary_id = str(selected_primaries[1])
	var p1: Dictionary = PRIMARY_MISSIONS[selected_primaries[1]]
	var p2: Dictionary = PRIMARY_MISSIONS[selected_primaries[2]]
	var player_actions := {1: [], 2: []}
	for owner in [1, 2]:
		player_actions[owner].append_array(actions_for_primary(str(selected_primaries[owner])))
	var actions: Array[String] = []
	for owner in [1, 2]:
		for action_id: String in player_actions[owner]:
			if action_id not in actions: actions.append(action_id)
	s.board_size = SIZE
	s.test_battlefield = ID
	s.battle_size = "Incursion - CA 2026-27 (reference lists)"
	s.first_player = 1
	var default_mode_count := int(selection_modes[1] == "force-disposition-default") + int(selection_modes[2] == "force-disposition-default")
	var primary_selection_mode := "sealed-force-disposition-default-pending" if reveal_pending else "force-disposition-default" if default_mode_count == 2 else "direct-selection-override" if default_mode_count == 0 and not selected_force_dispositions.is_empty() else "mixed-force-disposition-default-and-override" if not selected_force_dispositions.is_empty() else "direct-selection"
	var initial_stage := ("force-disposition-sealed" if simultaneous_sealed else "force-disposition-p1") if reveal_pending else "terrain"
	s.mission = {"id": ID, "primary_id": primary_id, "primary_ids": selected_primaries, "primary_names": {1: p1.name, 2: p2.name}, "primary_overrides": effective_primary_overrides, "primary_selection_modes": selection_modes, "secondary_pair_id": resolved_pair_id, "name": "P1: %s / P2: %s" % [p1.name, p2.name] if selected_primaries[1] != selected_primaries[2] else str(p1.name), "deployment_map_id": resolved_map_id, "deployment": str(map_spec.name), "deployment_zones": {"attacker": map_spec.attacker_zone, "defender": map_spec.defender_zone}, "force_dispositions": selected_force_dispositions, "force_disposition_names": selected_force_disposition_names, "primary_selection_mode": primary_selection_mode, "sealed_force_disposition_reveal": reveal_pending, "simultaneous_sealed_disposition": simultaneous_sealed, "sealed_force_disposition_choices": {}, "terrain_layout": terrain_layout, "secondary_mode": sec_mode, "secondary_cards": secondary_cards, "secondary_cards_by_player": fixed_cards_by_player, "tactical_decks": tactical_decks, "tactical_deck_seed": tactical_seed, "tactical_tempting_target_pending": {}, "tactical_discard_pending": {}, "twist": twist_id, "underdog_bonus": underdog_bonus, "underdog_awarded_rounds": {1: [], 2: []}, "blood_and_glory_awarded": {1: false, 2: false}, "rounds": 5, "stage": initial_stage, "roll_winner": 0, "attacker": 0, "defender": 0, "battle_ready": {}, "objectives": [], "tempting_targets": {}, "actions": actions, "actions_by_player": player_actions, "scores": {1: 0, 2: 0}, "primary": {1: 0, 2: 0}, "secondary": {1: 0, 2: 0}, "cards": cards_ledger, "round_points": {}, "scored": [], "dead_characters": [], "log": [], "turn_start_alive": {1: [], 2: []}, "turn_start_objective_units": {1: [], 2: []}, "turn_start_objective_controllers": [], "turn_start_central": {1: [], 2: []}, "turn_start_models": {1: [], 2: []}, "last_turn_losses": {1: 0, 2: 0}, "asset_secured_turn": {1: -1, 2: -1}, "sabotage_started_objectives": {1: {"turn": -1, "objectives": []}, 2: {"turn": -1, "objectives": []}}, "sabotage_committed_units": {1: [], 2: []}}
	s.mission.battle_start_strength = {}
	s.mission.battle_strength_recorded = false
	if not reveal_pending:
		_apply_primary_twist(s)
	terrain(s, false, terrain_layout, custom_battlefield)
	Registry.admit(s, "ca-dominance-hammer-fixed", ID)

static func secondary_mode(s: Dictionary) -> String:
	return str(s.get("mission", {}).get("secondary_mode", MissionDeck.MODE_FIXED))

static func secondary_cards_for_player(s: Dictionary, player: int) -> Array:
	var m: Dictionary = s.get("mission", {})
	if secondary_mode(s) == MissionDeck.MODE_TACTICAL:
		var decks: Variant = m.get("tactical_decks", {})
		if decks is Dictionary:
			var d: Variant = decks.get(player, decks.get(str(player), {}))
			if d is Dictionary:
				return d.get("active", [])
		return []
	var by_player: Variant = m.get("secondary_cards_by_player", {})
	if by_player is Dictionary and (by_player.has(player) or by_player.has(str(player))):
		var cards: Variant = by_player.get(player, by_player.get(str(player), []))
		if cards is Array and cards.size() == 2:
			return cards
	return m.get("secondary_cards", [])

static func player_has_secondary(s: Dictionary, player: int, card_id: String) -> bool:
	for card: Variant in secondary_cards_for_player(s, player):
		if str(card) == card_id: return true
	return false

static func secondary_pair_id(s: Dictionary) -> String:
	var selected := str(s.get("mission", {}).get("secondary_pair_id", DEFAULT_SECONDARY_PAIR))
	if SECONDARY_PAIRS.has(selected) or selected.begins_with(MissionDeck.CUSTOM_PAIR_PREFIX):
		return selected
	return DEFAULT_SECONDARY_PAIR

static func secondary_pair_label(s: Dictionary) -> String:
	if secondary_mode(s) == MissionDeck.MODE_TACTICAL:
		return "Tactical Missions (Deck)"
	var pair_id := secondary_pair_id(s)
	if SECONDARY_PAIRS.has(pair_id):
		return str(SECONDARY_PAIRS[pair_id].label)
	var p1_cards := secondary_cards_for_player(s, 1)
	var p2_cards := secondary_cards_for_player(s, 2)
	var p1_label := " + ".join(p1_cards.map(func(c: Variant) -> String: return str(SECONDARY_CARD_NAMES.get(str(c), str(c)))))
	if p1_cards == p2_cards or p2_cards.is_empty():
		return p1_label
	var p2_label := " + ".join(p2_cards.map(func(c: Variant) -> String: return str(SECONDARY_CARD_NAMES.get(str(c), str(c)))))
	return "P1: %s | P2: %s" % [p1_label, p2_label]

static func tempting_target_owners(s: Dictionary, objective_name: String) -> Array[String]:
	var owners: Array[String] = []
	var targets: Dictionary = s.get("mission", {}).get("tempting_targets", {})
	if targets.is_empty() and not player_has_secondary(s, 1, "a-tempting-target") and not player_has_secondary(s, 2, "a-tempting-target"):
		return owners
	for player in [1, 2]:
		if str(targets.get(player, targets.get(str(player), ""))) == objective_name: owners.append("P%d" % player)
	return owners

static func has_bring_it_down_roster_target(s: Dictionary, player: int) -> bool:
	var enemy := 3 - player
	for model: int in s.get("units", {}):
		var unit: Dictionary = s.units[model]
		if int(unit.get("owner", 0)) == enemy and int(unit.get("wounds", 0)) > 0 and int(unit.get("max_wounds", 0)) >= 10: return true
	return false

static func has_grievous_blow_roster_target(s: Dictionary, player: int) -> bool:
	var enemy := 3 - player
	for squad: int in s.get("squads", {}):
		var unit: Dictionary = s.squads[squad]
		if int(unit.get("owner", 0)) == enemy and int(unit.get("starting_strength", 0)) >= 13 and not G.alive(s, squad).is_empty(): return true
	return false

static func _area_contains_objective_point(area: Dictionary, point: Vector2) -> bool:
	if not area.has("polygon"):
		return false
	var polygon: PackedVector2Array = area.get("polygon", PackedVector2Array())
	return BaseGeometry.point_in_convex_polygon(point, polygon, 0.1)

## Binds each objective point to an enclosing compiled Terrain Area (and every
## sibling sharing its area_group_id for merged areas). Legacy v1 proxy layouts
## and uncovered points keep the project-authored 6x4" light objective pad.
static func resolve_terrain_objectives(points: Array, base_areas: Array) -> Dictionary:
	var pad_areas: Array[Dictionary] = []
	var objectives: Array[Dictionary] = []
	for point_record: Dictionary in points:
		var point: Vector2 = point_record.get("point", Vector2.ZERO)
		var covering: Dictionary = {}
		for area: Dictionary in base_areas:
			if not area is Dictionary:
				continue
			if _area_contains_objective_point(area, point):
				covering = area
				break
		if covering.is_empty():
			var bounds := Rect2(point - Vector2(3, 2), Vector2(6, 4))
			# Agreed custom ground-level terrain covering each fallback objective point.
			pad_areas.append({"name": str(point_record.get("name", "Objective")), "category": "light", "bounds": bounds, "features": [{"bounds": Rect2(bounds.position + Vector2(0, 0.8), Vector2(6, 0.2)), "height": 1.0, "blocks_end": true}]})
			objectives.append({"name": str(point_record.get("name", "Objective")), "kind": "terrain", "bounds": bounds, "role": str(point_record.get("role", "")), "controller": 0, "secured": 0, "levels": {1: 0, 2: 0}})
			continue
		var group_id := str(covering.get("area_group_id", "")).strip_edges()
		var linked: Array[Dictionary] = []
		if group_id.is_empty():
			linked.append(covering)
		else:
			for candidate: Dictionary in base_areas:
				if candidate is Dictionary and str(candidate.get("area_group_id", "")).strip_edges() == group_id:
					linked.append(candidate)
		var polygons: Array[PackedVector2Array] = []
		var merged_bounds := Rect2()
		var has_bounds := false
		var max_elevation := 0.0
		for linked_area: Dictionary in linked:
			if linked_area.has("polygon"):
				var polygon: PackedVector2Array = linked_area.get("polygon", PackedVector2Array())
				if polygon.size() >= 3:
					polygons.append(polygon.duplicate())
			if linked_area.get("bounds", null) is Rect2:
				var area_bounds: Rect2 = linked_area.bounds
				if not has_bounds:
					merged_bounds = area_bounds
					has_bounds = true
				else:
					merged_bounds = merged_bounds.merge(area_bounds)
			for surface: Dictionary in linked_area.get("surfaces", []):
				max_elevation = maxf(max_elevation, float(surface.get("elevation", 0.0)))
		var objective := {
			"name": str(point_record.get("name", "Objective")),
			"kind": "terrain",
			"bounds": merged_bounds,
			"polygons": polygons.duplicate(true),
			"role": str(point_record.get("role", "")),
			"controller": 0,
			"secured": 0,
			"levels": {1: 0, 2: 0},
			"max_elevation": max_elevation,
			"terrain_area_bound": true,
		}
		if not group_id.is_empty():
			objective["area_group_id"] = group_id
		objectives.append(objective)
	return {"pad_areas": pad_areas, "objectives": objectives}

static func terrain(s: Dictionary, two: bool, terrain_layout: String = DEFAULT_TERRAIN_LAYOUT, custom_battlefield: Dictionary = {}) -> void:
	var objectives: Array = []
	var resolved_custom := custom_battlefield
	if resolved_custom.is_empty():
		var stored_map: Variant = s.get("terrain", {}).get("battlefield_map", {})
		if stored_map is Dictionary and not stored_map.is_empty():
			resolved_custom = stored_map
	var map_id := deployment_map_id(s)
	if s.get("mission", {}).get("deployment_map_id", "") == "":
		map_id = T.deployment_map_for_layout(terrain_layout, resolved_custom)
	var map_spec: Dictionary = deployment_map_spec(map_id)
	var points: Array = []
	for item: Dictionary in map_spec.get("fixed_objectives", []):
		points.append(item.duplicate(true))
	var centrals: Array = map_spec.get("central_two" if two else "central_single", [Vector2.ZERO])
	for idx in range(centrals.size()):
		var pt: Vector2 = centrals[idx]
		var suffix := 0 if centrals.size() == 1 else (idx * 12)
		points.append({"name": "Central %d" % (suffix if not two else (0 if idx == 0 else 12)), "point": pt, "role": "central"})
	var base_areas: Array[Dictionary] = []
	var selected_source := "wahapedia-11e-event-companion-2026-27-take-and-hold-mirror"
	var compiled_custom: Dictionary = {}
	var selected_layout: Dictionary = {}
	if T.is_custom_layout_id(terrain_layout) and not resolved_custom.is_empty():
		var compiled := T.custom_layout(resolved_custom)
		if not compiled.has("error"):
			compiled_custom = compiled
			for area: Dictionary in compiled.get("areas", []):
				base_areas.append(area.duplicate(true))
			selected_source = str(compiled.get("source", "custom-battlefield-v1"))
	else:
		selected_layout = T.layout(terrain_layout)
		if not selected_layout.has("error"):
			selected_source = str(selected_layout.get("source", selected_source))
			for area: Dictionary in selected_layout.get("areas", []):
				base_areas.append(area.duplicate(true))
	var binding := resolve_terrain_objectives(points, base_areas)
	var areas: Array = []
	for pad: Dictionary in binding.get("pad_areas", []):
		areas.append(pad)
	for area: Dictionary in base_areas:
		areas.append(area)
	for objective: Dictionary in binding.get("objectives", []):
		objectives.append(objective)
	if not compiled_custom.is_empty():
		s.terrain = {
			"id": str(compiled_custom.id),
			"source": selected_source,
			"rules_hash": str(compiled_custom.get("rules_hash", "")),
			"board_theme": str(compiled_custom.get("board_theme", "ferrocrete_ruins")),
			"areas": areas,
			"area_styles": compiled_custom.get("area_styles", {}),
			"visual_props": compiled_custom.get("visual_props", []),
			"battlefield_map": compiled_custom.get("battlefield_map", {}),
		}
		s.mission.objectives = objectives
		return
	s.terrain = {"id": terrain_layout, "source": selected_source, "areas": areas}
	if not selected_layout.is_empty():
		if not str(selected_layout.get("rules_hash", "")).is_empty():
			s.terrain["rules_hash"] = str(selected_layout.rules_hash)
		if not str(selected_layout.get("board_theme", "")).is_empty():
			s.terrain["board_theme"] = str(selected_layout.board_theme)
		if selected_layout.get("area_styles", null) is Dictionary:
			s.terrain["area_styles"] = selected_layout.area_styles
		if selected_layout.get("visual_props", null) is Array:
			s.terrain["visual_props"] = selected_layout.visual_props
		if selected_layout.get("battlefield_map", null) is Dictionary:
			s.terrain["battlefield_map"] = selected_layout.battlefield_map
	s.mission.objectives = objectives

static func can_submit_sealed_disposition(s: Dictionary, player: int) -> bool:
	if not enabled(s) or player not in [1, 2]: return false
	var m: Dictionary = s.get("mission", {})
	if str(m.get("stage", "")) != "force-disposition-sealed": return false
	var choices_map: Variant = m.get("sealed_force_disposition_choices", {})
	if not choices_map is Dictionary: return false
	return not choices_map.has(player) and not choices_map.has(str(player))

static func actor(s: Dictionary) -> int:
	if not enabled(s) or s.phase == "army_selection": return -1
	if not sealed_force_disposition_state_error(s).is_empty(): return -1
	var m: Dictionary = s.mission
	var tactical_target: Variant = m.get("tactical_tempting_target_pending", {})
	if tactical_target is Dictionary and not tactical_target.is_empty():
		return int(tactical_target.get("selector", -1))
	var tactical_discard: Variant = m.get("tactical_discard_pending", {})
	if tactical_discard is Dictionary and not tactical_discard.is_empty():
		return int(tactical_discard.get("player", -1))
	match m.stage:
		"force-disposition-p1": return 1
		"force-disposition-p2": return 2
		"force-disposition-sealed":
			var locked: Dictionary = m.get("sealed_force_disposition_choices", {})
			for player in [1, 2]:
				if not locked.has(player) and not locked.has(str(player)): return player
			return -1
		"terrain", "roles-roll": return 1
		"tempting-target-p1": return 2
		"tempting-target-p2": return 1
		"roles-choice": return int(m.roll_winner)
		"battle-ready":
			for player in [1, 2]:
				if not m.battle_ready.has(player): return player
	if s.phase == "mission_first_turn": return 1
	return -1

static func choice(label: String, action: String, target: int = -1, value: String = "") -> Dictionary:
	return {"label": label, "action": action, "model": -1, "target": target, "value": value}

static func choices(s: Dictionary, player: int) -> Array:
	if s.get("test_winner", 0) != 0: return []
	var m: Dictionary = s.get("mission", {})
	var tactical_target: Variant = m.get("tactical_tempting_target_pending", {})
	if tactical_target is Dictionary and not tactical_target.is_empty():
		if player != int(tactical_target.get("selector", -1)): return []
		var target_owner := int(tactical_target.get("owner", 1))
		var target_options: Array = []
		for objective: Dictionary in m.get("objectives", []):
			if str(objective.get("role", "")) not in ["central", "expansion"]: continue
			var objective_name := str(objective.get("name", "Objective"))
			target_options.append(choice("Choose %s for Player %d" % [objective_name, target_owner], "mission-tactical-tempting-target", -1, objective_name))
		return target_options
	var tactical_discard: Variant = m.get("tactical_discard_pending", {})
	if tactical_discard is Dictionary and not tactical_discard.is_empty():
		if player != int(tactical_discard.get("player", -1)): return []
		var discard_options: Array = []
		var active_cards := secondary_cards_for_player(s, player)
		for card_id: Variant in active_cards:
			var card_str := str(card_id)
			var card_label := str(SECONDARY_CARD_NAMES.get(card_str, card_str))
			discard_options.append(choice("Discard %s (+1 CP)" % card_label, "mission-tactical-discard", -1, card_str))
		discard_options.append(choice("Keep active Tactical cards (0 CP)", "mission-tactical-keep", 0, ""))
		return discard_options
	if str(m.get("stage", "")) == "force-disposition-sealed":
		if not can_submit_sealed_disposition(s, player): return []
		var sealed_options: Array = []
		for disposition_id: String in available_force_dispositions(s, player):
			sealed_options.append(choice("Seal %s" % str(FORCE_DISPOSITIONS[disposition_id]), "mission-force-disposition", -1, disposition_id))
		return sealed_options
	if player != actor(s): return []
	if s.phase == "mission_first_turn": return [choice("Roll off for first turn (ties roll again)", "mission-first")]
	match m.stage:
		"force-disposition-p1", "force-disposition-p2":
			var options: Array = []
			for disposition_id: String in available_force_dispositions(s, player):
				options.append(choice("Seal %s" % str(FORCE_DISPOSITIONS[disposition_id]), "mission-force-disposition", -1, disposition_id))
			return options
		"terrain": return [choice("Roll central objective configuration (D6)", "mission-terrain")]
		"tempting-target-p1", "tempting-target-p2":
			var target_owner := 1 if m.stage == "tempting-target-p1" else 2
			var options: Array = []
			for objective: Dictionary in m.objectives:
				if str(objective.get("role", "")) not in ["central", "expansion"]: continue
				var objective_name := str(objective.get("name", "Objective"))
				options.append(choice("Choose %s for Player %d" % [objective_name, target_owner], "mission-tempting-target", -1, objective_name))
			return options
		"roles-roll": return [choice("Roll off for Attacker/Defender choice", "mission-roles")]
		"roles-choice":
			var map_spec := deployment_map_spec(deployment_map_id(s))
			return [choice("Choose Attacker (%s)" % str(map_spec.get("attacker_label", "left zone")), "mission-side", player), choice("Choose Defender (%s)" % str(map_spec.get("defender_label", "right zone")), "mission-side", 3 - player)]
		"battle-ready": return [choice("Battle Ready: no painting bonus", "mission-ready", 0), choice("Declare army Battle Ready (+10 VP at battle end)", "mission-ready", 1)]
	return []

static func optional_choices(s: Dictionary, player: int) -> Array:
	if not enabled(s) or s.get("test_winner", 0) != 0 or actor(s) > 0: return []
	if str(s.get("phase", "")) != "command" or player != int(s.get("active", 0)): return []
	if secondary_mode(s) != MissionDeck.MODE_TACTICAL: return []
	if int(s.get("cp", {}).get(player, 0)) < 1: return []
	var m: Dictionary = s.get("mission", {})
	var decks: Variant = m.get("tactical_decks", {})
	if not decks is Dictionary: return []
	var deck: Variant = decks.get(player, decks.get(str(player), {}))
	if not deck is Dictionary or bool(deck.get("new_orders_used", false)): return []
	if deck.get("draw_pile", []).is_empty(): return []
	var options: Array = []
	for card_id: Variant in deck.get("active", []):
		var card_str := str(card_id)
		var card_label := str(SECONDARY_CARD_NAMES.get(card_str, card_str))
		options.append(choice("New Orders (1 CP): replace %s" % card_label, "mission-new-orders", -1, card_str))
	return options

static func pending_decision(s: Dictionary) -> Dictionary:
	var owner := actor(s)
	if owner <= 0: return {}
	var options := choices(s, owner)
	if options.is_empty(): return {}
	var m: Dictionary = s.get("mission", {})
	var sub_key := str(m.get("stage", ""))
	if m.get("tactical_tempting_target_pending", {}) is Dictionary and not m.get("tactical_tempting_target_pending", {}).is_empty():
		sub_key = "tactical-tempting-target:%d" % int(s.get("turn", 0))
	elif m.get("tactical_discard_pending", {}) is Dictionary and not m.get("tactical_discard_pending", {}).is_empty():
		sub_key = "tactical-discard:%d" % int(s.get("turn", 0))
	return PendingDecision.create(s, "mission-preparation", "mission-preparation:%s" % sub_key, owner, options, false)

static func roll(roller: Callable) -> int:
	return int(roller.call()) if roller.is_valid() else randi_range(1, 6)

static func primary_id(s: Dictionary, player: int = 1) -> String:
	var mission: Dictionary = s.get("mission", {})
	var assignments: Variant = mission.get("primary_ids", {})
	if assignments is Dictionary and player in [1, 2]:
		var value: Variant = assignments.get(player, assignments.get(str(player), ""))
		if PRIMARY_MISSIONS.has(str(value)): return str(value)
	return str(mission.get("primary_id", "battlefield-dominance"))

static func primary_assignments(s: Dictionary) -> Dictionary:
	return {1: primary_id(s, 1), 2: primary_id(s, 2)}

static func force_disposition_assignments(s: Dictionary) -> Dictionary:
	var mission: Dictionary = s.get("mission", {})
	# Older saves used this field for the disposition associated with a primary
	# card, not the disposition selected from the player's roster.
	if not mission.has("primary_selection_mode"):
		return {}
	var force_dispositions: Dictionary = mission.get("force_dispositions", {})
	return force_dispositions.duplicate(true)

static func sealed_force_disposition_state_error(s: Dictionary) -> String:
	var mission_value: Variant = s.get("mission", {})
	if typeof(mission_value) != TYPE_DICTIONARY: return "Cannot continue while mission decision state is invalid."
	var mission: Dictionary = mission_value
	var sealed_value: Variant = mission.get("sealed_force_disposition_reveal", false)
	if typeof(sealed_value) != TYPE_BOOL: return "Cannot continue while sealed Force Disposition state is invalid."
	var choices_value: Variant = mission.get("sealed_force_disposition_choices", {})
	if typeof(choices_value) != TYPE_DICTIONARY: return "Cannot continue while sealed Force Disposition state is invalid."
	var sealed_choices: Dictionary = choices_value
	var stage := str(mission.get("stage", ""))
	var pending_stage := stage in ["force-disposition-p1", "force-disposition-p2", "force-disposition-sealed"]
	if not bool(sealed_value):
		if pending_stage or not sealed_choices.is_empty(): return "Cannot continue while sealed Force Disposition state is invalid."
		return ""
	if not enabled(s): return "Cannot continue while sealed Force Disposition state is invalid."
	var assignments := force_disposition_assignments(s)
	if pending_stage:
		if not assignments.is_empty() or str(mission.get("primary_selection_mode", "")) != "sealed-force-disposition-default-pending":
			return "Cannot continue while sealed Force Disposition state is invalid."
		if stage == "force-disposition-p1":
			if not sealed_choices.is_empty(): return "Cannot continue while sealed Force Disposition state is invalid."
		elif stage == "force-disposition-p2":
			if sealed_choices.size() != 1 or (not sealed_choices.has(1) and not sealed_choices.has("1")):
				return "Cannot continue while sealed Force Disposition state is invalid."
			var player_one_choice := str(sealed_choices.get(1, sealed_choices.get("1", "")))
			if player_one_choice not in available_force_dispositions(s, 1):
				return "Cannot continue while sealed Force Disposition state is invalid."
		else:
			if sealed_choices.size() >= 2:
				return "Cannot continue while sealed Force Disposition state is invalid."
			for raw_owner: Variant in sealed_choices:
				var owner := int(raw_owner)
				if owner not in [1, 2] or str(sealed_choices[raw_owner]) not in available_force_dispositions(s, owner):
					return "Cannot continue while sealed Force Disposition state is invalid."
		return ""
	if not sealed_choices.is_empty() or assignments.size() != 2 or str(mission.get("primary_selection_mode", "")) != "force-disposition-default":
		return "Cannot continue while sealed Force Disposition state is invalid."
	for player in [1, 2]:
		var disposition := str(assignments.get(player, assignments.get(str(player), "")))
		if disposition not in available_force_dispositions(s, player): return "Cannot continue while sealed Force Disposition state is invalid."
	return ""

static func _ensure_tracking(m: Dictionary) -> void:
	# Older saves for this mission predate the optional-primary trackers.
	if not m.get("turn_start_alive", null) is Dictionary: m.turn_start_alive = {1: [], 2: []}
	if not m.get("turn_start_objective_units", null) is Dictionary: m.turn_start_objective_units = {1: [], 2: []}
	if not m.get("turn_start_objective_controllers", null) is Array: m.turn_start_objective_controllers = []
	if not m.get("turn_start_central", null) is Dictionary: m.turn_start_central = {1: [], 2: []}
	if not m.get("turn_start_models", null) is Dictionary: m.turn_start_models = {1: [], 2: []}
	if not m.get("last_turn_losses", null) is Dictionary: m.last_turn_losses = {1: 0, 2: 0}
	if not m.get("asset_secured_turn", null) is Dictionary: m.asset_secured_turn = {1: -1, 2: -1}
	if not m.get("sabotage_started_objectives", null) is Dictionary: m.sabotage_started_objectives = {}
	if not m.get("sabotage_committed_units", null) is Dictionary: m.sabotage_committed_units = {1: [], 2: []}
	if not m.get("underdog_awarded_rounds", null) is Dictionary: m.underdog_awarded_rounds = {1: [], 2: []}
	if not m.get("blood_and_glory_awarded", null) is Dictionary: m.blood_and_glory_awarded = {1: false, 2: false}
	if not m.get("tactical_discard_resolved_turn", null) is int: m.tactical_discard_resolved_turn = -1
	for player in [1, 2]:
		if not m.turn_start_alive.has(player): m.turn_start_alive[player] = []
		if not m.turn_start_objective_units.has(player): m.turn_start_objective_units[player] = []
		if not m.turn_start_central.has(player): m.turn_start_central[player] = []
		if not m.turn_start_models.has(player): m.turn_start_models[player] = []
		if not m.last_turn_losses.has(player): m.last_turn_losses[player] = 0
		if not m.asset_secured_turn.has(player): m.asset_secured_turn[player] = -1
		if not m.sabotage_started_objectives.get(player, null) is Dictionary: m.sabotage_started_objectives[player] = {"turn": -1, "objectives": []}
		if not m.sabotage_committed_units.get(player, null) is Array: m.sabotage_committed_units[player] = []

static func start_turn(s: Dictionary) -> void:
	if not enabled(s): return
	var m: Dictionary = s.mission
	_ensure_tracking(m)
	if not bool(m.get("battle_strength_recorded", false)):
		m.battle_start_strength = {}
		for squad: int in s.squads:
			m.battle_start_strength[squad] = int(s.squads[squad].get("starting_strength", 0))
		m.battle_strength_recorded = true
	for player in [1, 2]:
		m.turn_start_alive[player] = []
		m.turn_start_objective_units[player] = []
		m.turn_start_central[player] = []
		m.turn_start_models[player] = []
		for squad: int in s.squads:
			if int(s.squads[squad].owner) != player or G.alive(s, squad).is_empty(): continue
			m.turn_start_alive[player].append(squad)
			if _within_any_objective(s, squad): m.turn_start_objective_units[player].append(squad)
			if _within_central(s, squad): m.turn_start_central[player].append(squad)
		for model: int in s.units:
			var unit: Dictionary = s.units[model]
			if int(unit.owner) == player and int(unit.wounds) > 0:
				m.turn_start_models[player].append({"model": model, "max_wounds": int(unit.max_wounds)})
	m.turn_start_objective_controllers = []
	for objective: Dictionary in m.get("objectives", []):
		m.turn_start_objective_controllers.append(int(objective.get("controller", 0)))

static func _tactical_card_eligible(s: Dictionary, player: int, card_id: String, round_number: int) -> bool:
	match card_id:
		"defend-stronghold":
			return round_number >= 2
		"bring-it-down":
			return has_bring_it_down_roster_target(s, player)
		"a-grievous-blow":
			return has_grievous_blow_roster_target(s, player)
		"assassination":
			var enemy := 3 - player
			for model: int in s.get("units", {}):
				var unit: Dictionary = s.units[model]
				if int(unit.get("owner", 0)) == enemy and int(unit.get("wounds", 0)) > 0 and Groups.character(unit):
					return true
			return false
		_:
			return true

static func start_command_tactical(s: Dictionary, _roller: Callable = Callable()) -> Array[String]:
	var notices: Array[String] = []
	if not enabled(s): return notices
	var m: Dictionary = s.mission
	_ensure_tracking(m)
	var active_player := int(s.get("active", 1))
	var round_number := int(s.get("round", 1))
	if MissionTwists.underdog_enabled(s) and round_number >= MissionTwists.UNDERDOG_ROUND_START:
		var awarded_list: Array = m.underdog_awarded_rounds.get(active_player, [])
		if round_number not in awarded_list:
			var own_vp := int(m.scores.get(active_player, 0))
			var opp_vp := int(m.scores.get(3 - active_player, 0))
			if opp_vp - own_vp >= MissionTwists.underdog_threshold():
				awarded_list.append(round_number)
				m.underdog_awarded_rounds[active_player] = awarded_list
				s.cp[active_player] = int(s.cp.get(active_player, 0)) + 1
				var underdog_msg := "Round %d Underdog bonus: Player %d trails by %d+ VP and gains +1 CP." % [round_number, active_player, MissionTwists.underdog_threshold()]
				m.log.append(underdog_msg)
				notices.append(underdog_msg)
	if secondary_mode(s) != MissionDeck.MODE_TACTICAL:
		return notices
	var decks: Variant = m.get("tactical_decks", {})
	if not decks is Dictionary: return notices
	var deck: Variant = decks.get(active_player, decks.get(str(active_player), {}))
	if not deck is Dictionary: return notices
	var checker := func(card_id: String, rnd: int) -> bool:
		return _tactical_card_eligible(s, active_player, card_id, rnd)
	var res := MissionDeck.draw_up_to_two(deck, round_number, checker)
	decks[active_player] = deck
	m.tactical_decks = decks
	var drawn: Array = res.get("drawn", [])
	var redrawn: Array = res.get("redrawn", [])
	if not redrawn.is_empty():
		var redrawn_names: Array[String] = []
		for c: Variant in redrawn: redrawn_names.append(str(SECONDARY_CARD_NAMES.get(str(c), str(c))))
		var redraw_msg := "P%d redrew ineligible Tactical card(s): %s." % [active_player, ", ".join(redrawn_names)]
		m.log.append(redraw_msg)
		notices.append(redraw_msg)
	if not drawn.is_empty():
		var drawn_names: Array[String] = []
		for c: Variant in drawn: drawn_names.append(str(SECONDARY_CARD_NAMES.get(str(c), str(c))))
		var draw_msg := "Round %d P%d drew Tactical Secondary: %s." % [round_number, active_player, ", ".join(drawn_names)]
		m.log.append(draw_msg)
		notices.append(draw_msg)
	if "a-tempting-target" in drawn:
		m.tactical_tempting_target_pending = {"owner": active_player, "selector": 3 - active_player}
		notices.append("A Tempting Target drawn: Player %d must choose a central or expansion objective for Player %d." % [3 - active_player, active_player])
	return notices

static func needs_tactical_end_turn_discard(s: Dictionary) -> bool:
	if not enabled(s) or secondary_mode(s) != MissionDeck.MODE_TACTICAL: return false
	if int(s.get("test_winner", 0)) != 0 or str(s.get("phase", "")) != "end_turn": return false
	if int(s.get("round", 1)) == 5 and int(s.get("active", 1)) != int(s.get("first_player", 1)): return false
	var m: Dictionary = s.get("mission", {})
	if int(m.get("tactical_discard_resolved_turn", -1)) == int(s.get("turn", 0)): return false
	var active_player := int(s.get("active", 1))
	return not secondary_cards_for_player(s, active_player).is_empty()

static func open_tactical_end_turn_discard(s: Dictionary) -> bool:
	if not needs_tactical_end_turn_discard(s): return false
	s.mission.tactical_discard_pending = {"player": int(s.active), "turn": int(s.turn)}
	return true

static func _within_central(s: Dictionary, squad: int) -> bool:
	for objective: Dictionary in s.mission.objectives:
		if objective.get("role", "") != "central": continue
		for model: int in G.alive(s, squad):
			if Objectives.in_range(s.units[model], objective): return true
	return false

static func _within_any_objective(s: Dictionary, squad: int) -> bool:
	for objective: Dictionary in s.mission.objectives:
		for model: int in G.alive(s, squad):
			if Objectives.in_range(s.units[model], objective): return true
	return false

static func _turn_losses(s: Dictionary) -> Dictionary:
	var result := {1: 0, 2: 0}
	var lost_central := {1: [], 2: []}
	for player in [1, 2]:
		for squad: int in s.mission.turn_start_alive.get(player, []):
			if G.alive(s, squad).is_empty():
				result[player] += 1
				if squad in s.mission.turn_start_central.get(player, []): lost_central[player].append(squad)
	return {"units": result, "central": lost_central}

static func apply(s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> String:
	var m: Dictionary = s.mission
	match selected.action:
		"mission-force-disposition":
			if not bool(m.get("sealed_force_disposition_reveal", false)) or m.stage not in ["force-disposition-p1", "force-disposition-p2", "force-disposition-sealed"]: return "Sealed Force Disposition selection is not active."
			var selected_disposition := str(selected.get("value", ""))
			if m.stage == "force-disposition-sealed":
				if player not in [1, 2]: return "Choose a valid player."
				if selected_disposition not in available_force_dispositions(s, player): return "Choose an available Force Disposition from this roster's detachment."
				if not m.get("sealed_force_disposition_choices", null) is Dictionary: m.sealed_force_disposition_choices = {}
				if m.sealed_force_disposition_choices.has(player) or m.sealed_force_disposition_choices.has(str(player)): return "Player %d already sealed a Force Disposition." % player
				m.sealed_force_disposition_choices[player] = selected_disposition
				if m.sealed_force_disposition_choices.size() == 2:
					var selection_error := _reveal_force_disposition_defaults(s, m.sealed_force_disposition_choices)
					if not selection_error.is_empty(): return selection_error
			else:
				var selecting_player := 1 if m.stage == "force-disposition-p1" else 2
				if selected_disposition not in available_force_dispositions(s, selecting_player): return "Choose an available Force Disposition from this roster's detachment."
				if player != selecting_player: return "This sealed choice belongs to Player %d." % selecting_player
				if not m.get("sealed_force_disposition_choices", null) is Dictionary: m.sealed_force_disposition_choices = {}
				m.sealed_force_disposition_choices[selecting_player] = selected_disposition
				if selecting_player == 1:
					m.stage = "force-disposition-p2"
				else:
					var selected_dispositions: Dictionary = m.sealed_force_disposition_choices
					var selection_error := _reveal_force_disposition_defaults(s, selected_dispositions)
					if not selection_error.is_empty(): return selection_error
		"mission-terrain":
			var die := roll(roller)
			if die < 1 or die > 6: return "Invalid mission die."
			terrain(s, die == 6, str(m.get("terrain_layout", DEFAULT_TERRAIN_LAYOUT)))
			m.terrain_die = die
			if secondary_mode(s) == MissionDeck.MODE_FIXED and player_has_secondary(s, 1, "a-tempting-target"):
				m.stage = "tempting-target-p1"
			elif secondary_mode(s) == MissionDeck.MODE_FIXED and player_has_secondary(s, 2, "a-tempting-target"):
				m.stage = "tempting-target-p2"
			else:
				m.stage = "roles-roll"
		"mission-tempting-target":
			var target_owner := 1 if m.stage == "tempting-target-p1" else 2 if m.stage == "tempting-target-p2" else 0
			if target_owner not in [1, 2]: return "Tempting Target selection is not active."
			var target_name := str(selected.get("value", ""))
			var target_is_eligible := false
			for objective: Dictionary in m.objectives:
				if str(objective.get("name", "")) == target_name and str(objective.get("role", "")) in ["central", "expansion"]:
					target_is_eligible = true
					break
			if not target_is_eligible: return "Choose a central or expansion objective for A Tempting Target."
			if not m.get("tempting_targets", null) is Dictionary: m.tempting_targets = {}
			m.tempting_targets[target_owner] = target_name
			m.log.append("Player %d selected %s as Player %d's Tempting Target." % [player, target_name, target_owner])
			if m.stage == "tempting-target-p1" and secondary_mode(s) == MissionDeck.MODE_FIXED and player_has_secondary(s, 2, "a-tempting-target"):
				m.stage = "tempting-target-p2"
			else:
				m.stage = "roles-roll"
		"mission-tactical-tempting-target":
			var pending_target: Variant = m.get("tactical_tempting_target_pending", {})
			if not pending_target is Dictionary or pending_target.is_empty(): return "Tactical Tempting Target selection is not active."
			var selector := int(pending_target.get("selector", -1))
			var target_owner := int(pending_target.get("owner", 1))
			if player != selector: return "This Tempting Target choice belongs to Player %d." % selector
			var target_name := str(selected.get("value", ""))
			var target_is_eligible := false
			for objective: Dictionary in m.objectives:
				if str(objective.get("name", "")) == target_name and str(objective.get("role", "")) in ["central", "expansion"]:
					target_is_eligible = true
					break
			if not target_is_eligible: return "Choose a central or expansion objective for A Tempting Target."
			if not m.get("tempting_targets", null) is Dictionary: m.tempting_targets = {}
			m.tempting_targets[target_owner] = target_name
			m.tactical_tempting_target_pending = {}
			m.log.append("Player %d selected %s as Player %d's Tempting Target." % [player, target_name, target_owner])
		"mission-new-orders":
			if secondary_mode(s) != MissionDeck.MODE_TACTICAL or str(s.get("phase", "")) != "command" or player != int(s.get("active", 0)):
				return "New Orders can only be used during your Command phase in Tactical Missions."
			if int(s.get("cp", {}).get(player, 0)) < 1:
				return "New Orders requires 1 CP."
			var card_id := str(selected.get("value", ""))
			var decks: Dictionary = m.get("tactical_decks", {})
			var deck: Dictionary = decks.get(player, decks.get(str(player), {}))
			var checker := func(cid: String, rnd: int) -> bool:
				return _tactical_card_eligible(s, player, cid, rnd)
			var res := MissionDeck.apply_new_orders(deck, card_id, int(s.get("round", 1)), checker)
			if not str(res.get("error", "")).is_empty(): return str(res.error)
			decks[player] = deck
			m.tactical_decks = decks
			s.cp[player] = int(s.cp[player]) - 1
			var drawn_names: Array[String] = []
			for c: Variant in res.get("drawn", []): drawn_names.append(str(SECONDARY_CARD_NAMES.get(str(c), str(c))))
			m.log.append("Player %d spent 1 CP on New Orders: replaced %s with %s." % [player, str(SECONDARY_CARD_NAMES.get(card_id, card_id)), ", ".join(drawn_names) if not drawn_names.is_empty() else "none"])
			if "a-tempting-target" in res.get("drawn", []):
				m.tactical_tempting_target_pending = {"owner": player, "selector": 3 - player}
		"mission-tactical-discard":
			var pending_discard: Variant = m.get("tactical_discard_pending", {})
			if not pending_discard is Dictionary or pending_discard.is_empty(): return "Tactical discard is not active."
			var discard_player := int(pending_discard.get("player", -1))
			if player != discard_player: return "This Tactical discard choice belongs to Player %d." % discard_player
			var card_id := str(selected.get("value", ""))
			var decks: Dictionary = m.get("tactical_decks", {})
			var deck: Dictionary = decks.get(player, decks.get(str(player), {}))
			if not MissionDeck.discard_active_card(deck, card_id):
				return "Select an active Tactical Secondary card to discard."
			if int(deck.get("discarded_for_cp_turn", -1)) != int(s.get("turn", 0)):
				deck["discarded_for_cp_turn"] = int(s.get("turn", 0))
				s.cp[player] = int(s.cp.get(player, 0)) + 1
			decks[player] = deck
			m.tactical_decks = decks
			m.tactical_discard_pending = {}
			m.tactical_discard_resolved_turn = int(s.get("turn", 0))
			m.log.append("Player %d discarded %s for +1 CP." % [player, str(SECONDARY_CARD_NAMES.get(card_id, card_id))])
		"mission-tactical-keep":
			var pending_keep: Variant = m.get("tactical_discard_pending", {})
			if not pending_keep is Dictionary or pending_keep.is_empty(): return "Tactical discard is not active."
			var keep_player := int(pending_keep.get("player", -1))
			if player != keep_player: return "This Tactical choice belongs to Player %d." % keep_player
			m.tactical_discard_pending = {}
			m.tactical_discard_resolved_turn = int(s.get("turn", 0))
		"mission-roles", "mission-first":
			var one := roll(roller)
			var two := roll(roller)
			if one < 1 or one > 6 or two < 1 or two > 6: return "Invalid mission dice."
			m.log.append("%s roll-off: P1 %d / P2 %d%s" % ["First turn" if selected.action == "mission-first" else "Roles", one, two, " (tie; roll again)" if one == two else ""])
			if one == two: return ""
			var winner := 1 if one > two else 2
			if selected.action == "mission-roles":
				m.roll_winner = winner
				m.stage = "roles-choice"
			else:
				s.first_player = winner
				s.active = winner
				s.phase = "pre_battle"
				m.stage = "battle"
				ScoutMoves.begin(s)
		"mission-side":
			m.attacker = selected.target
			m.defender = 3 - selected.target
			m.stage = "battle-ready"
			preview(s)
		"mission-ready":
			m.battle_ready[player] = selected.target == 1
			if m.battle_ready.size() == 2: m.stage = "formations"
		_: return "Unknown mission choice."
	return ""

static func preview(s: Dictionary) -> void:
	var map_spec := deployment_map_spec(deployment_map_id(s))
	var zones: Dictionary = s.get("mission", {}).get("deployment_zones", {"attacker": map_spec.attacker_zone, "defender": map_spec.defender_zone})
	var wall_polygons: Array[PackedVector2Array] = []
	var wall_bounds: Array[Rect2] = []
	var terrain_value: Variant = s.get("terrain", {})
	if terrain_value is Dictionary:
		var terrain_dict: Dictionary = terrain_value
		var areas_value: Variant = terrain_dict.get("areas", [])
		if areas_value is Array:
			var areas_list: Array = areas_value
			for area_var: Variant in areas_list:
				if not area_var is Dictionary:
					continue
				var area_dict: Dictionary = area_var
				var features_value: Variant = area_dict.get("features", [])
				if not features_value is Array:
					continue
				var features_list: Array = features_value
				for feature_var: Variant in features_list:
					if not feature_var is Dictionary:
						continue
					var feature_dict: Dictionary = feature_var
					if not bool(feature_dict.get("blocks_end", false)):
						continue
					var poly: PackedVector2Array = T._feature_polygon(feature_dict)
					if poly.size() < 3:
						continue
					var bounds := Rect2(poly[0], Vector2.ZERO)
					for point: Vector2 in poly:
						bounds = bounds.expand(point)
					wall_polygons.append(poly)
					wall_bounds.append(bounds.grow(3.5))
	for player: int in [1, 2]:
		var zone: Variant = zones.get("attacker" if player == s.mission.attacker else "defender", map_spec.attacker_zone if player == s.mission.attacker else map_spec.defender_zone)
		var z_bounds := DeploymentGeometry.zone_bounds(zone)
		var anchors: Array[Vector2] = []
		var anchor_y := z_bounds.position.y + 0.5
		while anchor_y <= z_bounds.end.y - 0.5:
			var anchor_x := z_bounds.position.x + 0.5
			while anchor_x <= z_bounds.end.x - 0.5:
				var anchor_point := Vector2(anchor_x, anchor_y)
				if DeploymentGeometry.point_in_zone(anchor_point, zone, 0.0):
					anchors.append(anchor_point)
				anchor_x += 2.0
			anchor_y += 2.0
		if anchors.is_empty():
			anchors.append(z_bounds.get_center())
		var squads: Array[int] = []
		for squad: int in s.squads:
			if int(s.squads[squad].owner) == player:
				squads.append(squad)
		squads.sort()
		var placed_models: Array[int] = []
		var anchor_cursor := 0
		for index in range(squads.size()):
			var squad: int = squads[index]
			var ids: Array[int] = G.alive(s, squad)
			ids.sort()
			if ids.is_empty():
				continue
			var max_radius := 0.63
			var max_pair_radius := 1.26
			var radii: Array[float] = []
			for id: int in ids:
				var radius := float(s.units[id].get("radius", 0.63))
				radii.append(radius)
				max_pair_radius = maxf(max_pair_radius, radius * 2.0)
			var spacing := maxf(1.4, max_pair_radius + 0.15)
			var base_columns := clampi(ceili(sqrt(float(ids.size()))), 1, ids.size())
			var column_options: Array[int] = []
			for raw_columns: int in [base_columns, mini(ids.size(), base_columns * 2), mini(ids.size(), base_columns + 2), mini(ids.size(), ceili(float(ids.size()) / 2.0)), ids.size()]:
				var column_choice := clampi(raw_columns, 1, ids.size())
				if column_choice not in column_options:
					column_options.append(column_choice)
			var original_positions: Array[Vector2] = []
			for id: int in ids:
				original_positions.append(Vector2(s.units[id].position))
			var found := false
			var start_anchor := anchor_cursor % anchors.size()
			for anchor_offset in range(anchors.size()):
				if found:
					break
				var anchor: Vector2 = anchors[(start_anchor + anchor_offset) % anchors.size()]
				for trial_columns: int in column_options:
					if found:
						break
					var columns := trial_columns
					var rows := ceili(float(ids.size()) / float(columns))
					var candidate_positions: Array[Vector2] = []
					for j in range(ids.size()):
						var column := j % columns
						var row := floori(float(j) / float(columns))
						var x_offset := (float(column) - float(columns - 1) * 0.5) * spacing
						var y_offset := (float(row) - float(rows - 1) * 0.5) * spacing
						candidate_positions.append(anchor + Vector2(x_offset, y_offset))
					var valid := true
					for j in range(ids.size()):
						var id: int = ids[j]
						var point: Vector2 = candidate_positions[j]
						s.units[id].position = point
						if not DeploymentGeometry.fits_inside_zone(s.units[id], zone, 0.001):
							valid = false
							break
						for wall_index in range(wall_polygons.size()):
							if not wall_bounds[wall_index].has_point(point):
								continue
							if BaseGeometry.overlaps_polygon(s.units[id], wall_polygons[wall_index], 0.001):
								valid = false
								break
						if not valid:
							break
						var candidate_overlaps := false
						for placed_id: int in placed_models:
							if BaseGeometry.overlaps(s.units[id], s.units[placed_id], 0.001):
								candidate_overlaps = true
								break
						if candidate_overlaps:
							valid = false
							break
					if valid and G.coherent(s, squad):
						for id: int in ids:
							placed_models.append(id)
						anchor_cursor = (start_anchor + anchor_offset + 1) % anchors.size()
						found = true
						break
					for j in range(ids.size()):
						s.units[ids[j]].position = original_positions[j]

static func award(s: Dictionary, player: int, source: String, requested: int, timing: String, card: String = "", apply_card_cap: bool = true) -> int:
	var m: Dictionary = s.mission
	var key := "%d:%d:%s" % [s.round, player, source]
	var amount := mini(requested, 45 - int(m[source][player]))
	# Event Companion FAQ: end-of-battle VP is outside the per-round scoring cap.
	if timing != "end battle": amount = mini(amount, 15 - int(m.round_points.get(key, 0)))
	if not card.is_empty():
		if not m.cards[player].has(card): m.cards[player][card] = 0
		if apply_card_cap:
			amount = mini(amount, 20 - int(m.cards[player][card]))
	amount = maxi(0, amount)
	m[source][player] += amount
	m.round_points[key] = int(m.round_points.get(key, 0)) + amount
	if not card.is_empty(): m.cards[player][card] += amount
	m.scores[player] += amount
	if amount > 0: m.log.append("Round %d P%d %s: +%d %s VP%s" % [s.round, player, timing, amount, source, " (" + card + ")" if not card.is_empty() else ""])
	return amount

static func controlled(s: Dictionary, player: int) -> int:
	var result := 0
	for objective: Dictionary in s.mission.objectives:
		if objective.controller == player: result += 1
	return result

static func primary_control(s: Dictionary) -> int:
	var result := 0
	var home := false
	var role := "attacker" if s.active == s.mission.attacker else "defender"
	for objective: Dictionary in s.mission.objectives:
		if objective.controller == s.active and objective.role == role: home = true
	for objective: Dictionary in s.mission.objectives:
		if objective.controller == s.active: result += 3 + (2 if home and objective.role != role else 0)
	return result

static func controlled_non_home(s: Dictionary, player: int) -> int:
	var result := 0
	var home_role := "attacker" if player == s.mission.attacker else "defender"
	for objective: Dictionary in s.mission.objectives:
		if objective.controller == player and objective.role != home_role: result += 1
	return result

static func controlled_central(s: Dictionary, player: int) -> int:
	return controlled_role(s, player, "central")

static func controlled_expansion(s: Dictionary, player: int) -> int:
	return controlled_role(s, player, "expansion")

static func controlled_role(s: Dictionary, player: int, role: String) -> int:
	var result := 0
	for objective: Dictionary in s.mission.objectives:
		if objective.controller == player and str(objective.get("role", "")) == role: result += 1
	return result

static func controlled_excluding_home_objectives(s: Dictionary, player: int) -> int:
	var result := 0
	for objective: Dictionary in s.mission.objectives:
		if objective.controller == player and str(objective.get("role", "")) not in ["attacker", "defender"]: result += 1
	return result

static func _primary_checkpoint(s: Dictionary) -> bool:
	return s.round >= 2 and ((s.phase == "command" and s.round < 5) or (s.phase == "end_turn" and s.round == 5))

static func _reveal_force_disposition_defaults(s: Dictionary, selected_dispositions: Dictionary) -> String:
	if selected_dispositions.size() != 2: return "Both players must lock a Force Disposition before the matchup can be revealed."
	var dispositions := {}
	var disposition_names := {}
	var primary_ids := {}
	var primary_names := {}
	var actions_by_player := {1: [], 2: []}
	var actions: Array[String] = []
	for player in [1, 2]:
		var disposition := str(selected_dispositions.get(player, selected_dispositions.get(str(player), "")))
		if disposition not in available_force_dispositions(s, player): return "Choose an available Force Disposition for both players' selected detachments."
		dispositions[player] = disposition
		disposition_names[player] = str(FORCE_DISPOSITIONS[disposition])
	for player in [1, 2]:
		var primary := default_primary_mission(str(dispositions[player]), str(dispositions[3 - player]))
		if not PRIMARY_MISSIONS.has(primary): return "This Force Disposition matchup has no supported primary default."
		primary_ids[player] = primary
		primary_names[player] = str(PRIMARY_MISSIONS[primary].name)
		actions_by_player[player].append_array(actions_for_primary(primary))
		for action_id: String in actions_by_player[player]:
			if action_id not in actions: actions.append(action_id)
	var mission: Dictionary = s.mission
	mission.force_dispositions = dispositions
	mission.force_disposition_names = disposition_names
	mission.primary_ids = primary_ids
	mission.primary_names = primary_names
	mission.primary_overrides = {1: false, 2: false}
	mission.primary_selection_modes = {1: "force-disposition-default", 2: "force-disposition-default"}
	mission.primary_selection_mode = "force-disposition-default"
	mission.primary_id = str(primary_ids[1])
	mission.name = "%s / %s" % [str(primary_names[1]), str(primary_names[2])] if primary_ids[1] != primary_ids[2] else str(primary_names[1])
	mission.actions = actions
	mission.actions_by_player = actions_by_player
	mission.sealed_force_disposition_choices = {}
	mission.stage = "terrain"
	mission.log.append("Both players locked their Force Dispositions. The matchup primary cards are revealed.")
	_apply_primary_twist(s)
	if s.get("saved_army_setup", null) is Dictionary:
		var setup_options: Dictionary = s.saved_army_setup.get("options", {})
		setup_options.force_dispositions = dispositions.duplicate(true)
		setup_options.primary_missions = mission.primary_ids.duplicate(true)
		setup_options.primary_overrides = {1: false, 2: false}
		setup_options.sealed_force_disposition_reveal = false
	if s.get("match_manifest", null) is Dictionary:
		var manifest: Dictionary = s.match_manifest
		manifest.force_dispositions = dispositions.duplicate(true)
		manifest.primary_mission = str(mission.primary_ids[1])
		manifest.primary_missions = mission.primary_ids.duplicate(true)
		manifest.primary_overrides = {1: false, 2: false}
		manifest.primary_selection_modes = {1: "force-disposition-default", 2: "force-disposition-default"}
		manifest.primary_selection_mode = "force-disposition-default"
		manifest.sealed_force_disposition_reveal = true
		if s.saved_army_setup is Dictionary: manifest.saved_armies = s.saved_army_setup.duplicate(true)
		s.pack_hash = var_to_str(manifest).sha256_text()
	return ""

static func _apply_primary_twist(s: Dictionary) -> void:
	var mission: Dictionary = s.get("mission", {})
	var twist_id := MissionTwists.active_twist(s)
	if twist_id not in ["mirrored-world", "scrambled-communications"]:
		return
	var primary_ids: Dictionary = mission.get("primary_ids", {1: "battlefield-dominance", 2: "battlefield-dominance"})
	var p1 := str(primary_ids.get(1, primary_ids.get("1", "battlefield-dominance")))
	var p2 := str(primary_ids.get(2, primary_ids.get("2", "battlefield-dominance")))
	if twist_id == "mirrored-world":
		primary_ids = {1: p1, 2: p1}
		mission.log.append("Twist â€” Mirrored World: both players use %s." % str(PRIMARY_MISSIONS[p1].name))
	elif twist_id == "scrambled-communications":
		primary_ids = {1: p2, 2: p1}
		mission.log.append("Twist â€” Scrambled Communications: players swapped Primary Missions (P1 %s Â· P2 %s)." % [str(PRIMARY_MISSIONS[p2].name), str(PRIMARY_MISSIONS[p1].name)])
	var new_names := {1: str(PRIMARY_MISSIONS[primary_ids[1]].name), 2: str(PRIMARY_MISSIONS[primary_ids[2]].name)}
	var actions_by_player := {1: [], 2: []}
	var actions: Array[String] = []
	for owner in [1, 2]:
		actions_by_player[owner].append_array(actions_for_primary(str(primary_ids[owner])))
		for action_id: String in actions_by_player[owner]:
			if action_id not in actions: actions.append(action_id)
	mission.primary_ids = primary_ids
	mission.primary_names = new_names
	mission.primary_id = str(primary_ids[1])
	mission.name = "%s / %s" % [new_names[1], new_names[2]] if primary_ids[1] != primary_ids[2] else str(new_names[1])
	mission.actions = actions
	mission.actions_by_player = actions_by_player

const MARKER_STORES := ["trapped", "decoyed", "triangulated", "intel_markers", "link_markers", "locate_markers", "consecrated"]


static func _marker_objective_index(entry: Variant) -> int:
	if entry is Dictionary:
		return int((entry as Dictionary).get("objective", -1))
	return int(entry)


static func _marker_objectives(s: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	var m: Dictionary = s.mission
	for store: String in MARKER_STORES:
		var by_player: Variant = m.get(store, {})
		if not by_player is Dictionary:
			continue
		var markers: Variant = (by_player as Dictionary).get(player, (by_player as Dictionary).get(str(player), []))
		if markers is Array:
			for entry: Variant in markers:
				var idx := _marker_objective_index(entry)
				if idx >= 0 and idx not in result:
					result.append(idx)
	return result


static func _marker_count_for(s: Dictionary, player: int) -> int:
	var total := 0
	var m: Dictionary = s.mission
	for store: String in MARKER_STORES:
		var by_player: Variant = m.get(store, {})
		if by_player is Dictionary:
			var markers: Variant = (by_player as Dictionary).get(player, (by_player as Dictionary).get(str(player), []))
			if markers is Array:
				total += (markers as Array).size()
	return total


static func _newly_controlled_count(s: Dictionary, player: int) -> int:
	var m: Dictionary = s.mission
	var prev: Array = m.get("turn_start_objective_controllers", [])
	var objs: Array = m.get("objectives", [])
	var home_role := "attacker" if player == int(m.get("attacker", 1)) else "defender"
	var result := 0
	for idx in range(mini(prev.size(), objs.size())):
		var obj: Dictionary = objs[idx]
		if int(obj.get("controller", 0)) == player and int(prev[idx]) != player and str(obj.get("role", "")) != home_role:
			result += 1
	return result


static func _enemy_started_on_objectives_destroyed(s: Dictionary, opponent: int) -> bool:
	for squad: int in s.mission.turn_start_objective_units.get(opponent, []):
		if s.squads.has(squad) and G.alive(s, squad).is_empty():
			return true
	return false


static func _sole_opponent_marker_condition(s: Dictionary, player: int, opponent: int) -> bool:
	if _marker_count_for(s, opponent) != 1:
		return false
	var marked := _marker_objectives(s, opponent)
	if marked.is_empty():
		return false
	var objective: Dictionary = s.mission.objectives[marked[0]]
	var friendly_inside := false
	var enemy_inside := false
	for model: int in s.units:
		var unit: Dictionary = s.units[model]
		if int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
			continue
		if not Objectives.in_range(unit, objective):
			continue
		if int(unit.get("owner", -1)) == player:
			friendly_inside = true
		elif int(unit.get("owner", -1)) == opponent:
			enemy_inside = true
	return friendly_inside and not enemy_inside


static func _ensure_locate_markers(s: Dictionary, player: int) -> void:
	var m: Dictionary = s.mission
	if not m.get("locate_markers", null) is Dictionary:
		m.locate_markers = {1: [], 2: []}
	if not (m.locate_markers.get(player, []) as Array).is_empty():
		return
	var zones: Dictionary = s.get("deployment", {}).get("zones", {})
	var zone: Variant = zones.get(player, zones.get(str(player), null))
	var placed: Array = []
	for idx in range(m.get("objectives", []).size()):
		if placed.size() >= 5:
			break
		var objective: Dictionary = m.objectives[idx]
		var center := Vector2(objective.get("position", Vector2.ZERO))
		if objective.get("bounds", null) is Rect2:
			center = (objective.bounds as Rect2).get_center()
		if zone != null and DeploymentGeometry.point_in_zone(center, zone):
			continue
		placed.append(idx)
	m.locate_markers[player] = placed


static func _sole_own_marker_scores(s: Dictionary, player: int) -> bool:
	var m: Dictionary = s.mission
	var markers: Array = m.get("locate_markers", {}).get(player, m.get("locate_markers", {}).get(str(player), []))
	if markers.size() != 1:
		return false
	var objective: Dictionary = m.objectives[int(markers[0])]
	var friendly_inside := false
	var enemy_inside := false
	for model: int in s.units:
		var unit: Dictionary = s.units[model]
		if int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
			continue
		if not Objectives.in_range(unit, objective):
			continue
		if int(unit.get("owner", -1)) == player:
			friendly_inside = true
		else:
			enemy_inside = true
	return friendly_inside and not enemy_inside


static func _condemned_squads(s: Dictionary, player: int, opponent: int) -> Array:
	var m: Dictionary = s.mission
	if not m.get("condemned", null) is Dictionary:
		m.condemned = {1: {}, 2: {}}
	var record: Dictionary = m.condemned.get(player, m.condemned.get(str(player), {}))
	if int(record.get("turn", -1)) == int(s.turn) and record.get("squads", null) is Array:
		return record.squads
	var selected: Array = []
	for squad: int in m.turn_start_objective_units.get(opponent, []):
		if selected.size() >= 3:
			break
		if s.squads.has(squad) and not G.alive(s, squad).is_empty() and squad not in selected:
			selected.append(squad)
	if selected.is_empty():
		for squad2: int in s.squads:
			if int(s.squads[squad2].get("owner", -1)) == opponent and not G.alive(s, squad2).is_empty():
				selected.append(squad2)
				break
	m.condemned[player] = {"turn": int(s.turn), "squads": selected}
	return selected


static func _place_consecration(s: Dictionary, player: int, opponent: int, losses: Dictionary) -> void:
	# Exact attribution via the destruction ledger: each distinct friendly
	# killer squad this turn that destroyed an enemy unit and was within
	# range of an objective at kill time consecrates one such objective.
	var m: Dictionary = s.mission
	if not m.get("consecrated", null) is Dictionary:
		m.consecrated = {1: [], 2: []}
	var consecrated: Array = m.consecrated.get(player, m.consecrated.get(str(player), []))
	var home_role := "attacker" if player == int(m.get("attacker", 1)) else "defender"
	var killer_squads: Array[int] = []
	for entry: Dictionary in s.get("destruction_ledger", []):
		if int(entry.get("turn", -1)) != int(s.turn):
			continue
		if int(entry.get("victim_owner", -1)) != opponent or int(entry.get("killer_owner", -1)) != player:
			continue
		var killer_squad := int(entry.get("killer_squad", -1))
		if killer_squad < 0 or killer_squad in killer_squads:
			continue
		killer_squads.append(killer_squad)
		for obj_var: Variant in entry.get("killer_objectives", []):
			var obj_idx := int(obj_var)
			if obj_idx < 0 or obj_idx >= m.objectives.size() or obj_idx in consecrated:
				continue
			if str(m.objectives[obj_idx].get("role", "")) == home_role:
				continue
			consecrated.append(obj_idx)
			break
	m.consecrated[player] = consecrated


static func _score_primary(s: Dictionary, losses: Dictionary) -> void:
	var m: Dictionary = s.mission
	var player: int = s.active
	var p := primary_id(s, player)
	var opponent := 3 - player
	var non_home := controlled_non_home(s, player)
	match p:
		"battlefield-dominance":
			if _primary_checkpoint(s): award(s, player, "primary", primary_control(s), s.phase)
			if s.phase == "end_turn" and s.round <= 2 and controlled(s, player) > controlled(s, opponent): award(s, player, "primary", 2, "end turn")
		"unstoppable-force":
			if s.phase == "end_turn":
				if int(losses.units[opponent]) > 0: award(s, player, "primary", 3, "end turn")
				if controlled_excluding_home_objectives(s, player) > 0: award(s, player, "primary", 3, "end turn")
				var prev_controllers: Array = m.get("turn_start_objective_controllers", [])
				var objs: Array = m.get("objectives", [])
				var captured_from_opponent := false
				for obj_idx in range(mini(prev_controllers.size(), objs.size())):
					if int(prev_controllers[obj_idx]) == opponent and int(objs[obj_idx].get("controller", 0)) == player:
						captured_from_opponent = true
						break
				if captured_from_opponent: award(s, player, "primary", 4, "end turn")
		"meatgrinder":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", 4, s.phase)
			if s.phase == "end_turn":
				if int(losses.units[opponent]) > 0: award(s, player, "primary", 3, "end turn")
				if s.round >= 2 and int(losses.units[opponent]) > int(m.last_turn_losses.get(player, 0)): award(s, player, "primary", 5, "end turn")
				if s.round >= 2 and _controls_home(s, player, opponent): award(s, player, "primary", 5, "end turn")
		"destroyers-wrath":
			if _primary_checkpoint(s):
				if non_home > 0: award(s, player, "primary", 4, s.phase)
				if controlled(s, player) > controlled(s, opponent): award(s, player, "primary", 6, s.phase)
			if s.phase == "end_turn":
				if int(losses.units[opponent]) > 0: award(s, player, "primary", 3, "end turn")
				if s.round >= 2 and int(losses.units[opponent]) > int(m.last_turn_losses.get(player, 0)): award(s, player, "primary", 4, "end turn")
		"outmanoeuvre":
			if s.phase == "command" and s.round in [2, 3] and non_home > 0: award(s, player, "primary", non_home * 5, s.phase)
			if s.phase == "end_turn":
				if _controls_home(s, player, opponent): award(s, player, "primary", 10, "end turn")
				if s.round == 1 and non_home > 0: award(s, player, "primary", non_home * 4, "end turn")
				if s.round >= 4 and non_home > 0: award(s, player, "primary", non_home * 6, "end turn")
		"immovable-object":
			if s.phase == "end_turn" and controlled_central(s, player) > 0: award(s, player, "primary", 3, "end turn")
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 5, s.phase)
		"delaying-action":
			if s.phase == "end_turn":
				award(s, player, "primary", int(losses.units[opponent]) * 2, "end turn")
				if s.round >= 2 and controlled_central(s, player) > 0 and controlled_expansion(s, player) > 0: award(s, player, "primary", 3, "end turn")
			if _primary_checkpoint(s) and controlled_excluding_home_objectives(s, player) > 0: award(s, player, "primary", 4, s.phase)
		"inescapable-dominion":
			if s.phase == "end_turn" and controlled(s, player) >= 3: award(s, player, "primary", 4, "end turn")
			if _primary_checkpoint(s):
				if controlled(s, player) >= 2: award(s, player, "primary", 5, s.phase)
				if controlled(s, player) > controlled(s, opponent): award(s, player, "primary", 4, s.phase)
		"sabotage":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", 4, s.phase)
			if s.phase == "end_turn":
				for record: Dictionary in m.sabotage_committed_units.get(player, []):
					if int(record.get("turn", -1)) != int(s.turn): continue
					var squad := int(record.get("squad", -1))
					if not s.squads.has(squad): continue
					award(s, player, "primary", 3, "end turn")
					if _unit_within_enemy_territory_objective(s, squad, player): award(s, player, "primary", 2, "end turn")
		"reconnaissance-sweep":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", 3, s.phase)
			if s.phase == "end_turn":
				var quarters_present := quarters(s, player, false)
				award(s, player, "primary", 6 if quarters_present >= 4 else 3 if quarters_present >= 3 else 0, "end turn")
				award(s, player, "primary", int(losses.units[opponent]), "end turn")
		"secure-asset":
			if _primary_checkpoint(s):
				if non_home > 0: award(s, player, "primary", 4, s.phase)
				if controlled(s, player) >= 3: award(s, player, "primary", 4, s.phase)
			if s.phase == "end_turn":
				if int(m.asset_secured_turn.get(player, -1)) == int(s.turn): award(s, player, "primary", 4, "end turn")
			var central_losses: Array = losses.central.get(opponent, [])
			if s.phase == "end_turn" and not central_losses.is_empty(): award(s, player, "primary", 2, "end turn")
		"determined-acquisition":
			if _primary_checkpoint(s):
				var in_opp_territory := 0
				for objective: Dictionary in m.objectives:
					if int(objective.get("controller", 0)) == player and _objective_in_territory(s, objective, opponent):
						in_opp_territory += 1
				award(s, player, "primary", controlled(s, player) * 3 + in_opp_territory * 3, s.phase)
			if s.phase == "end_turn":
				award(s, player, "primary", _newly_controlled_count(s, player) * 2, "end turn")
		"purge-and-secure":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
			if s.phase == "end_turn":
				# Exact attribution via the destruction ledger: (a) enemy that
				# started the turn within range of an objective was destroyed,
				# or (b) a friendly unit within range of an objective at kill
				# time destroyed an enemy unit this turn.
				var purge_hit := _enemy_started_on_objectives_destroyed(s, opponent)
				if not purge_hit:
					for entry: Dictionary in s.get("destruction_ledger", []):
						if int(entry.get("turn", -1)) == int(s.turn) and int(entry.get("victim_owner", -1)) == opponent and int(entry.get("killer_owner", -1)) == player and not (entry.get("killer_objectives", []) as Array).is_empty():
							purge_hit = true
							break
				if purge_hit: award(s, player, "primary", 3, "end turn")
				award(s, player, "primary", _newly_controlled_count(s, player) * 3, "end turn")
		"punishment":
			if _primary_checkpoint(s):
				_condemned_squads(s, player, opponent)
				if non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
				if controlled(s, player) > controlled(s, opponent): award(s, player, "primary", 5, s.phase)
			if s.phase == "end_turn":
				for condemned_squad: int in _condemned_squads(s, player, opponent):
					if s.squads.has(condemned_squad) and G.alive(s, condemned_squad).is_empty():
						award(s, player, "primary", 5, "end turn")
						break
		"consecrate":
			if _primary_checkpoint(s):
				if non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
				if controlled(s, player) > controlled(s, opponent): award(s, player, "primary", 4, s.phase)
			if s.phase == "end_turn":
				_place_consecration(s, player, opponent, losses)
				var consecrated_count: int = (m.get("consecrated", {}).get(player, []) as Array).size()
				award(s, player, "primary", 6 if consecrated_count >= 3 else 3 if consecrated_count >= 1 else 0, "end turn")
		"death-trap":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
			if s.phase == "end_turn":
				var trapped_now := 0
				for entry: Variant in (m.get("trapped", {}).get(player, []) as Array):
					if entry is Dictionary and int((entry as Dictionary).get("turn", -1)) == int(s.turn):
						trapped_now += 1
				if trapped_now > 0: award(s, player, "primary", trapped_now * 5, "end turn")
				if trapped_now > 0 and _enemy_started_on_objectives_destroyed(s, opponent): award(s, player, "primary", 3, "end turn")
		"smoke-and-mirrors":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
			if s.phase == "end_turn":
				var decoy_points := 0
				for obj_idx: int in _marker_objectives(s, player):
					var decoyed_obj: Dictionary = m.objectives[obj_idx]
					decoy_points += 2 + (2 if _objective_in_territory(s, decoyed_obj, opponent) else 0)
				if decoy_points > 0: award(s, player, "primary", decoy_points, "end turn")
		"locate-and-deny":
			_ensure_locate_markers(s, player)
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
			if s.phase == "end_turn":
				if _enemy_started_on_objectives_destroyed(s, opponent): award(s, player, "primary", 4, "end turn")
				if _sole_own_marker_scores(s, player): award(s, player, "primary", 4, "end turn")
		"triangulation":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
			if s.phase == "end_turn":
				var triangulated_count: int = (m.get("triangulated", {}).get(player, []) as Array).size()
				award(s, player, "primary", 10 if triangulated_count >= 3 else 6 if triangulated_count == 2 else 3 if triangulated_count == 1 else 0, "end turn")
		"surveil-the-foe":
			if _primary_checkpoint(s):
				if non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
				if controlled(s, player) > controlled(s, opponent): award(s, player, "primary", 4, s.phase)
			if s.phase == "end_turn":
				var surveilled_now: Array = []
				for record: Dictionary in (m.get("surveilled", {}).get(player, []) as Array):
					if int(record.get("turn", -1)) == int(s.turn):
						surveilled_now.append(int(record.get("squad", -1)))
				if not surveilled_now.is_empty():
					var opponent_marked := _marker_objectives(s, opponent)
					var all_marked := true
					for enemy_squad: int in surveilled_now:
						var marked := false
						for model: int in G.alive(s, enemy_squad):
							for obj_idx2: int in opponent_marked:
								if Objectives.in_range(s.units[model], m.objectives[obj_idx2]):
									marked = true
									break
							if marked: break
						if not marked:
							all_marked = false
							break
					if not all_marked: award(s, player, "primary", 4, "end turn")
				if _marker_count_for(s, opponent) == 0: award(s, player, "primary", 5, "end turn")
		"gather-intel":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
			if s.phase == "end_turn":
				if s.round == 1 and controlled_central(s, player) > 0: award(s, player, "primary", 6, "end turn")
				if s.round >= 2:
					var intel_now := 0
					for entry2: Variant in (m.get("intel_markers", {}).get(player, []) as Array):
						if entry2 is Dictionary and int((entry2 as Dictionary).get("turn", -1)) == int(s.turn):
							intel_now += 1
					if intel_now > 0: award(s, player, "primary", intel_now * 7, "end turn")
		"search-and-scour":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
			if s.phase == "end_turn":
				if controlled_central(s, player) > 0: award(s, player, "primary", 3, "end turn")
				if _enemy_started_on_objectives_destroyed(s, opponent): award(s, player, "primary", 2, "end turn")
		"vital-link":
			if _primary_checkpoint(s):
				if non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
				if controlled_central(s, player) > 0: award(s, player, "primary", 4, s.phase)
			if s.phase == "end_turn":
				var central_controlled := controlled_central(s, player)
				var link_points := central_controlled * 2
				for link_idx: int in _marker_objectives(s, player):
					if str(m.objectives[link_idx].get("role", "")) == "central" and int(m.objectives[link_idx].get("controller", 0)) == player:
						link_points += 1
				if link_points > 0: award(s, player, "primary", link_points, "end turn")
		"extract-relic":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
			if s.phase == "end_turn":
				if int(m.get("sensor_swept_turn", {}).get(player, -1)) == int(s.turn): award(s, player, "primary", 4, "end turn")
				if _enemy_started_on_objectives_destroyed(s, opponent): award(s, player, "primary", 3, "end turn")
				if _sole_opponent_marker_condition(s, player, opponent): award(s, player, "primary", 4, "end turn")
		"vanguard-operation":
			if _primary_checkpoint(s) and non_home > 0: award(s, player, "primary", non_home * 4, s.phase)
			if s.phase == "end_turn":
				var vanguard_now := false
				for record2: Dictionary in (m.get("vanguard_completed", {}).get(player, []) as Array):
					if int(record2.get("turn", -1)) == int(s.turn):
						vanguard_now = true
						break
				if vanguard_now: award(s, player, "primary", 4, "end turn")
				if int(losses.units.get(opponent, 0)) > 0: award(s, player, "primary", 2, "end turn")

static func _controls_home(s: Dictionary, player: int, owner: int) -> bool:
	var role := "attacker" if owner == s.mission.attacker else "defender"
	for objective: Dictionary in s.mission.objectives:
		if objective.role == role and objective.controller == player: return true
	return false

static func _unit_within_enemy_territory_objective(s: Dictionary, squad: int, player: int) -> bool:
	var opponent := 3 - player
	for objective: Dictionary in s.mission.objectives:
		if not _objective_in_territory(s, objective, opponent): continue
		for model: int in G.alive(s, squad):
			if Objectives.in_range(s.units[model], objective): return true
	return false

static func _territory_line_for_state(s: Dictionary) -> Dictionary:
	var line: Variant = deployment_map_spec(deployment_map_id(s)).get("territory_line", {})
	return line if line is Dictionary else {}

static func _objective_in_territory(s: Dictionary, objective: Dictionary, owner: int) -> bool:
	var zones: Dictionary = s.get("deployment", {}).get("zones", {})
	var zone: Variant = zones.get(owner, zones.get(str(owner), null))
	var opp_zone: Variant = zones.get(3 - owner, zones.get(str(3 - owner), null))
	if zone == null: return false
	if DeploymentGeometry.is_empty_zone(zone): return false
	var point: Vector2 = objective.get("position", Vector2.ZERO)
	if objective.get("bounds", null) is Rect2:
		var bounds: Rect2 = objective.bounds
		point = bounds.get_center()
	return DeploymentGeometry.point_in_territory(point, zone, opp_zone, s.get("board_size", SIZE), _territory_line_for_state(s))

static func _unit_wholly_in_territory(s: Dictionary, squad: int, owner: int) -> bool:
	var alive := G.alive(s, squad)
	if alive.is_empty(): return false
	var zones: Dictionary = s.get("deployment", {}).get("zones", {})
	var zone: Variant = zones.get(owner, zones.get(str(owner), null))
	var opp_zone: Variant = zones.get(3 - owner, zones.get(str(3 - owner), null))
	if zone == null or DeploymentGeometry.is_empty_zone(zone): return false
	for model: int in alive:
		var unit: Dictionary = s.units[model]
		if not unit.get("on_battlefield", true): return false
		if not DeploymentGeometry.model_wholly_in_territory(unit, zone, opp_zone, s.get("board_size", SIZE), _territory_line_for_state(s)): return false
	return true

static func _unit_wholly_in_deployment_zone(s: Dictionary, squad: int, zone_owner: int) -> bool:
	var zones: Dictionary = s.get("deployment", {}).get("zones", {})
	var zone: Variant = zones.get(zone_owner, zones.get(str(zone_owner), null))
	if zone == null or DeploymentGeometry.is_empty_zone(zone): return false
	if not s.squads.has(squad) or bool(s.squads[squad].get("battle_shocked", false)): return false
	var alive := G.alive(s, squad)
	if alive.is_empty(): return false
	for model: int in alive:
		var unit: Dictionary = s.units[model]
		if not unit.get("on_battlefield", true) or "AIRCRAFT" in unit.get("keywords", []): return false
		if not DeploymentGeometry.fits_inside_zone(unit, zone, 0.001): return false
	return true

static func _enemy_unit_in_deployment_zone(s: Dictionary, zone_owner: int) -> bool:
	var zones: Dictionary = s.get("deployment", {}).get("zones", {})
	var zone: Variant = zones.get(zone_owner, zones.get(str(zone_owner), null))
	if zone == null or DeploymentGeometry.is_empty_zone(zone): return false
	var enemy_player: int = 3 - zone_owner
	for squad: int in s.squads:
		if int(s.squads[squad].get("owner", 0)) != enemy_player: continue
		for model: int in G.alive(s, squad):
			var unit: Dictionary = s.units[model]
			if not unit.get("on_battlefield", true): continue
			if DeploymentGeometry.overlaps_zone(unit, zone, 0.001): return true
	return false

static func _outflank_unit_profile(s: Dictionary, squad: int, player: int) -> Dictionary:
	var zones: Dictionary = s.get("deployment", {}).get("zones", {})
	var zone: Variant = zones.get(player, zones.get(str(player), null))
	var opp_zone: Variant = zones.get(3 - player, zones.get(str(3 - player), null))
	if zone == null or DeploymentGeometry.is_empty_zone(zone): return {}
	if not s.squads.has(squad) or bool(s.squads[squad].get("battle_shocked", false)): return {}
	var half_board: Vector2 = s.get("board_size", SIZE) / 2.0
	var edges: Array[int] = []
	var outside_own_territory := true
	var alive := G.alive(s, squad)
	if alive.is_empty(): return {}
	for model: int in alive:
		var unit: Dictionary = s.units[model]
		if not unit.get("on_battlefield", true) or "AIRCRAFT" in unit.get("keywords", []): return {}
		if not DeploymentGeometry.model_outside_own_territory(unit, zone, opp_zone, s.get("board_size", SIZE), _territory_line_for_state(s)):
			outside_own_territory = false
		var ext := BaseGeometry.aabb_half_extents(unit)
		if unit.position.x - ext.x + half_board.x <= 6.001 and 0 not in edges: edges.append(0)
		if half_board.x - (unit.position.x + ext.x) <= 6.001 and 1 not in edges: edges.append(1)
		if unit.position.y - ext.y + half_board.y <= 6.001 and 2 not in edges: edges.append(2)
		if half_board.y - (unit.position.y + ext.y) <= 6.001 and 3 not in edges: edges.append(3)
	if edges.is_empty(): return {}
	return {"edges": edges, "outside_own_territory": outside_own_territory}

static func _outflank_score(s: Dictionary, player: int) -> int:
	var profiles: Array[Dictionary] = []
	var one_outside_near_edge := false
	for squad: int in s.squads:
		if int(s.squads[squad].get("owner", 0)) != player: continue
		var profile := _outflank_unit_profile(s, squad, player)
		if profile.is_empty(): continue
		profiles.append(profile)
		if bool(profile.get("outside_own_territory", false)): one_outside_near_edge = true
	for first_index in range(profiles.size()):
		var first_edges: Array = profiles[first_index].edges
		for second_index in range(first_index + 1, profiles.size()):
			var second_edges: Array = profiles[second_index].edges
			var opposite_edges := (0 in first_edges and 1 in second_edges) or (1 in first_edges and 0 in second_edges) or (2 in first_edges and 3 in second_edges) or (3 in first_edges and 2 in second_edges)
			if opposite_edges and (bool(profiles[first_index].outside_own_territory) or bool(profiles[second_index].outside_own_territory)): return 5
	return 3 if one_outside_near_edge else 0

static func _any_unit_within_centre(s: Dictionary, player: int, inches: float, exclude_aircraft_and_shocked: bool) -> bool:
	for squad: int in s.squads:
		if int(s.squads[squad].get("owner", 0)) != player: continue
		if exclude_aircraft_and_shocked and bool(s.squads[squad].get("battle_shocked", false)): continue
		for model: int in G.alive(s, squad):
			var unit: Dictionary = s.units[model]
			if not unit.get("on_battlefield", true): continue
			if exclude_aircraft_and_shocked and "AIRCRAFT" in unit.get("keywords", []): continue
			var horizontal_edge_distance := BaseGeometry.distance_to_point(unit, Vector2.ZERO)
			var distance_to_centre := Vector2(horizontal_edge_distance, float(unit.get("elevation", 0.0))).length()
			if distance_to_centre <= inches + 0.001: return true
	return false

static func _no_mans_land_unit_counts(s: Dictionary) -> Dictionary:
	var counts := {1: 0, 2: 0}
	var zones: Dictionary = s.get("deployment", {}).get("zones", {})
	if not zones.has(1) or not zones.has(2): return counts
	var zone_a: Variant = zones[1]
	var zone_b: Variant = zones[2]
	var board_size: Vector2 = s.get("board_size", SIZE)
	for squad: int in s.squads:
		var owner := int(s.squads[squad].get("owner", 0))
		if owner not in [1, 2] or bool(s.squads[squad].get("battle_shocked", false)): continue
		var alive := G.alive(s, squad)
		if alive.is_empty(): continue
		var wholly_in_no_mans_land := true
		for model: int in alive:
			var unit: Dictionary = s.units[model]
			if not unit.get("on_battlefield", true) or "AIRCRAFT" in unit.get("keywords", []): wholly_in_no_mans_land = false; break
			if not DeploymentGeometry.in_no_mans_land(unit, zone_a, zone_b, board_size): wholly_in_no_mans_land = false; break
		if wholly_in_no_mans_land: counts[owner] += 1
	return counts

static func no_enemy_wholly_in_territory(s: Dictionary, player: int) -> bool:
	var zones: Dictionary = s.get("deployment", {}).get("zones", {})
	var zone: Variant = zones.get(player, zones.get(str(player), null))
	if zone == null or DeploymentGeometry.is_empty_zone(zone): return false
	for squad: int in s.squads:
		if int(s.squads[squad].owner) != player and _unit_wholly_in_territory(s, squad, player): return false
	return true

static func quarters(s: Dictionary, player: int, exclude_aircraft_and_shocked: bool = true) -> int:
	var found: Array[int] = []
	for squad: int in s.squads:
		if s.squads[squad].owner != player or (exclude_aircraft_and_shocked and s.squads[squad].battle_shocked): continue
		var ids := G.alive(s, squad)
		if ids.is_empty(): continue
		var quarter := -1
		var valid := true
		for model: int in ids:
			var u: Dictionary = s.units[model]
			if not u.get("on_battlefield", true): valid = false; break
			if exclude_aircraft_and_shocked and "AIRCRAFT" in u.get("keywords", []): valid = false; break
			if BaseGeometry.distance_to_point(u, Vector2.ZERO) <= 6.001: valid = false; break
			var q: int = (0 if u.position.x < 0 else 1) + (0 if u.position.y < 0 else 2)
			var ext := BaseGeometry.aabb_half_extents(u)
			if absf(u.position.x) < ext.x - 0.001 or absf(u.position.y) < ext.y - 0.001 or (quarter >= 0 and q != quarter): valid = false; break
			quarter = q
		if valid and quarter not in found: found.append(quarter)
	return found.size()

static func _score_secondary_card(s: Dictionary, scoring_player: int, card_id: String, losses: Dictionary, apply_card_cap: bool) -> int:
	var m: Dictionary = s.mission
	var is_active_player := scoring_player == int(s.active)
	var enemy := 3 - scoring_player
	match card_id:
		"engage-on-all-fronts":
			if not is_active_player: return 0
			var count := quarters(s, scoring_player)
			return award(s, scoring_player, "secondary", 4 if count == 4 else 2 if count == 3 else 0, "end turn", "engage-on-all-fronts", apply_card_cap)
		"assassination":
			var gained := 0
			for model: int in s.units:
				var unit: Dictionary = s.units[model]
				if int(unit.owner) != enemy or int(unit.wounds) > 0 or not Groups.character(unit) or model in m.dead_characters: continue
				gained += award(s, scoring_player, "secondary", 3 + (1 if int(unit.max_wounds) >= 4 else 0), "end turn", "assassination", apply_card_cap)
			return gained
		"bring-it-down":
			var destroyed_large_models := 0
			for start_record: Dictionary in m.turn_start_models.get(enemy, []):
				var model := int(start_record.get("model", -1))
				if int(start_record.get("max_wounds", 0)) < 10 or not s.units.has(model): continue
				if int(s.units[model].get("wounds", 0)) <= 0: destroyed_large_models += 1
			return award(s, scoring_player, "secondary", destroyed_large_models * 4, "end turn", "bring-it-down", apply_card_cap)
		"a-grievous-blow":
			var destroyed_large_units := 0
			for squad: int in m.turn_start_alive.get(enemy, []):
				if int(m.battle_start_strength.get(squad, 0)) < 13 or not s.squads.has(squad): continue
				if G.alive(s, squad).is_empty(): destroyed_large_units += 1
			return award(s, scoring_player, "secondary", mini(destroyed_large_units * 4, 5), "end turn", "a-grievous-blow", apply_card_cap)
		"secure-no-mans-land":
			if not is_active_player: return 0
			if controlled_excluding_home_objectives(s, scoring_player) >= 2:
				return award(s, scoring_player, "secondary", 5, "end turn", "secure-no-mans-land", apply_card_cap)
			return 0
		"no-prisoners":
			var destroyed_enemy_units := int(losses.units.get(enemy, 0))
			return award(s, scoring_player, "secondary", mini(destroyed_enemy_units * 2, 5), "end turn", "no-prisoners", apply_card_cap)
		"behind-enemy-lines":
			if not is_active_player: return 0
			var forward_units := 0
			for squad: int in s.squads:
				if int(s.squads[squad].get("owner", 0)) != scoring_player: continue
				if _unit_wholly_in_deployment_zone(s, squad, enemy): forward_units += 1
			return award(s, scoring_player, "secondary", mini(forward_units * 3, 5), "end turn", "behind-enemy-lines", apply_card_cap)
		"centre-ground":
			if not is_active_player: return 0
			if _any_unit_within_centre(s, scoring_player, 3.0, true):
				var enemy_within_six := _any_unit_within_centre(s, enemy, 6.0, false)
				var enemy_within_three := _any_unit_within_centre(s, enemy, 3.0, false)
				if not enemy_within_six:
					return award(s, scoring_player, "secondary", 5, "end turn", "centre-ground", apply_card_cap)
				elif not enemy_within_three:
					return award(s, scoring_player, "secondary", 3, "end turn", "centre-ground", apply_card_cap)
			return 0
		"display-of-might":
			var no_mans_land_counts := _no_mans_land_unit_counts(s)
			var opposing_count := int(no_mans_land_counts.get(enemy, 0))
			if int(no_mans_land_counts.get(scoring_player, 0)) <= opposing_count: return 0
			var requested := 2 if is_active_player else 5
			return award(s, scoring_player, "secondary", requested, "end turn", "display-of-might", apply_card_cap)
		"overwhelming-force":
			var destroyed_near_objective := 0
			for squad: int in m.turn_start_objective_units.get(enemy, []):
				if s.squads.has(squad) and G.alive(s, squad).is_empty(): destroyed_near_objective += 1
			return award(s, scoring_player, "secondary", mini(destroyed_near_objective * 3, 5), "end turn", "overwhelming-force", apply_card_cap)
		"outflank":
			if not is_active_player: return 0
			var outflank_vp := _outflank_score(s, scoring_player)
			return award(s, scoring_player, "secondary", outflank_vp, "end turn", "outflank", apply_card_cap) if outflank_vp > 0 else 0
		"forward-position":
			if not is_active_player: return 0
			var forward_position_vp := (5 if _controls_home(s, scoring_player, enemy) else 0) + controlled_expansion(s, scoring_player) * 5
			return award(s, scoring_player, "secondary", forward_position_vp, "end turn", "forward-position", apply_card_cap) if forward_position_vp > 0 else 0
		"defend-stronghold":
			if s.round < 2 or is_active_player: return 0
			if _controls_home(s, scoring_player, scoring_player):
				var stronghold_vp := 3 if _enemy_unit_in_deployment_zone(s, scoring_player) else 5
				return award(s, scoring_player, "secondary", stronghold_vp, "end opponent turn", "defend-stronghold", apply_card_cap)
			return 0
		"a-tempting-target":
			if not is_active_player: return 0
			var targets: Dictionary = m.get("tempting_targets", {})
			var target_name := str(targets.get(scoring_player, targets.get(str(scoring_player), "")))
			if target_name.is_empty(): return 0
			for objective: Dictionary in m.objectives:
				if str(objective.get("name", "")) == target_name and int(objective.get("controller", 0)) == scoring_player:
					return award(s, scoring_player, "secondary", 5, "end turn", "a-tempting-target", apply_card_cap)
			return 0
	return 0

static func score(s: Dictionary) -> bool:
	if not enabled(s) or s.phase not in ["command", "end_turn"]: return false
	var m: Dictionary = s.mission
	_ensure_tracking(m)
	var key := "%d:%s" % [s.turn, s.phase]
	if key in m.scored: return false
	m.scored.append(key)
	var losses := _turn_losses(s) if s.phase == "end_turn" else {"units": {1: 0, 2: 0}, "central": {1: [], 2: []}}
	_score_primary(s, losses)
	if s.phase != "end_turn": return false
	if MissionTwists.is_active(s, "blood-and-glory"):
		for player in [1, 2]:
			if bool(m.blood_and_glory_awarded.get(player, false)): continue
			var enemy_warlord := MissionTwists.warlord_model_for_player(s, 3 - player)
			if enemy_warlord >= 0 and int(s.units[enemy_warlord].get("wounds", 0)) <= 0:
				m.blood_and_glory_awarded[player] = true
				award(s, player, "primary", 3, "end turn")
	var is_tactical := secondary_mode(s) == MissionDeck.MODE_TACTICAL
	for player in [1, 2]:
		var cards := secondary_cards_for_player(s, player).duplicate()
		for card_id: Variant in cards:
			var card_str := str(card_id)
			var gained := _score_secondary_card(s, player, card_str, losses, not is_tactical)
			if is_tactical and gained > 0:
				var decks: Dictionary = m.get("tactical_decks", {})
				var deck_key: Variant = player if decks.has(player) else str(player)
				var deck: Variant = decks.get(deck_key, {})
				if deck is Dictionary and MissionDeck.discard_active_card(deck, card_str):
					decks[deck_key] = deck
					m.tactical_decks = decks
				if card_str == "a-tempting-target" and m.get("tempting_targets", null) is Dictionary:
					m.tempting_targets.erase(player)
					m.tempting_targets.erase(str(player))
	for model: int in s.units:
		var unit: Dictionary = s.units[model]
		if int(unit.wounds) <= 0 and Groups.character(unit) and model not in m.dead_characters:
			m.dead_characters.append(model)
	m.last_turn_losses = losses.units.duplicate(true)
	if s.round == 5 and s.active != s.first_player:
		for player in [1, 2]:
			if bool(m.battle_ready.get(player, m.battle_ready.get(str(player), false))):
				m.scores[player] += 10
				m.log.append("End battle P%d: +10 Battle Ready VP." % player)
			if primary_id(s, player) == "reconnaissance-sweep" and no_enemy_wholly_in_territory(s, player):
				award(s, player, "primary", 10, "end battle")
			if primary_id(s, player) == "unstoppable-force" and controlled_excluding_home_objectives(s, player) > controlled_excluding_home_objectives(s, 3 - player):
				award(s, player, "primary", 5, "end battle")
			if primary_id(s, player) == "inescapable-dominion" and _controls_home(s, player, 3 - player):
				award(s, player, "primary", 5, "end battle")
			if primary_id(s, player) == "punishment" and _controls_home(s, player, 3 - player):
				award(s, player, "primary", 8, "end battle")
			if primary_id(s, player) == "consecrate":
				var opp_home_role := "attacker" if (3 - player) == int(m.get("attacker", 1)) else "defender"
				for consecrated_idx: int in _marker_objectives(s, player):
					if int(consecrated_idx) < m.objectives.size() and str(m.objectives[consecrated_idx].get("role", "")) == opp_home_role:
						award(s, player, "primary", 5, "end battle")
						break
			if primary_id(s, player) == "locate-and-deny" and _sole_own_marker_scores(s, player):
				award(s, player, "primary", 5, "end battle")
			if primary_id(s, player) == "triangulation" and controlled(s, player) >= 4:
				award(s, player, "primary", 10, "end battle")
			if primary_id(s, player) == "gather-intel":
				var intel_markers: Array = m.get("intel_markers", {}).get(player, [])
				if (intel_markers as Array).size() >= 3:
					award(s, player, "primary", 5, "end battle")
				var opp_home_idx := -1
				var opp_home_role2 := "attacker" if (3 - player) == int(m.get("attacker", 1)) else "defender"
				for obj_i: int in range(m.objectives.size()):
					if str(m.objectives[obj_i].get("role", "")) == opp_home_role2:
						opp_home_idx = obj_i
						break
				if opp_home_idx >= 0 and opp_home_idx in _marker_objectives(s, player):
					award(s, player, "primary", 5, "end battle")
			if primary_id(s, player) == "search-and-scour" and no_enemy_wholly_in_territory(s, player):
				award(s, player, "primary", 5, "end battle")
			if primary_id(s, player) == "vital-link" and _controls_home(s, player, 3 - player):
				award(s, player, "primary", 10, "end battle")
			if primary_id(s, player) == "extract-relic" and _sole_opponent_marker_condition(s, player, 3 - player):
				award(s, player, "primary", 5, "end battle")
			if primary_id(s, player) == "smoke-and-mirrors" and (m.get("decoyed", {}).get(player, []) as Array).size() >= 4:
				award(s, player, "primary", 10, "end battle")
		s.test_winner = 1 if m.scores[1] > m.scores[2] else 2 if m.scores[2] > m.scores[1] else -1
		m.stage = "complete"
		return true
	return false

static func summary(s: Dictionary) -> String:
	var m: Dictionary = s.mission
	var stage := str(m.get("stage", ""))
	if stage in ["force-disposition-p1", "force-disposition-p2"]:
		return "CA 2026-27 - Sealed Force Disposition selection\nPlayer %d: choose and lock your Force Disposition. The matchup stays hidden until both choices are locked." % actor(s)
	if stage == "force-disposition-sealed":
		var locked_count := (m.get("sealed_force_disposition_choices", {}) as Dictionary).size() if m.get("sealed_force_disposition_choices", {}) is Dictionary else 0
		return "CA 2026-27 - Simultaneous Sealed Force Disposition selection\nBoth players lock their Force Disposition privately (%d/2 locked). Choices remain hidden until both lock." % locked_count
	var is_tactical := secondary_mode(s) == MissionDeck.MODE_TACTICAL
	var sec_label := secondary_pair_label(s)
	var names: Dictionary = m.get("primary_names", {1: str(m.get("name", "Battlefield Dominance")), 2: str(m.get("name", "Battlefield Dominance"))})
	var selection_modes: Dictionary = m.get("primary_selection_modes", {})
	var p1_mode := str(selection_modes.get(1, "direct-selection"))
	var p2_mode := str(selection_modes.get(2, "direct-selection"))
	var p1_selection := "matchup default" if p1_mode == "force-disposition-default" else "direct override" if p1_mode == "direct-selection-override" else "direct selection"
	var p2_selection := "matchup default" if p2_mode == "force-disposition-default" else "direct override" if p2_mode == "direct-selection-override" else "direct selection"
	var tactical_summary := ""
	if is_tactical:
		var p1_active := ", ".join(secondary_cards_for_player(s, 1).map(func(c: Variant) -> String: return str(SECONDARY_CARD_NAMES.get(str(c), str(c)))))
		var p2_active := ", ".join(secondary_cards_for_player(s, 2).map(func(c: Variant) -> String: return str(SECONDARY_CARD_NAMES.get(str(c), str(c)))))
		tactical_summary = "\nActive Tactical Cards â€” P1: %s Â· P2: %s" % [p1_active if not p1_active.is_empty() else "none", p2_active if not p2_active.is_empty() else "none"]
	var target_summary := ""
	var targets: Dictionary = m.get("tempting_targets", {}) if m.get("tempting_targets", {}) is Dictionary else {}
	if not targets.is_empty() or player_has_secondary(s, 1, "a-tempting-target") or player_has_secondary(s, 2, "a-tempting-target"):
		var p1_target := str(targets.get(1, targets.get("1", "")))
		var p2_target := str(targets.get(2, targets.get("2", "")))
		target_summary = "\nTempting Targets â€” P1: %s Â· P2: %s" % [p1_target if not p1_target.is_empty() else "awaiting opponent", p2_target if not p2_target.is_empty() else "awaiting opponent"]
	var force_dispositions: Dictionary = m.get("force_disposition_names", {})
	var force_disposition_summary := ""
	if force_dispositions.size() == 2:
		force_disposition_summary = "\nForce Dispositions: P1 %s Â· P2 %s" % [str(force_dispositions.get(1, force_dispositions.get("1", ""))), str(force_dispositions.get(2, force_dispositions.get("2", "")))]
	var modifier_parts: Array[String] = []
	var twist_id := MissionTwists.active_twist(s)
	if twist_id != MissionTwists.DEFAULT_TWIST:
		modifier_parts.append("Twist: %s" % MissionTwists.twist_name(twist_id))
	if MissionTwists.underdog_enabled(s):
		modifier_parts.append("Underdog +1 CP")
	var modifier_summary := ""
	if not modifier_parts.is_empty():
		modifier_summary = "\n%s" % " Â· ".join(modifier_parts)
	var sec_kind := "Tactical secondaries" if is_tactical else "Fixed secondaries"
	return "CA 2026-27 - %s / %s\nPrimary: P1 %s (%d VP) Â· P2 %s (%d VP)\nSelection: P1 %s Â· P2 %s\nTotal: %d / %d VP | %s %d / %d VP\n%s%s%s%s%s | Round %d/5\n%s" % [str(m.get("name", "Battlefield Dominance")), str(m.get("deployment", "Hammer and Anvil")), str(names.get(1, names.get("1", "Primary"))), m.primary[1], str(names.get(2, names.get("2", "Primary"))), m.primary[2], p1_selection, p2_selection, m.scores[1], m.scores[2], sec_kind, m.secondary[1], m.secondary[2], sec_label, force_disposition_summary, tactical_summary, target_summary, modifier_summary, s.round, m.log[-1] if not m.log.is_empty() else "Resolve mission preparation choices."]

static func secret_formations(s: Dictionary) -> bool:
	return enabled(s) and s.phase == "deployment" and s.mission.stage == "formations" and s.unit_abilities.get("setup_players", []).size() < 2

static func public_state(s: Dictionary, player: int) -> Dictionary:
	var has_secret_formations := secret_formations(s)
	var has_sealed_stage := enabled(s) and str(s.get("mission", {}).get("stage", "")) == "force-disposition-sealed"
	var has_tactical_decks := enabled(s) and secondary_mode(s) == MissionDeck.MODE_TACTICAL
	if not has_secret_formations and not has_sealed_stage and not has_tactical_decks:
		return s
	var visible := s.duplicate(true)
	if has_sealed_stage:
		var m: Dictionary = visible.mission
		var raw_choices: Variant = m.get("sealed_force_disposition_choices", {})
		var locked_players: Array[int] = []
		var filtered_choices: Dictionary = {}
		if raw_choices is Dictionary:
			for owner in [1, 2]:
				if raw_choices.has(owner) or raw_choices.has(str(owner)):
					locked_players.append(owner)
					if owner == player:
						filtered_choices[owner] = raw_choices.get(owner, raw_choices.get(str(owner)))
		m.sealed_force_disposition_choices = filtered_choices
		m["sealed_force_disposition_locked_players"] = locked_players
	if has_tactical_decks:
		var m: Dictionary = visible.mission
		if m.get("tactical_decks", null) is Dictionary:
			m.tactical_decks = MissionDeck.public_decks(m.tactical_decks)
	if has_secret_formations:
		for squad: int in visible.unit_abilities.reserves.keys():
			if visible.squads[squad].owner == player: continue
			visible.unit_abilities.reserves.erase(squad)
			for unit: Dictionary in visible.units.values():
				if unit.squad == squad: unit.on_battlefield = true
		# The omission/order and log would otherwise reveal a private reserve choice.
		var sides := {1: [], 2: []}
		for squad: int in visible.squads:
			if not visible.unit_abilities.reserves.has(squad): sides[visible.squads[squad].owner].append(squad)
		sides[1].sort()
		sides[2].sort()
		visible.deployment.order = []
		for index in range(maxi(sides[1].size(), sides[2].size())):
			for owner in [visible.mission.defender, visible.mission.attacker]:
				if index < sides[owner].size(): visible.deployment.order.append(sides[owner][index])
		visible.events = []
	return visible

