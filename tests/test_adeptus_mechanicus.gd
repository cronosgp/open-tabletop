extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_adeptus_mechanicus_profiles.gd")
const Rules = preload("res://scripts/edition_11/adeptus_mechanicus_rules.gd")
const Equipment = preload("res://scripts/edition_11/adeptus_mechanicus_saved_equipment.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	check(Profiles.SOURCE_BOOK_ID == "000000015" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records Adeptus Mechanicus 000000015")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Adeptus Mechanicus CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 34, "All 34 AdMech self-faction standard datasheets present (got %d)" % cat.size())
	var dets := DetachmentCatalog.all_for_faction("Adeptus Mechanicus")
	var sup := DetachmentCatalog.supported_for_faction("Adeptus Mechanicus")
	check(dets.size() == 10 and sup.size() == 1 and str(sup[0].id) == "rad-zone-corps", "All 10 non-BA Adeptus Mechanicus detachments registered")

	for def_id: String in Equipment.ALL_SUPPORTED:
		var slug: String = def_id.get_slice(":", 3)
		var rec: Dictionary = cat[slug]
		var models := int(rec.models)
		var loadout: Variant = Equipment.defaults(def_id)
		if Equipment.is_model_scoped(def_id):
			var arr: Array = []
			for idx: int in range(models):
				arr.append(Equipment.defaults_for_model(def_id, models, idx))
			loadout = arr
		check(SavedEquipment.valid_saved_loadout(def_id, loadout, models), "SavedEquipment defaults valid for %s" % slug)
		var unit := {"position": Vector2.ZERO, "definition_id": def_id, "stats": rec.stats, "keywords": rec.keywords}
		var first_eq: Dictionary = loadout[0] if loadout is Array else loadout
		Equipment.prepare(unit, def_id, first_eq, models, 0)
		check(bool(unit.get("adeptus_mechanicus_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)

	var dis_loadout := {"adm_primary": "ferrumite-cannon"}
	check(SavedEquipment.points_for_loadout(Equipment.DISINTEGRATOR, dis_loadout, 1) == 10, "Skorpius Disintegrator ferrumite-cannon adds +10 wargear pts")
	var rng_models := int(cat["skitarii-rangers"].models)
	var selection := {
		"schema_version": 2,
		"faction": "Adeptus Mechanicus",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.DOMINUS, "models": 1, "copies": 1, "enhancement_id": "malphonic-susurrus"},
			{"definition_id": Equipment.RANGERS, "models": rng_models, "copies": 1},
			{"definition_id": Equipment.DISINTEGRATOR, "models": 1, "copies": 1, "saved_model_loadouts": [dis_loadout]},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "rad-zone-corps"})
	check(bool(leg.get("valid", false)), "Adeptus Mechanicus roster passes ArmyLegality: " + str(leg.get("errors", [])))
	check((Equipment.RANGERS) in LeaderCatalog.ATTACHMENTS.get(Equipment.DOMINUS, []), "Tech-Priest Dominus leads Skitarii Rangers")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "adeptus_mechanicus_detachment": "rad-zone-corps"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables Adeptus Mechanicus rules")
	if not state.has("error"):
		var dom_id := -1
		var dis_id := -1
		var rng_id := -1
		var p2_id := -1
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.owner) == 1:
				if str(u.definition_id).ends_with(":tech-priest-dominus"): dom_id = m_id
				elif str(u.definition_id).ends_with(":skorpius-disintegrator"): dis_id = m_id
				elif str(u.definition_id).ends_with(":skitarii-rangers") and rng_id < 0: rng_id = m_id
			elif p2_id < 0:
				p2_id = m_id
		var dom_sq := int(state.units[dom_id].squad)
		var dis_sq := int(state.units[dis_id].squad)
		var p2_sq := int(state.units[p2_id].squad)
		state.units[rng_id].position = Vector2(20.0, 20.0)
		state.units[dis_id].position = Vector2(22.0, 20.0)
		check(FactionRegistry.hook_unit_has_stealth(state, dom_sq), "Malphonic Susurrus grants Stealth")
		check(bool(Rules.select_imperative(state, 1, "protector").get("ok", false)), "Protector Imperative selected")
		check(FactionRegistry.hook_hit_bonus(state, dis_sq, dis_id, p2_sq, false) == 1, "Protector grants +1 BS (ranged Hit bonus)")
		check(FactionRegistry.hook_defender_hit_modifier(state, dis_sq, true) == -1, "Protector grants -1 incoming melee Hit near Battleline")
		check(bool(Rules.select_imperative(state, 1, "conqueror").get("ok", false)), "Conqueror Imperative selected")
		var prof := {"ap": 0, "keywords": {}}
		FactionRegistry.hook_apply_weapon_bonuses(state, dis_sq, dis_id, p2_sq, false, prof)
		check(bool(prof.keywords.get("assault", false)) and int(prof.ap) == -1, "Conqueror grants Assault + -1 AP near Battleline")

	print("Adeptus Mechanicus checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
