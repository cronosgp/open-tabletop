extends RefCounted
## Saved-list equipment summary extracted from main.gd.
## Pure read-only projection over a match state; no UI or node dependencies.

const UnitActions = preload("res://scripts/edition_11/unit_actions.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const CanoptekSpyders = preload("res://scripts/edition_11/canoptek_spyders.gd")
const CanoptekTombCrawlers = preload("res://scripts/edition_11/canoptek_tomb_crawlers.gd")
const NecronVehicleLoadouts = preload("res://scripts/edition_11/necron_vehicle_loadouts.gd")

static func for_state(match_state: Dictionary, owner: int) -> String:
	if owner not in [1, 2]: return ""
	var state := match_state
	var setup: Variant = state.get("saved_army_setup", {})
	if not setup is Dictionary: return ""
	var armies_value: Variant = setup.get("armies", {})
	if not armies_value is Dictionary: return ""
	var armies: Dictionary = armies_value
	var roster: Variant = armies.get(owner, armies.get(str(owner), {}))
	if not roster is Dictionary: return ""
	var squad_ids: Array = state.squads.keys()
	squad_ids.sort()
	var model_ids: Array = state.units.keys()
	model_ids.sort()
	var lines: Array[String] = []
	for squad_id: Variant in squad_ids:
		var squad: Dictionary = state.squads.get(squad_id, {})
		if int(squad.get("owner", -1)) != owner: continue
		var sergeant: Dictionary = {}
		for model_id: Variant in model_ids:
			var unit: Dictionary = state.units.get(model_id, {})
			if int(unit.get("squad", -1)) != int(squad_id): continue
			if not UnitActions.saved_army_intercessor_loadout_locked(state, unit): continue
			sergeant = unit
			break
		if sergeant.is_empty(): continue
		var rifle_names := {"bolt-rifle": "Bolt Rifle", "chainsword": "Chainsword", "hand-flamer": "Hand Flamer", "plasma-pistol": "Plasma Pistol", "power-weapon": "Power Weapon"}
		var melee_names := {"knives-and-fists": "Knives and Fists", "chainsword": "Chainsword", "power-fist": "Power Fist", "power-weapon": "Power Weapon", "thunder-hammer": "Thunder Hammer"}
		var rifle := str(sergeant.get("intercessor_rifle_choice", "bolt-rifle"))
		var melee := str(sergeant.get("intercessor_melee_choice", "knives-and-fists"))
		var launcher_count := 0
		for model_id: Variant in model_ids:
			var unit: Dictionary = state.units.get(model_id, {})
			if int(unit.get("squad", -1)) == int(squad_id) and UnitAbilities.identity(unit) == "intercessor-squad" and bool(unit.get("intercessor_grenade_launcher", false)):
				launcher_count += 1
		var equipment_summary := "%s + %s" % [str(rifle_names.get(rifle, "Bolt Rifle")), str(melee_names.get(melee, "Knives and Fists"))]
		if launcher_count > 0: equipment_summary += " · %d Grenade Launcher%s" % [launcher_count, "" if launcher_count == 1 else "s"]
		lines.append("%s · %s" % [str(squad.get("name", "Intercessor Squad")), equipment_summary])
	for squad_id: Variant in squad_ids:
		var squad: Dictionary = state.squads.get(squad_id, {})
		if int(squad.get("owner", -1)) != owner: continue
		if bool(squad.get("reiver_loadout_locked", false)):
			var reiver_gear: Array[String] = []
			if bool(squad.get("reiver_grav_chutes", false)): reiver_gear.append("Grav-chutes")
			if bool(squad.get("reiver_grapnel_launchers", false)): reiver_gear.append("Grapnel Launchers")
			lines.append("%s · %s" % [str(squad.get("name", "Reiver Squad")), " + ".join(reiver_gear) if not reiver_gear.is_empty() else "No optional gear"])
			continue
		var weapon_counts: Dictionary = {}
		var unit_name := ""
		for model_id: Variant in model_ids:
			var unit: Dictionary = state.units.get(model_id, {})
			if int(unit.get("squad", -1)) != int(squad_id): continue
			if unit.has("saved_model_equipment") and SavedEquipment.supports(str(unit.get("definition_id", ""))):
				unit_name = str(squad.get("name", "Unit"))
				var package := SavedEquipment.summary(str(unit.definition_id), unit.saved_model_equipment, int(squad.get("starting_strength", 0)), int(unit.get("saved_equipment_model_index", -1)))
				weapon_counts[package] = int(weapon_counts.get(package, 0)) + 1
			elif bool(unit.get("aggressor_loadout_locked", false)):
				unit_name = "Aggressor Squad"
				var package := "Auto Boltstorm Gauntlets + Fragstorm Grenade Launcher" if bool(unit.get("aggressor_saved_boltstorm_choice", false)) else "Flamestorm Gauntlets"
				weapon_counts[package] = int(weapon_counts.get(package, 0)) + 1
			elif bool(unit.get("outrider_loadout_locked", false)):
				unit_name = "Outrider Squad"
				var model_equipment_name := "Plasma Pistol" if bool(unit.get("outrider_plasma_pistol", false)) else "Heavy Bolt Pistol"
				if bool(unit.get("sergeant", false)):
					var melee_name: String = str({"chainsword": "Chainsword", "power-weapon": "Power Weapon", "thunder-hammer": "Thunder Hammer"}.get(str(unit.get("outrider_melee_choice", "chainsword")), "Unresolved melee weapon"))
					model_equipment_name = "Sergeant: %s · %s" % [melee_name, model_equipment_name]
				weapon_counts[model_equipment_name] = int(weapon_counts.get(model_equipment_name, 0)) + 1
			elif bool(unit.get("ravenwing_darkshroud_loadout_locked", false)):
				unit_name = "Ravenwing Darkshroud"
				var weapon_name := "Assault Cannon" if bool(unit.get("ravenwing_darkshroud_assault_cannon", false)) else "Heavy Bolter"
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("land_speeder_loadout_locked", false)):
				unit_name = "Land Speeder"
				var weapon_name := "Pyrecannon" if bool(unit.get("land_speeder_pyrecannon", false)) else "Onslaught Gatling Cannon"
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("land_speeder_vengeance_loadout_locked", false)):
				unit_name = "Land Speeder Vengeance"
				var weapon_name := "Assault Cannon" if bool(unit.get("land_speeder_vengeance_assault_cannon", false)) else "Heavy Bolter"
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("invader_atv_loadout_locked", false)):
				unit_name = "Invader ATVs"
				var weapon_name := "Multi-melta" if bool(unit.get("invader_atv_multi_melta", false)) else "Onslaught Gatling Cannon"
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("hellblaster_loadout_locked", false)):
				unit_name = "Hellblaster Squad"
				var weapon_name := "Plasma Pistol" if bool(unit.get("plasma_pistol", false)) else "Bolt Pistol"
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("assault_intercessor_loadout_locked", false)):
				unit_name = "Assault Intercessor Squad"
				var pistol_name: String = str({"heavy-bolt-pistol": "Heavy Bolt Pistol", "hand-flamer": "Hand Flamer", "plasma-pistol": "Plasma Pistol"}.get(str(unit.get("assault_intercessor_sergeant_pistol_choice", "heavy-bolt-pistol")), "Unresolved pistol"))
				var melee_name: String = str({"chainsword": "Chainsword", "power-fist": "Power Fist", "power-weapon": "Power Weapon", "thunder-hammer": "Thunder Hammer"}.get(str(unit.get("assault_intercessor_sergeant_melee_choice", "chainsword")), "Unresolved melee weapon"))
				var weapon_name := "Sergeant: %s · %s" % [pistol_name, melee_name]
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("heavy_intercessor_loadout_locked", false)):
				unit_name = "Heavy Intercessor Squad"
				var weapon_name := "Heavy Bolter" if bool(unit.get("heavy_intercessor_heavy_bolter", false)) else "Heavy Bolt Rifle"
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("inceptor_loadout_locked", false)):
				unit_name = "Inceptor Squad"
				var weapon_name := "Plasma Exterminators" if bool(unit.get("inceptor_plasma_exterminators", false)) else "Assault Bolters"
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("scout_loadout_locked", false)):
				unit_name = "Scout Squad"
				var scout_gun := str(unit.get("scout_gun", "boltgun"))
				var weapon_name: String = str({"boltgun": "Boltgun", "shotgun": "Shotgun", "sniper-rifle": "Sniper Rifle", "heavy-bolter": "Heavy Bolter", "missile-launcher": "Missile Launcher"}.get(scout_gun, "Unresolved weapon"))
				if bool(unit.get("sergeant", false)):
					var blade := str(unit.get("scout_blade", "combat-knife"))
					weapon_name = "Sergeant: %s + %s" % [weapon_name, "Chainsword" if blade == "chainsword" else "Combat Knife"]
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("eliminator_sergeant_loadout_locked", false)) or bool(unit.get("eliminator_trooper_loadout_locked", false)):
				unit_name = "Eliminator Squad"
				var weapon_id := str(unit.get("eliminator_sergeant_weapon_choice", unit.get("eliminator_trooper_weapon_choice", "sniper")))
				var weapon_name: String = str({"sniper": "Bolt Sniper Rifle", "las": "Las Fusil", "carbine": "Instigator Bolt Carbine"}.get(weapon_id, "Unresolved weapon"))
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("canoptek_macrocytes_loadout_locked", false)):
				unit_name = "Canoptek Macrocytes"
				var loadout_id := str(unit.get("canoptek_macrocytes_loadout", "gauss-scalpel"))
				var loadout_name: String = str({"gauss-scalpel": "Gauss scalpel", "tesla-caster": "Tesla caster", "atomiser-beam-projector": "Atomiser beam + Nanoscarab Projector", "accelerator-mandible": "Accelerator Mandible"}.get(loadout_id, "Unresolved equipment"))
				weapon_counts[loadout_name] = int(weapon_counts.get(loadout_name, 0)) + 1
			elif bool(unit.get("canoptek_spyders_loadout_locked", false)):
				unit_name = "Canoptek Spyders"
				var equipment_names: Array[String] = []
				for option: String in CanoptekSpyders.OPTIONS:
					if bool(unit.get(CanoptekSpyders.equipment_field(option), false)):
						equipment_names.append(CanoptekSpyders.equipment_label(option))
				var loadout_name := ", ".join(equipment_names) if not equipment_names.is_empty() else "Default equipment"
				weapon_counts[loadout_name] = int(weapon_counts.get(loadout_name, 0)) + 1
			elif bool(unit.get("canoptek_tomb_crawlers_loadout_locked", false)):
				unit_name = "Canoptek Tomb Crawlers"
				var loadout_id := str(unit.get("canoptek_tomb_crawlers_loadout", CanoptekTombCrawlers.GAUSS_REAPER))
				var loadout_name := "Transdimensional isolator" if loadout_id == CanoptekTombCrawlers.ISOLATOR else "Twin gauss reaper"
				weapon_counts[loadout_name] = int(weapon_counts.get(loadout_name, 0)) + 1
			elif bool(unit.get("annihilation_barge_loadout_locked", false)):
				unit_name = "Annihilation Barge"
				var loadout_id := str(unit.get("necron_annihilation_barge_loadout", NecronVehicleLoadouts.BARGE_GAUSS))
				var loadout_name := NecronVehicleLoadouts.choice_label(NecronVehicleLoadouts.ANNIHILATION_BARGE, loadout_id)
				weapon_counts[loadout_name] = int(weapon_counts.get(loadout_name, 0)) + 1
			elif bool(unit.get("monolith_loadout_locked", false)):
				unit_name = "Monolith"
				var loadout_id := str(unit.get("necron_monolith_loadout", NecronVehicleLoadouts.MONOLITH_ARCS))
				var loadout_name := NecronVehicleLoadouts.choice_label(NecronVehicleLoadouts.MONOLITH, loadout_id)
				weapon_counts[loadout_name] = int(weapon_counts.get(loadout_name, 0)) + 1
			elif bool(unit.get("necron_warrior_loadout_locked", false)):
				unit_name = "Necron Warriors"
				var weapon_id := str(unit.get("necron_warrior_weapon_choice", "gauss-flayer"))
				var weapon_name: String = str({"gauss-flayer": "Gauss flayer", "gauss-reaper": "Gauss reaper"}.get(weapon_id, "Unresolved weapon"))
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
			elif bool(unit.get("immortal_loadout_locked", false)):
				unit_name = "Immortals"
				var weapon_id := str(unit.get("immortal_weapon_choice", "gauss-blaster"))
				var weapon_name: String = str({"gauss-blaster": "Gauss blaster", "tesla-carbine": "Tesla carbine"}.get(weapon_id, "Unresolved weapon"))
				weapon_counts[weapon_name] = int(weapon_counts.get(weapon_name, 0)) + 1
		if not weapon_counts.is_empty():
			var weapon_names := weapon_counts.keys()
			weapon_names.sort()
			var weapon_summary: Array[String] = []
			for weapon_name: String in weapon_names: weapon_summary.append("%d %s" % [int(weapon_counts[weapon_name]), weapon_name])
			lines.append("%s · %s" % [str(squad.get("name", unit_name)), " / ".join(weapon_summary)])
	if lines.is_empty(): return ""
	return "Saved list equipment used in this match\n" + "\n".join(lines)
