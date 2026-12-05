extends SceneTree

const AudioManager = preload("res://scripts/audio/audio_manager.gd")
const TabletopAids = preload("res://scripts/ui/tabletop_aids.gd")
const CombatVfx = preload("res://scripts/ui/combat_vfx.gd")
const AttackFeedback = preload("res://scripts/ui/attack_feedback.gd")
const TableCameraMotion = preload("res://scripts/ui/table_camera_motion.gd")
const SettingsController = preload("res://scripts/ui/settings_controller.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. M10-A AudioManager: buses, dB conversion, mutes, procedural WAV cues, settings roundtrip
	var audio := AudioManager.new()
	root.add_child(audio)
	for bus_name: String in ["Master", "SFX", "UI", "Ambience"]:
		check(AudioServer.get_bus_index(bus_name) >= 0, "AudioServer bus exists: %s" % bus_name)
	check(absf(AudioManager.linear_to_bus_db(0.0) - (-80.0)) < 0.01, "0.0 linear clamps cleanly to -80 dB")
	audio.set_bus_volume("SFX", 0.5)
	check(absf(audio.get_bus_volume("SFX") - 0.5) < 0.01, "SFX bus linear volume updates accurately")
	audio.set_bus_muted("Ambience", true)
	check(audio.is_bus_muted("Ambience") and AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambience")), "Ambience mute updates AudioServer bus")
	check(not audio.play_cue("ambience_hum"), "Muted bus blocks play_cue")
	audio.set_bus_muted("Ambience", false)
	for cue_id: String in ["dice_roll", "ranged_fire", "melee_clash", "impact_hit", "casualty", "deadly_demise", "phase_advance", "stratagem_alert", "ui_click", "ui_confirm", "ambience_hum"]:
		var wav := audio.stream_for_cue(cue_id)
		check(wav != null and wav.format == AudioStreamWAV.FORMAT_16_BITS and not wav.data.is_empty(), "Procedural WAV cue non-empty: %s" % cue_id)
		check(audio.play_cue(cue_id, false), "Cue plays when unmuted: %s" % cue_id)
	check(not audio.play_cue("ranged_fire", true), "Reduced motion suppresses high-intensity combat cue")
	var exported: Dictionary = audio.export_settings()
	audio.set_bus_volume("UI", 0.25)
	audio.set_bus_muted("UI", true)
	audio.apply_settings(exported)
	check(absf(audio.get_bus_volume("UI") - 0.75) < 0.01 and not audio.is_bus_muted("UI"), "export_settings/apply_settings restores volumes and mutes")

	# Audio + reduced_motion ConfigFile round-trip persistence check
	var cfg_path := "user://test_m10_ui_settings.cfg"
	var cfg_save := ConfigFile.new()
	audio.set_bus_volume("SFX", 0.45)
	audio.set_bus_muted("Ambience", true)
	cfg_save.set_value("presentation", "reduced_motion", true)
	cfg_save.set_value("audio", "volumes", audio.export_settings().get("volumes", {}))
	cfg_save.set_value("audio", "mutes", audio.export_settings().get("mutes", {}))
	check(cfg_save.save(cfg_path) == OK, "ConfigFile saves [audio] and reduced_motion")
	var cfg_load := ConfigFile.new()
	check(cfg_load.load(cfg_path) == OK, "ConfigFile reloads saved audio/motion preferences")
	var audio_reloaded := AudioManager.new()
	root.add_child(audio_reloaded)
	audio_reloaded.apply_settings({
		"volumes": cfg_load.get_value("audio", "volumes", {}),
		"mutes": cfg_load.get_value("audio", "mutes", {}),
	})
	check(absf(audio_reloaded.get_bus_volume("SFX") - 0.45) < 0.01 and audio_reloaded.is_bus_muted("Ambience") and bool(cfg_load.get_value("presentation", "reduced_motion", false)), "ConfigFile roundtrip preserves [audio] volumes/mutes and reduced_motion")
	if FileAccess.file_exists(cfg_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))
	audio_reloaded.queue_free()

	# 2. M10-B TabletopAids: measuring tape, rings, and 1:1 Terrain.pair LOS parity
	var pt := TabletopAids.measure_points(Vector2(0, 0), Vector2(3, 4), 0.0, 0.0)
	check(absf(float(pt.total) - 5.0) < 0.001, "measure_points 3-4-5 triangle exact")

	var terrain_state := {
		"terrain": {
			"areas": [
				{"name": "Dense Ruin", "category": "dense", "bounds": Rect2(4, -3, 4, 6), "features": []},
				{"name": "Barricade", "category": "light", "bounds": Rect2(14, -3, 2, 6), "features": [{"bounds": Rect2(14.5, -2.5, 1.0, 5.0), "height": 1.0}]},
			],
		},
		"squads": {1: {"owner": 1}, 2: {"owner": 2}},
		"units": {
			10: {"owner": 1, "squad": 1, "wounds": 2, "on_battlefield": true, "position": Vector2(0, 0), "elevation": 0.0, "radius": 0.5, "sight_height": 1.3, "stats": {"move": 6}},
			20: {"owner": 2, "squad": 2, "wounds": 2, "on_battlefield": true, "position": Vector2(12, 0), "elevation": 0.0, "radius": 0.5, "sight_height": 1.3},
			30: {"owner": 2, "squad": 2, "wounds": 2, "on_battlefield": true, "position": Vector2(20, 0), "elevation": 2.0, "radius": 0.5, "sight_height": 1.3},
			40: {"owner": 2, "squad": 2, "wounds": 2, "on_battlefield": true, "position": Vector2(0, -10), "elevation": 0.0, "radius": 0.5, "sight_height": 1.3},
		},
	}
	var edge_m := TabletopAids.measure_models(terrain_state, 10, 40)
	check(absf(float(edge_m.edge) - BaseGeometry.edge_distance(terrain_state.units[10], terrain_state.units[40])) < 0.0001, "measure_models matches BaseGeometry.edge_distance 1:1")
	var pt_m := TabletopAids.measure_model_to_point(terrain_state, 10, Vector2(0, 5))
	check(absf(float(pt_m.edge) - BaseGeometry.distance_to_point(terrain_state.units[10], Vector2(0, 5))) < 0.0001, "measure_model_to_point matches BaseGeometry.distance_to_point 1:1")

	var screen_spec := TabletopAids.screening_ring_spec(terrain_state.units[10], 9.0)
	check(absf(float(screen_spec.radius) - (0.5 + 9.0)) < 0.0001, "screening_ring_spec adds 9.0\" to bounding radius")
	var threat_specs := TabletopAids.threat_ring_specs(terrain_state.units[10], "movement")
	check(threat_specs.size() == 3 and absf(float(threat_specs[0].radius) - 6.5) < 0.001, "threat_ring_specs returns move/advance/charge rings")

	var clear_los := TabletopAids.check_true_los(terrain_state, 10, 40)
	var clear_ref := Terrain.pair(terrain_state, 10, 40)
	check(clear_los.status == "clear" and bool(clear_los.visible) == bool(clear_ref.visible), "Clear LOS matches Terrain.pair 1:1")

	var blocked_los := TabletopAids.check_true_los(terrain_state, 10, 20)
	var blocked_ref := Terrain.pair(terrain_state, 10, 20)
	check(blocked_los.status == "blocked" and bool(blocked_los.visible) == bool(blocked_ref.visible), "Dense-blocked LOS matches Terrain.pair 1:1")

	var aids := TabletopAids.new()
	root.add_child(aids)
	aids.set_tape_points(Vector3.ZERO, Vector3(10, 0, 0))
	aids.set_los_preview(terrain_state, 10, 40)
	aids.show_screening_rings = true
	aids.show_threat_rings = true
	aids.sync_rings(terrain_state, 10)
	check(aids.get_child_count() == 3, "TabletopAids renders tape, LOS, and tactical ring children")
	aids.clear_all()

	# 3. M10-C CombatVfx, AttackFeedback, Trauma Camera Shake & Reduced Motion
	check(TableCameraMotion.shake_offset(0.8, 0.25, Vector2(0.32, 0.22), false) != Vector3.ZERO, "Camera trauma produces non-zero shake offset normally")
	check(TableCameraMotion.shake_offset(0.8, 0.25, Vector2(0.32, 0.22), true) == Vector3.ZERO, "Reduced motion forces camera shake offset to Vector3.ZERO")
	check(TableCameraMotion.next_trauma(0.5, 0.1, 2.0) < 0.5 and TableCameraMotion.next_trauma(0.1, 1.0, 2.0) == 0.0, "Camera trauma decays smoothly to zero")

	var vfx := CombatVfx.new()
	root.add_child(vfx)
	vfx.spawn_ranged_tracer(Vector3.ZERO, Vector3(6, 0, 0), true)
	vfx.spawn_melee_clash(Vector3(3, 0, 0), true)
	vfx.spawn_deadly_demise(Vector3(3, 0, 0), 2)
	check(vfx.tracers_spawned == 1 and vfx.clashes_spawned == 1 and vfx.demises_spawned == 1 and vfx.callouts_spawned >= 1, "CombatVfx spawns tracer, clash, demise, and callouts when motion allowed")

	vfx.reduced_motion = true
	var prev_tracers := vfx.tracers_spawned
	var prev_clashes := vfx.clashes_spawned
	var prev_demises := vfx.demises_spawned
	vfx.spawn_ranged_tracer(Vector3.ZERO, Vector3(6, 0, 0), true)
	vfx.spawn_melee_clash(Vector3(3, 0, 0), true)
	vfx.spawn_deadly_demise(Vector3(3, 0, 0), 3)
	check(vfx.tracers_spawned == prev_tracers and vfx.clashes_spawned == prev_clashes and vfx.demises_spawned == prev_demises, "Reduced motion skips tracers, clash bursts, and shockwave rings")

	var badge_state := {"squads": {1: {"battle_shocked": true, "charged": true}}, "units": {1: {"squad": 1, "wounds": 2, "on_battlefield": true, "position": Vector2(2, 2)}}}
	vfx.sync_status_badges(badge_state, true)
	check(vfx.status_badges_count == 1, "3D status badge created for Shocked/Charged squad")

	var trauma_hits := []
	var fx := AttackFeedback.new()
	fx.combat_vfx = vfx
	fx.audio_manager = audio
	fx.trauma_callback = func(amt: float): trauma_hits.append(amt)
	root.add_child(fx)
	var atk_state := {"units": {100: {"squad": 1, "position": Vector2.ZERO, "wounds": 2}, 200: {"squad": 2, "position": Vector2(5, 0), "wounds": 1}}, "squads": {1: {"name": "Attackers"}, 2: {"name": "Targets"}}}
	fx.sync(atk_state, true, true)
	atk_state.last_attack = {"completion_revision": 1, "melee": false, "assignments": [{"model": 100, "target": 2}], "pools": [{"target_squad": 2, "damage_applied": 2}]}
	fx.sync(atk_state, true, true)
	check(fx.bursts == 1 and trauma_hits.size() == 1, "AttackFeedback triggers trauma and keeps single burst child")

	audio.queue_free()
	aids.queue_free()
	vfx.queue_free()
	fx.queue_free()
	await process_frame
	print("M10 tabletop aids, audio & game feel checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
