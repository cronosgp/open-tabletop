extends RefCounted
## Visual-only aliases for playable profiles. Never infer game rules from model names.
## This Necron body was visually verified in docs/data/model-import-validation.md.
## Its parent is a separate base; the board already supplies the gameplay base.
const VERIFIED_NECRON_BODY = "https://steamusercontent-a.akamaihd.net/ugc/1344838192475887657/22D8862FB1ED4E13B18FDC6F3CA44A064C13D17C/"
const Assets = preload("res://scripts/local_models.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const PROFILE_NAME_OVERRIDES := {
	"adrax-agatone": "Adrax Agatone Salamanders",
	"mephiston": "Chief Librarian Mephiston",
	"emperor-s-champion": "Emperor’s Champion",
	"eradicator-squad-with-melta-rifles": "Eradicator Squad with Melta Rifles",
	"black-templars-gladiator-lancer": "Gladiator Lancer",
	"black-templars-gladiator-reaper": "Gladiator Reaper",
	"black-templars-gladiator-valiant": "Gladiator Valiant",
	"black-templars-impulsor": "Impulsor",
	"invader-atvs": "Invader ATVs",
	"kor-sarro-khan": "Kor’sarro Khan",
	"nephilim-jetfighter": "Nephilim Jetfighter",
	"marneus-calgar": "Marneus Calgar",
	"black-templars-repulsor": "Repulsor",
	"black-templars-repulsor-executioner": "Repulsor Executioner",
	"ravenwing-dark-talon": "Ravenwing Dark Talon"
}
## Reviewed visual-only fallbacks for profiles without a compatible exact-named OBJ.
## These choices affect appearance only; they do not change datasheets or army rules.
const PROFILE_VISUAL_ALIASES := {
	"adrax-agatone": ["Salamanders Captain"],
	"asmodai": ["Asmodai (Old Model)", "Asmodai"],
	"astorath": ["Astorath the Grim"],
	"belial": ["Belial - Grandmaster Of The Deathwing"],
	"caanok-var": ["Caanok Vaar"],
	"captain-on-bike": ["Ravenwing Captain on Bike"],
	"captain-titus": ["Wardens Of Ultramar - Captain Titus"],
	"deathwatch-terminator-squad": ["Deathwatch Terminator Captain with Power Fist"],
	"decimus-kill-team": ["Deathwatch Veteran"],
	"eradicator-squad-with-heavy-bolters": ["Primaris Eradicator w/Heavy Melta Rifle"],
	"fortis-kill-team": ["Intercessor"],
	"indomitor-kill-team": ["Heavy Intercessor 1"],
	"kaius-konorius": ["Primaris Captain"],
	"land-raider-excelsior": ["Ultramarine Land Raider"],
	"land-speeder": ["Land Speeder - Blood Angels"],
	"land-speeder-vengeance": ["Landspeeder Vengeance"],
	"marshal": ["Black Templars Marshal"],
	"nephilim-jetfighter": ["Ultramarine Stormtalon Gunship"],
	"spectrus-kill-team": ["Infiltrator"],
	"relic-razorback": ["Razorback Lascannon"],
	"suboden-khan": ["Khan on Bike"],
	"talonstrike-kill-team": ["Assault Intercessor with Jump Pack 4"],
	"wardens-of-ultramar": ["Wardens Of Ultramar - Veteran Sergeant Metaurus"],
	"ravenwing-dark-talon": ["Ultramarine Stormtalon Gunship"],
	"wolf-guard-headtakers": ["Headtakers"],
	"wulfen-with-storm-shields": ["Wulfen - Thunderhammer & Stormshield"]
}
## Reviewed TTS labels for complete Intercessor Sergeant assemblies. Keys mirror
## the two presentation-only weapon choices used by the current setup controls.
const INTERCESSOR_SERGEANT_VARIANT_NAMES := {
	"bolt-rifle|knives-and-fists": ["Intercessors Sgt w/ Bolt Rifle", "Intercessor Sgt w/ Bolt Rifle", "Intercessor Sergeant - Bolt Rifle", "Intercessor Sergeant - BR"],
	"bolt-rifle|power-weapon": ["Intercessors Sgt w/ Bolt Rifle and Power Sword", "Intercessor Sgt w/ Bolt Rifle and Power Sword", "Intercessor Sergeant - Bolt Rifle and Power Sword", "Intercessor Sergeant - BR - PS"],
	"bolt-rifle|thunder-hammer": ["Intercessors Sgt w/ Bolt Rifle and Thunder Hammer", "Intercessor Sgt w/ Bolt Rifle and Thunder Hammer", "Intercessor Sgt with hammer n rifle", "Intercessor Sergeant - Bolt Rifle and Thunder Hammer"],
	"plasma-pistol|chainsword": ["Intercessors Sgt w/ Plasma Pistol and Chainsword", "Intercessors Sgt w/ Plasma Pistol and  Chainsword", "Intercessor Sgt w/ Plasma Pistol and Chainsword"],
	"plasma-pistol|power-weapon": ["Intercessors Sgt w/ Plasma Pistol and Power Sword", "Intercessor Sgt w/ Plasma Pistol and Power Sword"],
	"plasma-pistol|power-fist": ["Intercessors Sgt w/ Plasma Pistol and Power Fist", "Intercessor Sgt w/ Plasma Pistol and Power Fist"],
	"plasma-pistol|thunder-hammer": ["Intercessors Sgt w/ Plasma Pistol and Thunder Hammer", "Intercessor Sgt w/ Plasma Pistol and Thunder Hammer"]
}
const INTERCESSOR_SERGEANT_DEFAULT_ROLE := "intercessor-sergeant:default"
const INTERCESSOR_GRENADIER_ROLE := "intercessor-model:grenade-launcher"
const INTERCESSOR_GRENADIER_VARIANT_NAMES := ["Intercessor w/ Grenade Launcher", "Intercessor Grenadier"]
static var _names_loaded := false
static var _profile_names: Dictionary = {}
static var _profile_model_roles: Dictionary = {}
static var _profile_records: Dictionary = {}
static var _profile_descriptors: Dictionary = {}

const SUBUNIT_QUALIFIER_TOKENS := [
	"assault", "heavy", "jump", "jetpack", "terminator", "gravis", "phobos",
	"bike", "outrider", "chaos", "death", "blightlord", "deathshroud", "scarab",
	"occult", "ancient", "captain", "librarian", "chaplain", "lieutenant",
	"apothecary", "techmarine", "dreadnought", "venerable", "brutalis", "redemptor",
	"ballistus", "bladeguard", "sternguard", "vanguard", "hellblaster", "eliminator",
	"infiltrator", "incursor", "reiver", "aggressor", "eradicator", "desolation",
	"centurion", "devastator", "scout", "wolf", "wulfen", "blood", "grey", "black",
	"dark", "ravenwing", "deathwing", "sanguinary", "victrix"
]

const COMMON_WEAPON_SHORTHAND_MAP := {
	"gl": ["astartes-grenade-launcher", "grenade-launcher"],
	"grenade-launcher": ["astartes-grenade-launcher", "grenade-launcher"],
	"br": ["bolt-rifle"],
	"auto-bolt-rifle": ["bolt-rifle"],
	"stalker-bolt-rifle": ["bolt-rifle"],
	"ps": ["power-weapon", "master-crafted-power-weapon", "relic-blade"],
	"power-sword": ["power-weapon", "master-crafted-power-weapon", "relic-blade"],
	"power-axe": ["power-weapon", "master-crafted-power-weapon"],
	"power-maul": ["power-weapon", "master-crafted-power-weapon"],
	"power-lance": ["power-weapon", "master-crafted-power-weapon"],
	"pf": ["power-fist"],
	"th": ["thunder-hammer"],
	"hammer": ["thunder-hammer"],
	"ss": ["storm-shield", "relic-shield", "blizzard-shield", "praesidium-shield"],
	"stormshield": ["storm-shield", "relic-shield", "blizzard-shield", "praesidium-shield"],
	"shield": ["storm-shield", "relic-shield", "blizzard-shield", "praesidium-shield"],
	"cs": ["astartes-chainsword", "chainsword"],
	"chainsword": ["astartes-chainsword", "chainsword"],
	"pp": ["plasma-pistol"],
	"hf": ["hand-flamer"],
	"hb": ["heavy-bolter", "twin-heavy-bolter"],
	"mm": ["multi-melta"],
	"ac": ["assault-cannon", "twin-assault-cannon"],
	"assault-cannon": ["assault-cannon", "twin-assault-cannon"],
	"sb": ["storm-bolter"],
	"lc": ["lightning-claws", "twin-lightning-claws"],
	"claws": ["lightning-claws", "twin-lightning-claws"],
	"reaper": ["gauss-reaper"],
	"flayer": ["gauss-flayer"],
	"sniper": ["bolt-sniper-rifle"],
	"lasfusil": ["las-fusil"],
	"incinerator": ["plasma-incinerator"],
	"exterminator": ["plasma-exterminators"],
	"exterminators": ["plasma-exterminators"],
	"boltstorm": ["auto-boltstorm-gauntlets"],
	"fragstorm": ["fragstorm-grenade-launcher"],
	"flamer": ["flamer", "hand-flamer", "heavy-flamer", "flamestorm-gauntlets", "baal-flamestorm-cannon", "pyrecannon"],
	"flamers": ["flamestorm-gauntlets", "flamer", "heavy-flamer", "baal-flamestorm-cannon", "pyrecannon"],
	"tesla": ["tesla-carbine"],
	"gauss": ["gauss-blaster", "gauss-flayer", "gauss-reaper"],
}

static func choose(definition: String, entries: Array) -> Dictionary:
	if not supported_definition(definition): return {"error": "No visual alias for " + definition, "variants": 0, "options": [], "visual_alias": false}
	var options := variants(definition, entries)
	if options.is_empty(): return {"error": "No compatible complete OBJ for " + definition + ". Select a model manually in Models.", "variants": 0, "options": [], "visual_alias": uses_reviewed_visual_alias(definition)}
	return {"error": "", "entry": options[0], "variants": options.size(), "options": options, "visual_alias": _is_reviewed_alias_entry(definition, options[0])}

static func uses_reviewed_visual_alias(definition: String) -> bool:
	if not definition.begins_with("40kdc:11e:"): return false
	var identity_parts := definition.split(":")
	var identity: String = identity_parts[-1] if not identity_parts.is_empty() else definition
	return PROFILE_VISUAL_ALIASES.has(identity)

static func supported_definition(definition: String) -> bool:
	if not definition.begins_with("40kdc:11e:"): return false
	if not _profile_alias_names(definition).is_empty(): return true
	if not _profile_name(definition).is_empty(): return true
	for suffix in [":intercessor-squad", ":assault-intercessor-squad", ":heavy-intercessor-squad", ":aggressor-squad", ":necron-warriors", ":terminator-squad", ":immortals", ":hellblaster-squad", ":bladeguard-veteran-squad", ":captain", ":chaplain"]:
		if definition.ends_with(suffix): return true
	return false

static var _noise_regexes: Array[RegEx] = []
static var _trailing_mm_regex: RegEx = null

static func _label_noise_regexes() -> Array[RegEx]:
	if not _noise_regexes.is_empty():
		return _noise_regexes
	for pattern: String in [
		"(?i)\\b\\d+\\s*/\\s*\\d+\\b",
		"(?i)#\\d+\\b",
		"(?i)\\bphotoscan(?:\\s+\\d{4}-\\d{2}-\\d{2})?\\b",
		"(?i)\\bpart\\s+\\d+\\b",
		"(?i)\\btexturable\\s+topper\\b",
	]:
		var rx := RegEx.new()
		if rx.compile(pattern) == OK:
			_noise_regexes.append(rx)
	return _noise_regexes

static func clean_match_label(raw_name: String) -> String:
	var cleaned := Assets.clean_display_name(raw_name)
	for rx: RegEx in _label_noise_regexes():
		cleaned = rx.sub(cleaned, " ", true)
	var parts: Array[String] = []
	for word: String in cleaned.split(" ", false):
		var trimmed := word.strip_edges()
		if not trimmed.is_empty():
			parts.append(trimmed)
	var compact := " ".join(parts).strip_edges()
	if _trailing_mm_regex == null:
		var mm_rx := RegEx.new()
		if mm_rx.compile("(?i)\\s+\\d+(?:\\s*x\\s*\\d+)?\\s*mm$") == OK:
			_trailing_mm_regex = mm_rx
	if _trailing_mm_regex != null:
		compact = _trailing_mm_regex.sub(compact, "", false).strip_edges()
	return compact

static func _entry_family_root(entry: Dictionary) -> String:
	var explicit := str(entry.get("family_root_path", "")).strip_edges()
	if not explicit.is_empty():
		return explicit
	return str(Assets._state_family_info(str(entry.get("path", ""))).get("family_root_path", ""))

static func _entry_state_key(entry: Dictionary) -> String:
	var explicit := str(entry.get("state_key", "")).strip_edges()
	if not explicit.is_empty():
		return explicit
	return str(Assets._state_family_info(str(entry.get("path", ""))).get("state_key", "base"))

static func variants(definition: String, entries: Array) -> Array[Dictionary]:
	entries = entries.filter(func(entry: Dictionary) -> bool: return entry.get("visual_category", "miniature") == "miniature")
	var result := _base_variants(definition, entries)
	# Generated associations supplement the old aliases without redefining rules.
	for entry: Dictionary in equipment_variants(definition, entries):
		var replaced := false
		for index in range(result.size()):
			if result[index].get("variant_id", "") == entry.variant_id:
				result[index] = entry
				replaced = true
				break
		if not replaced: result.append(entry)
	var known: Dictionary = {}
	for entry: Dictionary in result: known[str(entry.get("variant_id", ""))] = true
	for role_entry: Dictionary in intercessor_sergeant_variants(definition, entries):
		var identity := str(role_entry.get("variant_id", ""))
		if identity.is_empty(): continue
		if known.has(identity):
			for index in range(result.size()):
				if result[index].get("variant_id", "") == identity:
					if result[index].get("visual_definitions", []).is_empty(): result[index] = role_entry
					else: result[index]["visual_role"] = str(role_entry.get("visual_role", ""))
			continue
		known[identity] = true
		result.append(role_entry)
	for role_entry: Dictionary in intercessor_grenadier_variants(definition, entries):
		var identity := str(role_entry.get("variant_id", ""))
		if identity.is_empty(): continue
		if known.has(identity):
			for index in range(result.size()):
				if result[index].get("variant_id", "") == identity:
					if result[index].get("visual_definitions", []).is_empty(): result[index] = role_entry
					else: result[index]["visual_role"] = str(role_entry.get("visual_role", ""))
			continue
		known[identity] = true
		result.append(role_entry)
	_append_state_family_siblings(result, entries, known)
	return result

static func _append_state_family_siblings(result: Array[Dictionary], entries: Array, known: Dictionary) -> void:
	if result.is_empty() or entries.is_empty():
		return
	var matched_roots: Dictionary = {}
	for variant: Dictionary in result:
		var root := _entry_family_root(variant)
		if not root.is_empty() and not matched_roots.has(root):
			matched_roots[root] = variant
		if str(variant.get("family_root_path", "")).is_empty() and not root.is_empty():
			variant["family_root_path"] = root
		if str(variant.get("state_key", "")).is_empty():
			variant["state_key"] = _entry_state_key(variant)
	if matched_roots.is_empty():
		return
	var siblings: Array[Dictionary] = []
	for raw_entry: Variant in entries:
		if not raw_entry is Dictionary:
			continue
		var entry: Dictionary = raw_entry
		if entry.get("visual_category", "miniature") != "miniature" or "/ChildObjects/" in str(entry.get("path", "")):
			continue
		var lower_raw := str(entry.get("name", "")).to_lower()
		if "component" in lower_raw or "base" in lower_raw:
			continue
		var root := _entry_family_root(entry)
		if root.is_empty() or not matched_roots.has(root):
			continue
		if _entry_state_key(entry) == "base" and str(matched_roots[root].get("state_key", "base")) == "base":
			continue
		var plan := Assets.component_plan(entry)
		if not _complete_visual_source(entry, plan):
			continue
		var identity := _source_variant_identity(entry, plan.components).sha256_text()
		if known.has(identity):
			continue
		known[identity] = true
		var sibling := entry.duplicate(true)
		sibling["variant_id"] = identity
		sibling["family_root_path"] = root
		sibling["state_key"] = _entry_state_key(entry)
		sibling["state_sibling_of"] = str(matched_roots[root].get("name", ""))
		if str(sibling.get("source_group_hint", "")).is_empty():
			sibling["source_group_hint"] = str(matched_roots[root].get("source_group_hint", ""))
		siblings.append(sibling)
	siblings.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("state_key", "")) < str(b.get("state_key", ""))
	)
	for sibling: Dictionary in siblings:
		result.append(sibling)

static func equipment_variants(definition: String, entries: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var known := {}
	var unindexed_entries: Array[Dictionary] = []
	for entry: Dictionary in entries:
		if entry.get("visual_category", "miniature") != "miniature" or "/ChildObjects/" in str(entry.get("path", "")): continue
		if definition not in entry.get("visual_definitions", []):
			if entry.get("visual_definitions", []).is_empty(): unindexed_entries.append(entry)
			continue
		var plan := Assets.component_plan(entry)
		if not _complete_visual_source(entry, plan): continue
		var identity := _source_variant_identity(entry, plan.components).sha256_text()
		if known.has(identity): continue
		known[identity] = true
		var option := entry.duplicate(true)
		option.variant_id = identity
		if not option.get("visual_weapons", []).is_empty() or not str(option.get("visual_model_role", "")).is_empty() or option.get("visual_role_constraints", {}).has(definition):
			option.visual_role = "equipment:" + definition
		result.append(option)
	for entry: Dictionary in _inferred_equipment_variants(definition, unindexed_entries):
		var identity := str(entry.get("variant_id", ""))
		if identity.is_empty() or known.has(identity): continue
		known[identity] = true
		result.append(entry)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a.variant_id) < str(b.variant_id))
	return result

static func weapon_term(value: String) -> String:
	var normalized := _normalized_visual_label(value).replace("_", " ").replace("+", " ")
	while "  " in normalized: normalized = normalized.replace("  ", " ")
	return normalized.strip_edges().replace(" ", "-")

## Match the equipped instances, not a transient attack mode or a UI label.
static func equipment_visual_score(entry: Dictionary, definition: String, unit: Dictionary) -> int:
	return int(equipment_visual_assessment(entry, definition, unit).get("score", -1))

## Describes how much trustworthy local metadata agrees with a saved model loadout.
## Confidence is evidence coverage, not a probability or a claim about sculpt parity.
static func equipment_visual_assessment(entry: Dictionary, definition: String, unit: Dictionary) -> Dictionary:
	var assessment := {
		"score": -1,
		"confidence": "unverified",
		"role_match": false,
		"matched_weapons": [],
		"configured_weapons": [],
		"coverage": 0.0,
		"rationale": "No applicable local equipment or role evidence is available."
	}
	if definition not in entry.get("visual_definitions", []): return assessment
	var role := str(entry.get("visual_model_role", ""))
	if role == "sergeant" and not bool(unit.get("sergeant", false)):
		assessment.confidence = "conflict"
		assessment.rationale = "The catalog role is for a Sergeant, but the saved model is not a Sergeant."
		return assessment
	var role_bonus := 1 if role == "sergeant" else 0
	var constraints: Dictionary = entry.get("visual_role_constraints", {})
	var role_recorded := role == "sergeant"
	if constraints.has(definition):
		var constraint: Dictionary = constraints[definition]
		role_recorded = true
		if str(constraint.get("status", "")) in ["unresolved_model_role", "ambiguous_model_role"]:
			assessment.rationale = "The catalog model-role evidence is unresolved, so it cannot confirm compatibility."
			return assessment
		var actual_roles := model_roles(unit)
		var matched := false
		for expected: String in constraint.get("roles", []):
			for actual: String in actual_roles:
				if _model_role_matches(expected, actual): matched = true
		if not matched:
			assessment.confidence = "conflict"
			assessment.rationale = "The recorded catalog model role does not match the saved model role."
			return assessment
		role_bonus = 2
	elif not role.is_empty() and role != "sergeant":
		role_recorded = true
		var matched := false
		for actual: String in model_roles(unit):
			if _model_role_matches(role, actual): matched = true
		if not matched:
			assessment.confidence = "conflict"
			assessment.rationale = "The recorded catalog model role does not match the saved model role."
			return assessment
		role_bonus = 2
	elif not role.is_empty():
		role_recorded = true
		role_bonus = 1
	var equipped := {}
	for key: String in ["ranged_weapons", "melee_weapons"]:
		for weapon: Dictionary in unit.get(key, []):
			if not str(weapon.get("name", "")).is_empty(): equipped[weapon_term(str(weapon.name))] = true
			for profile: Dictionary in weapon.get("profiles", {}).values():
				var name := str(profile.get("name", ""))
				# Profile modes do not represent additional physical weapons.
				for separator: String in [" – ", " — ", " - "]:
					name = name.split(separator)[0]
				if not name.is_empty(): equipped[weapon_term(name)] = true
			if str(weapon.get("name", "")).is_empty() and weapon.get("profiles", {}).is_empty() and not str(weapon.get("id", "")).is_empty():
				equipped[weapon_term(str(weapon.id))] = true
	var configured_weapons: Array = equipped.keys()
	configured_weapons.sort()
	assessment.configured_weapons = configured_weapons
	assessment.role_match = role_recorded
	var weapons: Array = entry.get("visual_weapons", [])
	var aliases: Dictionary = entry.get("visual_weapon_aliases", {}).get(definition, {})
	var matched_weapons := {}
	for hint: Variant in weapons:
		var raw_term := weapon_term(str(hint))
		var term := raw_term
		if definition.ends_with(":intercessor-squad") and term == "grenade-launcher" and equipped.has("astartes-grenade-launcher"):
			term = "astartes-grenade-launcher"
		if not equipped.has(term):
			var aliased := weapon_term(str(aliases.get(raw_term, "")))
			if not aliased.is_empty() and equipped.has(aliased):
				term = aliased
			else:
				term = _resolve_weapon_synonym(raw_term, definition, equipped)
		if term.is_empty() or not equipped.has(term):
			assessment.confidence = "conflict"
			assessment.rationale = "A recorded catalog weapon hint does not match the saved physical weapons."
			assessment.score = -1
			return assessment
		matched_weapons[term] = true
	var matched_list: Array = matched_weapons.keys()
	matched_list.sort()
	assessment.matched_weapons = matched_list
	assessment.score = matched_list.size() * 10 + role_bonus
	if not matched_list.is_empty() and not configured_weapons.is_empty():
		assessment.coverage = float(matched_list.size()) / float(configured_weapons.size())
		if matched_list.size() == configured_weapons.size():
			assessment.confidence = "strong"
			assessment.rationale = "Catalog weapon hints cover all %d saved physical weapon%s." % [configured_weapons.size(), "" if configured_weapons.size() == 1 else "s"]
		else:
			assessment.confidence = "partial"
			assessment.rationale = "Catalog weapon hints cover %d of %d saved physical weapons." % [matched_list.size(), configured_weapons.size()]
	elif role_recorded:
		assessment.confidence = "role_only"
		assessment.rationale = "The catalog role matches, but no saved weapon is confirmed by weapon hints."
	else:
		assessment.confidence = "unverified"
		assessment.rationale = "No matching saved weapon or model-role evidence is recorded."
	return assessment

static func _model_role_matches(expected: String, actual: String) -> bool:
	var wanted := _name_tokens(expected)
	var present := _name_tokens(actual)
	if wanted.is_empty() or present.is_empty(): return false
	# Runtime role keys can be shorter than the source model name (e.g.
	# 'cenobyte' / 'Cenobyte Servitor'); both are bounded by the same datasheet.
	var wanted_present := true
	for token: String in wanted:
		if token not in present: wanted_present = false
	var present_wanted := true
	for token: String in present:
		if token not in wanted: present_wanted = false
	return wanted_present or present_wanted

static func model_roles(unit: Dictionary) -> Array[String]:
	var roles: Array[String] = []
	for key: String in unit:
		if key == "attachment_role" or not (key.ends_with("_role") or key == "model_role"): continue
		if unit[key] is String and not str(unit[key]).is_empty(): roles.append(str(unit[key]))
	if not roles.is_empty(): return roles
	_load_current_profile_names()
	var indexed_roles: Array = _profile_model_roles.get(str(unit.get("definition_id", "")), [])
	for key: String in unit:
		if not key.ends_with("_model") or not unit[key] is int: continue
		var index := int(unit[key])
		if index >= 0 and index < indexed_roles.size():
			for name: String in indexed_roles[index]:
				if not name.is_empty() and name not in roles: roles.append(name)
	if bool(unit.get("sergeant", false)) and "sergeant" not in roles: roles.append("sergeant")
	if roles.is_empty():
		var name := str(_profile_names.get(str(unit.get("definition_id", "")), ""))
		if not name.is_empty(): roles.append(name)
	return roles

static func _base_variants(definition: String, entries: Array) -> Array[Dictionary]:
	var exact_alias_names := _profile_alias_names(definition)
	var preferred_profile_name := _profile_name(definition)
	if not preferred_profile_name.is_empty():
		var preferred := _named_profile_variants(preferred_profile_name, entries)
		if not preferred.is_empty():
			var identities: Dictionary = {}
			for entry: Dictionary in preferred: identities[str(entry.get("variant_id", ""))] = true
			for fallback: Dictionary in _exact_named_variants(exact_alias_names, entries):
				if not identities.has(str(fallback.get("variant_id", ""))): preferred.append(fallback)
			return preferred
	if not exact_alias_names.is_empty(): return _exact_named_variants(exact_alias_names, entries)
	var token := ""
	if definition.ends_with(":intercessor-squad"): token = "intercessor"
	elif definition.ends_with(":assault-intercessor-squad"): token = "assault intercessor"
	elif definition.ends_with(":heavy-intercessor-squad"): token = "heavy intercessor"
	elif definition.ends_with(":necron-warriors"): token = "necron warrior"
	elif definition.ends_with(":terminator-squad"): token = "terminator"
	elif definition.ends_with(":immortals"): token = "immortal"
	elif definition.ends_with(":hellblaster-squad"): token = "hellblaster"
	elif definition.ends_with(":bladeguard-veteran-squad"): token = "bladeguard"
	elif definition.ends_with(":captain"): token = "captain"
	elif definition.ends_with(":chaplain"): token = "chaplain"
	if token.is_empty():
		var profile_name := _profile_name(definition)
		if profile_name.is_empty(): return []
		return _named_profile_variants(profile_name, entries)
	var candidates: Array[Dictionary] = []
	var seen: Dictionary = {}
	var expected_tokens := _name_tokens(_profile_name(definition))
	if expected_tokens.is_empty(): expected_tokens = _name_tokens(token)
	for entry: Dictionary in entries:
		var name := str(entry.get("name", "")).to_lower().replace("_", " ").replace("-", " ")
		if token not in name or "base" in name or "jump" in name: continue
		if token == "intercessor" and ("assault" in name or "heavy" in name): continue
		if token == "bladeguard" and "ancient" in name: continue
		if token == "captain":
			var rejected_captain_variant := false
			for phrase in ["terminator", "gravis", "phobos", "bike", "death company", "titus", "calgar", "lysander", "sicarius", "helbrecht", "artemis", "garadon"]:
				if phrase in name:
					rejected_captain_variant = true
					break
			if rejected_captain_variant: continue
		if token == "chaplain":
			var rejected_chaplain_variant := false
			for phrase in ["terminator", "bike", "death company", "grimaldus", "ulrik", "asmodai", "astorath", "lemartes"]:
				if phrase in name:
					rejected_chaplain_variant = true
					break
			if rejected_chaplain_variant: continue
		if token == "terminator" and ("captain" in name or "librarian" in name or "chaplain" in name or "chaos" in name or "blightlord" in name or "deathshroud" in name or "scarab occult" in name): continue
		var refs: Dictionary = entry.get("references", {})
		var verified_body: bool = token == "necron warrior" and refs.get("MeshURL", "") == VERIFIED_NECRON_BODY
		if ("/ChildObjects/" in str(entry.get("path", "")) or "component" in name) and not verified_body: continue
		var candidate_tokens := _name_tokens(str(entry.get("name", "")))
		var family_match := candidate_tokens == expected_tokens or (token == "immortal" and "immortal" in candidate_tokens and "gauss" in candidate_tokens)
		if not family_match and not verified_body: continue
		var plan := Assets.component_plan(entry)
		if not str(plan.get("error", "")).is_empty(): continue
		var identity := _source_variant_identity(entry, plan.components)
		if seen.has(identity): continue
		seen[identity] = true
		var rank := 0 if name.strip_edges() in [token, token + "s", "primaris " + token] else 1
		if token == "immortal" and "gauss" in name: rank = -1
		if verified_body: rank = -1
		candidates.append({"rank": rank, "key": identity, "entry": entry})
	if candidates.is_empty(): return []
	# Different paint schemes are equivalent visual variants; use a stable choice.
	candidates.sort_custom(func(a: Dictionary, b: Dictionary): return a.key < b.key if a.rank == b.rank else a.rank < b.rank)
	var result: Array[Dictionary] = []
	for candidate: Dictionary in candidates:
		var entry: Dictionary = candidate.entry.duplicate(true)
		entry.variant_id = candidate.key.sha256_text()
		result.append(entry)
	return result

static func intercessor_sergeant_visual_role(unit: Dictionary) -> String:
	if not bool(unit.get("sergeant", false)) or not str(unit.get("definition_id", "")).ends_with(":intercessor-squad"): return ""
	var key := "%s|%s" % [str(unit.get("intercessor_rifle_choice", "bolt-rifle")), str(unit.get("intercessor_melee_choice", "knives-and-fists"))]
	return "intercessor-sergeant:" + key if INTERCESSOR_SERGEANT_VARIANT_NAMES.has(key) else INTERCESSOR_SERGEANT_DEFAULT_ROLE

static func intercessor_model_visual_role(unit: Dictionary) -> String:
	if not str(unit.get("definition_id", "")).ends_with(":intercessor-squad"): return ""
	if bool(unit.get("sergeant", false)): return intercessor_sergeant_visual_role(unit)
	if bool(unit.get("intercessor_grenade_launcher", false)): return INTERCESSOR_GRENADIER_ROLE
	return ""

static func intercessor_grenadier_variants(definition: String, entries: Array) -> Array[Dictionary]:
	if not definition.ends_with(":intercessor-squad"): return []
	var result: Array[Dictionary] = []
	var seen: Dictionary = {}
	for alias: String in INTERCESSOR_GRENADIER_VARIANT_NAMES:
		var expected_label := _normalized_visual_label(alias)
		for entry: Dictionary in entries:
			if _normalized_visual_label(str(entry.get("name", ""))) != expected_label: continue
			if "/ChildObjects/" in str(entry.get("path", "")): continue
			var plan := Assets.component_plan(entry)
			if not _complete_visual_source(entry, plan): continue
			var identity := _source_variant_identity(entry, plan.components)
			var family_key := str(entry.get("source_group_hint", "")).to_lower().strip_edges() + "|" + geometry_identity(entry)
			if seen.has(family_key): continue
			seen[family_key] = true
			var role_entry: Dictionary = entry.duplicate(true)
			role_entry["variant_id"] = identity.sha256_text()
			role_entry["visual_role"] = INTERCESSOR_GRENADIER_ROLE
			result.append(role_entry)
	return result

static func intercessor_sergeant_variants(definition: String, entries: Array) -> Array[Dictionary]:
	if not definition.ends_with(":intercessor-squad"): return []
	var result: Array[Dictionary] = []
	var seen: Dictionary = {}
	var roles: Array = INTERCESSOR_SERGEANT_VARIANT_NAMES.keys()
	roles.sort()
	for loadout_key: String in roles:
		var aliases: Array = INTERCESSOR_SERGEANT_VARIANT_NAMES[loadout_key]
		for entry: Dictionary in entries:
			var label := _normalized_visual_label(str(entry.get("name", "")))
			var matches := false
			for alias: String in aliases:
				if label == _normalized_visual_label(alias):
					matches = true
					break
			if not matches or "/ChildObjects/" in str(entry.get("path", "")): continue
			var plan := Assets.component_plan(entry)
			if not _complete_visual_source(entry, plan): continue
			var identity := _source_variant_identity(entry, plan.components)
			var variant_id := identity.sha256_text()
			var family_key := str(entry.get("source_group_hint", "")).to_lower().strip_edges() + "|" + loadout_key + "|" + geometry_identity(entry)
			if seen.has(family_key): continue
			seen[family_key] = true
			var role_entry: Dictionary = entry.duplicate(true)
			role_entry["variant_id"] = variant_id
			role_entry["visual_role"] = "intercessor-sergeant:" + loadout_key
			result.append(role_entry)
	return result

static func _complete_visual_source(entry: Dictionary, plan: Dictionary) -> bool:
	if not str(plan.get("error", "")).is_empty(): return false
	var planned: Array = plan.get("components", [])
	var source: Variant = entry.get("components", null)
	if not source is Array: return int(entry.get("child_components", 0)) == 0 and planned.size() == 1
	var renderable_count := 0
	for component: Variant in source:
		if not component is Dictionary: return false
		if bool(component.get("base_candidate", false)) and not bool(entry.get("preserve_source_pose", false)): continue
		var kind := str(component.get("kind", ""))
		var refs: Dictionary = component.get("references", {})
		if kind == "CustomMesh" and not str(refs.get("MeshURL", "")).strip_edges().trim_prefix("{verifycache}").is_empty(): renderable_count += 1
		elif kind == "CustomAssetbundle" and (not str(refs.get("AssetbundleURL", "")).strip_edges().trim_prefix("{verifycache}").is_empty() or not str(refs.get("AssetbundleSecondaryURL", "")).strip_edges().trim_prefix("{verifycache}").is_empty()): renderable_count += 1
	return renderable_count > 0 and renderable_count == planned.size()

static func _normalized_visual_label(value: String) -> String:
	var normalized := value.to_lower().replace("’", "'").replace("&", " and ").replace("/", " ").replace("-", " ")
	for punctuation: String in ["'", ".", ",", ":", "(", ")"]: normalized = normalized.replace(punctuation, " ")
	var words: Array[String] = []
	for word: String in normalized.split(" ", false): words.append(word.strip_edges())
	return " ".join(words)

static func _is_reviewed_alias_entry(definition: String, entry: Dictionary) -> bool:
	var aliases := _profile_alias_names(definition)
	return str(entry.get("name", "")).strip_edges().to_lower() in aliases

static func _profile_alias_names(definition: String) -> Array[String]:
	var identity_parts := definition.split(":")
	var identity: String = identity_parts[-1] if not identity_parts.is_empty() else definition
	if PROFILE_VISUAL_ALIASES.has(identity):
		var reviewed: Array[String] = []
		for name: String in PROFILE_VISUAL_ALIASES[identity]: reviewed.append(name.to_lower())
		return reviewed
	if definition.ends_with(":death-company-marines-with-jump-packs"):
		return ["death company (jump) - chainsword", "death company marines with jump packs - eviscerator"]
	if definition.ends_with(":death-company-marines"): return ["death company - chainsword"]
	if definition.ends_with(":desolation-squad"): return ["primaris desolation squad sergeant"]
	if definition.ends_with(":scout-squad"): return ["scout bolter"]
	return []

static func _exact_named_variants(names: Array[String], entries: Array) -> Array[Dictionary]:
	var candidates: Array[Dictionary] = []
	var seen: Dictionary = {}
	for entry: Dictionary in entries:
		var normalized_name := str(entry.get("name", "")).strip_edges().to_lower()
		var name_rank := names.find(normalized_name)
		if name_rank < 0: continue
		if "component" in str(entry.get("name", "")).to_lower(): continue
		var plan := Assets.component_plan(entry)
		if not str(plan.get("error", "")).is_empty(): continue
		var identity := _source_variant_identity(entry, plan.components)
		if seen.has(identity):
			var existing_index := int(seen[identity])
			if name_rank < int(candidates[existing_index].rank): candidates[existing_index].rank = name_rank
			continue
		seen[identity] = candidates.size()
		candidates.append({"rank": name_rank, "key": identity, "entry": entry})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary): return str(a.key) < str(b.key) if a.rank == b.rank else a.rank < b.rank)
	var result: Array[Dictionary] = []
	for candidate: Dictionary in candidates:
		var entry: Dictionary = candidate.entry.duplicate(true)
		entry.variant_id = str(candidate.key).sha256_text()
		result.append(entry)
	return result

static func _named_profile_variants(profile_name: String, entries: Array) -> Array[Dictionary]:
	var target_tokens := _name_tokens(profile_name)
	if target_tokens.is_empty(): return []
	var candidates: Array[Dictionary] = []
	var seen: Dictionary = {}
	for entry: Dictionary in entries:
		if "component" in str(entry.get("name", "")).to_lower(): continue
		var entry_name := str(entry.get("name", ""))
		var candidate_tokens := _name_tokens(entry_name)
		var exact := candidate_tokens == target_tokens
		if not exact: continue
		var plan := Assets.component_plan(entry)
		if not str(plan.get("error", "")).is_empty(): continue
		var identity := _source_variant_identity(entry, plan.components)
		if seen.has(identity): continue
		seen[identity] = true
		candidates.append({"rank": 0 if exact else 1, "key": identity, "entry": entry})
	var has_exact := false
	for candidate: Dictionary in candidates:
		if int(candidate.rank) == 0: has_exact = true
	if has_exact:
		var exact_candidates: Array[Dictionary] = []
		for candidate: Dictionary in candidates:
			if int(candidate.rank) == 0: exact_candidates.append(candidate)
		candidates = exact_candidates
	candidates.sort_custom(func(a: Dictionary, b: Dictionary): return a.key < b.key if a.rank == b.rank else a.rank < b.rank)
	var result: Array[Dictionary] = []
	for candidate: Dictionary in candidates:
		var entry: Dictionary = candidate.entry.duplicate(true)
		entry.variant_id = str(candidate.key).sha256_text()
		result.append(entry)
	return result

static func _name_tokens(value: String) -> Array[String]:
	var cleaned := clean_match_label(value)
	var normalized := cleaned.to_lower().replace("’", "'").replace("-", " ")
	for punctuation: String in ["'", ".", ",", ":", "(", ")"]: normalized = normalized.replace(punctuation, " ")
	var tokens: Array[String] = []
	for token_value: String in normalized.split(" ", false):
		var token := token_value.strip_edges()
		if token in ["squad", "team", "with", "the", "and", "of", "in", "on", "armour", "armor"]: continue
		if token == "primaris" or token == "master": continue
		if token == "atvs": token = "atv"
		if token.length() > 4 and token.ends_with("s"): token = token.trim_suffix("s")
		if not token.is_empty() and token not in tokens: tokens.append(token)
	tokens.sort()
	return tokens

static func geometry_identity(entry: Dictionary) -> String:
	var geometry: Array = []
	var plan := Assets.component_plan(entry)
	for component: Dictionary in plan.get("components", []):
		var refs: Dictionary = component.references
		geometry.append([refs.get("MeshURL", ""), refs.get("AssetbundleURL", ""), component.get("transforms", [])])
	return JSON.stringify(geometry).sha256_text()

static func paint_reference(entry: Dictionary) -> String:
	var plan := Assets.component_plan(entry)
	var components: Array = plan.get("components", [])
	if components.size() != 1 or components[0].kind != "CustomMesh": return ""
	return str(components[0].references.get("DiffuseURL", ""))

static func _asset_identity(entry: Dictionary, components: Array) -> String:
	var references: Array = []
	for component: Dictionary in components:
		var refs: Dictionary = component.get("references", {})
		references.append([refs.get("MeshURL", ""), refs.get("DiffuseURL", ""), refs.get("NormalURL", ""), refs.get("AssetbundleURL", ""), refs.get("AssetbundleSecondaryURL", ""), component.get("transforms", [])])
	if references.is_empty():
		var refs: Dictionary = entry.get("references", {})
		references.append([refs.get("MeshURL", ""), refs.get("DiffuseURL", ""), refs.get("NormalURL", ""), refs.get("AssetbundleURL", ""), refs.get("AssetbundleSecondaryURL", "")])
	return JSON.stringify(references)

static func _source_variant_identity(entry: Dictionary, components: Array) -> String:
	# Keep distinct TTS objects selectable even when they reuse the same mesh
	# references. Geometry identity still deduplicates those objects for the
	# automatic distinct-sculpt pool.
	var guid := str(entry.get("guid", "")).strip_edges()
	var path := str(entry.get("path", "")).strip_edges()
	var source := ""
	if not guid.is_empty() or not path.is_empty():
		source = JSON.stringify([guid, path, str(entry.get("name", "")), str(entry.get("kind", ""))])
	else:
		source = str(entry.get("id", ""))
	if source.is_empty(): return _asset_identity(entry, components)
	return JSON.stringify([source, _asset_identity(entry, components)])

static func _profile_name(definition: String) -> String:
	var identity_parts := definition.split(":")
	var identity: String = identity_parts[-1] if not identity_parts.is_empty() else definition
	_load_current_profile_names()
	var override := str(PROFILE_NAME_OVERRIDES.get(identity, ""))
	if not override.is_empty(): return override
	if _profile_names.has(definition): return str(_profile_names[definition])
	return ""

static func _load_current_profile_names() -> void:
	if _names_loaded: return
	_names_loaded = true
	for spec: Dictionary in FactionRegistry.all_profile_catalog_specs():
		for identity: String in spec.catalog:
			var definition := str(spec.prefix) + identity
			var profile: Dictionary = spec.catalog[identity]
			_profile_records[definition] = profile
			_profile_names[definition] = str(profile.get("name", ""))
			var roles: Array = []
			for loadout: Dictionary in profile.get("model_loadouts", []):
				roles.append([str(loadout.get("source_model_name", "")), str(loadout.get("role", ""))])
			_profile_model_roles[definition] = roles

static func _profile_descriptor(definition: String) -> Dictionary:
	if _profile_descriptors.has(definition): return _profile_descriptors[definition]
	_load_current_profile_names()
	var profile: Dictionary = _profile_records.get(definition, {})
	if profile.is_empty():
		var empty_desc := {}
		_profile_descriptors[definition] = empty_desc
		return empty_desc
	var name_token_sets: Array = []
	var allowed_qualifiers := {}
	var primary_name := str(profile.get("name", ""))
	if not primary_name.is_empty():
		var primary_tokens := _name_tokens(primary_name)
		if not primary_tokens.is_empty():
			name_token_sets.append(primary_tokens)
			for tok: String in primary_tokens: allowed_qualifiers[tok] = true
	var slug := definition.get_slice(":", 3) if definition.count(":") >= 3 else definition
	var override_name := str(PROFILE_NAME_OVERRIDES.get(slug, ""))
	if not override_name.is_empty():
		var override_tokens := _name_tokens(override_name)
		if not override_tokens.is_empty() and override_tokens not in name_token_sets:
			name_token_sets.append(override_tokens)
			for tok: String in override_tokens: allowed_qualifiers[tok] = true
	for alias_name: String in _profile_alias_names(definition):
		var alias_tokens := _name_tokens(alias_name)
		if not alias_tokens.is_empty() and alias_tokens not in name_token_sets:
			name_token_sets.append(alias_tokens)
			for tok: String in alias_tokens: allowed_qualifiers[tok] = true
	var weapon_terms := {}
	var weapon_groups: Array = []
	weapon_groups.append_array(profile.get("ranged", []))
	weapon_groups.append_array(profile.get("melee", []))
	var additional: Variant = profile.get("additional_weapon_profiles", {})
	if additional is Dictionary:
		weapon_groups.append_array(additional.get("ranged", []))
		weapon_groups.append_array(additional.get("melee", []))
	var model_roles_list: Array[Dictionary] = []
	for loadout: Variant in profile.get("model_loadouts", []):
		if not loadout is Dictionary: continue
		weapon_groups.append_array(loadout.get("ranged", []))
		weapon_groups.append_array(loadout.get("melee", []))
		var source_model := str(loadout.get("source_model_name", ""))
		var role_id := str(loadout.get("role", ""))
		var role_tokens := _name_tokens(source_model if not source_model.is_empty() else role_id)
		for tok: String in role_tokens: allowed_qualifiers[tok] = true
		if not role_tokens.is_empty():
			model_roles_list.append({"role": role_id, "source_name": source_model, "tokens": role_tokens})
	for weapon_val: Variant in weapon_groups:
		if not weapon_val is Dictionary: continue
		var weapon: Dictionary = weapon_val
		var raw_names: Array[String] = []
		if not str(weapon.get("name", "")).is_empty(): raw_names.append(str(weapon.name))
		if not str(weapon.get("id", "")).is_empty(): raw_names.append(str(weapon.id).replace("-", " "))
		for prof: Variant in weapon.get("profiles", {}).values():
			if not prof is Dictionary: continue
			var pname := str(prof.get("name", ""))
			for sep: String in [" – ", " — ", " - "]:
				pname = pname.split(sep)[0]
			if not pname.is_empty(): raw_names.append(pname)
		for raw_name: String in raw_names:
			var term := weapon_term(raw_name)
			if not term.is_empty(): weapon_terms[term] = true
	var weapon_aliases := {}
	for shorthand: String in COMMON_WEAPON_SHORTHAND_MAP:
		if weapon_terms.has(shorthand): continue
		for target_term: String in COMMON_WEAPON_SHORTHAND_MAP[shorthand]:
			if weapon_terms.has(target_term):
				weapon_aliases[shorthand] = target_term
				break
	# Unique 1-word distinctive suffixes (e.g. "caliver", "culverin", "las-talon").
	var suffix_candidates := {}
	var generic_suffixes := ["gun", "rifle", "pistol", "cannon", "blade", "weapon", "sword", "axe", "launcher", "bolt", "heavy", "twin", "astartes", "master", "crafted", "storm", "power", "combi", "array", "carbine", "blaster"]
	for canonical_term: String in weapon_terms:
		var parts := canonical_term.split("-", false)
		if parts.size() >= 2:
			var last_word := parts[-1]
			if last_word.length() >= 5 and last_word not in generic_suffixes and not weapon_terms.has(last_word):
				if not suffix_candidates.has(last_word): suffix_candidates[last_word] = []
				if canonical_term not in suffix_candidates[last_word]: suffix_candidates[last_word].append(canonical_term)
	for suffix_word: String in suffix_candidates:
		if suffix_candidates[suffix_word].size() == 1 and not weapon_aliases.has(suffix_word):
			weapon_aliases[suffix_word] = suffix_candidates[suffix_word][0]
	var phrase_map := {}
	for canonical_term: String in weapon_terms:
		var phrase := canonical_term.replace("-", " ")
		phrase_map[phrase] = {"term": canonical_term, "alias": ""}
	for alias_term: String in weapon_aliases:
		var phrase := alias_term.replace("-", " ")
		if not phrase_map.has(phrase):
			phrase_map[phrase] = {"term": alias_term, "alias": str(weapon_aliases[alias_term])}
	var phrases: Array = phrase_map.keys()
	phrases.sort_custom(func(a: String, b: String) -> bool:
		var la := a.length()
		var lb := b.length()
		return a < b if la == lb else la > lb
	)
	var descriptor := {
		"name_token_sets": name_token_sets,
		"allowed_qualifiers": allowed_qualifiers,
		"weapon_terms": weapon_terms,
		"weapon_aliases": weapon_aliases,
		"phrase_map": phrase_map,
		"phrases": phrases,
		"model_roles": model_roles_list,
	}
	_profile_descriptors[definition] = descriptor
	return descriptor

static func _resolve_weapon_synonym(raw_term: String, definition: String, equipped: Dictionary) -> String:
	if raw_term.is_empty(): return ""
	if COMMON_WEAPON_SHORTHAND_MAP.has(raw_term):
		for candidate: String in COMMON_WEAPON_SHORTHAND_MAP[raw_term]:
			if equipped.has(candidate): return candidate
	var descriptor := _profile_descriptor(definition)
	var aliases: Dictionary = descriptor.get("weapon_aliases", {})
	if aliases.has(raw_term):
		var mapped := str(aliases[raw_term])
		if equipped.has(mapped): return mapped
	return ""

static func _strip_tts_count_prefix(raw_name: String) -> String:
	var trimmed := raw_name.strip_edges()
	var space_idx := trimmed.find(" ")
	if space_idx <= 0: return trimmed
	var prefix := trimmed.substr(0, space_idx)
	if "/" in prefix:
		var parts := prefix.split("/")
		if parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int():
			return trimmed.substr(space_idx + 1).strip_edges()
	return trimmed

static func _inferred_equipment_variants(definition: String, entries: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if entries.is_empty(): return result
	var descriptor := _profile_descriptor(definition)
	if descriptor.is_empty(): return result
	var name_token_sets: Array = descriptor.get("name_token_sets", [])
	var allowed_qualifiers: Dictionary = descriptor.get("allowed_qualifiers", {})
	var phrases: Array = descriptor.get("phrases", [])
	var phrase_map: Dictionary = descriptor.get("phrase_map", {})
	var model_roles_list: Array = descriptor.get("model_roles", [])
	if name_token_sets.is_empty(): return result
	var known := {}
	for entry: Dictionary in entries:
		var raw_name := str(entry.get("name", ""))
		var lower_raw := raw_name.to_lower()
		if "component" in lower_raw or "base" in lower_raw: continue
		var cleaned := clean_match_label(raw_name)
		var normalized := _normalized_visual_label(cleaned)
		if normalized.is_empty(): continue
		var entry_tokens := _name_tokens(cleaned)
		var matched_name_tokens: Array = []
		for candidate_set: Array in name_token_sets:
			var all_present := true
			for tok: String in candidate_set:
				if tok not in entry_tokens:
					all_present = false
					break
			if all_present:
				matched_name_tokens = candidate_set
				break
		var matched_role_entry: Dictionary = {}
		if matched_name_tokens.is_empty() and not model_roles_list.is_empty():
			for role_rec: Dictionary in model_roles_list:
				var rtokens: Array = role_rec.get("tokens", [])
				if rtokens.is_empty(): continue
				if rtokens.size() == 1 and str(rtokens[0]) not in ["cenobyte", "servitor", "ancient", "champion"]: continue
				var all_role := true
				for tok: String in rtokens:
					if tok not in entry_tokens:
						all_role = false
						break
				if all_role:
					matched_role_entry = role_rec
					matched_name_tokens = rtokens
					break
		if matched_name_tokens.is_empty(): continue
		var padded := " " + normalized + " "
		var found_weapons: Array[String] = []
		var found_aliases: Dictionary = {}
		var covered_words: Dictionary = {}
		for tok: String in matched_name_tokens: covered_words[tok] = true
		var remaining := padded
		for phrase_val: Variant in phrases:
			var phrase := str(phrase_val)
			var needle := " " + phrase + " "
			if needle in remaining:
				var info: Dictionary = phrase_map[phrase]
				var wterm := str(info.term)
				if wterm not in found_weapons: found_weapons.append(wterm)
				var walias := str(info.alias)
				if not walias.is_empty(): found_aliases[wterm] = walias
				remaining = remaining.replace(needle, " ")
				for pw: String in phrase.split(" ", false): covered_words[pw] = true
		var has_sergeant := false
		for sgt_word: String in ["sergeant", "sgt", "sargeant"]:
			if (" " + sgt_word + " ") in remaining:
				has_sergeant = true
				covered_words[sgt_word] = true
				remaining = remaining.replace(" " + sgt_word + " ", " ")
		if not has_sergeant and matched_role_entry.is_empty() and not model_roles_list.is_empty():
			for role_rec: Dictionary in model_roles_list:
				var rtokens: Array = role_rec.get("tokens", [])
				if rtokens.is_empty(): continue
				var all_role := true
				for tok: String in rtokens:
					if tok not in entry_tokens:
						all_role = false
						break
				if all_role:
					matched_role_entry = role_rec
					for tok: String in rtokens: covered_words[tok] = true
					break
		if found_weapons.is_empty() and not has_sergeant and matched_role_entry.is_empty(): continue
		# Reject sub-unit qualifier conflicts (e.g. Assault/Heavy/Terminator/Jump) not part of this sheet or matched weapon.
		var conflict := false
		for rem_word: String in remaining.split(" ", false):
			var singular := rem_word.trim_suffix("s") if rem_word.length() > 4 and rem_word.ends_with("s") else rem_word
			if (rem_word in SUBUNIT_QUALIFIER_TOKENS or singular in SUBUNIT_QUALIFIER_TOKENS or rem_word == "deathwatch") and not allowed_qualifiers.has(rem_word) and not allowed_qualifiers.has(singular):
				conflict = true
				break
		if conflict: continue
		var plan := Assets.component_plan(entry)
		if not _complete_visual_source(entry, plan): continue
		var identity := _source_variant_identity(entry, plan.components).sha256_text()
		if known.has(identity): continue
		known[identity] = true
		var option := entry.duplicate(true)
		option["variant_id"] = identity
		option["visual_definitions"] = [definition]
		option["visual_weapons"] = found_weapons
		if not found_aliases.is_empty():
			option["visual_weapon_aliases"] = {definition: found_aliases}
		if has_sergeant:
			option["visual_model_role"] = "sergeant"
		elif not matched_role_entry.is_empty():
			var role_label := str(matched_role_entry.get("source_name", matched_role_entry.get("role", "")))
			option["visual_role_constraints"] = {definition: {"status": "label_model_role", "roles": [role_label]}}
		option["visual_role"] = "equipment:" + definition
		option["visual_inferred_label"] = true
		result.append(option)
	return result


