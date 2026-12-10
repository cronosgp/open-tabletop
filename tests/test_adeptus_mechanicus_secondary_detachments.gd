extends SceneTree
## Focused checks for the eight remaining Adeptus Mechanicus secondary detachments.
const Rules = preload("res://scripts/edition_11/adeptus_mechanicus_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state(detachment: String) -> Dictionary:
	var state := {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": "command",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:adeptus-mechanicus:" + slug,
		"owner": owner,
		"squad": squad,
		"wounds": 1,
		"max_wounds": 1,
		"position": position,
		"base": {"radius_inches": 1.0},
		"base_radius_inches": 1.0,
		"keywords": keywords,
		"movement": 6,
		"enhancement_id": enhancement,
		"melee_weapons": [{"id": "test-blade"}],
		"ranged_weapons": [{"id": "test-rifle"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug, "objectives": []}

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("Adeptus Mechanicus")
	check(supported.size() == 10, "All 10 Adeptus Mechanicus detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["data-psalm-conclave", "explorator-maniple", "cohort-cybernetica", "haloscreed-battle-clade", "eradication-cohort", "cohort-acquisitus", "lords-of-the-forge", "luminen-auto-choir"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "data-psalm-conclave") == 4, "Data-Psalm Conclave has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "explorator-maniple") == 4, "Explorator Maniple has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "cohort-cybernetica") == 4, "Cohort Cybernetica has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "haloscreed-battle-clade") == 4, "Haloscreed Battle Clade has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "eradication-cohort") == 4, "Eradication Cohort has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "cohort-acquisitus") == 2, "Cohort Acquisitus has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "lords-of-the-forge") == 2, "Lords of the Forge has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "luminen-auto-choir") == 2, "Luminen Auto-choir has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "data-psalm-conclave") == 6, "Data-Psalm Conclave has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "explorator-maniple") == 6, "Explorator Maniple has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "cohort-cybernetica") == 6, "Cohort Cybernetica has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "haloscreed-battle-clade") == 6, "Haloscreed Battle Clade has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "eradication-cohort") == 6, "Eradication Cohort has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "cohort-acquisitus") == 3, "Cohort Acquisitus has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "lords-of-the-forge") == 3, "Lords of the Forge has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "luminen-auto-choir") == 3, "Luminen Auto-choir has 3 Stratagems")

	# Data-Psalm Conclave: Benedictions of the Omnissiah.
	var state := _state("data-psalm-conclave")
	_add(state, 1, 1, 1, "kataphron-breachers", Vector2.ZERO, ["ADEPTUS MECHANICUS", "CULT MECHANICUS", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.select_benediction(state, 1, "panegyric-procession").get("ok", false)), "Data-Psalm selects a Benediction")
	check(Rules.panegyric_applies(state, 1), "Panegyric Procession is active for Cult Mechanicus")
	var profile := {"range_inches": 24.0, "strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile["ap"]) <= -2, "Panegyric Procession improves AP within half range")
	check(bool(Rules.select_benediction(state, 1, "citation-in-savagery").get("ok", false)), "A Benediction can be selected")
	state.phase = "fight"
	state.squads[1]["charged"] = true
	check(Rules.citation_in_savagery_applies(state, 1), "Citation in Savagery applies after a charge")
	check(Rules.melee_attack_bonus(state, 1, {}) >= 1, "Citation in Savagery adds 1 Attack")

	# Explorator Maniple: Acquisition At Any Cost.
	state = _state("explorator-maniple")
	_add(state, 1, 1, 1, "tech-priest-dominus", Vector2.ZERO, ["ADEPTUS MECHANICUS", "TECH-PRIEST", "CHARACTER", "CULT MECHANICUS"], "logis")
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.select_acquisition_objective(state, 1, "objective-a").get("ok", false)), "Explorator Maniple selects an Acquisition objective")
	state.squads[1]["objectives"] = ["objective-a"]
	check(Rules.within_acquisition(state, 1), "Acquisition objective range is tracked")
	check(Rules.hit_bonus(state, 1, 1, 2, false) >= 1, "Logis adds 1 to the Hit roll")
	state.units[1]["enhancement_id"] = "genetor"
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 4, "Genetor grants a 4+ invulnerable save within Acquisition range")

	# Cohort Cybernetica: Cyber-Psalm Programming.
	state = _state("cohort-cybernetica")
	_add(state, 1, 1, 1, "kastelan-robots", Vector2.ZERO, ["ADEPTUS MECHANICUS", "LEGIO CYBERNETICA", "VEHICLE"])
	check(is_equal_approx(Rules.move_bonus(state, 1), 2.0), "Cyber-Psalm Programming adds 2\" Move")
	check(Rules.oc_bonus(state, 1) >= 1, "Cyber-Psalm Programming adds 1 OC")
	state.squads[1]["battle_shocked"] = true
	check(Rules.oc_bonus(state, 1) == 0, "Cyber-Psalm Programming OC bonus stops while Battle-shocked")

	# Haloscreed Battle Clade: Noospheric Transference.
	state = _state("haloscreed-battle-clade")
	_add(state, 1, 1, 1, "skitarii-rangers", Vector2.ZERO, ["ADEPTUS MECHANICUS", "SKITARII", "INFANTRY"])
	check(bool(Rules.select_halo_units(state, 1, [1]).get("ok", false)), "Noospheric Transference selects a unit")
	check(Rules.halo_unit(state, 1), "Selected unit gains HALO OVERRIDE")
	check(bool(Rules.select_halo_override(state, 1, "electromotive-energisation").get("ok", false)), "An Override ability is selected")
	check(is_equal_approx(Rules.move_bonus(state, 1), 2.0), "Electromotive Energisation adds 2\" Move")
	Rules.select_halo_override(state, 1, "predation-protocols")
	check(Rules.charge_after_advance(state, 1), "Predation Protocols allows a charge after Advance")
	Rules.select_halo_override(state, 1, "muted-servomotors")
	check(Rules.unit_has_stealth(state, 1), "Muted Servomotors grants Stealth")

	# Eradication Cohort: Murderous Imperative.
	state = _state("eradication-cohort")
	_add(state, 1, 1, 1, "skitarii-rangers", Vector2.ZERO, ["ADEPTUS MECHANICUS", "SKITARII", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.select_imperative(state, 1, "protector")
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "ones", "Murderous Imperative re-rolls Hit 1s under Protector")
	Rules.select_imperative(state, 1, "conqueror")
	check(Rules.wound_reroll(state, 1, 1, 2, false) == "ones", "Murderous Imperative re-rolls Wound 1s under Conqueror")

	# Cohort Acquisitus: Noospheric Recon.
	state = _state("cohort-acquisitus")
	_add(state, 1, 1, 1, "serberys-raiders", Vector2.ZERO, ["ADEPTUS MECHANICUS", "SKITARII", "SERBERYS RAIDERS", "MOUNTED"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.recon_augury_applies(state, 1), "Serberys Raiders gain RECON AUGURY")
	var analysed := Rules.analyse_target(state, 1, 2)
	check(bool(analysed.get("ok", false)) and int(analysed.get("detection_range_bonus", 0)) == 3, "Enhanced Augurs marks an enemy for +3\" detection")
	check(Rules.is_analysed(state, 2), "Analysed state is recorded")

	# Lords of the Forge: War-Form Mantles.
	state = _state("lords-of-the-forge")
	_add(state, 1, 1, 1, "tech-priest-dominus", Vector2.ZERO, ["ADEPTUS MECHANICUS", "TECH-PRIEST", "CHARACTER", "CULT MECHANICUS"])
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 4, "War-Form Mantles grants a 4+ invulnerable save")
	var fnp := Rules.feels_no_pain_for_unit(state, state.units[1])
	check(_has_fnp(fnp, 5), "War-Form Mantles grants Feel No Pain 5+")

	# Luminen Auto-choir: Cyber-Static Canticles.
	state = _state("luminen-auto-choir")
	_add(state, 1, 1, 1, "corpuscarii-electro-priests", Vector2.ZERO, ["ADEPTUS MECHANICUS", "CORPUSCARII", "ELECTRO-PRIESTS", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var ranged := {"range_inches": 18.0, "strength": 5, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, ranged)
	check(bool(ranged["keywords"].get("lethal-hits", false)), "Cyber-Static Canticles grants LETHAL HITS to Corpuscarii")
	state.units[1]["max_wounds"] = 3
	state.units[1]["wounds"] = 1
	state.units[1]["keywords"] = ["ADEPTUS MECHANICUS", "FULGURITE", "ELECTRO-PRIESTS", "INFANTRY"]
	check(Rules.heal_after_fight(state, 1) == 2, "Fulgurite units heal D3 wounds after fighting")
	check(int(state.units[1]["wounds"]) == 3, "Healing restores the Fulgurite model")

	# Enhancement helpers and target restrictions.
	check(Rules.enhancement_allowed_for_unit("mechanicus-locum", "40kdc:11e:adeptus-mechanicus:tech-priest-dominus", ["ADEPTUS MECHANICUS", "TECH-PRIEST", "CHARACTER"]), "Mechanicus Locum is legal on Tech-Priests")
	check(not Rules.enhancement_allowed_for_unit("mechanicus-locum", "40kdc:11e:adeptus-mechanicus:skitarii-rangers", ["ADEPTUS MECHANICUS", "SKITARII", "INFANTRY"]), "Mechanicus Locum is not legal on Skitarii Rangers")
	check(Rules.enhancement_allowed_for_unit("omnicogitator", "40kdc:11e:adeptus-mechanicus:skitarii-marshal", ["ADEPTUS MECHANICUS", "SKITARII MARSHAL", "CHARACTER"]), "Omnicogitator is legal on a Skitarii Marshal")
	check(not Rules.enhancement_allowed_for_unit("omnicogitator", "40kdc:11e:adeptus-mechanicus:tech-priest-dominus", ["ADEPTUS MECHANICUS", "TECH-PRIEST", "CHARACTER"]), "Omnicogitator is not legal on a Tech-Priest Dominus")
	check(Rules.enhancement_allowed_for_unit("stealth-screened-cybercanids", "40kdc:11e:adeptus-mechanicus:serberys-raiders", ["ADEPTUS MECHANICUS", "SERBERYS RAIDERS"]), "Stealth-Screened Cybercanids is legal on Serberys Raiders")
	check(Rules.enhancement_allowed_for_unit("transoracular-dyad-wafers", "40kdc:11e:adeptus-mechanicus:cybernetica-datasmith", ["ADEPTUS MECHANICUS", "CHARACTER", "CYBERNETICA DATASMITH"]), "Transoracular Dyad Wafers is legal on a Cybernetica Datasmith")

	print("Adeptus Mechanicus secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total

func _has_fnp(entries: Array, target: int) -> bool:
	for entry: Variant in entries:
		if entry is Dictionary and int(entry.get("target", 0)) == target:
			return true
	return false
