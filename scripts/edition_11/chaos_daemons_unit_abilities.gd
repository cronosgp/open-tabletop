extends RefCounted
## Chaos Daemons datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Track A bounded layer for all 53 standard Chaos Daemons datasheets. Combat and
## movement effects are exposed through the FactionRegistry hooks; phase windows
## the engine does not own (start-of-phase selections, preys/quotas, returns and
## reserve moves) are explicit helpers whose caller supplies the timing. Shadow of
## Chaos and Daemonic Pact stay owned by chaos_daemons_rules.gd; this module only
## reports whether a datasheet aura extends the Shadow so the rules layer can reuse
## its own state. No helper claims full army legality or mission certification.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "chaos-daemons-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:chaos-daemons:"

const GODS: Array[String] = ["KHORNE", "TZEENTCH", "NURGLE", "SLAANESH"]

## Duplicated locally so this module never preloads chaos_daemons_rules.gd.
const GREATER_DAEMON_SLUGS: Array[String] = [
	"bloodthirster", "great-unclean-one", "kairos-fateweaver",
	"chaos-daemons-keeper-of-secrets", "lord-of-change", "rotigus",
	"chaos-daemons-shalaxi-helbane", "skarbrand",
]

## Every non-core datasheet ability implemented by this module.
const DATASHEET_CAPABILITIES: Array[String] = [
	"pack-leader", "prey-of-the-blood-god", "brass-collar-of-bloody-vengeance", "greater-daemon-of-khorne",
	"rage-embodied", "murderlust", "lord-of-decapitations", "skulls-for-khorne", "blood-throne",
	"champion-slayer", "collar-of-khorne", "hunters-from-the-warp", "daemonic-icon", "instrument-of-chaos",
	"bane-of-cowards", "brass-stampede", "skulls-of-the-fallen", "greater-daemon-of-tzeentch",
	"one-head-looks-forward", "one-head-looks-back", "formless-horror", "mischief-and-confusion",
	"ptarixs-sorcerous-syphon", "xiratps-sorcerous-barrages", "daemon-lord-of-tzeentch", "master-of-magicks",
	"bounding-leaps", "blazing-warpfire", "flames-of-change", "manifestation-of-destruction", "slashing-dive",
	"eldritch-flames", "blessed-by-the-plague-god", "tally-of-pestilence", "greater-daemon-of-nurgle",
	"daemon-lord-of-nurgle", "nurgles-rot", "reverberating-summons", "infected-outbreak", "mischief-makers",
	"grotesque-regeneration", "deaths-heads", "the-eternal-dance", "dazzling-acrobatics", "shining-aegis",
	"daemon-lord-of-slaanesh", "mesmerising-form", "greater-daemon-of-slaanesh", "tranceweaver",
	"symphony-of-pain", "horrifying-beauty", "soporific-musk", "cutting-down-the-foe", "unholy-speed",
	"the-dark-master", "shadow-form-abilities", "supreme-commander", "wreathed-in-shadows", "pall-of-despair",
	"shadow-lord", "daemonic-lord", "prince-of-darkness", "unholy-vigour", "daemonic-allegiance",
	"daemon-prince-of-khorne", "daemon-prince-of-tzeentch", "daemon-prince-of-nurgle", "daemon-prince-of-slaanesh",
	"scuttling-walker", "bloodmaster", "a-gory-path", "skullmasters-fury", "devastating-charge", "changecaster",
	"storm-of-mutating-sorcery", "fateskimmer", "rider-of-the-immaterial-winds", "fluxmaster", "altered-reality",
	"virulent-blessing", "deluge-of-nurgle", "beast-handler", "seed-the-garden-of-nurgle", "poxbringer",
	"feculent-despair", "jolly-gutpipes", "disease-of-mirth", "keep-counting", "meet-your-quota", "shroud-of-flies",
	"diseased-cover", "fortification", "shadow-of-khorne", "cover", "harmonic-alignment", "discordant-disruption",
	"swallow-energy", "horrible-fascination", "no-prey-can-evade", "monarch-of-the-hunt", "prince-of-slaanesh",
	"delightful-agonies", "daemon-lord-of-khorne", "relentless-carnage", "split", "sullen-malevolence",
	"exploding-horrors", "horrors-are-pink-horrors-are-blue-whereonce-there-was-one-now-there-are-two",
	"malefic-destruction", "harbinger-of-death", "tormentbringer", "hysterical-frenzy",
]

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return bool(state.get("chaos_daemons", {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has("chaos_daemons"):
		state["chaos_daemons"] = {
			"enabled": true,
			"detachments": {1: "daemonic-incursion", 2: "daemonic-incursion"},
			"corrupted_objectives": {},
			"blood_tainted_objectives": {},
			"active_stratagems": {},
		}
	var bucket: Dictionary = state.chaos_daemons
	for key: String in ["marks", "used_once", "modes"]:
		if not bucket.has(key):
			bucket[key] = {}
	for key: String in ["prey", "quarry", "tally", "fought"]:
		if not bucket.has(key):
			bucket[key] = {}

static func _units(state: Dictionary, squad: int, living_only: bool = true) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad:
			continue
		if living_only and int(unit.get("wounds", 0)) <= 0:
			continue
		result.append(unit)
	return result

static func _slug(unit: Dictionary) -> String:
	return str(unit.get("definition_id", "")).get_slice(":", 3)

static func _keywords(unit: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for keyword: Variant in unit.get("keywords", []):
		var norm := str(keyword).replace("’", "'").strip_edges().to_upper()
		if not norm.is_empty() and norm not in result:
			result.append(norm)
	return result

static func _has_keyword(unit: Dictionary, keyword: String) -> bool:
	return keyword.strip_edges().to_upper() in _keywords(unit)

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _has_keyword(unit, keyword):
			return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) == slug:
			return true
	return false

static func _unit_is_daemon(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return _has_keyword(unit, "LEGIONES DAEMONICA")

static func _owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

static func _charged(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("charged", false))

static func _leading(state: Dictionary, squad: int, slug: String) -> bool:
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	var has_source := false
	var has_bodyguard := false
	for unit: Dictionary in _units(state, squad, true):
		var role := str(unit.get("attachment_role", ""))
		if _slug(unit) == slug and (role in ["leader", "support"] or not record.get("attached", false)):
			has_source = true
		elif role == "bodyguard" or (not record.get("attached", false) and _slug(unit) != slug):
			has_bodyguard = true
	return has_source and has_bodyguard

static func _god(unit: Dictionary) -> String:
	var chosen := str(unit.get("daemonic_allegiance", "")).strip_edges().to_upper()
	if chosen in GODS:
		return chosen
	for god: String in GODS:
		if _has_keyword(unit, god):
			return god
	return ""

static func _squad_god(state: Dictionary, squad: int) -> String:
	for unit: Dictionary in _units(state, squad, true):
		var god := _god(unit)
		if not god.is_empty():
			return god
	return ""

static func _squad_has_god(state: Dictionary, squad: int, god: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _god(unit) == god:
			return true
	return false

static func _within_range(state: Dictionary, squad: int, target_squad: int, maximum: float) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for target: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(unit, target) <= maximum + 0.001:
				return true
	return false

static func _within_aura(state: Dictionary, squad: int, source_slug: String, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001:
				return true
	return false

static func _within_enemy_aura(state: Dictionary, target_squad: int, source_slug: String, maximum: float) -> bool:
	var target_owner := _owner(state, target_squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == target_owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		for member: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001:
				return true
	return false

static func _attacker_engaged_with_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for key: Variant in state.get("units", {}):
			var other: Dictionary = state.units[key]
			if int(other.get("wounds", 0)) <= 0 or int(other.get("owner", -2)) == int(unit.get("owner", -1)):
				continue
			if _slug(other) == slug and Geometry.within_engagement(unit, other):
				return true
	return false

static func _near_objective(state: Dictionary, squad: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

static func _squad_has_wargear(state: Dictionary, squad: int, wargear_id: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if wargear_id in unit.get("wargear", []):
			return true
	return false

static func _profile_name(profile: Dictionary) -> String:
	return str(profile.get("name", profile.get("id", ""))).to_lower()

static func _profile_matches(profile: Dictionary, fragments: Array[String]) -> bool:
	var label := _profile_name(profile)
	for fragment: String in fragments:
		if fragment in label:
			return true
	return false

static func _mark(state: Dictionary, key: String) -> Dictionary:
	var record: Variant = state.get("chaos_daemons", {}).get("marks", {}).get(key, {})
	return record if record is Dictionary else {}

static func _set_mark(state: Dictionary, key: String, payload: Dictionary) -> void:
	ensure_state(state)
	state.chaos_daemons.marks[key] = payload

static func _same_phase(state: Dictionary, key: String) -> bool:
	var record := _mark(state, key)
	return int(record.get("turn", -1)) == int(state.get("turn", -2)) and str(record.get("phase", "")) == str(state.get("phase", ""))

static func _lasts_until_turn(state: Dictionary, key: String) -> bool:
	var record := _mark(state, key)
	return int(record.get("until_turn", -1)) >= int(state.get("turn", 0))

static func _prey(state: Dictionary, squad: int) -> int:
	return int(state.get("chaos_daemons", {}).get("prey", {}).get(squad, -1))

static func _quarry(state: Dictionary, squad: int) -> int:
	return int(state.get("chaos_daemons", {}).get("quarry", {}).get(squad, -1))

static func _mark_target(state: Dictionary, prefix: String, target_squad: int) -> bool:
	var key := "%s:%d" % [prefix, target_squad]
	return _same_phase(state, key) or _lasts_until_turn(state, key)

# ---------------------------------------------------------------------------
# Daemonic allegiance, Shadow of Chaos and god auras
# ---------------------------------------------------------------------------

static func set_daemonic_allegiance(state: Dictionary, model_id: int, god: String) -> Dictionary:
	var upper := god.strip_edges().to_upper()
	if not upper in GODS:
		return {"error": "Daemonic Allegiance must be KHORNE, TZEENTCH, NURGLE or SLAANESH."}
	if not state.get("units", {}).has(model_id):
		return {"error": "Unknown model for Daemonic Allegiance."}
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) not in ["daemon-prince-of-chaos", "daemon-prince-of-chaos-with-wings", "soul-grinder"]:
		return {"error": "This datasheet does not have Daemonic Allegiance."}
	ensure_state(state)
	state.chaos_daemons.modes["allegiance:%d" % model_id] = upper
	unit.daemonic_allegiance = upper
	return {"ok": true, "god": upper}

static func daemonic_allegiance(state: Dictionary, model_id: int) -> String:
	if not state.get("units", {}).has(model_id):
		return ""
	var stored := str(state.get("chaos_daemons", {}).get("modes", {}).get("allegiance:%d" % model_id, ""))
	return stored if not stored.is_empty() else _god(state.units[model_id])

static func toughness_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	# Daemon Lord of Nurgle (Great Unclean One aura): friendly Nurgle +1 Toughness.
	if _squad_has_god(state, squad, "NURGLE") and _within_aura(state, squad, "great-unclean-one", 6.0):
		bonus += 1
	# Daemonic Allegiance (Nurgle): Daemon Princes add 1 Toughness.
	for key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0:
			continue
		if _slug(unit) in ["daemon-prince-of-chaos", "daemon-prince-of-chaos-with-wings"]:
			if daemonic_allegiance(state, int(key)) == "NURGLE":
				bonus += 1
				break
	return bonus

static func consolidate_distance(state: Dictionary, squad: int) -> float:
	# A Gory Path (Bloodmaster): Consolidate up to 6" instead of 3".
	return 6.0 if enabled(state) and _squad_has_slug(state, squad, "bloodmaster") else 3.0

static func grants_shadow_of_chaos(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or _units(state, squad, true).is_empty():
		return false
	var god := _squad_god(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("wounds", 0)) <= 0 or int(source.get("owner", -2)) != _owner(state, squad):
			continue
		var slug := _slug(source)
		if slug != "belakor" and slug != "skull-altar" and slug not in GREATER_DAEMON_SLUGS:
			continue
		if slug in GREATER_DAEMON_SLUGS and not god.is_empty() and _god(source) != god:
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= 6.001:
				return true
	return false

static func terrain_is_shadow_of_chaos(state: Dictionary, owner: int, terrain_id: String) -> bool:
	if not enabled(state) or terrain_id.is_empty():
		return false
	var record: Variant = state.get("chaos_daemons", {}).get("marks", {}).get("seed-garden:%d" % owner, {})
	return record is Dictionary and str(record.get("terrain", "")) == terrain_id

# ---------------------------------------------------------------------------
# Combat hooks (consumed by faction_registry.gd)
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, _model: int, _target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Daemon Lord of Khorne (Bloodthirster aura): friendly Khorne Legionaries melee +1 Hit.
	if melee and _squad_has_god(state, squad, "KHORNE") and _within_aura(state, squad, "bloodthirster", 6.0):
		modifier += 1
	# Mischief Makers (Nurglings): engaged attackers suffer -1 Hit.
	if melee and _attacker_engaged_with_slug(state, squad, "nurglings"):
		modifier -= 1
	# Mischief and Confusion / Horrible Fascination: the affected enemy unit subtracts 1.
	for prefix: String in ["mischief", "horrible-fascination"]:
		if _mark_target(state, prefix, squad):
			modifier -= 1
	return modifier

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Mesmerising Form (Keeper of Secrets): attacks targeting this model subtract 1.
	if _squad_has_slug(state, target_squad, "chaos-daemons-keeper-of-secrets"):
		modifier -= 1
	# Fluxmaster: melee attacks targeting this unit subtract 1.
	if melee and _squad_has_slug(state, target_squad, "fluxmaster"):
		modifier -= 1
	return modifier

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var unit: Dictionary = state.units[model]
	var slug := _slug(unit)
	# Skulls for Khorne (Skulltaker): attacks against a Character re-roll Hit.
	if slug == "skulltaker" and _squad_has_keyword(state, target_squad, "CHARACTER"):
		return "failed"
	# Monarch of the Hunt (Shalaxi Helbane): melee attacks against the quarry.
	if melee and slug == "chaos-daemons-shalaxi-helbane" and _quarry(state, int(unit.get("squad", -1))) == target_squad:
		return "failed"
	# Tranceweaver: re-roll Hit rolls of 1, or the whole roll against an objective.
	if _squad_has_slug(state, squad, "tranceweaver"):
		return "failed" if _near_objective(state, target_squad) else "ones"
	# Shadow Lord (Be'lakor Shadow Form aura): friendly Legionaries re-roll Hit rolls of 1.
	if _shadow_lord_active(state, squad):
		return "ones"
	# Symphony of Pain: friendly Slaanesh Legionaries re-roll Hit against the marked unit.
	if _squad_has_god(state, squad, "SLAANESH") and _mark_target(state, "symphony-of-pain", target_squad):
		return "failed"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var unit: Dictionary = state.units[model]
	var slug := _slug(unit)
	# Skulls for Khorne (Skulltaker): attacks against a Character re-roll Wound.
	if slug == "skulltaker" and _squad_has_keyword(state, target_squad, "CHARACTER"):
		return "failed"
	# Prey of the Blood God (Karanak): melee attacks against the prey re-roll Wound.
	if melee and _squad_has_slug(state, squad, "karanak") and _prey(state, squad) == target_squad:
		return "failed"
	# Champion Slayer (Rendmaster): melee attacks against Character or Monster.
	if melee and slug == "rendmaster-on-blood-throne":
		if _squad_has_keyword(state, target_squad, "CHARACTER") or _squad_has_keyword(state, target_squad, "MONSTER"):
			return "failed"
	# Monarch of the Hunt (Shalaxi Helbane): melee attacks against the quarry.
	if melee and slug == "chaos-daemons-shalaxi-helbane" and _quarry(state, int(unit.get("squad", -1))) == target_squad:
		return "failed"
	# Death's Heads (Plague Drones): friendly Nurgle Legionaries against the marked unit.
	if _squad_has_god(state, squad, "NURGLE") and _mark_target(state, "deaths-heads", target_squad):
		return "failed"
	# Symphony of Pain: friendly Slaanesh Legionaries re-roll Wound against the marked unit.
	if _squad_has_god(state, squad, "SLAANESH") and _mark_target(state, "symphony-of-pain", target_squad):
		return "failed"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Bloodmaster: while leading, models in that unit add 1 to Wound rolls.
	if _leading(state, squad, "bloodmaster"):
		modifier += 1
	# The Eternal Dance (Masque): friendly Slaanesh melee attacks against the chosen unit +1.
	if melee and _squad_has_god(state, squad, "SLAANESH") and _mark_target(state, "eternal-dance", target_squad):
		modifier += 1
	# The Eternal Dance: models in the chosen enemy unit subtract 1 from melee Wound rolls.
	if melee and _mark_target(state, "eternal-dance", squad):
		modifier -= 1
	return modifier

static func melee_attack_bonus(state: Dictionary, model_id: int, weapon: Variant) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	var profile: Dictionary = weapon if weapon is Dictionary else {}
	var slug := _slug(unit)
	var bonus := 0
	# Malefic Destruction (Daemon Prince with Wings): once per battle, hellforged +3 Attacks.
	if slug == "daemon-prince-of-chaos-with-wings" and _profile_matches(profile, ["hellforged"]):
		if _same_phase(state, "malefic-destruction:%d" % model_id):
			bonus += 3
	return bonus

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	if not profile.has("keywords"):
		profile["keywords"] = {}
	var keywords: Dictionary = profile.get("keywords", {})
	var slug := ""
	if state.get("units", {}).has(model):
		slug = _slug(state.units[model])
	# Rage Embodied (Skarbrand aura): friendly Khorne Legionaries melee +1 Attack.
	if melee and _squad_has_god(state, squad, "KHORNE") and _within_aura(state, squad, "skarbrand", 6.0):
		if profile.get("attacks") is int:
			profile["attacks"] = int(profile.get("attacks", 1)) + 1
	# Lord of Decapitations (Skulltaker leading): melee weapons have Devastating Wounds.
	if melee and _leading(state, squad, "skulltaker"):
		keywords["devastating-wounds"] = true
	# Blazing Warpfire (Exalted Flamer leading): ranged weapons have Assault.
	if not melee and _leading(state, squad, "exalted-flamer"):
		keywords["assault"] = true
	# Cutting Down the Foe (Hellflayers): after a charge, melee Strength and Damage +1.
	if melee and _squad_has_slug(state, squad, "hellflayers") and _charged(state, squad):
		profile["strength"] = int(profile.get("strength", 0)) + 1
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	# Skullmaster's Fury: Juggernaut's bladed horns gain Devastating Wounds.
	if melee and _leading(state, squad, "skullmaster") and _charged(state, squad):
		if _profile_matches(profile, ["juggernaut"]):
			keywords["devastating-wounds"] = true
	# Changecaster (leading): ranged weapons have Sustained Hits 1.
	if not melee and _leading(state, squad, "changecaster"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Fateskimmer (leading): melee weapons have Lethal Hits.
	if melee and _leading(state, squad, "fateskimmer"):
		keywords["lethal-hits"] = true
	# Keep Counting! (Spoilpox Scrivener leading): melee weapons have Sustained Hits 1.
	if melee and _leading(state, squad, "spoilpox-scrivener"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Daemon Lord of Tzeentch (Lord of Change aura): friendly Tzeentch ranged +1 Strength.
	if not melee and _squad_has_god(state, squad, "TZEENTCH") and _within_aura(state, squad, "lord-of-change", 6.0):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	# Daemon Lord of Slaanesh (Keeper of Secrets aura): friendly Slaanesh melee AP improved by 1.
	if melee and _squad_has_god(state, squad, "SLAANESH") and _within_aura(state, squad, "chaos-daemons-keeper-of-secrets", 6.0):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	# Tormentbringer (aura): friendly Slaanesh melee weapons have Sustained Hits 1.
	if melee and _squad_has_god(state, squad, "SLAANESH") and _within_aura(state, squad, "tormentbringer", 6.0):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Master of Magicks (Lord of Change): chosen ability on Bolt of Change.
	if not melee and slug == "lord-of-change" and _profile_matches(profile, ["bolt of change"]):
		var mode := str(state.get("chaos_daemons", {}).get("modes", {}).get("master-of-magicks:%d" % squad, ""))
		if not mode.is_empty():
			keywords["ignores-cover"] = mode == "ignores-cover" or bool(keywords.get("ignores-cover", false))
			keywords["lethal-hits"] = mode == "lethal-hits" or bool(keywords.get("lethal-hits", false))
			keywords["sustained-hits-d3"] = mode == "sustained-hits-d3"
	# Harbinger of Death (Daemon Prince with Wings): chosen ability on hellforged weapons.
	if melee and slug == "daemon-prince-of-chaos-with-wings" and _profile_matches(profile, ["hellforged"]):
		var harbinger := str(state.get("chaos_daemons", {}).get("modes", {}).get("harbinger:%d" % model, ""))
		if harbinger == "lethal-hits":
			keywords["lethal-hits"] = true
		elif harbinger == "precision":
			keywords["precision"] = true
		elif harbinger == "sustained-hits":
			keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Daemonic Allegiance (Khorne): +2 Strength with hellforged weapons.
	if melee and slug in ["daemon-prince-of-chaos", "daemon-prince-of-chaos-with-wings"]:
		if daemonic_allegiance(state, model) == "KHORNE" and _profile_matches(profile, ["hellforged"]):
			profile["strength"] = int(profile.get("strength", 0)) + 2
	# Daemonic Allegiance (Tzeentch): +3 Attacks with the infernal cannon.
	if not melee and slug in ["daemon-prince-of-chaos", "daemon-prince-of-chaos-with-wings"]:
		if daemonic_allegiance(state, model) == "TZEENTCH" and _profile_matches(profile, ["infernal"]):
			if profile.get("attacks") is int:
				profile["attacks"] = int(profile.get("attacks", 1)) + 3
	# Blood Throne (Rendmaster): friendly Khorne attacks against the marked unit +1 S/AP/D.
	if _squad_has_god(state, squad, "KHORNE") and _mark_target(state, "blood-throne", target_squad):
		profile["strength"] = int(profile.get("strength", 0)) + 1
		profile["ap"] = int(profile.get("ap", 0)) - 1
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	# Virulent Blessing (Rotigus): friendly Nurgle attacks allocated to the marked unit +1 Damage.
	if _squad_has_god(state, squad, "NURGLE") and _mark_target(state, "virulent-blessing", target_squad):
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	profile["keywords"] = keywords

static func critical_hit_threshold(state: Dictionary, squad: int, base: int = 6) -> int:
	if not enabled(state):
		return base
	# Poxbringer (leading): unmodified Hit rolls of 5+ score Critical Hits.
	if _leading(state, squad, "poxbringer"):
		return mini(base, 5)
	return base

static func critical_wound_threshold(state: Dictionary, squad: int, base: int = 6) -> int:
	if not enabled(state):
		return base
	# Prince of Slaanesh (Syll'esske leading): unmodified Wound rolls of 5+ score Critical Wounds.
	if _leading(state, squad, "syllesske"):
		return mini(base, 5)
	return base

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var squad := int(unit.get("squad", -1))
	# Blessed by the Plague God (Epidemius leading): 4+ invulnerable save.
	if _leading(state, squad, "epidemius"):
		return 4
	# Unholy Vigour (Daemon Prince): active until the end of the phase.
	var model_id := -1
	for key: Variant in state.get("units", {}):
		if state.units[key] == unit:
			model_id = int(key)
			break
	if model_id >= 0 and _same_phase(state, "unholy-vigour:%d" % model_id):
		return 3
	return 0

static func save_target_override(state: Dictionary, unit: Dictionary) -> int:
	if not enabled(state):
		return 0
	# Shining Aegis: the bearer has a Save characteristic of 3+.
	if bool(unit.get("cd_shining_aegis", false)) or _squad_has_wargear(state, int(unit.get("squad", -1)), "shining-aegis"):
		return 3
	return 0

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state):
		return result
	# Collar of Khorne (Flesh Hounds): Feel No Pain 3+ against Psychic Attacks.
	if _slug(unit) == "flesh-hounds" or bool(unit.get("cd_collar_of_khorne", false)):
		result.append({"target": 3, "against": "psychic"})
	# Brass Collar of Bloody Vengeance (Karanak): 3+ against Psychic and mortal wounds.
	if _slug(unit) == "karanak" or bool(unit.get("cd_brass_collar", false)):
		result.append({"target": 3, "against": "psychic"})
		result.append({"target": 3, "against": "mortal"})
	# Swallow Energy (Contorted Epitome leading): 4+ against mortal wounds and Psychic Attacks.
	if _leading(state, int(unit.get("squad", -1)), "contorted-epitome"):
		result.append({"target": 4, "against": "psychic"})
		result.append({"target": 4, "against": "mortal"})
	return result

static func unit_has_stealth(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Fluxmaster: this unit has Stealth.
	if _squad_has_slug(state, squad, "fluxmaster"):
		return true
	# Prince of Darkness (Daemon Prince aura): friendly Legionaries within 6".
	if _squad_has_keyword(state, squad, "INFANTRY") and _within_aura(state, squad, "daemon-prince-of-chaos", 6.0):
		return true
	# Shroud of Flies (Feculent Gnarlmaw aura): friendly Nurgle within 6".
	if _squad_has_god(state, squad, "NURGLE") and _within_aura(state, squad, "feculent-gnarlmaw", 6.0):
		return true
	return false

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	# Daemonic Icon: the bearer's unit has Leadership 6+.
	for unit: Dictionary in _units(state, squad, true):
		if bool(unit.get("cd_has_icon", false)) or bool(unit.get("cd_daemonic_icon", false)):
			return mini(base_ld, 6)
	if _squad_has_wargear(state, squad, "daemonic-icon"):
		return mini(base_ld, 6)
	return base_ld

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	var squad := int(unit.get("squad", -1))
	var bonus := 0
	# Meet Your Quota! (Spoilpox Scrivener leading): +1 Objective Control.
	if _leading(state, squad, "spoilpox-scrivener"):
		bonus += 1
	# Deluge of Nurgle (Rotigus aura): enemy models within 6" subtract 1 Objective Control.
	if _squad_has_keyword(state, squad, "LEGIONES DAEMONICA") and _within_enemy_aura(state, squad, "rotigus", 6.0):
		bonus -= 1
	return bonus

static func enemy_leadership_penalty(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	# Sullen Malevolence (Blue Horrors or a Pink Horrors unit in blue mode) within 6".
	if _within_blue_horrors_aura(state, enemy_squad, 6.0):
		return -1
	return 0

static func _within_blue_horrors_aura(state: Dictionary, target_squad: int, maximum: float) -> bool:
	var target_owner := _owner(state, target_squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == target_owner or int(source.get("wounds", 0)) <= 0:
			continue
		var slug := _slug(source)
		if slug != "blue-horrors" and not (slug == "pink-horrors" and str(source.get("horrors_mode", "pink")) == "blue"):
			continue
		for member: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001:
				return true
	return false

static func ptarixs_sorcerous_syphon_modifier(state: Dictionary, attacker_squad: int, psychic: bool) -> int:
	if not enabled(state) or not psychic:
		return 0
	# P'tarix's Sorcerous Syphon: enemy Psychic Attacks within 12" subtract 1 from Wound.
	return -1 if _within_enemy_aura(state, attacker_squad, "the-blue-scribes", 12.0) else 0

static func desperate_escape_required(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state):
		return false
	# Bane of Cowards (Bloodletters) and Soporific Musk (Fiends) exclude Monsters and Vehicles.
	if _squad_has_keyword(state, enemy_squad, "MONSTER") or _squad_has_keyword(state, enemy_squad, "VEHICLE"):
		return false
	for key: Variant in state.get("squads", {}):
		var own := int(key)
		if _owner(state, own) == _owner(state, enemy_squad):
			continue
		if not (_squad_has_slug(state, own, "bloodletters") or _squad_has_slug(state, own, "chaos-daemons-fiends")):
			continue
		if within_engagement(state, own, enemy_squad):
			return true
	return false

static func desperate_escape_modifier(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	# Battle-shocked units subtract 1 from each Desperate Escape test.
	return -1 if bool(state.get("squads", {}).get(enemy_squad, {}).get("battle_shocked", false)) else 0

static func skulls_of_the_fallen(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "skull-cannon"):
		return {"error": "Skulls of the Fallen requires a Skull Cannon."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Skulls of the Fallen is used after this model has shot."}
	return {"ok": true, "battle_shock_test": enemy_squad}

static func storm_of_mutating_sorcery(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "changecaster"):
		return {"error": "Storm of Mutating Sorcery requires a Changecaster."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Storm of Mutating Sorcery is used after this model has shot."}
	if not _squad_has_keyword(state, enemy_squad, "INFANTRY"):
		return {"error": "Storm of Mutating Sorcery only affects INFANTRY."}
	return {"ok": true, "battle_shock_test": enemy_squad}

static func beast_handler_allows_extra_heroic_intervention(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "horticulous-slimux")

# ---------------------------------------------------------------------------
# Movement, charge and phase hooks
# ---------------------------------------------------------------------------

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Instrument of Chaos: add 1 to Charge rolls for the bearer's unit.
	if _squad_has_wargear(state, squad, "instrument-of-chaos"):
		modifier += 1
	for unit: Dictionary in _units(state, squad, true):
		if bool(unit.get("cd_has_instrument", false)):
			modifier += 1
			break
	# Flames of Change: an aflame unit subtracts 2 from Charge rolls.
	if _lasts_until_turn(state, "flames-of-change:%d" % squad):
		modifier -= 2
	return modifier

static func advance_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# Flames of Change: an aflame unit subtracts 2 from Advance rolls.
	return -2 if _lasts_until_turn(state, "flames-of-change:%d" % squad) else 0

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Pack Leader (Karanak leading).
	if _leading(state, squad, "karanak"):
		return true
	# Unholy Speed (Seekers).
	if _squad_has_slug(state, squad, "chaos-daemons-seekers"):
		return true
	# No Prey Can Evade (Shalaxi Helbane).
	if _squad_has_slug(state, squad, "chaos-daemons-shalaxi-helbane"):
		return true
	# Jolly Gutpipes (Sloppity Bilepiper leading).
	return _leading(state, squad, "sloppity-bilepiper")

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if can_reroll_advance(state, squad):
		return true
	# Beast Handler (Horticulous Slimux leading).
	return _leading(state, squad, "horticulous-slimux")

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Murderlust (Skarbrand) and Dazzling Acrobatics (The Masque).
	return _squad_has_slug(state, squad, "skarbrand") or _squad_has_slug(state, squad, "the-masque-of-slaanesh")

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Dazzling Acrobatics (The Masque of Slaanesh).
	return _squad_has_slug(state, squad, "the-masque-of-slaanesh")

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Bounding Leaps (Flamers).
	return _squad_has_slug(state, squad, "flamers")

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Jolly Gutpipes (Sloppity Bilepiper leading): +1 Move.
	if _leading(state, squad, "sloppity-bilepiper"):
		return 1.0
	# Daemonic Allegiance (Slaanesh): Daemon Princes add 2" Move.
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) in ["daemon-prince-of-chaos", "daemon-prince-of-chaos-with-wings"]:
			for key: Variant in state.get("units", {}):
				if state.units[key] == unit and daemonic_allegiance(state, int(key)) == "SLAANESH":
					return 2.0
	return 0.0

static func move_penalty(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var penalty := 0.0
	# Flames of Change: an aflame unit subtracts 2" Move.
	if _lasts_until_turn(state, "flames-of-change:%d" % squad):
		penalty -= 2.0
	# Deluge of Nurgle (Rotigus aura): enemies within 6" subtract 2" Move.
	if _within_enemy_aura(state, squad, "rotigus", 6.0):
		penalty -= 2.0
	return penalty

static func target_blocked(state: Dictionary, squad: int, target_squad: int, melee: bool, phase: String) -> bool:
	if not enabled(state) or melee or phase != "shooting":
		return false
	# Wreathed in Shadows (Be'lakor): targets within 6" can only be shot from within 18".
	if not _shadow_form_active(state, "wreathed-in-shadows"):
		return false
	if not _within_aura(state, target_squad, "belakor", 6.0):
		return false
	if not _squad_has_keyword(state, target_squad, "LEGIONES DAEMONICA"):
		return false
	for unit: Dictionary in _units(state, squad, true):
		for target: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(unit, target) <= 18.001:
				return false
	return true

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	# Beast Handler (Horticulous Slimux): one Heroic Intervention at -1 CP per battle.
	if stratagem_id != "heroic-intervention" or not _leading(state, squad, "horticulous-slimux"):
		return 0
	var key := "beast-handler:%d" % player
	if int(state.get("chaos_daemons", {}).get("used_once", {}).get(key, 0)) > 0:
		return 0
	return 1

static func consume_stratagem_cp_discount(state: Dictionary, player: int, _squad: int, stratagem_id: String = "") -> void:
	if not enabled(state) or stratagem_id != "heroic-intervention":
		return
	ensure_state(state)
	state.chaos_daemons.used_once["beast-handler:%d" % player] = 1

# ---------------------------------------------------------------------------
# Battle-shock windows and enemy debuffs
# ---------------------------------------------------------------------------

static func within_engagement(state: Dictionary, squad: int, other: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for target: Dictionary in _units(state, other, true):
			if Geometry.within_engagement(unit, target):
				return true
	return false

static func horrifying_beauty_targets(state: Dictionary) -> Array[int]:
	var targets: Array[int] = []
	if not enabled(state):
		return targets
	for key: Variant in state.get("squads", {}):
		var enemy := int(key)
		for source_key: Variant in state.get("units", {}):
			var source: Dictionary = state.units[source_key]
			if _slug(source) != "chaos-daemons-daemonettes" or int(source.get("wounds", 0)) <= 0:
				continue
			if int(source.get("owner", -2)) == _owner(state, enemy):
				continue
			if within_engagement(state, int(source.get("squad", -1)), enemy):
				if enemy not in targets:
					targets.append(enemy)
				break
	return targets

static func horrifying_beauty_test_modifier(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	# Horrifying Beauty: subtract 1 from the Battle-shock test if Below Half-strength.
	return -1 if _below_half_strength(state, enemy_squad) else 0

static func disease_of_mirth_targets(state: Dictionary) -> Array[int]:
	var targets: Array[int] = []
	if not enabled(state):
		return targets
	for key: Variant in state.get("squads", {}):
		var enemy := int(key)
		if _squad_has_keyword(state, enemy, "MONSTER") or _squad_has_keyword(state, enemy, "VEHICLE"):
			continue
		if _within_enemy_aura(state, enemy, "sloppity-bilepiper", 6.0):
			targets.append(enemy)
	return targets

static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	var living := _units(state, squad, true)
	if living.is_empty():
		return false
	var starting := maxi(living.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", living.size())))
	if starting == 1 and living.size() == 1:
		return int(living[0].get("wounds", 0)) * 2 < maxi(1, int(living[0].get("max_wounds", 1)))
	return living.size() * 2 < starting

static func devastating_charge_targets(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state) or not _squad_has_slug(state, squad, "skullmaster") or not _charged(state, squad):
		return result
	for key: Variant in state.get("squads", {}):
		var enemy := int(key)
		if _owner(state, enemy) != _owner(state, squad) and within_engagement(state, squad, enemy):
			result.append(enemy)
	return result

static func mandatory_battle_shock(state: Dictionary, _squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Chaos Daemons datasheet abilities are not enabled."}
	return {"ok": true, "battle_shock_test": enemy_squad}

# ---------------------------------------------------------------------------
# Target marks and selected windows
# ---------------------------------------------------------------------------

static func select_prey(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "karanak"):
		return {"error": "Prey of the Blood God requires Karanak."}
	if int(state.get("battle_round", 1)) != 1:
		return {"error": "Prey of the Blood God is selected in the first battle round."}
	ensure_state(state)
	state.chaos_daemons.prey[squad] = enemy_squad
	return {"ok": true, "prey": enemy_squad}

static func replace_prey(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "karanak"):
		return {"error": "Prey of the Blood God requires Karanak."}
	ensure_state(state)
	state.chaos_daemons.prey[squad] = enemy_squad
	return {"ok": true, "prey": enemy_squad}

static func select_quarry(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "chaos-daemons-shalaxi-helbane"):
		return {"error": "Monarch of the Hunt requires Shalaxi Helbane."}
	if int(state.get("battle_round", 1)) != 1:
		return {"error": "Monarch of the Hunt is selected in the first battle round."}
	ensure_state(state)
	state.chaos_daemons.quarry[squad] = enemy_squad
	return {"ok": true, "quarry": enemy_squad}

static func replace_quarry(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "chaos-daemons-shalaxi-helbane"):
		return {"error": "Monarch of the Hunt requires Shalaxi Helbane."}
	ensure_state(state)
	state.chaos_daemons.quarry[squad] = enemy_squad
	return {"ok": true, "quarry": enemy_squad}

static func apply_blood_throne(state: Dictionary, squad: int, enemy_squad: int, visible: bool) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "rendmaster-on-blood-throne"):
		return {"error": "Blood Throne requires a Rendmaster on Blood Throne."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Blood Throne is chosen at the start of the Fight phase."}
	if not visible or not _within_range(state, squad, enemy_squad, 18.0):
		return {"error": "Blood Throne requires a visible enemy unit within 18\"."}
	_set_mark(state, "blood-throne:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "phase": "fight"})
	return {"ok": true, "target": enemy_squad}

static func apply_virulent_blessing(state: Dictionary, squad: int, enemy_squad: int, visible: bool) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "rotigus"):
		return {"error": "Virulent Blessing requires Rotigus."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Virulent Blessing is chosen at the start of the Fight phase."}
	if not visible or not _within_range(state, squad, enemy_squad, 24.0):
		return {"error": "Virulent Blessing requires a visible enemy unit within 24\"."}
	_set_mark(state, "virulent-blessing:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "phase": "fight"})
	return {"ok": true, "target": enemy_squad}

static func apply_eternal_dance(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "the-masque-of-slaanesh"):
		return {"error": "The Eternal Dance requires The Masque of Slaanesh."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "The Eternal Dance is chosen at the start of the Fight phase."}
	if not _within_range(state, squad, enemy_squad, 6.0):
		return {"error": "The Eternal Dance requires an enemy unit within 6\"."}
	_set_mark(state, "eternal-dance:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "phase": "fight"})
	return {"ok": true, "target": enemy_squad}

static func apply_symphony_of_pain(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "tranceweaver"):
		return {"error": "Symphony of Pain requires a Tranceweaver."}
	if str(state.get("phase", "")) != "movement":
		return {"error": "Symphony of Pain is used at the end of your Movement phase."}
	if not bool(state.get("squads", {}).get(enemy_squad, {}).get("battle_shocked", false)):
		return {"error": "Symphony of Pain requires a Battle-shocked enemy unit."}
	if not _within_range(state, squad, enemy_squad, 12.0):
		return {"error": "Symphony of Pain requires an enemy unit within 12\"."}
	_set_mark(state, "symphony-of-pain:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "until_turn": int(state.get("turn", 0))})
	return {"ok": true, "target": enemy_squad}

static func apply_deaths_heads(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "plague-drones"):
		return {"error": "Death's Heads requires Plague Drones."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Death's Heads is used after this unit has shot."}
	_set_mark(state, "deaths-heads:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "until_turn": int(state.get("turn", 0))})
	return {"ok": true, "target": enemy_squad}

static func apply_eldritch_flames(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "burning-chariot"):
		return {"error": "Eldritch Flames requires a Burning Chariot."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Eldritch Flames is used after this model has shot."}
	_set_mark(state, "eldritch-flames:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "phase": "shooting"})
	return {"ok": true, "target": enemy_squad}

static func target_has_no_cover(state: Dictionary, enemy_squad: int) -> bool:
	return enabled(state) and _same_phase(state, "eldritch-flames:%d" % enemy_squad)

static func apply_flames_of_change(state: Dictionary, squad: int, enemy_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "exalted-flamer"):
		return {"error": "Flames of Change requires an Exalted Flamer."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Flames of Change is used after this model has shot."}
	if _squad_has_keyword(state, enemy_squad, "MONSTER") or _squad_has_keyword(state, enemy_squad, "VEHICLE"):
		return {"error": "Flames of Change cannot target MONSTER or VEHICLE units."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll < 4:
		return {"ok": true, "aflame": false}
	var turn := int(state.get("turn", 0))
	_set_mark(state, "flames-of-change:%d" % enemy_squad, {"turn": turn, "until_turn": turn + 1})
	return {"ok": true, "aflame": true}

static func apply_nurgles_rot(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "great-unclean-one"):
		return {"error": "Nurgle's Rot requires a Great Unclean One."}
	if str(state.get("phase", "")) != "movement":
		return {"error": "Nurgle's Rot is used at the end of your Movement phase."}
	if not _within_range(state, squad, enemy_squad, 12.0):
		return {"error": "Nurgle's Rot requires an enemy unit within 12\"."}
	var turn := int(state.get("turn", 0))
	_set_mark(state, "nurgles-rot:%d" % enemy_squad, {"turn": turn, "until_turn": turn + 1})
	return {"ok": true, "target": enemy_squad}

static func toughness_modifier(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	# Nurgle's Rot: -1 Toughness until the start of your next Movement phase.
	if _lasts_until_turn(state, "nurgles-rot:%d" % enemy_squad):
		return -1
	return 0

static func apply_mischief_and_confusion(state: Dictionary, model_id: int, enemy_squad: int, visible: bool, roller: Callable) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id) or _slug(state.units[model_id]) != "the-changeling":
		return {"error": "Mischief and Confusion requires The Changeling."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Mischief and Confusion is used at the start of the opponent's Shooting phase."}
	if not visible or not _within_range(state, int(state.units[model_id].get("squad", -1)), enemy_squad, 12.0):
		return {"error": "Mischief and Confusion requires a visible enemy unit within 12\"."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll <= 1:
		return {"error": "Mischief and Confusion has no effect on a 1."}
	if roll <= 5:
		_set_mark(state, "mischief:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "phase": "shooting"})
		return {"ok": true, "hit_penalty": true}
	_set_mark(state, "mischief-shoot:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "phase": "shooting"})
	return {"ok": true, "cannot_shoot": true}

static func cannot_shoot(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state):
		return false
	return _same_phase(state, "mischief-shoot:%d" % enemy_squad) or _same_phase(state, "horrible-fascination-shoot:%d" % enemy_squad)

static func apply_horrible_fascination(state: Dictionary, model_id: int, enemy_squad: int, visible: bool, roller: Callable) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id) or _slug(state.units[model_id]) != "contorted-epitome":
		return {"error": "Horrible Fascination requires a Contorted Epitome."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Horrible Fascination is used at the start of the opponent's Shooting phase."}
	if not visible or not _within_range(state, int(state.units[model_id].get("squad", -1)), enemy_squad, 12.0):
		return {"error": "Horrible Fascination requires a visible enemy unit within 12\"."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll <= 1:
		var psyker: Dictionary = state.units[model_id]
		psyker.wounds = maxi(0, int(psyker.get("wounds", 0)) - 2)
		return {"ok": true, "self_mortal_wounds": 2}
	if roll <= 5:
		_set_mark(state, "horrible-fascination:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "phase": "shooting"})
		return {"ok": true, "hit_penalty": true}
	_set_mark(state, "horrible-fascination-shoot:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "phase": "shooting"})
	return {"ok": true, "cannot_shoot": true}

static func apply_discordant_disruption(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state):
		return false
	# Discordant Disruption (Infernal Enrapturess): enemy Psyker within 12" has Hazardous Psychic weapons.
	return _squad_has_keyword(state, enemy_squad, "PSYKER") and _within_enemy_aura(state, enemy_squad, "infernal-enrapturess", 12.0)

static func apply_feculent_despair(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	# Feculent Despair (Poxbringer aura): Battle-shock test within 6" subtracts 1.
	return -1 if _within_enemy_aura(state, enemy_squad, "poxbringer", 6.0) else 0

static func battle_shock_reroll(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Shadow of Khorne (Skull Altar aura): friendly Khorne within 6" re-rolls Battle-shock.
	return _squad_has_god(state, squad, "KHORNE") and _within_aura(state, squad, "skull-altar", 6.0)

# ---------------------------------------------------------------------------
# Sheet-specific helpers
# ---------------------------------------------------------------------------

static func kairos_command_cp(state: Dictionary, squad: int, leadership_roll: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "kairos-fateweaver"):
		return {"error": "One Head Looks Forward requires Kairos Fateweaver."}
	if str(state.get("phase", "")) != "command":
		return {"error": "One Head Looks Forward is used at the end of your Command phase."}
	var target := 6
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) == "kairos-fateweaver":
			target = int(unit.get("leadership", unit.get("leadership_target", 6)))
			break
	if leadership_roll < target:
		return {"ok": true, "cp": 0}
	return {"ok": true, "cp": 1}

static func one_head_looks_back(state: Dictionary, squad: int, enemy_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "kairos-fateweaver"):
		return 0
	if not _within_range(state, squad, enemy_squad, 12.0):
		return 0
	var key := "one-head-looks-back:%d" % int(state.get("turn", 0))
	if int(state.get("chaos_daemons", {}).get("used_once", {}).get(key, 0)) > 0:
		return 0
	return 1

static func consume_one_head_looks_back(state: Dictionary) -> void:
	ensure_state(state)
	state.chaos_daemons.used_once["one-head-looks-back:%d" % int(state.get("turn", 0))] = 1

static func add_tally_of_pestilence(state: Dictionary, owner: int, destroyed_models: int = 1) -> int:
	ensure_state(state)
	var tally := int(state.chaos_daemons.tally.get(owner, 0)) + maxi(0, destroyed_models)
	state.chaos_daemons.tally[owner] = tally
	return tally

static func resolve_tally_of_pestilence(state: Dictionary, owner: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Chaos Daemons datasheet abilities are not enabled."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Tally of Pestilence is resolved at the start of your Command phase."}
	var tally := int(state.get("chaos_daemons", {}).get("tally", {}).get(owner, 0))
	if tally < 7:
		return {"ok": true, "cp": 0, "tally": tally}
	ensure_state(state)
	state.chaos_daemons.tally[owner] = 0
	return {"ok": true, "cp": 1, "tally": 0}

static func mark_infected_outbreak(state: Dictionary, squad: int, objective_id: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "plaguebearers"):
		return {"error": "Infected Outbreak requires Plaguebearers."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Infected Outbreak is used at the end of your Command phase."}
	if not _squad_near_controlled_objective(state, squad):
		return {"error": "Infected Outbreak requires an objective you control in range."}
	ensure_state(state)
	state.chaos_daemons.used_once["infected-outbreak:%s" % objective_id] = _owner(state, squad)
	return {"ok": true, "objective_id": objective_id}

static func objective_is_infected(state: Dictionary, objective_id: String, owner: int) -> bool:
	return int(state.get("chaos_daemons", {}).get("used_once", {}).get("infected-outbreak:%s" % objective_id, -1)) == owner

static func _squad_near_controlled_objective(state: Dictionary, squad: int) -> bool:
	var owner := _owner(state, squad)
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary or int(objective.get("controller", -1)) != owner:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

static func resolve_grotesque_regeneration(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "beasts-of-nurgle"):
		return 0
	var healed := 0
	for unit: Dictionary in _units(state, squad, true):
		var maximum := int(unit.get("max_wounds", unit.get("wounds", 0)))
		var missing := maximum - int(unit.get("wounds", 0))
		if missing > 0:
			unit.wounds = maximum
			healed += missing
	return healed

static func reverberating_summons(state: Dictionary, owner: int, model_id: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Reverberating Summons requires a Great Unclean One."}
	if _slug(state.units[model_id]) != "great-unclean-one":
		return {"error": "Reverberating Summons requires a Great Unclean One."}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != owner or _slug(unit) != "plaguebearers":
			continue
		if int(unit.get("wounds", 0)) > 0:
			continue
		if Geometry.edge(state.units[model_id], unit) <= 12.001:
			unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
			return {"ok": true, "returned": true}
	return {"ok": true, "returned": false}

static func harmonic_alignment_return(state: Dictionary, squad: int, amount: int) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "infernal-enrapturess"):
		return {"error": "Harmonic Alignment requires an Infernal Enrapturess leading a unit."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Harmonic Alignment is used in your Command phase."}
	var returned := 0
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if returned >= clampi(amount, 1, 3):
			break
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if str(unit.get("attachment_role", "")) != "bodyguard":
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		returned += 1
	return {"ok": true, "returned": returned}

static func champion_slayer_heal(state: Dictionary, model_id: int, amount: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "rendmaster-on-blood-throne":
		return 0
	var healed := mini(maxi(0, amount), maxi(0, int(unit.get("max_wounds", 1)) - int(unit.get("wounds", 0))))
	unit.wounds = int(unit.get("wounds", 0)) + healed
	return healed

static func skulls_for_khorne_cp(state: Dictionary, killer_squad: int, target_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, killer_squad, "skulltaker"):
		return 0
	return 1 if _squad_has_keyword(state, target_squad, "CHARACTER") else 0

static func relentless_carnage_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "bloodthirster"):
		return 0
	var mortals := 0
	for _i in range(8):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals

static func brass_stampede_mortal_wounds(state: Dictionary, squad: int, d6_roller: Callable, d3_roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "bloodcrushers"):
		return 0
	var models := _units(state, squad, true).size()
	var mortals := 0
	for _i in range(models):
		if int(d6_roller.call()) >= 4:
			mortals += clampi(int(d3_roller.call()) if d3_roller.is_valid() else 2, 1, 3)
	return mortals

static func slashing_dive_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "screamers"):
		return 0
	var mortals := 0
	for _i in range(_units(state, squad, true).size()):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals

static func xiratps_sorcerous_barrages(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "the-blue-scribes"):
		return 0
	if str(state.get("phase", "")) != "movement" or not _within_range(state, squad, target_squad, 6.0):
		return 0
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll <= 1:
		return 0
	if roll <= 3:
		return 1
	if roll <= 5:
		return 2
	return 4

static func no_prey_can_evade_double_roll(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "chaos-daemons-shalaxi-helbane")

static func alter_reality_available(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	if _slug(state.units[model_id]) != "fluxmaster":
		return false
	return int(state.get("chaos_daemons", {}).get("used_once", {}).get("altered-reality:%d" % int(state.get("battle_round", 1)), 0)) == 0

static func consume_alter_reality(state: Dictionary) -> Dictionary:
	ensure_state(state)
	var key := "altered-reality:%d" % int(state.get("battle_round", 1))
	if int(state.chaos_daemons.used_once.get(key, 0)) > 0:
		return {"error": "Altered Reality has already been used this battle round."}
	state.chaos_daemons.used_once[key] = 1
	return {"ok": true, "value": 6}

static func activate_unholy_vigour(state: Dictionary, model_id: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Unholy Vigour requires a Daemon Prince."}
	if _slug(state.units[model_id]) != "daemon-prince-of-chaos":
		return {"error": "Unholy Vigour requires a Daemon Prince of Chaos."}
	var key := "unholy-vigour:%d" % model_id
	if int(state.get("chaos_daemons", {}).get("used_once", {}).get(key, 0)) > 0:
		return {"error": "Unholy Vigour has already been used this battle."}
	ensure_state(state)
	state.chaos_daemons.used_once[key] = 1
	_set_mark(state, key, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true, "invulnerable": 3}

static func set_shadow_form(state: Dictionary, form: String) -> Dictionary:
	if not enabled(state):
		return {"error": "Chaos Daemons datasheet abilities are not enabled."}
	if form not in ["wreathed-in-shadows", "pall-of-despair", "shadow-lord"]:
		return {"error": "Unknown Shadow Form ability: %s" % form}
	ensure_state(state)
	state.chaos_daemons.modes["shadow-form"] = form
	return {"ok": true, "form": form}

static func shadow_form(state: Dictionary) -> String:
	return str(state.get("chaos_daemons", {}).get("modes", {}).get("shadow-form", ""))

static func _shadow_form_active(state: Dictionary, form: String) -> bool:
	return shadow_form(state) == form

static func _shadow_lord_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _shadow_form_active(state, "shadow-lord"):
		return false
	return _within_aura(state, squad, "belakor", 6.0) and _squad_has_keyword(state, squad, "LEGIONES DAEMONICA")

static func pall_of_despair_targets(state: Dictionary) -> Array[int]:
	var targets: Array[int] = []
	if not enabled(state) or not _shadow_form_active(state, "pall-of-despair"):
		return targets
	var owner := int(state.get("active", -1))
	for key: Variant in state.get("squads", {}):
		var enemy := int(key)
		if _owner(state, enemy) == owner or not _below_starting_strength(state, enemy):
			continue
		if _within_enemy_aura(state, enemy, "belakor", 9.0):
			targets.append(enemy)
	return targets

static func resolve_pall_of_despair(state: Dictionary, model_id: int, failed_units: int, d3_roller: Callable) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "belakor" or not _shadow_form_active(state, "pall-of-despair"):
		return 0
	var healed := 0
	for _i in range(maxi(0, failed_units)):
		healed += clampi(int(d3_roller.call()) if d3_roller.is_valid() else 2, 1, 3)
	healed = mini(healed, maxi(0, int(unit.get("max_wounds", 1)) - int(unit.get("wounds", 0))))
	unit.wounds = int(unit.get("wounds", 0)) + healed
	return healed

static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _units(state, squad, true)
	if living.is_empty():
		return false
	var starting := maxi(living.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", living.size())))
	if starting == 1 and living.size() == 1:
		return int(living[0].get("wounds", 0)) < int(living[0].get("max_wounds", living[0].get("wounds", 0)))
	return living.size() < starting

static func daemonic_lord_lone_operative(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "daemon-prince-of-chaos":
		return false
	var owner := int(unit.get("owner", -1))
	for key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[key]
		if int(key) == model_id or int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if _has_keyword(other, "INFANTRY") and _unit_is_daemon(other) and Geometry.edge(unit, other) <= 3.001:
			return true
	return false

static func scuttling_walker_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "soul-grinder")

static func set_master_of_magicks(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "lord-of-change"):
		return {"error": "Master of Magicks requires a Lord of Change."}
	if mode not in ["ignores-cover", "lethal-hits", "sustained-hits-d3"]:
		return {"error": "Unknown Master of Magicks ability: %s" % mode}
	ensure_state(state)
	state.chaos_daemons.modes["master-of-magicks:%d" % squad] = mode
	return {"ok": true, "mode": mode}

static func set_harbinger_of_death(state: Dictionary, model_id: int, mode: String) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Harbinger of Death requires a Daemon Prince with Wings."}
	if _slug(state.units[model_id]) != "daemon-prince-of-chaos-with-wings":
		return {"error": "Harbinger of Death requires a Daemon Prince with Wings."}
	if mode not in ["lethal-hits", "precision", "sustained-hits"]:
		return {"error": "Unknown Harbinger of Death ability: %s" % mode}
	ensure_state(state)
	state.chaos_daemons.modes["harbinger:%d" % model_id] = mode
	return {"ok": true, "mode": mode}

static func activate_malefic_destruction(state: Dictionary, model_id: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Malefic Destruction requires a Daemon Prince with Wings."}
	if _slug(state.units[model_id]) != "daemon-prince-of-chaos-with-wings":
		return {"error": "Malefic Destruction requires a Daemon Prince with Wings."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Malefic Destruction is used at the start of the Fight phase."}
	var key := "malefic-destruction:%d" % model_id
	if int(state.get("chaos_daemons", {}).get("used_once", {}).get(key, 0)) > 0:
		return {"error": "Malefic Destruction has already been used this battle."}
	ensure_state(state)
	state.chaos_daemons.used_once[key] = 1
	_set_mark(state, key, {"turn": int(state.get("turn", 0)), "phase": "fight"})
	return {"ok": true, "attacks": 3}

static func set_delightful_agonies(state: Dictionary, model_id: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Delightful Agonies requires Syll'esske."}
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "syllesske":
		return {"error": "Delightful Agonies requires Syll'esske."}
	var key := "delightful-agonies:%d" % model_id
	if int(state.get("chaos_daemons", {}).get("used_once", {}).get(key, 0)) > 0:
		return {"error": "Delightful Agonies has already been used."}
	ensure_state(state)
	state.chaos_daemons.used_once[key] = 1
	if (int(roller.call()) if roller.is_valid() else 1) < 2:
		return {"ok": true, "returned": false}
	unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
	return {"ok": true, "returned": true}

static func set_hysterical_frenzy_fight(state: Dictionary, model_id: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Hysterical Frenzy requires a Tormentbringer."}
	var unit: Dictionary = state.units[model_id]
	if not _squad_has_slug(state, int(unit.get("squad", -1)), "tormentbringer"):
		return {"error": "Hysterical Frenzy requires a Tormentbringer."}
	var key := "fought:%d:%d:%s" % [model_id, int(state.get("turn", 0)), str(state.get("phase", ""))]
	if bool(state.get("chaos_daemons", {}).get("fought", {}).get(key, false)):
		return {"error": "This model has already fought this phase."}
	ensure_state(state)
	state.chaos_daemons.fought[key] = true
	return {"ok": true, "fight": true, "remove_after": true}

static func mark_fought(state: Dictionary, model_id: int) -> void:
	ensure_state(state)
	state.chaos_daemons.fought["fought:%d:%d:%s" % [model_id, int(state.get("turn", 0)), str(state.get("phase", ""))]] = true

static func can_enter_strategic_reserves(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Hunters from the Warp (Flesh Hounds) / Rider of the Immaterial Winds (Fateskimmer).
	if not (_squad_has_slug(state, squad, "flesh-hounds") or _squad_has_slug(state, squad, "fateskimmer")):
		return false
	for unit: Dictionary in _units(state, squad, true):
		for key: Variant in state.get("squads", {}):
			var enemy := int(key)
			if _owner(state, enemy) == _owner(state, squad):
				continue
			for other: Dictionary in _units(state, enemy, true):
				if Geometry.within_engagement(unit, other):
					return false
	return true

static func seed_the_garden_of_nurgle(state: Dictionary, model_id: int, terrain_id: String) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Seed the Garden of Nurgle requires Horticulous Slimux."}
	if _slug(state.units[model_id]) != "horticulous-slimux":
		return {"error": "Seed the Garden of Nurgle requires Horticulous Slimux."}
	if str(state.get("phase", "")) != "movement":
		return {"error": "Seed the Garden of Nurgle is used at the end of your Movement phase."}
	ensure_state(state)
	state.chaos_daemons.marks["seed-garden:%d" % int(state.units[model_id].get("owner", -1))] = {"terrain": terrain_id}
	return {"ok": true, "terrain": terrain_id}

static func fortification_ranged_hit_modifier(state: Dictionary, target_squad: int, pistol: bool, only_engaged_with_fortifications: bool) -> int:
	if not enabled(state) or pistol or not only_engaged_with_fortifications:
		return 0
	for unit: Dictionary in _units(state, target_squad, true):
		if _has_keyword(unit, "FORTIFICATION") or _slug(unit) in ["feculent-gnarlmaw", "skull-altar"]:
			return -1
	return 0

static func fortification_cover(state: Dictionary, target_squad: int, fully_visible: bool) -> bool:
	if not enabled(state) or fully_visible:
		return false
	for unit: Dictionary in _units(state, target_squad, true):
		if _slug(unit) in ["feculent-gnarlmaw", "skull-altar"]:
			return true
	return false

static func fortification_desperate_escape_exempt(state: Dictionary, target_squad: int, battle_shocked: bool, moves_over_enemy: bool) -> bool:
	if not enabled(state) or not battle_shocked or moves_over_enemy:
		return false
	for unit: Dictionary in _units(state, target_squad, true):
		if _slug(unit) in ["feculent-gnarlmaw", "skull-altar"]:
			return true
	return false

static func is_supreme_commander(state: Dictionary, model_id: int) -> bool:
	return enabled(state) and state.get("units", {}).has(model_id) and _slug(state.units[model_id]) == "belakor"

static func manifestation_of_destruction(state: Dictionary, model_id: int) -> bool:
	return enabled(state) and state.get("units", {}).has(model_id) and _slug(state.units[model_id]) == "exalted-flamer"

static func greater_daemon_aura_applies(state: Dictionary, squad: int, god: String) -> bool:
	if not enabled(state) or not _squad_has_god(state, squad, god):
		return false
	for key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[key]
		if int(source.get("owner", -2)) != _owner(state, squad) or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) not in GREATER_DAEMON_SLUGS or _god(source) != god:
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= 6.001:
				return true
	return false

static func formless_horror_targeting(state: Dictionary, enemy_squad: int, battle_shock_passed: bool) -> bool:
	if not enabled(state):
		return true
	# Formless Horror (The Changeling): a failed Battle-shock blocks targeting this phase.
	if battle_shock_passed:
		return true
	_set_mark(state, "formless-horror:%d" % enemy_squad, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return false

static func cannot_target_changeling(state: Dictionary, enemy_squad: int) -> bool:
	return enabled(state) and _same_phase(state, "formless-horror:%d" % enemy_squad)

# ---------------------------------------------------------------------------
# Horrors
# ---------------------------------------------------------------------------

static func horrors_mode(state: Dictionary, squad: int) -> String:
	for unit: Dictionary in _units(state, squad, false):
		if _slug(unit) == "pink-horrors":
			return str(unit.get("horrors_mode", "pink"))
	return "blue" if _squad_has_slug(state, squad, "blue-horrors") else "pink"

static func split_horrors(state: Dictionary, squad: int, pink_destroyed: int, blue_destroyed: int, roller: Callable) -> Dictionary:
	if not enabled(state):
		return {"error": "Chaos Daemons datasheet abilities are not enabled."}
	if not _squad_has_slug(state, squad, "pink-horrors") and not _squad_has_slug(state, squad, "blue-horrors"):
		return {"error": "Split requires Horrors."}
	var blue := 0
	var brimstone := 0
	for _i in range(maxi(0, pink_destroyed)):
		if int(roller.call()) >= 4:
			blue += 2
	for _i in range(maxi(0, blue_destroyed)):
		if int(roller.call()) >= 4:
			brimstone += 1
	return {"ok": true, "blue": blue, "brimstone": brimstone, "models_added": blue + brimstone}

static func exploding_horrors_mortal_wounds(state: Dictionary, squad: int, brimstone_models: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "blue-horrors"):
		return {"error": "Exploding Horrors requires Blue Horrors."}
	var mortals := 0
	var destroyed := 0
	for _i in range(maxi(0, brimstone_models)):
		if int(roller.call()) >= 4:
			destroyed += 1
			mortals += 1
	return {"ok": true, "destroyed": destroyed, "mortal_wounds": mortals}

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.chaos_daemons.marks = {}
	state.chaos_daemons.modes.erase("shadow-form")

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	var current := int(state.get("turn", 0))
	var kept: Dictionary = {}
	for key: Variant in state.chaos_daemons.marks:
		var record: Variant = state.chaos_daemons.marks[key]
		if record is Dictionary and int(record.get("until_turn", -1)) >= current + 1:
			kept[key] = record
	state.chaos_daemons.marks = kept
	state.chaos_daemons.fought = {}
