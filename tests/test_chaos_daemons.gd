extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_chaos_daemons_profiles.gd")
const Rules = preload("res://scripts/edition_11/chaos_daemons_rules.gd")
const Equipment = preload("res://scripts/edition_11/chaos_daemons_saved_equipment.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyCapabilities = preload("res://scripts/edition_11/army_capabilities.gd")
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
	check(Profiles.SOURCE_BOOK_ID == "000000025" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records Chaos Daemons 000000025 snapshot 20261031T053336Z")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Wahapedia Chaos Daemons slice CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 53, "All 53 standard Chaos Daemons datasheets present (got %d)" % cat.size())

	var dets := DetachmentCatalog.all_for_faction("Chaos Daemons")
	var sup_dets := DetachmentCatalog.supported_for_faction("Chaos Daemons")
	check(dets.size() == 9 and sup_dets.size() == 1 and str(sup_dets[0].id) == "daemonic-incursion", "All 9 non-BA Chaos Daemons detachments registered and Daemonic Incursion supported")

	# All 12 option-bearing datasheets validate defaults and prepare without missing weapons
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
		check(bool(unit.get("chaos_daemons_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)

	# Keeper of Secrets Shining Aegis grants 5+ Feel No Pain
	var kos := {"position": Vector2.ZERO, "definition_id": Equipment.KEEPER_OF_SECRETS, "stats": cat["chaos-daemons-keeper-of-secrets"].stats, "keywords": cat["chaos-daemons-keeper-of-secrets"].keywords}
	Equipment.prepare(kos, Equipment.KEEPER_OF_SECRETS, {Equipment.KOS_OFFHAND_FIELD: "shining-aegis"}, 1, 0)
	check(bool(kos.get("cd_shining_aegis", false)), "Keeper of Secrets Shining Aegis flag recorded")

	# Primary Chaos Daemons roster + Enhancement god check + Leader bindings + PreparedTraining
	var selection := {
		"schema_version": 2,
		"faction": "Chaos Daemons",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "bloodmaster", "models": 1, "copies": 1, "enhancement_id": "argath-the-king-of-blades"},
			{"definition_id": Equipment.PREFIX + "bloodletters", "models": 10, "copies": 1},
			{"definition_id": Equipment.PREFIX + "great-unclean-one", "models": 1, "copies": 1},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "daemonic-incursion"})
	check(bool(leg.get("valid", false)), "Primary Chaos Daemons roster passes ArmyLegality: " + str(leg.get("errors", [])))

	var bad_enh := ArmyLegality.evaluate_selection({
		"schema_version": 2,
		"faction": "Chaos Daemons",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "bloodmaster", "models": 1, "copies": 1, "enhancement_id": "the-everstave"},
			{"definition_id": Equipment.PREFIX + "bloodletters", "models": 10, "copies": 1},
		],
	}, {"detachment_id": "daemonic-incursion"})
	check(not bool(bad_enh.get("valid", false)), "Tzeentch Enhancement The Everstave rejected on Khorne Bloodmaster")

	check((Equipment.PREFIX + "bloodletters") in LeaderCatalog.ATTACHMENTS.get(Equipment.PREFIX + "bloodmaster", []), "Bloodmaster leads Bloodletters")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "chaos_daemons_detachment": "daemonic-incursion"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables Chaos Daemons rules cleanly: " + str(state.get("error", "")))
	if not state.has("error"):
		check(Rules.position_in_shadow_of_chaos(state, 1, Vector2(6.0, 22.0)), "Player 1 deployment zone is within Shadow of Chaos")
		var bm_id := -1
		var bm_sq := -1
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.get("owner", -1)) == 1 and str(u.get("definition_id", "")).ends_with(":bloodmaster"):
				bm_id = m_id
				bm_sq = int(u.get("squad", -1))
				u.position = Vector2(6.0, 22.0)
				break
		check(bm_sq >= 0 and FactionRegistry.hook_melee_attack_bonus(state, bm_id, {}) == 2, "A'rgath grants +2 melee attacks in Shadow of Chaos via FactionRegistry")

	print("Chaos Daemons checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
