extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_adepta_sororitas_profiles.gd")
const Rules = preload("res://scripts/edition_11/adepta_sororitas_rules.gd")
const Equipment = preload("res://scripts/edition_11/adepta_sororitas_saved_equipment.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	check(Profiles.SOURCE_BOOK_ID == "000000112" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records Adepta Sororitas 000000112")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Adepta Sororitas CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 33, "All 33 AS self-faction standard datasheets present (got %d)" % cat.size())
	var dets := DetachmentCatalog.all_for_faction("Adepta Sororitas")
	var sup := DetachmentCatalog.supported_for_faction("Adepta Sororitas")
	check(dets.size() == 8 and sup.size() == 8, "All 8 non-BA Adepta Sororitas detachments registered and supported")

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
		check(bool(unit.get("adepta_sororitas_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)

	var imm_loadout := {"as_primary": "twin-multi-melta", "as_hunter_killer": false}
	check(SavedEquipment.points_for_loadout(Equipment.IMMOLATOR, imm_loadout, 1) == 15, "Immolator twin-multi-melta adds +15 wargear pts")
	var bss_models := int(cat["battle-sisters-squad"].models)
	var selection := {
		"schema_version": 2,
		"faction": "Adepta Sororitas",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.CANONESS, "models": 1, "copies": 1, "enhancement_id": "mantle-of-ophelia"},
			{"definition_id": Equipment.BATTLE_SISTERS, "models": bss_models, "copies": 1},
			{"definition_id": Equipment.IMMOLATOR, "models": 1, "copies": 1, "saved_model_loadouts": [imm_loadout]},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "hallowed-martyrs"})
	check(bool(leg.get("valid", false)), "Adepta Sororitas roster passes ArmyLegality: " + str(leg.get("errors", [])))
	var bad_enh := {
		"schema_version": 2,
		"faction": "Adepta Sororitas",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "hospitaller", "models": 1, "copies": 1, "enhancement_id": "mantle-of-ophelia"},
		],
	}
	check(not bool(ArmyLegality.evaluate_selection(bad_enh, {"detachment_id": "hallowed-martyrs"}).get("valid", false)), "Mantle of Ophelia restricted to Canoness/Palatine models")
	check((Equipment.BATTLE_SISTERS) in LeaderCatalog.ATTACHMENTS.get(Equipment.CANONESS, []), "Canoness leads Battle Sisters Squad")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "adepta_sororitas_detachment": "hallowed-martyrs"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables Adepta Sororitas rules")
	if not state.has("error"):
		var canoness_id := -1
		var p2_u := -1
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.owner) == 1 and str(u.definition_id).ends_with(":canoness"):
				canoness_id = m_id
			elif int(u.owner) == 2 and p2_u < 0:
				p2_u = m_id
		check(canoness_id >= 0 and p2_u >= 0, "Materialized Canoness and opponent unit")
		var c_sq := int(state.units[canoness_id].squad)
		var p2_sq := int(state.units[p2_u].squad)
		Rules.gain_miracle_die(state, 1, 6)
		check(Rules.consume_miracle_die(state, 1, c_sq, 0) == 6, "Acts of Faith consumes Miracle die")
		check(Rules.consume_miracle_die(state, 1, c_sq, 0) == 0, "Once per phase per unit Act of Faith gate enforced")
		state.units[canoness_id].max_wounds = 4
		state.units[canoness_id].wounds = 1
		check(FactionRegistry.hook_hit_bonus(state, c_sq, canoness_id, p2_sq, false) == 0, "Hallowed Martyrs legacy +1 Hit branch is guarded after declarative promotion")
		check(FactionRegistry.hook_attacker_wound_modifier(state, c_sq, canoness_id, p2_sq, false) == 0, "Hallowed Martyrs legacy +1 Wound branch is guarded after declarative promotion")
		var martyrs_ctx := {}
		var martyrs_profile := {"keywords": {}}
		var martyrs_fired := EffectDescriptorEngine.apply_to_combat(state, c_sq, p2_sq, canoness_id, false, martyrs_ctx, martyrs_profile)
		check(int(martyrs_ctx.get("hit_modifier", 0)) == 1, "Hallowed Martyrs authoritative descriptor grants +1 Hit below Starting Strength once")
		check(int(martyrs_ctx.get("wound_modifier", 0)) == 1, "Hallowed Martyrs authoritative descriptor grants +1 Wound below Half-strength once")
		check(martyrs_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "martyrs-hit") and martyrs_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "martyrs-wound"), "Hallowed Martyrs descriptors are attributed in the combat breakdown")
		check(FactionRegistry.hook_damage_reduction(state, canoness_id, "normal") == 100, "Mantle of Ophelia reduces allocated Damage to 1")

	print("Adepta Sororitas checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
