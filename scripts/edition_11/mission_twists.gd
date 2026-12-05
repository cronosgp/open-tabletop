extends RefCounted
## Chapter Approved 2026-27 Mission Deck Twists and Underdog catch-up mechanics.
## Zero edition_11 preloads so it sits at the base of the rules DAG.

const DEFAULT_TWIST := "none"
const UNDERDOG_ROUND_START := 3
const UNDERDOG_VP_DEFICIT := 6

const TWISTS := {
	"none": {
		"id": "none",
		"name": "No Twist",
		"summary": "Standard Chapter Approved 2026-27 match without Twist modifiers.",
	},
	"mirrored-world": {
		"id": "mirrored-world",
		"name": "Mirrored World",
		"summary": "Both players use the same Primary Mission (Player 1's selected or rolled primary is mirrored to both sides).",
	},
	"scrambled-communications": {
		"id": "scrambled-communications",
		"name": "Scrambled Communications",
		"summary": "Players swap their assigned Primary Mission cards after selection or reveal.",
	},
	"martial-pride": {
		"id": "martial-pride",
		"name": "Martial Pride",
		"summary": "BATTLELINE units can start mission actions after Advancing and can still shoot in a turn they start an action.",
	},
	"nowhere-to-hide": {
		"id": "nowhere-to-hide",
		"name": "Nowhere to Hide",
		"summary": "Dense terrain footprints no longer block line of sight across their footprint boundary (solid walls still block).",
	},
	"blood-and-glory": {
		"id": "blood-and-glory",
		"name": "Blood and Glory",
		"summary": "Warlords gain +1 OC; destroying the enemy Warlord awards +3 bonus Primary VP once per battle.",
	},
}

const MIRRORED_WORLD_POOL := [
	"battlefield-dominance",
	"meatgrinder",
	"reconnaissance-sweep",
	"outmanoeuvre",
	"sabotage",
]

static func is_valid(twist_id: String) -> bool:
	return TWISTS.has(twist_id)

static func twist_name(twist_id: String) -> String:
	return str(TWISTS.get(twist_id, TWISTS[DEFAULT_TWIST]).get("name", "No Twist"))

static func twist_summary(twist_id: String) -> String:
	return str(TWISTS.get(twist_id, TWISTS[DEFAULT_TWIST]).get("summary", ""))

static func active_twist(state: Dictionary) -> String:
	var raw := str(state.get("mission", {}).get("twist", DEFAULT_TWIST))
	return raw if TWISTS.has(raw) else DEFAULT_TWIST

static func is_active(state: Dictionary, twist_id: String) -> bool:
	return active_twist(state) == twist_id

static func underdog_enabled(state: Dictionary) -> bool:
	return bool(state.get("mission", {}).get("underdog_bonus", false))

static func underdog_threshold() -> int:
	return UNDERDOG_VP_DEFICIT

static func is_warlord_model(state: Dictionary, model_id: int) -> bool:
	var units: Variant = state.get("units", {})
	if not units is Dictionary or not units.has(model_id):
		return false
	var unit: Dictionary = units[model_id]
	if bool(unit.get("warlord", false)):
		return true
	var owner := int(unit.get("owner", 0))
	if owner not in [1, 2]:
		return false
	var warlords: Variant = state.get("unit_abilities", {}).get("warlords", {})
	if not warlords is Dictionary:
		return false
	return int(warlords.get(owner, warlords.get(str(owner), -1))) == model_id

static func warlord_model_for_player(state: Dictionary, owner: int) -> int:
	var warlords: Variant = state.get("unit_abilities", {}).get("warlords", {})
	if warlords is Dictionary:
		var wid := int(warlords.get(owner, warlords.get(str(owner), -1)))
		if wid >= 0 and state.get("units", {}).has(wid):
			return wid
	for model_id: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[model_id]
		if int(unit.get("owner", 0)) == owner and bool(unit.get("warlord", false)):
			return int(model_id)
	return -1

static func warlord_oc_bonus(state: Dictionary, model_id: int) -> int:
	if not is_active(state, "blood-and-glory"):
		return 0
	return 1 if is_warlord_model(state, model_id) else 0
