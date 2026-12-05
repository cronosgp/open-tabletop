extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_astra_militarum_profiles.gd")
const Rules = preload("res://scripts/edition_11/astra_militarum_rules.gd")
const Equipment = preload("res://scripts/edition_11/astra_militarum_saved_equipment.gd")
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
	check(Profiles.SOURCE_BOOK_ID == "000000016" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records Astra Militarum 000000016")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Astra Militarum CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 69, "All 69 Astra Militarum self-faction standard datasheets present (got %d)" % cat.size())
	var dets := DetachmentCatalog.all_for_faction("Astra Militarum")
	var sup := DetachmentCatalog.supported_for_faction("Astra Militarum")
	check(dets.size() == 11 and sup.size() == 1 and str(sup[0].id) == "combined-arms", "All 11 non-BA Astra Militarum detachments registered")

	var checked := 0
	for slug: String in cat:
		var def_id := Equipment.PREFIX + slug
		if not Equipment.supports(def_id): continue
		checked += 1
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
		check(bool(unit.get("astra_militarum_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)
	check(checked == 54, "All 54 Astra Militarum option-bearing datasheets covered (got %d)" % checked)

	var lrc_loadout := {"am_primary": "demolisher-battle-cannon", "am_secondary": "lascannon", "am_sponsons": "multi-melta", "am_extra": false}
	check(SavedEquipment.points_for_loadout(Equipment.PREFIX + "leman-russ-commander", lrc_loadout, 1) == 30, "Leman Russ Commander Demolisher + Lascannon + Multi-meltas adds +30 wargear pts")
	var cst_models := int(cat["cadian-shock-troops"].models)
	var selection := {
		"schema_version": 2,
		"faction": "Astra Militarum",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "cadian-castellan", "models": 1, "copies": 1, "enhancement_id": "drill-commander"},
			{"definition_id": Equipment.PREFIX + "cadian-shock-troops", "models": cst_models, "copies": 1},
			{"definition_id": Equipment.PREFIX + "leman-russ-commander", "models": 1, "copies": 1, "saved_model_loadouts": [lrc_loadout]},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "combined-arms"})
	check(bool(leg.get("valid", false)), "Astra Militarum roster passes ArmyLegality: " + str(leg.get("errors", [])))
	var bad_enh := {
		"schema_version": 2,
		"faction": "Astra Militarum",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "astra-militarum-tech-priest-enginseer", "models": 1, "copies": 1, "enhancement_id": "drill-commander"},
		],
	}
	check(not bool(ArmyLegality.evaluate_selection(bad_enh, {"detachment_id": "combined-arms"}).get("valid", false)), "Drill Commander requires OFFICER keyword")
	check((Equipment.PREFIX + "cadian-shock-troops") in LeaderCatalog.ATTACHMENTS.get(Equipment.PREFIX + "cadian-castellan", []), "Cadian Castellan leads Cadian Shock Troops")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "astra_militarum_detachment": "combined-arms"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables Astra Militarum rules")
	if not state.has("error"):
		var cast_id := -1
		var cst_id := -1
		var lrc_id := -1
		var p2_inf_id := -1
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.owner) == 1:
				if str(u.definition_id).ends_with(":cadian-castellan"): cast_id = m_id
				elif str(u.definition_id).ends_with(":cadian-shock-troops") and cst_id < 0: cst_id = m_id
				elif str(u.definition_id).ends_with(":leman-russ-commander"): lrc_id = m_id
			elif int(u.owner) == 2 and str(u.definition_id).ends_with(":cadian-shock-troops") and p2_inf_id < 0:
				p2_inf_id = m_id
		var cst_sq := int(state.units[cst_id].squad)
		var lrc_sq := int(state.units[lrc_id].squad)
		var p2_sq := int(state.units[p2_inf_id].squad)
		check(bool(Rules.issue_order(state, 1, cast_id, cst_sq, "take-aim").get("ok", false)), "Officer issues Take Aim! Order")
		check(FactionRegistry.hook_hit_bonus(state, cst_sq, cst_id, p2_sq, false) == 1, "Take Aim! grants +1 BS")
		var prof := {"critical_hit": 6, "keywords": {}}
		FactionRegistry.hook_apply_weapon_bonuses(state, cst_sq, cst_id, p2_sq, false, prof)
		check(bool(prof.keywords.get("lethal-hits", false)), "Born Soldiers grants Regiment Lethal Hits vs Infantry")
		var sq_prof := {"critical_hit": 6, "keywords": {}}
		FactionRegistry.hook_apply_weapon_bonuses(state, lrc_sq, lrc_id, p2_sq, false, sq_prof)
		check(not bool(sq_prof.keywords.get("lethal-hits", false)), "Squadron does not get Lethal Hits vs Infantry")

	print("Astra Militarum checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
