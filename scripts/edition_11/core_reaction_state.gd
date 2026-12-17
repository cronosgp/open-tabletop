extends RefCounted
## Shared low-level state for Core Rules reaction stratagems.
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const Registry = preload("res://scripts/edition_11/capabilities.gd")
const ID := "core-reaction-stratagems-2026-10-high-marshal-helbrecht-v3-defensive-array"
const ADMITTED_ABILITIES := ["fire-overwatch", "heroic-intervention", "counteroffensive", "epic-challenge", "explosives", "smokescreen", "crushing-impact"]

static func enable(state: Dictionary) -> void:
	if state.has("core_reactions"): return
	state.core_reactions = {"implementation": ID, "overwatch": {}, "heroic": {}, "chargers": [], "charge_closed": false, "epic": {}}
	state.pack_hash = (str(state.pack_hash) + ID).sha256_text()
	state.scope = "Core stratagems: Smokescreen, Explosives, Fire Overwatch, Heroic Intervention, Counteroffensive, Epic Challenge and Crushing Impact/Tank Shock. " + str(state.get("scope", ""))
	for ability: String in ADMITTED_ABILITIES: Registry.admit(state, ability, ID)

static func enabled(state: Dictionary) -> bool:
	var core: Dictionary = state.get("core_reactions", {})
	return str(core.get("implementation", "")) == ID and state.has("stratagems") and UnitAbilities.enabled(state)

static func phase_key(state: Dictionary) -> String:
	return "%d:%s" % [state.turn, state.phase]

static func heroic_charger(state: Dictionary, player: int, squad: int) -> bool:
	if not enabled(state): return false
	var core: Dictionary = state.get("core_reactions", {})
	var heroic_value: Variant = core.get("heroic", {})
	var heroic: Dictionary = heroic_value if heroic_value is Dictionary else {}
	return str(heroic.get("phase_key", "")) == phase_key(state) and int(heroic.get("player", -1)) == player and int(heroic.get("squad", -1)) == squad
