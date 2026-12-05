extends RefCounted
## Persistent 11e saved equipment options for all 16 option-bearing Imperial Agents datasheets.
## The 13 option-free datasheets keep fixed loadouts from CurrentImperialAgents.

const Profiles = preload("res://scripts/edition_11/current_reference_imperial_agents_profiles.gd")

const PREFIX := "40kdc:11e:imperial-agents:"
const INQUISITOR := PREFIX + "inquisitor"
const NAVY_BREACHERS := PREFIX + "imperial-navy-breachers"
const VIGILANT_SQUAD := PREFIX + "vigilant-squad"
const SUBDUCTOR_SQUAD := PREFIX + "subductor-squad"
const EXACTION_SQUAD := PREFIX + "exaction-squad"
const INQUISITORIAL_AGENTS := PREFIX + "inquisitorial-agents"
const MINISTORUM_PRIEST := PREFIX + "ministorum-priest"
const GK_TERMINATORS := PREFIX + "grey-knights-terminator-squad"
const DW_KILL_TEAM := PREFIX + "deathwatch-kill-team"
const CORVUS_BLACKSTAR := PREFIX + "imperial-agents-corvus-blackstar"
const SOB_SQUAD := PREFIX + "sisters-of-battle-squad"
const SOB_IMMOLATOR := PREFIX + "sisters-of-battle-immolator"
const CHIMERA := PREFIX + "inquisitorial-chimera"
const RHINO := PREFIX + "imperial-rhino"
const SANCTIFIERS := PREFIX + "sanctifiers"
const AQUILA_KILL_TEAM := PREFIX + "aquila-kill-team"

const ALL_SUPPORTED := [
	INQUISITOR,
	NAVY_BREACHERS,
	VIGILANT_SQUAD,
	SUBDUCTOR_SQUAD,
	EXACTION_SQUAD,
	INQUISITORIAL_AGENTS,
	MINISTORUM_PRIEST,
	GK_TERMINATORS,
	DW_KILL_TEAM,
	CORVUS_BLACKSTAR,
	SOB_SQUAD,
	SOB_IMMOLATOR,
	CHIMERA,
	RHINO,
	SANCTIFIERS,
	AQUILA_KILL_TEAM,
]

const MODEL_SCOPED := [
	NAVY_BREACHERS,
	VIGILANT_SQUAD,
	EXACTION_SQUAD,
	INQUISITORIAL_AGENTS,
	GK_TERMINATORS,
	DW_KILL_TEAM,
	SOB_SQUAD,
	SANCTIFIERS,
	AQUILA_KILL_TEAM,
]

const INQ_PISTOL_FIELD := "ia_inquisitor_ranged"
const INQ_PSYCHIC_FIELD := "ia_inquisitor_psychic"
const INQ_MELEE_FIELD := "ia_inquisitor_melee"
const BREACHER_LOADOUT_FIELD := "ia_breacher_loadout"
const ARBITES_LOADOUT_FIELD := "ia_arbites_loadout"
const SUBDUCTOR_AQUILA_FIELD := "ia_subductor_nuncio_aquila"
const AGENT_LOADOUT_FIELD := "ia_inquisitorial_agent_loadout"
const PRIEST_LOADOUT_FIELD := "ia_priest_loadout"
const GKT_LOADOUT_FIELD := "ia_gk_terminator_loadout"
const DW_LOADOUT_FIELD := "ia_dw_kill_team_loadout"
const CORVUS_PRIMARY_FIELD := "ia_corvus_primary"
const CORVUS_MISSILE_FIELD := "ia_corvus_missiles"
const CORVUS_HB_FIELD := "ia_corvus_hurricane_bolter"
const SOB_LOADOUT_FIELD := "ia_sob_loadout"
const IMMOLATOR_PRIMARY_FIELD := "ia_immolator_primary"
const IMMOLATOR_HK_FIELD := "ia_immolator_hunter_killer"
const CHIMERA_PRIMARY_FIELD := "ia_chimera_primary"
const CHIMERA_HULL_FIELD := "ia_chimera_hull"
const CHIMERA_PINTLE_FIELD := "ia_chimera_pintle"
const CHIMERA_HK_FIELD := "ia_chimera_hunter_killer"
const RHINO_HK_FIELD := "ia_rhino_hunter_killer"
const SANCTIFIER_LOADOUT_FIELD := "ia_sanctifier_loadout"
const AQUILA_LOADOUT_FIELD := "ia_aquila_loadout"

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
	var rec := Profiles.profile(_identity(definition))
	return models in rec.get("points_by_models", {}).keys()

static func defaults(definition: String) -> Dictionary:
	if definition == INQUISITOR:
		return {INQ_PISTOL_FIELD: "bolt-pistol", INQ_PSYCHIC_FIELD: false, INQ_MELEE_FIELD: "inquisitorial-melee-weapon"}
	if definition == NAVY_BREACHERS:
		return {BREACHER_LOADOUT_FIELD: "standard"}
	if definition in [VIGILANT_SQUAD, EXACTION_SQUAD]:
		return {ARBITES_LOADOUT_FIELD: "combat-shotgun"}
	if definition == SUBDUCTOR_SQUAD:
		return {SUBDUCTOR_AQUILA_FIELD: false}
	if definition == INQUISITORIAL_AGENTS:
		return {AGENT_LOADOUT_FIELD: "standard"}
	if definition == MINISTORUM_PRIEST:
		return {PRIEST_LOADOUT_FIELD: "zealots-vindictor"}
	if definition == GK_TERMINATORS:
		return {GKT_LOADOUT_FIELD: "storm-bolter"}
	if definition == DW_KILL_TEAM:
		return {DW_LOADOUT_FIELD: "boltgun-power-weapon"}
	if definition == CORVUS_BLACKSTAR:
		return {CORVUS_PRIMARY_FIELD: "twin-assault-cannon", CORVUS_MISSILE_FIELD: "blackstar-rocket-launcher", CORVUS_HB_FIELD: false}
	if definition == SOB_SQUAD:
		return {SOB_LOADOUT_FIELD: "boltgun"}
	if definition == SOB_IMMOLATOR:
		return {IMMOLATOR_PRIMARY_FIELD: "immolation-flamers", IMMOLATOR_HK_FIELD: false}
	if definition == CHIMERA:
		return {CHIMERA_PRIMARY_FIELD: "multi-laser", CHIMERA_HULL_FIELD: "heavy-bolter", CHIMERA_PINTLE_FIELD: "none", CHIMERA_HK_FIELD: false}
	if definition == RHINO:
		return {RHINO_HK_FIELD: false}
	if definition == SANCTIFIERS:
		return {SANCTIFIER_LOADOUT_FIELD: "standard"}
	if definition == AQUILA_KILL_TEAM:
		return {AQUILA_LOADOUT_FIELD: "standard"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if models > 0 and role(definition, models, model_index).is_empty():
		return {}
	if definition == NAVY_BREACHERS:
		if model_index == 0:
			return {BREACHER_LOADOUT_FIELD: "sergeant-shotgun"}
		if model_index == 1:
			return {BREACHER_LOADOUT_FIELD: "navis-las-volley"}
	if definition == SOB_SQUAD and model_index == 0:
		return {SOB_LOADOUT_FIELD: "superior-boltgun"}
	if definition == SANCTIFIERS and model_index == 0:
		return {SANCTIFIER_LOADOUT_FIELD: "missionary-plasma"}
	if definition == AQUILA_KILL_TEAM:
		if model_index == 0:
			return {AQUILA_LOADOUT_FIELD: "watch-sergeant"}
		if model_index == 1:
			return {AQUILA_LOADOUT_FIELD: "stalker-bolt-rifle"}
		if model_index == 2:
			return {AQUILA_LOADOUT_FIELD: "infernus-heavy-bolter"}
		if model_index == 3:
			return {AQUILA_LOADOUT_FIELD: "heavy-thunder-hammer"}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	if definition == NAVY_BREACHERS:
		return "sergeant" if model_index == 0 else ("gunner" if model_index == 1 else "armsman")
	if definition == SOB_SQUAD:
		return "sister-superior" if model_index == 0 else "battle-sister"
	if definition == SANCTIFIERS:
		return "missionary" if model_index == 0 else "sanctifier"
	return _identity(definition)

static func model_label(definition: String, models: int, model_index: int) -> String:
	var r := role(definition, models, model_index)
	if r.is_empty():
		return ""
	var rec := Profiles.profile(_identity(definition))
	var base := str(rec.get("name", "Model"))
	return "%s %d (%s)" % [base, model_index + 1, r] if models > 1 else base

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 0)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if models > 0 and role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	if definition == INQUISITOR:
		return [
			{"field": INQ_PISTOL_FIELD, "label": "Ranged Sidearm", "choices": _choices(["bolt-pistol", "combi-weapon"], ["Bolt pistol", "Combi-weapon"])},
			{"field": INQ_PSYCHIC_FIELD, "label": "Psychic Gifts + Shock Wave", "choices": [{"id": false, "label": "Blessed Wardings"}, {"id": true, "label": "Psychic Gifts + Psychic Shock Wave"}]},
			{"field": INQ_MELEE_FIELD, "label": "Melee Weapon", "choices": _choices(["inquisitorial-melee-weapon", "force-weapon"], ["Inquisitorial melee weapon", "Force weapon (requires Psychic Gifts)"])},
		]
	if definition == NAVY_BREACHERS:
		if model_index == 0:
			return [{"field": BREACHER_LOADOUT_FIELD, "label": "Sergeant-at-Arms Armament", "choices": _choices(["sergeant-shotgun", "sergeant-autopistol-chainsword", "sergeant-bolt-power"], ["Navis shotgun", "Autopistol + Chainsword", "Bolt pistol + Power weapon"])}]
		if model_index == 1:
			return [{"field": BREACHER_LOADOUT_FIELD, "label": "Special Weapon", "choices": _choices(["navis-las-volley", "meltagun", "plasma-gun"], ["Navis las-volley", "Meltagun", "Plasma gun"])}]
		return [{"field": BREACHER_LOADOUT_FIELD, "label": "Breacher Specialist", "choices": _choices(["standard", "autopistol-power", "autopistol-chainfist", "demolition-charge"], ["Navis shotgun", "Autopistol + Power weapon", "Autopistol + Chainfist", "Navis shotgun + Demolition charge"])}]
	if definition == VIGILANT_SQUAD:
		return [{"field": ARBITES_LOADOUT_FIELD, "label": "Vigilant Loadout", "choices": _choices(["combat-shotgun", "executioner-shotgun", "arbites-grenade-launcher", "heavy-stubber", "webber", "nuncio-aquila"], ["Arbites combat shotgun", "Executioner shotgun", "Arbites grenade launcher", "Heavy stubber", "Webber", "Nuncio Aquila"])}]
	if definition == EXACTION_SQUAD:
		return [{"field": ARBITES_LOADOUT_FIELD, "label": "Exaction Loadout", "choices": _choices(["combat-shotgun", "executioner-shotgun", "arbites-grenade-launcher", "heavy-stubber", "webber", "excruciator-maul", "medi-kit", "soulguilt-scanner", "nuncio-aquila"], ["Arbites combat shotgun", "Executioner shotgun", "Arbites grenade launcher", "Heavy stubber", "Webber", "Excruciator maul", "Arbites medi-kit", "Soulguilt scanner", "Nuncio Aquila"])}]
	if definition == SUBDUCTOR_SQUAD:
		return [{"field": SUBDUCTOR_AQUILA_FIELD, "label": "Nuncio Aquila (Proctor-Subductor)", "choices": [{"id": false, "label": "Standard"}, {"id": true, "label": "Equipped with Nuncio Aquila"}]}]
	if definition == INQUISITORIAL_AGENTS:
		return [{"field": AGENT_LOADOUT_FIELD, "label": "Inquisitorial Agent Loadout", "choices": _choices(["standard", "plasma-pistol", "eviscerator", "mystic-stave", "servitor-heavy-bolter", "servitor-multi-melta", "servitor-plasma-cannon", "tome-skull"], ["Agent firearm + melee", "Plasma pistol", "Eviscerator", "Mystic stave", "Gun Servitor (Heavy bolter)", "Gun Servitor (Multi-melta)", "Gun Servitor (Plasma cannon)", "Tome-skull bearer"])}]
	if definition == MINISTORUM_PRIEST:
		return [{"field": PRIEST_LOADOUT_FIELD, "label": "Priest Loadout", "choices": _choices(["zealots-vindictor", "holy-pistol-power-weapon"], ["Zealot's vindictor", "Holy pistol + Power weapon"])}]
	if definition == GK_TERMINATORS:
		return [{"field": GKT_LOADOUT_FIELD, "label": "Terminator Wargear", "choices": _choices(["storm-bolter", "incinerator", "psilencer", "psycannon", "ancients-banner", "narthecium"], ["Storm bolter", "Incinerator", "Psilencer", "Psycannon (+5 pts)", "Ancient's banner + Storm bolter", "Narthecium"])}]
	if definition == DW_KILL_TEAM:
		return [{"field": DW_LOADOUT_FIELD, "label": "Deathwatch Veteran Loadout", "choices": _choices(["boltgun-power-weapon", "combi-xenophase", "heavy-thunder-hammer", "black-shield-blades", "stalker-boltgun", "deathwatch-shotgun", "boltgun-shield", "power-weapon-shield", "infernus-heavy-bolter", "frag-cannon"], ["Boltgun + Power weapon", "Combi-weapon + Xenophase blade (Sgt)", "Heavy thunder hammer", "Black Shield blades", "Stalker-pattern boltgun + Knives", "Deathwatch shotgun + Knives", "Boltgun + Storm shield", "Power weapon + Storm shield", "Infernus heavy bolter", "Frag cannon"])}]
	if definition == CORVUS_BLACKSTAR:
		return [
			{"field": CORVUS_PRIMARY_FIELD, "label": "Primary Nose Weapon", "choices": _choices(["twin-assault-cannon", "twin-lascannon"], ["Twin assault cannon", "Twin lascannon"])},
			{"field": CORVUS_MISSILE_FIELD, "label": "Wing Launchers (x2)", "choices": _choices(["blackstar-rocket-launcher", "stormstrike-missile-launcher"], ["2 Blackstar rocket launchers", "2 Stormstrike missile launchers"])},
			{"field": CORVUS_HB_FIELD, "label": "Hurricane Bolter", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == SOB_SQUAD:
		if model_index == 0:
			return [{"field": SOB_LOADOUT_FIELD, "label": "Sister Superior Armament", "choices": _choices(["superior-boltgun", "superior-combi", "superior-plasma-power", "superior-inferno-power"], ["Boltgun", "Combi-weapon + Chainsword", "Plasma pistol + Power weapon", "Inferno pistol + Power weapon"])}]
		return [{"field": SOB_LOADOUT_FIELD, "label": "Battle Sister Armament", "choices": _choices(["boltgun", "storm-bolter", "meltagun", "ministorum-flamer", "heavy-bolter", "ministorum-heavy-flamer", "multi-melta", "simulacrum-imperialis"], ["Boltgun", "Artificer-crafted storm bolter", "Meltagun", "Ministorum flamer", "Heavy bolter", "Ministorum heavy flamer", "Multi-melta", "Boltgun + Simulacrum imperialis"])}]
	if definition == SOB_IMMOLATOR:
		return [
			{"field": IMMOLATOR_PRIMARY_FIELD, "label": "Turret Weapon", "choices": _choices(["immolation-flamers", "twin-heavy-bolter", "twin-multi-melta"], ["Immolation flamers", "Twin heavy bolter", "Twin multi-melta (+15 pts)"])},
			{"field": IMMOLATOR_HK_FIELD, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Hunter-killer missile"}]},
		]
	if definition == CHIMERA:
		return [
			{"field": CHIMERA_PRIMARY_FIELD, "label": "Turret Weapon", "choices": _choices(["multi-laser", "heavy-bolter", "heavy-flamer"], ["Multi-laser", "Heavy bolter", "Heavy flamer"])},
			{"field": CHIMERA_HULL_FIELD, "label": "Hull Weapon", "choices": _choices(["heavy-bolter", "heavy-flamer"], ["Heavy bolter", "Heavy flamer"])},
			{"field": CHIMERA_PINTLE_FIELD, "label": "Pintle Mount", "choices": _choices(["none", "heavy-stubber", "storm-bolter"], ["None", "Heavy stubber", "Storm bolter"])},
			{"field": CHIMERA_HK_FIELD, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Hunter-killer missile"}]},
		]
	if definition == RHINO:
		return [{"field": RHINO_HK_FIELD, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Hunter-killer missile"}]}]
	if definition == SANCTIFIERS:
		if model_index == 0:
			return [{"field": SANCTIFIER_LOADOUT_FIELD, "label": "Missionary Armament", "choices": _choices(["missionary-plasma", "missionary-meltagun", "missionary-holy-fire"], ["Plasma gun", "Meltagun", "Plasma gun + Holy fire"])}]
		return [{"field": SANCTIFIER_LOADOUT_FIELD, "label": "Sanctifier Armament", "choices": _choices(["standard", "ministorum-hand-flamer", "simulacrum-imperialis"], ["Sanctifier melee weapon", "Ministorum hand flamer + CCW", "Simulacrum imperialis + CCW"])}]
	if definition == AQUILA_KILL_TEAM:
		return [{"field": AQUILA_LOADOUT_FIELD, "label": "Aquila Operative Loadout", "choices": _choices(["standard", "watch-sergeant", "stalker-bolt-rifle", "plasma-incinerator", "infernus-heavy-bolter", "frag-cannon", "hellstorm-bolt-rifle", "heavy-thunder-hammer", "power-weapon-shield"], ["Veteran", "Watch Sergeant", "Stalker bolt rifle", "Plasma incinerator", "Infernus heavy bolter", "Frag cannon", "Hellstorm bolt rifle + Grenade launcher", "Heavy thunder hammer", "Power weapon + Storm shield"])}]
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
	if not _matches_descriptors(equipment, controls_for_model(definition, models, model_index)):
		return false
	if definition == INQUISITOR and str(equipment.get(INQ_MELEE_FIELD, "")) == "force-weapon" and not bool(equipment.get(INQ_PSYCHIC_FIELD, false)):
		return false
	return true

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
	if definition == GK_TERMINATORS:
		var per5 := maxi(1, models / 5)
		var heavies := 0
		var banners := 0
		var narthecia := 0
		for row: Dictionary in loadout:
			var c := str(row.get(GKT_LOADOUT_FIELD, ""))
			if c in ["incinerator", "psilencer", "psycannon"]: heavies += 1
			elif c == "ancients-banner": banners += 1
			elif c == "narthecium": narthecia += 1
		return heavies <= per5 and banners <= 1 and narthecia <= 1
	return true

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not supports(definition) or not valid_saved(definition, loadout, models):
		return 0
	if definition == SOB_IMMOLATOR:
		if str(loadout.get(IMMOLATOR_PRIMARY_FIELD, "")) == "twin-multi-melta":
			return int(Profiles.profile("sisters-of-battle-immolator").get("wargear_costs", {}).get("twin-multi-melta", 15))
	elif definition == GK_TERMINATORS and loadout is Array:
		var psycannons := 0
		for row: Dictionary in loadout:
			if str(row.get(GKT_LOADOUT_FIELD, "")) == "psycannon":
				psycannons += 1
		return psycannons * int(Profiles.profile("grey-knights-terminator-squad").get("wargear_costs", {}).get("psycannon", 5))
	return 0

static func _weapon(slug: String, kind: String, weapon_id: String) -> Dictionary:
	return Profiles.additional_weapon(slug, kind, weapon_id)

static func _weapon_copy(slug: String, kind: String, weapon_id: String, override_id: String) -> Dictionary:
	var w := _weapon(slug, kind, weapon_id)
	if not w.is_empty():
		w.id = override_id
	return w

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	var idx := 0 if model_index < 0 and not is_model_scoped(definition) else model_index
	if not valid_for_model(definition, equipment, models, idx):
		return
	var slug := _identity(definition)
	var source := Profiles.profile(slug)
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []

	if definition == INQUISITOR:
		ranged.append(_weapon(slug, "ranged", str(equipment[INQ_PISTOL_FIELD])))
		if bool(equipment[INQ_PSYCHIC_FIELD]):
			ranged.append(_weapon(slug, "ranged", "psychic-shock-wave"))
		melee.append(_weapon(slug, "melee", str(equipment[INQ_MELEE_FIELD])))

	elif definition == NAVY_BREACHERS:
		var choice := str(equipment[BREACHER_LOADOUT_FIELD])
		if choice == "sergeant-shotgun":
			ranged.append(_weapon(slug, "ranged", "navis-shotgun"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif choice == "sergeant-autopistol-chainsword":
			ranged.append(_weapon(slug, "ranged", "autopistol"))
			melee.append(_weapon(slug, "melee", "chainsword"))
		elif choice == "sergeant-bolt-power":
			ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
			melee.append(_weapon(slug, "melee", "power-weapon"))
		elif choice in ["navis-las-volley", "meltagun", "plasma-gun"]:
			ranged.append(_weapon(slug, "ranged", choice))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif choice == "autopistol-power":
			ranged.append(_weapon(slug, "ranged", "autopistol"))
			melee.append(_weapon(slug, "melee", "power-weapon"))
		elif choice == "autopistol-chainfist":
			ranged.append(_weapon(slug, "ranged", "autopistol"))
			melee.append(_weapon(slug, "melee", "chainfist"))
		elif choice == "demolition-charge":
			ranged.append(_weapon(slug, "ranged", "navis-shotgun"))
			ranged.append(_weapon(slug, "ranged", "demolition-charge"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", "navis-shotgun"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))

	elif definition in [VIGILANT_SQUAD, EXACTION_SQUAD]:
		var choice := str(equipment[ARBITES_LOADOUT_FIELD])
		ranged.append(_weapon(slug, "ranged", "arbites-shotpistol"))
		if choice in ["executioner-shotgun", "arbites-grenade-launcher", "heavy-stubber", "webber"]:
			ranged.append(_weapon(slug, "ranged", choice))
		else:
			ranged.append(_weapon(slug, "ranged", "arbites-combat-shotgun"))
		if choice == "excruciator-maul":
			melee.append(_weapon(slug, "melee", "excruciator-maul"))
		else:
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))

	elif definition == SUBDUCTOR_SQUAD:
		ranged.append(_weapon(slug, "ranged", "arbites-shotpistol"))
		melee.append(_weapon(slug, "melee", "shock-maul"))

	elif definition == INQUISITORIAL_AGENTS:
		var choice := str(equipment[AGENT_LOADOUT_FIELD])
		if choice == "plasma-pistol":
			ranged.append(_weapon(slug, "ranged", "plasma-pistol"))
			melee.append(_weapon(slug, "melee", "agent-melee-weapon"))
		elif choice in ["eviscerator", "mystic-stave"]:
			ranged.append(_weapon(slug, "ranged", "agent-firearm"))
			melee.append(_weapon(slug, "melee", choice))
		elif choice in ["servitor-heavy-bolter", "servitor-multi-melta", "servitor-plasma-cannon"]:
			ranged.append(_weapon(slug, "ranged", choice.substr("servitor-".length())))
			melee.append(_weapon(slug, "melee", "agent-melee-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", "agent-firearm"))
			melee.append(_weapon(slug, "melee", "agent-melee-weapon"))

	elif definition == MINISTORUM_PRIEST:
		if str(equipment[PRIEST_LOADOUT_FIELD]) == "holy-pistol-power-weapon":
			ranged.append(_weapon(slug, "ranged", "holy-pistol"))
			melee.append(_weapon(slug, "melee", "power-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", "zealots-vindictor"))
			melee.append(_weapon(slug, "melee", "zealots-vindictor"))

	elif definition == GK_TERMINATORS:
		var choice := str(equipment[GKT_LOADOUT_FIELD])
		if choice in ["incinerator", "psilencer", "psycannon"]:
			ranged.append(_weapon(slug, "ranged", choice))
		elif choice != "narthecium":
			ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		melee.append(_weapon(slug, "melee", "nemesis-force-weapon"))

	elif definition == DW_KILL_TEAM:
		var choice := str(equipment[DW_LOADOUT_FIELD])
		if choice == "combi-xenophase":
			ranged.append(_weapon(slug, "ranged", "combi-weapon"))
			melee.append(_weapon(slug, "melee", "xenophase-blade"))
		elif choice in ["heavy-thunder-hammer", "black-shield-blades"]:
			melee.append(_weapon(slug, "melee", choice))
		elif choice in ["stalker-boltgun", "deathwatch-shotgun", "infernus-heavy-bolter", "frag-cannon"]:
			var wid := "stalker-pattern-boltgun" if choice == "stalker-boltgun" else choice
			ranged.append(_weapon(slug, "ranged", wid))
			melee.append(_weapon(slug, "melee", "knives-and-fists"))
		elif choice == "boltgun-shield":
			ranged.append(_weapon(slug, "ranged", "boltgun"))
			melee.append(_weapon(slug, "melee", "knives-and-fists"))
		elif choice == "power-weapon-shield":
			melee.append(_weapon(slug, "melee", "power-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", "boltgun"))
			melee.append(_weapon(slug, "melee", "power-weapon"))

	elif definition == CORVUS_BLACKSTAR:
		ranged.append(_weapon(slug, "ranged", str(equipment[CORVUS_PRIMARY_FIELD])))
		var miss := str(equipment[CORVUS_MISSILE_FIELD])
		ranged.append(_weapon(slug, "ranged", miss))
		ranged.append(_weapon_copy(slug, "ranged", miss, miss + "-2"))
		if bool(equipment[CORVUS_HB_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hurricane-bolter"))
		melee.append(_weapon(slug, "melee", "armoured-hull"))

	elif definition == SOB_SQUAD:
		var choice := str(equipment[SOB_LOADOUT_FIELD])
		ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
		if choice == "superior-combi":
			ranged.append(_weapon(slug, "ranged", "combi-weapon"))
			melee.append(_weapon(slug, "melee", "chainsword"))
		elif choice == "superior-plasma-power":
			ranged.append(_weapon(slug, "ranged", "plasma-pistol"))
			melee.append(_weapon(slug, "melee", "power-weapon"))
		elif choice == "superior-inferno-power":
			ranged.append(_weapon(slug, "ranged", "inferno-pistol"))
			melee.append(_weapon(slug, "melee", "power-weapon"))
		elif choice in ["meltagun", "ministorum-flamer", "heavy-bolter", "ministorum-heavy-flamer", "multi-melta"]:
			ranged.append(_weapon(slug, "ranged", choice))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif choice == "storm-bolter":
			ranged.append(_weapon(slug, "ranged", "artificer-crafted-storm-bolter"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", "boltgun"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))

	elif definition == SOB_IMMOLATOR:
		ranged.append(_weapon(slug, "ranged", "heavy-bolter"))
		ranged.append(_weapon(slug, "ranged", str(equipment[IMMOLATOR_PRIMARY_FIELD])))
		if bool(equipment[IMMOLATOR_HK_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == CHIMERA:
		ranged.append(_weapon(slug, "ranged", str(equipment[CHIMERA_PRIMARY_FIELD])))
		ranged.append(_weapon(slug, "ranged", str(equipment[CHIMERA_HULL_FIELD])))
		ranged.append(_weapon(slug, "ranged", "lasgun-array"))
		var pintle := str(equipment[CHIMERA_PINTLE_FIELD])
		if pintle != "none":
			ranged.append(_weapon(slug, "ranged", pintle))
		if bool(equipment[CHIMERA_HK_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == RHINO:
		ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		if bool(equipment[RHINO_HK_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == SANCTIFIERS:
		var choice := str(equipment[SANCTIFIER_LOADOUT_FIELD])
		if choice == "missionary-meltagun":
			ranged.append(_weapon(slug, "ranged", "meltagun"))
			melee.append(_weapon(slug, "melee", "sanctifier-melee-weapon"))
		elif choice == "missionary-holy-fire":
			ranged.append(_weapon(slug, "ranged", "plasma-gun"))
			ranged.append(_weapon(slug, "ranged", "holy-fire"))
			melee.append(_weapon(slug, "melee", "sanctifier-melee-weapon"))
		elif choice == "missionary-plasma":
			ranged.append(_weapon(slug, "ranged", "plasma-gun"))
			melee.append(_weapon(slug, "melee", "sanctifier-melee-weapon"))
		elif choice == "ministorum-hand-flamer":
			ranged.append(_weapon(slug, "ranged", "ministorum-hand-flamer"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif choice == "simulacrum-imperialis":
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else:
			melee.append(_weapon(slug, "melee", "sanctifier-melee-weapon"))

	elif definition == AQUILA_KILL_TEAM:
		var choice := str(equipment[AQUILA_LOADOUT_FIELD])
		if choice == "watch-sergeant":
			ranged.append(_weapon(slug, "ranged", "deathwatch-marksman-bolt-carbine"))
			melee.append(_weapon(slug, "melee", "xenophase-blade"))
		elif choice in ["stalker-bolt-rifle", "plasma-incinerator", "infernus-heavy-bolter", "frag-cannon"]:
			ranged.append(_weapon(slug, "ranged", choice))
			melee.append(_weapon(slug, "melee", "knives-and-fists"))
		elif choice == "hellstorm-bolt-rifle":
			ranged.append(_weapon(slug, "ranged", "hellstorm-bolt-rifle"))
			ranged.append(_weapon(slug, "ranged", "astartes-grenade-launcher"))
			melee.append(_weapon(slug, "melee", "knives-and-fists"))
		elif choice == "heavy-thunder-hammer":
			ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
			melee.append(_weapon(slug, "melee", "heavy-thunder-hammer"))
		elif choice == "power-weapon-shield":
			ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
			melee.append(_weapon(slug, "melee", "power-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
			melee.append(_weapon(slug, "melee", "knives-and-fists"))

	if ranged.has({}) or melee.has({}):
		return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	unit.defense = {
		"toughness": int(source.stats.toughness),
		"save_target": int(source.stats.save_target),
		"invulnerable_target": int(source.stats.get("invulnerable_target", 0)),
	}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.imperial_agents_saved_equipment_locked = true
