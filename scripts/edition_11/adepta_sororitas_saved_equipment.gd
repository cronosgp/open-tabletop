extends RefCounted
## Persistent 11e saved equipment options for all 20 option-bearing Adepta Sororitas datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_adepta_sororitas_profiles.gd")

const PREFIX := "40kdc:11e:adepta-sororitas:"
const PENITENT_ENGINES := PREFIX + "penitent-engines"
const CANONESS := PREFIX + "canoness"
const BATTLE_SISTERS := PREFIX + "battle-sisters-squad"
const SERAPHIM := PREFIX + "seraphim-squad"
const RETRIBUTORS := PREFIX + "retributor-squad"
const DOMINIONS := PREFIX + "dominion-squad"
const RHINO := PREFIX + "sororitas-rhino"
const IMMOLATOR := PREFIX + "immolator"
const EXORCIST := PREFIX + "exorcist"
const PRIEST := PREFIX + "adepta-sororitas-ministorum-priest"
const ZEPHYRIM := PREFIX + "zephyrim-squad"
const MORTIFIERS := PREFIX + "mortifiers"
const PALATINE := PREFIX + "palatine"
const SACRESANTS := PREFIX + "celestian-sacresants"
const PARAGON_WARSUITS := PREFIX + "paragon-warsuits"
const CASTIGATOR := PREFIX + "castigator"
const NOVITIATES := PREFIX + "sisters-novitiate-squad"
const CANONESS_JUMP := PREFIX + "canoness-with-jump-pack"
const SANCTIFIERS := PREFIX + "adepta-sororitas-sanctifiers"
const INSIDIANTS := PREFIX + "celestian-insidiants"

const ALL_SUPPORTED := [
	PENITENT_ENGINES, CANONESS, BATTLE_SISTERS, SERAPHIM, RETRIBUTORS, DOMINIONS,
	RHINO, IMMOLATOR, EXORCIST, PRIEST, ZEPHYRIM, MORTIFIERS, PALATINE, SACRESANTS,
	PARAGON_WARSUITS, CASTIGATOR, NOVITIATES, CANONESS_JUMP, SANCTIFIERS, INSIDIANTS,
]

const MODEL_SCOPED := [
	PENITENT_ENGINES, BATTLE_SISTERS, SERAPHIM, RETRIBUTORS, DOMINIONS, ZEPHYRIM,
	MORTIFIERS, SACRESANTS, PARAGON_WARSUITS, NOVITIATES, SANCTIFIERS, INSIDIANTS,
]

const F_LOADOUT := "as_loadout"
const F_PRIMARY := "as_primary"
const F_SECONDARY := "as_secondary"
const F_EXTRA := "as_extra"
const F_HK := "as_hunter_killer"

static func supports(definition: String) -> bool:
	return definition in ALL_SUPPORTED

static func is_model_scoped(definition: String) -> bool:
	return definition in MODEL_SCOPED

static func _identity(definition: String) -> String:
	return definition.substr(PREFIX.length()) if definition.begins_with(PREFIX) else definition

static func _choices(ids: Array[String], labels: Array[String]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for index: int in range(ids.size()):
		result.append({"id": ids[index], "label": labels[index]})
	return result

static func _valid_models_for(definition: String, models: int) -> bool:
	return models in Profiles.profile(_identity(definition)).get("points_by_models", {}).keys()

static func defaults(definition: String) -> Dictionary:
	if definition in [PENITENT_ENGINES, BATTLE_SISTERS, SERAPHIM, RETRIBUTORS, DOMINIONS, ZEPHYRIM, MORTIFIERS, SACRESANTS, PARAGON_WARSUITS, NOVITIATES, SANCTIFIERS, INSIDIANTS]:
		return {F_LOADOUT: "standard"}
	if definition == CANONESS:
		return {F_PRIMARY: "bolt-pistol", F_SECONDARY: "hallowed-chainsword", F_EXTRA: "none"}
	if definition in [RHINO, EXORCIST, IMMOLATOR]:
		if definition == RHINO:
			return {F_HK: false}
		if definition == EXORCIST:
			return {F_PRIMARY: "exorcist-missile-launcher", F_HK: false}
		return {F_PRIMARY: "immolation-flamers", F_HK: false}
	if definition == CASTIGATOR:
		return {F_PRIMARY: "castigator-autocannons", F_EXTRA: false, F_HK: false}
	if definition == PRIEST:
		return {F_PRIMARY: "zealots-vindictor"}
	if definition == PALATINE:
		return {F_PRIMARY: "bolt-pistol"}
	if definition == CANONESS_JUMP:
		return {F_PRIMARY: "blessed-halberd"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if models > 0 and role(definition, models, model_index).is_empty():
		return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	return "superior" if model_index == 0 and definition in [BATTLE_SISTERS, SERAPHIM, RETRIBUTORS, DOMINIONS, ZEPHYRIM, SACRESANTS, NOVITIATES, SANCTIFIERS, INSIDIANTS] else _identity(definition)

static func model_label(definition: String, models: int, model_index: int) -> String:
	if role(definition, models, model_index).is_empty():
		return ""
	var rec := Profiles.profile(_identity(definition))
	var base := str(rec.get("name", "Model"))
	return "%s %d" % [base, model_index + 1] if models > 1 else base

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 0)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if models > 0 and role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	if definition == PENITENT_ENGINES:
		return [{"field": F_LOADOUT, "label": "Melee Armament", "choices": _choices(["standard", "buzz-blade-flail", "twin-flails"], ["Twin penitent buzz-blades", "Buzz-blade + Flail", "Twin penitent flails"])}]
	if definition == CANONESS:
		return [
			{"field": F_PRIMARY, "label": "Ranged Weapon", "choices": _choices(["bolt-pistol", "condemnor-boltgun", "inferno-pistol", "plasma-pistol"], ["Bolt pistol", "Condemnor boltgun", "Inferno pistol", "Plasma pistol"])},
			{"field": F_SECONDARY, "label": "Melee Weapon", "choices": _choices(["hallowed-chainsword", "blessed-blade", "power-weapon"], ["Hallowed chainsword", "Blessed blade", "Power weapon"])},
			{"field": F_EXTRA, "label": "Relic Wargear", "choices": _choices(["none", "brazier-of-holy-fire", "null-rod", "rod-of-office"], ["None", "Brazier of holy fire", "Null rod", "Rod of office"])},
		]
	if definition == BATTLE_SISTERS:
		return [{"field": F_LOADOUT, "label": "Battle Sister Armament", "choices": _choices(["standard", "combi-weapon", "plasma-pistol", "artificer-crafted-storm-bolter", "meltagun", "ministorum-flamer", "heavy-bolter", "ministorum-heavy-flamer", "multi-melta", "simulacrum"], ["Boltgun", "Combi-weapon (Sgt)", "Plasma pistol + Power weapon (Sgt)", "Artificer-crafted storm bolter", "Meltagun", "Ministorum flamer", "Heavy bolter", "Ministorum heavy flamer", "Multi-melta", "Simulacrum imperialis"])}]
	if definition == SERAPHIM:
		return [{"field": F_LOADOUT, "label": "Seraphim Armament", "choices": _choices(["standard", "inferno-pistols", "hand-flamers", "plasma-power"], ["2 Bolt pistols", "2 Inferno pistols", "2 Ministorum hand flamers", "Plasma pistol + Power weapon (Sgt)"])}]
	if definition == RETRIBUTORS:
		return [{"field": F_LOADOUT, "label": "Retributor Armament", "choices": _choices(["standard", "ministorum-heavy-flamer", "multi-melta", "superior-plasma"], ["Heavy bolter", "Ministorum heavy flamer", "Multi-melta (+5 pts)", "Plasma pistol + Power weapon (Sgt)"])}]
	if definition == DOMINIONS:
		return [{"field": F_LOADOUT, "label": "Dominion Armament", "choices": _choices(["standard", "artificer-crafted-storm-bolter", "meltagun", "ministorum-flamer", "simulacrum"], ["Boltgun", "Artificer-crafted storm bolter", "Meltagun (+5 pts)", "Ministorum flamer", "Simulacrum imperialis"])}]
	if definition == RHINO:
		return [{"field": F_HK, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]}]
	if definition == IMMOLATOR:
		return [
			{"field": F_PRIMARY, "label": "Turret Weapon", "choices": _choices(["immolation-flamers", "twin-heavy-bolter", "twin-multi-melta"], ["Immolation flamers", "Twin heavy bolter", "Twin multi-melta (+15 pts)"])},
			{"field": F_HK, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == EXORCIST:
		return [
			{"field": F_PRIMARY, "label": "Missile Launcher", "choices": _choices(["exorcist-missile-launcher", "exorcist-conflagration-rockets"], ["Exorcist missile launcher", "Exorcist conflagration rockets"])},
			{"field": F_HK, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == PRIEST:
		return [{"field": F_PRIMARY, "label": "Priest Loadout", "choices": _choices(["zealots-vindictor", "holy-pistol-power-weapon"], ["Zealot's vindictor", "Holy pistol + Power weapon"])}]
	if definition == ZEPHYRIM:
		return [{"field": F_LOADOUT, "label": "Zephyrim Armament", "choices": _choices(["standard", "plasma-pistol", "sacred-banner"], ["Bolt pistol + Power weapon", "Plasma pistol (Sgt)", "Sacred banner (Sgt)"])}]
	if definition == MORTIFIERS:
		return [{"field": F_LOADOUT, "label": "Mortifier Configuration", "choices": _choices(["standard", "heavy-bolter-flamer", "dual-flamers", "flails", "anchorite"], ["2 Heavy bolters + Twin buzz-blades", "Heavy bolter + Flamer", "2 Mortifier flamers", "Twin penitent flails", "Anchorite sarcophagus"])}]
	if definition == PALATINE:
		return [{"field": F_PRIMARY, "label": "Sidearm", "choices": _choices(["bolt-pistol", "plasma-pistol"], ["Bolt pistol", "Plasma pistol"])}]
	if definition == SACRESANTS:
		return [{"field": F_LOADOUT, "label": "Sacresant Armament", "choices": _choices(["standard", "anointed-halberd", "spear-plasma"], ["Hallowed mace + Bolt pistol", "Anointed halberd", "Spear of the faithful + Plasma pistol (Sgt)"])}]
	if definition == PARAGON_WARSUITS:
		return [{"field": F_LOADOUT, "label": "Warsuit Armament", "choices": _choices(["standard", "multi-melta-blade", "heavy-flamer-mace", "multi-melta-mace"], ["Heavy bolter + Storm bolters + War blade", "Multi-melta (+10 pts) + War blade", "Ministorum heavy flamer + War mace", "Multi-melta (+10 pts) + Grenade launchers + War mace"])}]
	if definition == CASTIGATOR:
		return [
			{"field": F_PRIMARY, "label": "Main Cannon", "choices": _choices(["castigator-autocannons", "castigator-battle-cannon"], ["Castigator autocannons", "Castigator battle cannon"])},
			{"field": F_EXTRA, "label": "Storm Bolter", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
			{"field": F_HK, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == NOVITIATES:
		return [{"field": F_LOADOUT, "label": "Novitiate Armament", "choices": _choices(["standard", "melee", "ministorum-flamer", "superior-plasma"], ["Autogun", "Novitiate melee weapons", "Ministorum flamer", "Plasma pistol + Power weapon (Sgt)"])}]
	if definition == CANONESS_JUMP:
		return [{"field": F_PRIMARY, "label": "Armament", "choices": _choices(["blessed-halberd", "holy-eviscerator", "hand-flamer-power"], ["Blessed halberd", "Holy Eviscerator", "Ministorum hand flamer + Power weapon"])}]
	if definition == SANCTIFIERS:
		return [{"field": F_LOADOUT, "label": "Sanctifier Armament", "choices": _choices(["standard", "meltagun", "holy-fire", "ministorum-hand-flamer"], ["Sanctifier melee", "Meltagun (Missionary)", "Plasma gun + Holy fire (Missionary)", "Ministorum hand flamer"])}]
	if definition == INSIDIANTS:
		return [{"field": F_LOADOUT, "label": "Insidiant Armament", "choices": _choices(["standard", "hand-flamer", "blessed-sword", "virge-of-admonition", "inferno-pistol"], ["Condemnor bolt pistol + Null mace", "Ministorum hand flamer", "Blessed sword", "Virge of admonition", "Inferno pistol (Sgt)"])}]
	var empty: Array[Dictionary] = []
	return empty

static func _matches_descriptors(equipment: Variant, descriptors: Array[Dictionary]) -> bool:
	if not equipment is Dictionary or equipment.size() != descriptors.size():
		return false
	for descriptor: Dictionary in descriptors:
		var field := str(descriptor.field)
		if not equipment.has(field):
			return false
		var val: Variant = equipment[field]
		var matched := false
		for choice: Dictionary in descriptor.choices:
			if typeof(choice.id) == typeof(val) and choice.id == val:
				matched = true
				break
		if not matched:
			return false
	return true

static func valid_for_model(definition: String, equipment: Variant, models: int, model_index: int) -> bool:
	if not supports(definition) or not equipment is Dictionary or not _valid_models_for(definition, models):
		return false
	if model_index < 0 or model_index >= models:
		return false
	return _matches_descriptors(equipment, controls_for_model(definition, models, model_index))

static func valid(definition: String, equipment: Variant, models: int) -> bool:
	if is_model_scoped(definition):
		return false
	return valid_for_model(definition, equipment, models, 0)

static func valid_saved(definition: String, loadout: Variant, models: int) -> bool:
	if not supports(definition) or not _valid_models_for(definition, models):
		return false
	if not is_model_scoped(definition):
		return valid(definition, loadout, models)
	if not loadout is Array or loadout.size() != models:
		return false
	for index: int in range(models):
		if not valid_for_model(definition, loadout[index], models, index):
			return false
	return true

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not supports(definition) or not valid_saved(definition, loadout, models):
		return 0
	if definition == IMMOLATOR and str(loadout.get(F_PRIMARY, "")) == "twin-multi-melta":
		return 15
	if definition == RETRIBUTORS and loadout is Array:
		var c := 0
		for row: Dictionary in loadout:
			if str(row.get(F_LOADOUT, "")) == "multi-melta": c += 5
		return c
	if definition == DOMINIONS and loadout is Array:
		var c := 0
		for row: Dictionary in loadout:
			if str(row.get(F_LOADOUT, "")) == "meltagun": c += 5
		return c
	if definition == PARAGON_WARSUITS and loadout is Array:
		var c := 0
		for row: Dictionary in loadout:
			if str(row.get(F_LOADOUT, "")) in ["multi-melta-blade", "multi-melta-mace"]: c += 10
		return c
	return 0

static func _weapon(slug: String, kind: String, weapon_id: String) -> Dictionary:
	return Profiles.additional_weapon(slug, kind, weapon_id)

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	var idx := 0 if model_index < 0 and not is_model_scoped(definition) else model_index
	if not valid_for_model(definition, equipment, models, idx):
		return
	var slug := _identity(definition)
	var source := Profiles.profile(slug)
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []

	if definition == PENITENT_ENGINES:
		ranged.append(_weapon(slug, "ranged", "penitent-flamers"))
		var c := str(equipment[F_LOADOUT])
		if c == "buzz-blade-flail":
			melee.append(_weapon(slug, "melee", "penitent-buzz-blade"))
			melee.append(_weapon(slug, "melee", "penitent-flail"))
		elif c == "twin-flails":
			melee.append(_weapon(slug, "melee", "twin-penitent-flails"))
		else:
			melee.append(_weapon(slug, "melee", "twin-penitent-buzz-blades"))
	elif definition == CANONESS:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		if str(equipment[F_EXTRA]) == "brazier-of-holy-fire":
			ranged.append(_weapon(slug, "ranged", "brazier-of-holy-fire"))
		melee.append(_weapon(slug, "melee", str(equipment[F_SECONDARY])))
	elif definition == BATTLE_SISTERS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
		if c in ["artificer-crafted-storm-bolter", "meltagun", "ministorum-flamer", "heavy-bolter", "ministorum-heavy-flamer", "multi-melta", "combi-weapon"]:
			ranged.append(_weapon(slug, "ranged", c))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "plasma-pistol":
			ranged.append(_weapon(slug, "ranged", "plasma-pistol"))
			melee.append(_weapon(slug, "melee", "power-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", "boltgun"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == SERAPHIM:
		var c := str(equipment[F_LOADOUT])
		if c == "inferno-pistols": ranged.append(_weapon(slug, "ranged", "inferno-pistol")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "hand-flamers": ranged.append(_weapon(slug, "ranged", "ministorum-hand-flamer")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "plasma-power": ranged.append(_weapon(slug, "ranged", "plasma-pistol")); melee.append(_weapon(slug, "melee", "power-weapon"))
		else: ranged.append(_weapon(slug, "ranged", "bolt-pistol")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == RETRIBUTORS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
		if c in ["ministorum-heavy-flamer", "multi-melta"]:
			ranged.append(_weapon(slug, "ranged", c)); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "superior-plasma":
			ranged.append(_weapon(slug, "ranged", "plasma-pistol")); melee.append(_weapon(slug, "melee", "power-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", "heavy-bolter")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == DOMINIONS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
		ranged.append(_weapon(slug, "ranged", c if c in ["artificer-crafted-storm-bolter", "meltagun", "ministorum-flamer"] else "boltgun"))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition in [RHINO, IMMOLATOR, EXORCIST, CASTIGATOR]:
		if definition == RHINO: ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		elif definition == IMMOLATOR:
			ranged.append(_weapon(slug, "ranged", "heavy-bolter")); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		elif definition == EXORCIST:
			ranged.append(_weapon(slug, "ranged", "heavy-bolter")); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		elif definition == CASTIGATOR:
			ranged.append(_weapon(slug, "ranged", "heavy-bolter")); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
			if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		if bool(equipment[F_HK]): ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif definition == PRIEST:
		var c := str(equipment[F_PRIMARY])
		ranged.append(_weapon(slug, "ranged", "holy-pistol" if c == "holy-pistol-power-weapon" else "zealots-vindictor"))
		melee.append(_weapon(slug, "melee", "power-weapon" if c == "holy-pistol-power-weapon" else "zealots-vindictor"))
	elif definition == ZEPHYRIM:
		ranged.append(_weapon(slug, "ranged", "plasma-pistol" if str(equipment[F_LOADOUT]) == "plasma-pistol" else "bolt-pistol"))
		melee.append(_weapon(slug, "melee", "power-weapon"))
	elif definition == MORTIFIERS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "mortifier-flamer" if c in ["heavy-bolter-flamer", "dual-flamers"] else "heavy-bolter"))
		melee.append(_weapon(slug, "melee", "twin-penitent-flails" if c == "flails" else "twin-penitent-buzz-blades"))
	elif definition == PALATINE:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		melee.append(_weapon(slug, "melee", "palatine-blade"))
	elif definition == SACRESANTS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "plasma-pistol" if c == "spear-plasma" else "bolt-pistol"))
		melee.append(_weapon(slug, "melee", "spear-of-the-faithful" if c == "spear-plasma" else ("anointed-halberd" if c == "anointed-halberd" else "hallowed-mace")))
	elif definition == PARAGON_WARSUITS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
		ranged.append(_weapon(slug, "ranged", "multi-melta" if "multi-melta" in c else ("ministorum-heavy-flamer" if "heavy-flamer" in c else "heavy-bolter")))
		ranged.append(_weapon(slug, "ranged", "paragon-grenade-launchers" if c == "multi-melta-mace" else "paragon-storm-bolters"))
		melee.append(_weapon(slug, "melee", "paragon-war-mace" if "mace" in c else "paragon-war-blade"))
	elif definition == NOVITIATES:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "autopistol"))
		if c == "superior-plasma": ranged.append(_weapon(slug, "ranged", "plasma-pistol")); melee.append(_weapon(slug, "melee", "power-weapon"))
		elif c == "ministorum-flamer": ranged.append(_weapon(slug, "ranged", "ministorum-flamer")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "melee": melee.append(_weapon(slug, "melee", "novitiate-melee-weapons"))
		else: ranged.append(_weapon(slug, "ranged", "autogun")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == CANONESS_JUMP:
		var c := str(equipment[F_PRIMARY])
		if c == "hand-flamer-power": ranged.append(_weapon(slug, "ranged", "ministorum-hand-flamer")); melee.append(_weapon(slug, "melee", "power-weapon"))
		else: melee.append(_weapon(slug, "melee", c))
	elif definition == SANCTIFIERS:
		var c := str(equipment[F_LOADOUT])
		if c == "meltagun": ranged.append(_weapon(slug, "ranged", "meltagun")); melee.append(_weapon(slug, "melee", "sanctifier-melee-weapon"))
		elif c == "holy-fire": ranged.append(_weapon(slug, "ranged", "plasma-gun")); ranged.append(_weapon(slug, "ranged", "holy-fire")); melee.append(_weapon(slug, "melee", "sanctifier-melee-weapon"))
		elif c == "ministorum-hand-flamer": ranged.append(_weapon(slug, "ranged", "ministorum-hand-flamer")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else: melee.append(_weapon(slug, "melee", "sanctifier-melee-weapon"))
	elif definition == INSIDIANTS:
		var c := str(equipment[F_LOADOUT])
		if c in ["hand-flamer", "inferno-pistol"]:
			ranged.append(_weapon(slug, "ranged", "ministorum-hand-flamer" if c == "hand-flamer" else "inferno-pistol"))
			melee.append(_weapon(slug, "melee", "null-mace"))
		elif c in ["blessed-sword", "virge-of-admonition"]:
			melee.append(_weapon(slug, "melee", c))
		else:
			ranged.append(_weapon(slug, "ranged", "condemnor-bolt-pistol")); melee.append(_weapon(slug, "melee", "null-mace"))

	if melee.has({}) or ranged.has({}):
		return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	unit.defense = {"toughness": int(source.stats.toughness), "save_target": int(source.stats.save_target), "invulnerable_target": int(source.stats.get("invulnerable_target", 0))}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.adepta_sororitas_saved_equipment_locked = true
