extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Unified capability registry (roadmap A4).
## Single machine-readable source of truth for what is recognised, what is
## supported, and what is activated for a given match. Runtime admission and
## rules gates consume this registry; tests audit it. The current UI presents
## a general partial-support notice rather than a per-capability inventory.
##
## "recognised" (in KNOWN) means the id is understood and tracked.
## "supported" means an implementation is enabled for its declared code scope.
## "source_status" records whether current source applicability is reconciled.
## validation_metadata() resolves network evidence not yet mapped to a capability
## as "not_mapped" and leaves certification "not_certified" by default.
## "enabled" (state.capabilities) means the option is active for this match.

const CATEGORY_UNIT := "unit_ability"
const CATEGORY_FACTION := "faction_rule"
const CATEGORY_DETACHMENT := "detachment"
const CATEGORY_STRATAGEM := "stratagem"
const CATEGORY_ENHANCEMENT := "enhancement"
const CATEGORY_MISSION := "mission"
const CATEGORY_ROSTER := "roster"
const CATEGORY_GEOMETRY := "geometry"
const CATEGORY_MOVEMENT := "movement_rule"
const CATEGORY_TRANSPORT := "transport_rule"
const CATEGORY_ATTACK_RULE := "attack_rule"

## Registry id -> metadata. supported=false means recognised but blocked until
## a verified implementation exists. Ids use the datasheet kebab-case slugs.
## KNOWN lives in data/edition_11/capability_registry.json (M1-C).
## Re-export with tools/export_reference_data.gd after editing the catalog, then run
## tests/test_reference_data_schema.py.
const REGISTRY_ID := "capability-registry-11e"
const KNOWN_PATH := "res://data/edition_11/capability_registry.json"
static var KNOWN: Dictionary = _load_known()


static func _load_known() -> Dictionary:
	var file := FileAccess.open(KNOWN_PATH, FileAccess.READ)
	if file == null:
		return {}
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not document is Dictionary:
		return {}
	if str(document.get("reference_id", "")) != REGISTRY_ID:
		return {}
	var table: Variant = document.get("capabilities", {})
	if not table is Dictionary:
		return {}
	return ReferenceData.normalize(table)

static func known(capability: String) -> bool:
	return KNOWN.has(capability)

static func supported(capability: String) -> bool:
	return KNOWN.get(capability, {}).get("supported", false)

static func source_status(capability: String) -> String:
	return str(KNOWN.get(capability, {}).get("source_status", "not_recorded"))

## Effective evidence record. "not_mapped" means this registry has no capability-
## specific network evidence mapping; it does not claim that no network test exists.
static func validation_metadata(capability: String) -> Dictionary:
	var result: Dictionary = KNOWN.get(capability, {}).duplicate(true)
	result["network_validation_status"] = str(result.get("network_validation_status", "not_mapped"))
	result["certification_status"] = str(result.get("certification_status", "not_certified"))
	return result

static func category(capability: String) -> String:
	return KNOWN.get(capability, {}).get("category", "")

static func name(capability: String) -> String:
	return KNOWN.get(capability, {}).get("name", capability)

## Record that a verified implementation is active for this match.
static func admit(state: Dictionary, capability: String, implementation: String) -> bool:
	if not supported(capability): return false
	if not state.has("capabilities"): state.capabilities = {}
	state.capabilities[capability] = {"implementation": implementation, "enabled": true}
	return true

## Canonical per-squad bookkeeping: move a capability from disabled to enabled.
static func admit_squad(state: Dictionary, squad: int, capability: String) -> bool:
	if not supported(capability) or category(capability) not in [CATEGORY_UNIT, CATEGORY_FACTION, CATEGORY_DETACHMENT] or not state.get("squads", {}).has(squad): return false
	var entry: Dictionary = state.squads[squad]
	var disabled: Array = entry.get("disabled_abilities", []).duplicate()
	disabled.erase(capability)
	entry.disabled_abilities = disabled
	var enabled: Array = entry.get("enabled_abilities", []).duplicate()
	if capability not in enabled: enabled.append(capability)
	entry.enabled_abilities = enabled
	return true

static func enabled(state: Dictionary, capability: String) -> bool:
	return supported(capability) and state.get("capabilities", {}).get(capability, {}).get("enabled", false)

## Recognised-but-unsupported capabilities still disabled on any squad.
static func blocked(state: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for squad: int in state.squads:
		for capability: String in state.squads[squad].get("disabled_abilities", []):
			if KNOWN.has(capability) and not supported(capability) and capability not in result:
				result.append(capability)
	result.sort()
	return result

## Human-readable scope derived from the registry, replacing hand-edited strings.
static func summary(_state: Dictionary) -> String:
	var unsupported: Array[String] = []
	for capability: String in KNOWN:
		if not KNOWN[capability].supported and not KNOWN[capability].get("superseded", false) and capability not in unsupported:
			unsupported.append(capability)
	unsupported.sort()
	var names: Array[String] = []
	for capability: String in unsupported:
		names.append(str(KNOWN[capability].name))
	if names.is_empty(): return "All registered capabilities are supported."
	return "Not implemented: " + ", ".join(names) + "."
