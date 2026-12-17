extends SceneTree
## Multi-detachment runtime stacking tests across Space Marines, non-Marine
## factions, declarative EffectDescriptorEngine, MatchSave round-trip, and
## single-detachment pack_hash non-regression.

const Classic = preload("res://scripts/edition_11/classic_formations.gd")
const Prepared = preload("res://scripts/edition_11/prepared_training.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const DetachmentState = preload("res://scripts/edition_11/detachment_state.gd")
const DetachmentStratagems = preload("res://scripts/edition_11/detachment_stratagems.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const NecronRules = preload("res://scripts/edition_11/necron_rules.gd")
const CanoptekCourt = preload("res://scripts/edition_11/canoptek_court.gd")
const OrksRules = preload("res://scripts/edition_11/orks_rules.gd")
const GreenTide = preload("res://scripts/edition_11/green_tide.gd")
const TyranidsRules = preload("res://scripts/edition_11/tyranids_rules.gd")
const AeldariRules = preload("res://scripts/edition_11/aeldari_rules.gd")
const MatchSave = preload("res://scripts/match_save.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. Strike Force Space Marines (Blade of Ultramar + Ironstorm Spearhead) & Necrons (Awakened Dynasty + Hand of the Dynasty).
	var crusade_cfg: Dictionary = Classic.battle_launch_config("battle:sf-crusade-indomitus", false)
	check(str(crusade_cfg.get("error", "")).is_empty(), "Crusade Indomitus config builds cleanly")
	var crusade_state: Dictionary = Prepared.initial_state(crusade_cfg.get("options", {}), crusade_cfg.get("selections", {}))
	check(not crusade_state.has("error"), "Crusade Indomitus initial_state builds cleanly: %s" % str(crusade_state.get("error", "")))
	if not crusade_state.has("error"):
		check(Combat.Doctrines.has_detachment(crusade_state, 1, "blade-of-ultramar"), "P1 Blade of Ultramar active")
		check(Combat.Doctrines.has_detachment(crusade_state, 1, "ironstorm-spearhead"), "P1 Ironstorm Spearhead simultaneously active")
		check(Combat.Doctrines.detachments_for(crusade_state, 1) == ["blade-of-ultramar", "ironstorm-spearhead"], "P1 ordered SM detachments preserved")
		check(Capabilities.enabled(crusade_state, "ultramarines-armour-of-contempt"), "Blade of Ultramar capability admitted")
		check(Capabilities.enabled(crusade_state, "ironstorm-auto-targeters"), "Ironstorm Spearhead capability admitted")
		check(Capabilities.enabled(crusade_state, "ironstorm-might-of-the-machine-spirit"), "Ironstorm stratagem capability admitted")
		check(Combat.Doctrines.blade_mastered_doctrines_active(crusade_state, 1), "Mastered Doctrines active with Calgar + Blade of Ultramar")
		check(DetachmentStratagems.ironstorm_enabled(crusade_state, 1), "Ironstorm stratagem family enabled in multi-detachment match")
		check(NecronRules.has_detachment(crusade_state, 2, "awakened-dynasty"), "P2 Awakened Dynasty active")
		check(NecronRules.has_detachment(crusade_state, 2, "hand-of-the-dynasty"), "P2 Hand of the Dynasty simultaneously active")
		check(Capabilities.enabled(crusade_state, "awakened-dynasty"), "Awakened Dynasty capability admitted")
		check(Capabilities.enabled(crusade_state, "hand-of-the-dynasty"), "Hand of the Dynasty capability admitted")
		check((crusade_state.get("match_manifest", {}) as Dictionary).has("detachments_all"), "Multi-detachment manifest records detachments_all")
		var save_path := "user://test-isolated/multi-det-save.json"
		var write_err: String = MatchSave.write(crusade_state, {}, 123, {}, save_path)
		check(write_err.is_empty(), "MatchSave.write succeeds: %s" % write_err)
		var loaded: Dictionary = MatchSave.read(save_path)
		var loaded_state: Dictionary = loaded.get("state", {}) if loaded.get("state", {}) is Dictionary else {}
		check(DetachmentState.has_detachment(loaded_state, 1, "ironstorm-spearhead"), "MatchSave round-trip preserves P1 secondary SM detachment")
		check(DetachmentState.has_detachment(loaded_state, 2, "hand-of-the-dynasty"), "MatchSave round-trip preserves P2 secondary Necron detachment")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))

	# 2. Space Marines 3-detachment Tri-Wing (Wrath of the Rock + Inner Circle Task Force + Darkflight Pursuit).
	var rock_cfg: Dictionary = Classic.battle_launch_config("battle:sf-plague-wars-strike", false)
	check(str(rock_cfg.get("error", "")).is_empty(), "Plague Wars Strike Force config builds cleanly")
	var rock_state: Dictionary = Prepared.initial_state(rock_cfg.get("options", {}), rock_cfg.get("selections", {}))
	check(not rock_state.has("error"), "Plague Wars Strike Force initial_state builds cleanly")
	if not rock_state.has("error"):
		check(Combat.Doctrines.has_detachment(rock_state, 1, "wrath-of-the-rock"), "P1 Wrath of the Rock active")
		check(Combat.Doctrines.has_detachment(rock_state, 1, "inner-circle-task-force"), "P1 Inner Circle Task Force active")
		check(Combat.Doctrines.has_detachment(rock_state, 1, "darkflight-pursuit"), "P1 Darkflight Pursuit active")
		check(Capabilities.enabled(rock_state, "black-winged-vigilance"), "Darkflight Pursuit capability admitted")

	# 3. Orks War Horde + Green Tide & Tyranids Invasion Fleet + Talons of the Norn Queen & Aeldari Warhost + Spirit Conclave.
	var octarius_cfg: Dictionary = Classic.battle_launch_config("battle:sf-octarius-war", false)
	var octarius_state: Dictionary = Prepared.initial_state(octarius_cfg.get("options", {}), octarius_cfg.get("selections", {}))
	check(not octarius_state.has("error"), "Octarius War initial_state builds cleanly")
	if not octarius_state.has("error"):
		check(OrksRules.has_detachment(octarius_state, 1, "war-horde"), "P1 Orks War Horde active")
		check(OrksRules.has_detachment(octarius_state, 1, "green-tide"), "P1 Orks Green Tide simultaneously active")
		check(GreenTide.is_green_tide(octarius_state, 1), "GreenTide companion module recognizes stacked green-tide detachment")
		check(Capabilities.enabled(octarius_state, "green-tide"), "Green Tide capability admitted")
		check(TyranidsRules.has_detachment(octarius_state, 2, "invasion-fleet"), "P2 Tyranids Invasion Fleet active")
		check(TyranidsRules.has_detachment(octarius_state, 2, "talons-of-the-norn-queen"), "P2 Tyranids Talons of the Norn Queen simultaneously active")
		check(Capabilities.enabled(octarius_state, "talons-of-the-norn-queen"), "Talons of the Norn Queen capability admitted")

	var khaine_cfg: Dictionary = Classic.battle_launch_config("battle:sf-webway-insurrection", false)
	var khaine_state: Dictionary = Prepared.initial_state(khaine_cfg.get("options", {}), khaine_cfg.get("selections", {}))
	check(not khaine_state.has("error"), "Webway Insurrection initial_state builds cleanly")
	if not khaine_state.has("error"):
		check(AeldariRules.has_detachment(khaine_state, 1, "warhost"), "P1 Aeldari Warhost active")
		check(AeldariRules.has_detachment(khaine_state, 1, "spirit-conclave"), "P1 Aeldari Spirit Conclave simultaneously active")
		check(Capabilities.enabled(khaine_state, "spirit-conclave"), "Spirit Conclave capability admitted")

	# 4. Direct multi-detachment rules checks: Necron Awakened + Canoptek Court preserves primary & activates CanoptekCourt,
	# and EffectDescriptorEngine builds attacker_detachment_ids with every active detachment.
	var necron_direct := {"units": {101: {"owner": 1, "squad": 1, "alive": true, "position": Vector2.ZERO, "keywords": ["NECRONS", "CRYPTEK"]}}, "squads": {1: {"owner": 1, "name": "Technomancer"}}, "detachments": {}}
	DetachmentState.register_owner_detachments(necron_direct, 1, ["awakened-dynasty", "canoptek-court"])
	NecronRules.enable(necron_direct, {1: "awakened-dynasty"})
	CanoptekCourt.enable(necron_direct, {1: "canoptek-court"})
	check(NecronRules.detachment_for(necron_direct, 1) == "awakened-dynasty", "Necron primary detachment remains awakened-dynasty")
	check(CanoptekCourt.is_canoptek_court(necron_direct, 1), "CanoptekCourt recognizes stacked canoptek-court detachment")
	check(str(necron_direct.get("detachments", {}).get(1, "")) == "awakened-dynasty", "CanoptekCourt does not overwrite primary state.detachments[1]")

	var p2_tyranid_squad := -1
	for sq_var: Variant in octarius_state.get("squads", {}):
		var sq_id := int(sq_var)
		if int(octarius_state.squads[sq_var].get("owner", -1)) == 2:
			p2_tyranid_squad = sq_id
			break
	check(p2_tyranid_squad >= 0, "Located P2 Tyranids squad in Octarius state")
	var ctx: Dictionary = EffectDescriptorEngine.build_context(octarius_state, p2_tyranid_squad, -1, -1, true)
	var ctx_dets: Array = ctx.get("attacker_detachment_ids", [])
	check("invasion-fleet" in ctx_dets and "talons-of-the-norn-queen" in ctx_dets, "EffectDescriptorEngine context includes all attacker detachment IDs (got %s)" % str(ctx_dets))

	# 5. Single-detachment pack_hash non-regression & manifest cleanliness.
	var arm_cfg: Dictionary = Classic.battle_launch_config("battle:classic-armageddon", false)
	var arm_state_a: Dictionary = Prepared.initial_state(arm_cfg.get("options", {}), arm_cfg.get("selections", {}))
	var arm_state_b: Dictionary = Prepared.initial_state(arm_cfg.get("options", {}), arm_cfg.get("selections", {}))
	check(not arm_state_a.has("error"), "Single-detachment classic Armageddon builds cleanly")
	if not arm_state_a.has("error"):
		var man_a: Dictionary = arm_state_a.get("match_manifest", {})
		check(not man_a.has("detachments_all"), "Single-detachment manifest omits detachments_all for pack_hash parity")
		check(str(arm_state_a.get("pack_hash", "")) == str(arm_state_b.get("pack_hash", "")) and not str(arm_state_a.get("pack_hash", "")).is_empty(), "Single-detachment pack_hash deterministic")

	if failures == 0:
		print("MULTI DETACHMENT RUNTIME: PASS")
	else:
		print("MULTI DETACHMENT RUNTIME: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
