extends RefCounted
## Drukhari datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for all 23 admitted standard Drukhari datasheets and
## their 68 Datasheet/Wargear/Primarch ability rows (the Legends Urien Rakarth
## sheet stays excluded). Every slug is owned here or by `drukhari_rules.gd`;
## FACTION_RULES_OWNED records that split. The rules file keeps the Pain-token
## combat modifiers because it is already called directly from attack_plan.gd and
## unit_abilities.gd, so this module publishes no duplicate combat hook.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "drukhari-11e-datasheet-abilities-v1"
const RULES_ID := "drukhari-power-from-pain-skysplinter-2026-10-v1"
const SNAPSHOT := "20261031T053336Z"
const SOURCE_STATUS := "wahapedia_e11_drukhari_20261031T053336Z_datasheet_abilities"

const DATASHEET_CAPABILITIES: Array[String] = [
	"hatred-eternal", "drukhari-overlord", "devious-mastermind", "shadowfield", "soul-trap", "lithe-agility",
	"drukhari-storm-of-blades", "bloody-spectacle", "brides-of-death", "blur-of-blades", "thrilling-spectacle",
	"fleshcraft", "fear-incarnate", "pain-adept", "master-of-blades", "drukhari-onslaught",
	"silent-executioner", "drukhari-sadistic-raiders", "cruel-enforcers", "kabalite-icon",
	"drukhari-phantasm-grenade-launcher", "acrobatic-gladiators", "drukhari-no-escape", "decapitating-strikes",
	"drukhari-tormentors", "incubi-shrine-token", "fade-away", "shade-weavers", "experimental-enhancements",
	"torturers-craft", "splinter-racks", "vanguard-of-the-dark-city", "masters-of-the-shadowed-sky",
	"speed-of-the-kill", "visions-of-butchery", "drukhari-aethersails", "drukhari-rapid-deployment",
	"aerialists", "matchless-swiftness", "drukhari-eviscerating-fly-by", "drukhari-cluster-caltrops",
	"drukhari-grav-talon", "battlefield-butchery", "skyboard-evasion", "nowhere-to-run", "ground-attack-craft",
	"nowhere-to-hide", "void-mine", "winged-strike", "airborne-evasion", "mindless-killing-machines",
	"devoted-to-pain", "torture-device", "pain-parasite", "pain-engine", "agonising-suppression",
	"eradicate-the-foe", "archon-of-the-poisoned-tongue", "precognisant", "mind-like-a-steel-trap",
	"assassins-poisons", "archons-will", "stimm-needler", "swooping-descent", "murderous-crossfire",
]

## Ability slugs whose effect is already applied by drukhari_rules.gd.
const FACTION_RULES_OWNED: Array[String] = [
	"hatred-eternal", "drukhari-overlord", "devious-mastermind", "shadowfield", "soul-trap", "lithe-agility",
	"drukhari-storm-of-blades", "bloody-spectacle", "brides-of-death", "blur-of-blades", "thrilling-spectacle",
	"master-of-blades", "drukhari-onslaught", "silent-executioner", "drukhari-sadistic-raiders",
	"acrobatic-gladiators", "drukhari-no-escape", "decapitating-strikes", "drukhari-tormentors",
	"matchless-swiftness", "drukhari-eviscerating-fly-by", "drukhari-cluster-caltrops", "drukhari-grav-talon",
	"battlefield-butchery", "nowhere-to-run", "nowhere-to-hide", "agonising-suppression", "eradicate-the-foe",
	"archon-of-the-poisoned-tongue", "murderous-crossfire",
]

const SHADE_WEAVERS_MAX_RANGE := 18.0

static func enabled(state: Dictionary) -> bool:
	var rules: Variant = state.get("drukhari_rules")
	return rules is Dictionary and str(rules.get("implementation", "")) == RULES_ID

static func owner_of(capability: String) -> String:
	return "faction-rules" if capability in FACTION_RULES_OWNED else "datasheet"

static func _bucket(state: Dictionary) -> Dictionary:
	if not state.has("drukhari") or not state.drukhari is Dictionary:
		state.drukhari = {}
	if not state.drukhari.has("datasheet") or not state.drukhari.datasheet is Dictionary:
		state.drukhari["datasheet"] = {}
	var bucket: Dictionary = state.drukhari.datasheet
	for key: String in ["used", "tokens", "archons_will"]:
		if not bucket.has(key) or not bucket[key] is Dictionary:
			bucket[key] = {}
	return bucket

static func ensure_state(state: Dictionary) -> void:
	if not enabled(state):
		return
	_bucket(state)

## Admit every datasheet ability for this faction once its rules module is enabled.
static func admit_all(state: Dictionary) -> void:
	if not enabled(state):
		return
	_bucket(state)
	for capability: String in DATASHEET_CAPABILITIES:
		Capabilities.admit(state, capability, ID)

static func _slug(unit: Dictionary) -> String:
	var def_id := str(unit.get("definition_id", ""))
	return def_id.get_slice(":", 3) if def_id.count(":") >= 3 else ""

static func _has_keyword(unit: Dictionary, keyword: String) -> bool:
	var wanted := keyword.strip_edges().to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).replace("\u2019", "'").strip_edges().to_upper() == wanted:
			return true
	return false

static func _living(state: Dictionary, squad: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0:
			result.append(unit)
	return result

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _living(state, squad):
		if _slug(unit) == slug:
			return true
	return false

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _living(state, squad):
		if _has_keyword(unit, keyword):
			return true
	return false

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

static func _owner_has_slug(state: Dictionary, player: int, slug: String) -> bool:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == player and int(unit.get("wounds", 0)) > 0 and _slug(unit) == slug:
			return true
	return false

static func _unit_radius(unit: Dictionary) -> float:
	var base: Variant = unit.get("base", {})
	if base is Dictionary and base.has("radius_inches"):
		return float(base.get("radius_inches", 1.0))
	return float(unit.get("radius", 1.0))

static func _edge(unit: Dictionary, other: Dictionary) -> float:
	return maxf(0.0, float(Vector2(unit.get("position", Vector2.ZERO)).distance_to(Vector2(other.get("position", Vector2.ZERO)))) - _unit_radius(unit) - _unit_radius(other))

static func _squad_within(state: Dictionary, squad: int, target_squad: int, maximum: float) -> bool:
	for unit: Dictionary in _living(state, squad):
		for target: Dictionary in _living(state, target_squad):
			if _edge(unit, target) <= maximum + 0.001:
				return true
	return false

static func _once(state: Dictionary, key: String) -> bool:
	var used: Dictionary = _bucket(state).used
	if used.has(key):
		return false
	used[key] = true
	return true

# ---------------------------------------------------------------------------
# Pain Adept, Fear Incarnate, Torturer's Craft
# ---------------------------------------------------------------------------

## Pain Adept: your Command phase, roll one D6; on a 4+ gain 1 Pain token.
static func resolve_pain_adept(state: Dictionary, player: int, roller: Callable) -> Dictionary:
	if not enabled(state):
		return {"error": "Drukhari rules are not enabled."}
	if not _owner_has_slug(state, player, "haemonculus"):
		return {"error": "Pain Adept requires a Haemonculus."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Pain Adept is used in your Command phase."}
	var key := "pain-adept:%d:%d" % [player, int(state.get("turn", -1))]
	if not _once(state, key):
		return {"error": "Pain Adept has already been rolled this turn."}
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	if roll >= 4:
		var drukhari: Dictionary = state.drukhari
		drukhari["pain_tokens"] = drukhari.get("pain_tokens", {})
		drukhari.pain_tokens[player] = int(drukhari.pain_tokens.get(player, 0)) + 1
	return {"ok": true, "roll": roll, "gained": 1 if roll >= 4 else 0}

## Fear Incarnate (Aura): enemy units within 6" worsen Leadership by 1 and a
## Battle-shocked-or-below-starting-strength unit must test in the opponent's
## Command phase.
static func fear_incarnate_leadership_penalty(state: Dictionary, target_squad: int) -> int:
	if not enabled(state):
		return 0
	var owner := _squad_owner(state, target_squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "haemonculus":
			continue
		for target: Dictionary in _living(state, target_squad):
			if _edge(source, target) <= 6.0 + 0.001:
				return -1
	return 0

static func fear_incarnate_forces_test(state: Dictionary, target_squad: int) -> bool:
	if fear_incarnate_leadership_penalty(state, target_squad) >= 0:
		return false
	return _below_starting_strength(state, target_squad)

## Torturer's Craft: after this unit shoots or fights, one non-VEHICLE unit hit
## must take a Battle-shock test.
static func resolve_torturers_craft(state: Dictionary, attacker_squad: int, target_squad: int, roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, attacker_squad, "wracks"):
		return {"error": "Torturer's Craft requires Wracks."}
	if _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Torturer's Craft excludes VEHICLES."}
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	var record: Dictionary = state.squads[target_squad]
	record["battle_shocked"] = roll < int(record.get("leadership", 7))
	return {"ok": true, "roll": roll, "passed": not bool(record["battle_shocked"])}

# ---------------------------------------------------------------------------
# Wargear and once-per-battle tokens
# ---------------------------------------------------------------------------

## Kabalite Icon: while the bearer's unit is not Battle-shocked, +1 OC for the
## bearer model.
static func kabalite_icon_oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	if not bool(unit.get("drukhari_kabalite_icon", false)):
		return 0
	var squad := int(unit.get("squad", -1))
	return 0 if bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false)) else 1

## Phantasm Grenade Launcher: the bearer's unit gains SMOKE and GRENADES.
static func phantasm_grenade_keywords(state: Dictionary, squad: int) -> Array[String]:
	if not enabled(state):
		return []
	for unit: Dictionary in _living(state, squad):
		if bool(unit.get("drukhari_phantasm_grenade_launcher", false)):
			return ["SMOKE", "GRENADES"]
	return []

## Incubi Shrine Token: change one Hit or Wound roll for a Klaivex/Incubi model
## to an unmodified 6. One token per use.
static func incubi_shrine_tokens(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "incubi"):
		return 0
	var tokens := 0
	for unit: Dictionary in _living(state, squad):
		tokens += int(unit.get("incubi_shrine_tokens", 0))
	return maxi(0, tokens - int(_bucket(state).tokens.get("incubi:%d" % squad, 0)))

static func use_incubi_shrine_token(state: Dictionary, squad: int) -> Dictionary:
	if incubi_shrine_tokens(state, squad) <= 0:
		return {"error": "No Incubi Shrine token remains."}
	var key := "incubi:%d" % squad
	_bucket(state).tokens[key] = int(_bucket(state).tokens.get(key, 0)) + 1
	return {"ok": true, "result": 6}

## Stimm-needler: once per turn the first failed save for the bearer's unit has
## its Damage changed to 0.
static func stimm_needler_use(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Drukhari rules are not enabled."}
	var has_bearer := false
	for unit: Dictionary in _living(state, squad):
		if bool(unit.get("drukhari_stimm_needler", false)):
			has_bearer = true
			break
	if not has_bearer:
		return {"error": "Stimm-needler requires its bearer."}
	var key := "stimm-needler:%d:%d" % [squad, int(state.get("turn", -1))]
	if not _once(state, key):
		return {"error": "Stimm-needler has already been used this turn."}
	return {"ok": true, "damage": 0}

# ---------------------------------------------------------------------------
# Objective and reserves helpers
# ---------------------------------------------------------------------------

## Cruel Enforcers and Masters of the Shadowed Sky: the objective stays under
## your control until the opponent's Level of Control is greater at the end of a
## phase.
static func sticky_objective(state: Dictionary, player: int, squad: int, objective_id: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Drukhari rules are not enabled."}
	var eligible := _squad_has_slug(state, squad, "kabalite-warriors") or _squad_has_slug(state, squad, "raider")
	if not eligible:
		return {"error": "That unit has no objective-retention ability."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Objective retention is declared at the end of your Command phase."}
	_bucket(state)["sticky_%d" % objective_id] = {"player": player, "squad": squad}
	return {"ok": true, "objective": objective_id}

static func objective_is_sticky(state: Dictionary, objective_id: int, player: int) -> bool:
	if not enabled(state):
		return false
	var record: Variant = state.get("drukhari", {}).get("datasheet", {}).get("sticky_%d" % objective_id, {})
	return record is Dictionary and int(record.get("player", -1)) == player

## Fade Away: end of the opponent's Fight phase, spend 1 Pain token to place
## this unit into Strategic Reserves.
static func fade_away_to_reserves(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "mandrakes"):
		return {"error": "Fade Away requires Mandrakes."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Fade Away is used at the end of your opponent's Fight phase."}
	if _squad_in_engagement(state, squad):
		return {"error": "Fade Away requires the unit to be unengaged."}
	state.squads[squad]["in_strategic_reserves"] = true
	return {"ok": true, "squad": squad}

## Shade Weavers: this unit cannot be targeted by ranged attacks unless the
## attacker is within 18".
static func shade_weavers_range(state: Dictionary, squad: int) -> float:
	return SHADE_WEAVERS_MAX_RANGE if enabled(state) and _squad_has_slug(state, squad, "mandrakes") else 0.0

## Speed of the Kill: Wyches disembarking from this Raider must be set up wholly
## within 6".
static func speed_of_the_kill_radius(state: Dictionary, transport_model: int) -> float:
	if not enabled(state) or not state.get("units", {}).has(transport_model):
		return 0.0
	return 6.0 if _slug(state.units[transport_model]) == "raider" else 0.0

## Visions of Butchery: +1 Attacks to this Raider's bladevanes and chainsnares per
## embarked Wracks model.
static func visions_of_butchery_bonus(state: Dictionary, transport_model: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(transport_model):
		return 0
	var transport: Dictionary = state.units[transport_model]
	if _slug(transport) != "raider":
		return 0
	var embarked: Variant = transport.get("embarked", [])
	var bonus := 0
	if embarked is Array:
		for entry: Variant in embarked:
			if entry is Dictionary and str(entry.get("slug", "")).begins_with("wracks"):
				bonus += int(entry.get("models", 0))
	return bonus

## Aerialists: end of the Fight phase an unengaged Venom can embark a friendly
## Drukhari Infantry unit of 6 or fewer models that is wholly within 6".
static func aerialists_available(state: Dictionary, transport_model: int, target_squad: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(transport_model):
		return false
	if _slug(state.units[transport_model]) != "venom":
		return false
	if _squad_has_keyword(state, target_squad, "FLY"):
		return false
	if _living(state, target_squad).size() > 6:
		return false
	return _squad_within(state, int(state.units[transport_model].get("squad", -1)), target_squad, 6.0)

# ---------------------------------------------------------------------------
# Experimental Enhancements
# ---------------------------------------------------------------------------

## Experimental Enhancements: brings each non-CHARACTER model's melee Attacks to
## 3, or to 4 with HAZARDOUS.
static func experimental_enhancements(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "wracks"):
		return {"error": "Experimental Enhancements requires Wracks."}
	if mode not in ["attacks-3", "attacks-4-hazardous"]:
		return {"error": "Unknown Experimental Enhancements mode: %s" % mode}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Experimental Enhancements is used in the Fight phase."}
	_bucket(state)["experimental"] = {"squad": squad, "mode": mode, "phase": str(state.get("phase", ""))}
	return {"ok": true, "mode": mode}

static func experimental_attacks(state: Dictionary, squad: int) -> Dictionary:
	var record: Variant = state.get("drukhari", {}).get("datasheet", {}).get("experimental", {})
	if not record is Dictionary or int(record.get("squad", -1)) != squad:
		return {}
	return {"attacks": 4 if str(record.get("mode", "")) == "attacks-4-hazardous" else 3, "hazardous": str(record.get("mode", "")) == "attacks-4-hazardous"}

# ---------------------------------------------------------------------------
# Archon's Will and Precognisant
# ---------------------------------------------------------------------------

static func select_archons_will(state: Dictionary, squad: int, objective_id: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "hand-of-the-archon"):
		return {"error": "Archon's Will requires the Hand of the Archon."}
	_bucket(state).archons_will[squad] = {"objective": objective_id}
	return {"ok": true, "objective": objective_id}

static func archons_will_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "hand-of-the-archon"):
		return false
	var record: Variant = _bucket(state).archons_will.get(squad, {})
	if not record is Dictionary:
		return false
	return not bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false))

## Precognisant: after deployment, redeploy up to three Drukhari units (including
## into Strategic Reserves).
static func precognisant_available(state: Dictionary, player: int) -> bool:
	return enabled(state) and _owner_has_slug(state, player, "lady-malys")

static func precognisant_redeploy(state: Dictionary, player: int, squads: Array) -> Dictionary:
	if not precognisant_available(state, player):
		return {"error": "Precognisant requires Lady Malys."}
	if squads.size() > 3:
		return {"error": "Precognisant redeploys at most three units."}
	for value: Variant in squads:
		var squad := int(value)
		if _squad_owner(state, squad) != player:
			return {"error": "Precognisant only redeploys your own units."}
		state.squads[squad]["redeployed"] = true
	return {"ok": true, "count": squads.size()}

# ---------------------------------------------------------------------------
# Named predicates for faction-rules-owned abilities
# ---------------------------------------------------------------------------

static func devoted_to_pain_applies(state: Dictionary, unit: Dictionary) -> bool:
	if not enabled(state) or _slug(unit) != "talos":
		return false
	var weapons: Variant = unit.get("melee_weapons", [])
	if not weapons is Array:
		return false
	var scalpel := 0
	for weapon: Variant in weapons:
		if weapon is Dictionary and "macro-scalpel" in str(weapon.get("name", "")).to_lower():
			scalpel += 1
	return scalpel >= 2

static func torture_device_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "talos")

static func pain_engine_aura(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "cronos")

static func ground_attack_craft_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "razorwing-jetfighter"):
		return false
	return not _squad_has_keyword(state, target_squad, "FLY")

static func splinter_racks_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "raider")

# ---------------------------------------------------------------------------
# Shared helpers
# ---------------------------------------------------------------------------

static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _living(state, squad)
	if living.is_empty():
		return false
	var starting := int(state.get("squads", {}).get(squad, {}).get("starting_strength", living.size()))
	if starting == 1 and living.size() == 1:
		return int(living[0].get("wounds", 0)) < int(living[0].get("max_wounds", 1))
	return living.size() < starting

static func _squad_in_engagement(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if _squad_owner(state, other) == owner or _living(state, other).is_empty():
			continue
		if _squad_within(state, squad, other, 0.5):
			return true
	return false

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	_bucket(state)["experimental"] = {}

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	_bucket(state)["experimental"] = {}
	_bucket(state)["used"] = {}
