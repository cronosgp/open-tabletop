extends Node
## Centralized Godot 4.7 audio bus manager & procedural 16-bit PCM SFX pack.
## Guarantees Master/SFX/UI/Ambience bus routing, dB/linear slider mapping,
## mute toggles, and zero external binary audio dependencies.

const BUS_NAMES: Array[String] = ["Master", "SFX", "UI", "Ambience"]
const DEFAULT_VOLUMES := {
	"Master": 0.85,
	"SFX": 0.80,
	"UI": 0.75,
	"Ambience": 0.35,
}
const DEFAULT_MUTES := {
	"Master": false,
	"SFX": false,
	"UI": false,
	"Ambience": false,
}

const CUE_BUS := {
	"dice_roll": "SFX",
	"ranged_fire": "SFX",
	"melee_clash": "SFX",
	"impact_hit": "SFX",
	"casualty": "SFX",
	"deadly_demise": "SFX",
	"phase_advance": "UI",
	"stratagem_alert": "UI",
	"ui_click": "UI",
	"ui_confirm": "UI",
	"ambience_hum": "Ambience",
}

const OPTIONAL_COMBAT_CUES := ["dice_roll", "ranged_fire", "melee_clash", "impact_hit", "casualty", "deadly_demise", "ui_confirm"]

var _volumes: Dictionary = DEFAULT_VOLUMES.duplicate()
var _mutes: Dictionary = DEFAULT_MUTES.duplicate()
var _streams: Dictionary = {}
var _players: Dictionary = {}
var _ambience_player: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()
var combat_cues_enabled := true
var played_cues: Array[String] = []

func _ready() -> void:
	_rng.randomize()
	ensure_buses()
	_sync_all_buses()

static func ensure_buses() -> void:
	for bus_name: String in ["SFX", "UI", "Ambience"]:
		var idx := AudioServer.get_bus_index(bus_name)
		if idx < 0:
			idx = AudioServer.bus_count
			AudioServer.add_bus()
			AudioServer.set_bus_name(idx, bus_name)
		if idx > 0:
			AudioServer.set_bus_send(idx, "Master")

static func linear_to_bus_db(linear: float) -> float:
	var clamped := clampf(linear, 0.0, 1.0)
	if clamped <= 0.0001:
		return -80.0
	return linear_to_db(clamped)

func set_bus_volume(bus_name: String, linear: float) -> void:
	if bus_name not in BUS_NAMES:
		return
	ensure_buses()
	var clamped := clampf(linear, 0.0, 1.0)
	_volumes[bus_name] = clamped
	_apply_bus_state(bus_name)

func get_bus_volume(bus_name: String) -> float:
	return float(_volumes.get(bus_name, DEFAULT_VOLUMES.get(bus_name, 0.8)))

func set_bus_muted(bus_name: String, muted: bool) -> void:
	if bus_name not in BUS_NAMES:
		return
	ensure_buses()
	_mutes[bus_name] = muted
	_apply_bus_state(bus_name)
	if bus_name in ["Master", "Ambience"] and _ambience_player != null and is_bus_muted(bus_name):
		_ambience_player.stop()

func is_bus_muted(bus_name: String) -> bool:
	return bool(_mutes.get(bus_name, false))

func export_settings() -> Dictionary:
	return {
		"volumes": _volumes.duplicate(),
		"mutes": _mutes.duplicate(),
	}

func apply_settings(cfg: Dictionary) -> void:
	ensure_buses()
	var vols: Variant = cfg.get("volumes", {})
	var mutes: Variant = cfg.get("mutes", {})
	for bus_name: String in BUS_NAMES:
		var v := float(vols.get(bus_name, DEFAULT_VOLUMES[bus_name])) if vols is Dictionary else float(DEFAULT_VOLUMES[bus_name])
		var m := bool(mutes.get(bus_name, DEFAULT_MUTES[bus_name])) if mutes is Dictionary else bool(DEFAULT_MUTES[bus_name])
		_volumes[bus_name] = clampf(v, 0.0, 1.0)
		_mutes[bus_name] = m
		_apply_bus_state(bus_name)

func stream_for_cue(cue_id: String) -> AudioStreamWAV:
	if not CUE_BUS.has(cue_id):
		return null
	if not _streams.has(cue_id):
		_streams[cue_id] = _synth_cue(cue_id)
	return _streams[cue_id] as AudioStreamWAV

func play_cue(cue_id: String, reduced_motion: bool = false) -> bool:
	if not CUE_BUS.has(cue_id):
		return false
	ensure_buses()
	if not combat_cues_enabled and cue_id in OPTIONAL_COMBAT_CUES:
		return false
	if reduced_motion and cue_id in ["ranged_fire", "melee_clash", "deadly_demise"]:
		return false
	var bus_name := str(CUE_BUS[cue_id])
	if is_bus_muted("Master") or is_bus_muted(bus_name):
		return false
	if get_bus_volume("Master") <= 0.0001 or get_bus_volume(bus_name) <= 0.0001:
		return false
	var wav := stream_for_cue(cue_id)
	if wav == null:
		return false
	if is_inside_tree():
		var player := _player_for_bus(bus_name)
		player.stream = wav
		player.pitch_scale = 1.0 if cue_id in ["phase_advance", "ambience_hum", "ui_confirm"] else _rng.randf_range(0.96, 1.04)
		player.play()
	played_cues.append(cue_id)
	if played_cues.size() > 32:
		played_cues.pop_front()
	return true

func set_ambience_active(active: bool) -> void:
	ensure_buses()
	if not active or is_bus_muted("Master") or is_bus_muted("Ambience") or get_bus_volume("Ambience") <= 0.0001:
		if _ambience_player != null:
			_ambience_player.stop()
		return
	if not is_inside_tree():
		return
	if _ambience_player == null:
		_ambience_player = AudioStreamPlayer.new()
		_ambience_player.bus = "Ambience"
		_ambience_player.volume_db = -14.0
		add_child(_ambience_player)
	if _ambience_player.stream == null:
		_ambience_player.stream = stream_for_cue("ambience_hum")
	if not _ambience_player.playing:
		_ambience_player.play()

func _sync_all_buses() -> void:
	for bus_name: String in BUS_NAMES:
		_apply_bus_state(bus_name)

func _apply_bus_state(bus_name: String) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var linear := get_bus_volume(bus_name)
	AudioServer.set_bus_volume_db(idx, linear_to_bus_db(linear))
	AudioServer.set_bus_mute(idx, is_bus_muted(bus_name) or linear <= 0.0001)

func _player_for_bus(bus_name: String) -> AudioStreamPlayer:
	if not _players.has(bus_name):
		var player := AudioStreamPlayer.new()
		player.bus = bus_name
		add_child(player)
		_players[bus_name] = player
	return _players[bus_name] as AudioStreamPlayer

func _synth_cue(cue_id: String) -> AudioStreamWAV:
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var seconds := 0.12
	var loop := false
	match cue_id:
		"dice_roll": seconds = 0.22
		"ranged_fire": seconds = 0.11
		"melee_clash": seconds = 0.16
		"impact_hit": seconds = 0.14
		"casualty": seconds = 0.19
		"deadly_demise": seconds = 0.36
		"phase_advance": seconds = 0.22
		"stratagem_alert": seconds = 0.24
		"ui_click": seconds = 0.04
		"ui_confirm": seconds = 0.06
		"ambience_hum":
			seconds = 1.0
			loop = true
	var count := maxi(1, int(float(wave.mix_rate) * seconds))
	var samples := PackedByteArray()
	samples.resize(count * 2)
	for i in count:
		var t := float(i) / float(wave.mix_rate)
		var sample := _sample_for(cue_id, t, seconds)
		samples.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 14000.0))
	wave.data = samples
	if loop:
		wave.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wave.loop_begin = 0
		wave.loop_end = count
	return wave

func _sample_for(cue_id: String, t: float, total: float) -> float:
	match cue_id:
		"dice_roll":
			var phase := fmod(t, 0.045)
			return sin(TAU * 420.0 * t + sin(TAU * 95.0 * t)) * exp(-phase * 55.0) * (1.0 - t / total)
		"ranged_fire":
			var sweep := lerpf(980.0, 220.0, t / total)
			return (sin(TAU * sweep * t) + 0.35 * sin(TAU * 1450.0 * t)) * exp(-t * 32.0)
		"melee_clash":
			return (0.65 * sin(TAU * 920.0 * t) + 0.35 * sin(TAU * 1380.0 * t)) * exp(-t * 22.0)
		"impact_hit":
			return sin(TAU * 145.0 * t) * exp(-t * 26.0)
		"casualty":
			var drop := lerpf(190.0, 75.0, t / total)
			return sin(TAU * drop * t) * exp(-t * 16.0)
		"deadly_demise":
			var rumble := sin(TAU * lerpf(110.0, 42.0, t / total) * t)
			var crunch := 0.25 * sin(TAU * 290.0 * t) * exp(-t * 18.0)
			return (0.85 * rumble * exp(-t * 7.5)) + crunch
		"phase_advance":
			var freq := 523.25 if t < 0.10 else 659.25
			return sin(TAU * freq * t) * exp(-fmod(t, 0.10) * 18.0) * 0.65
		"stratagem_alert":
			var alt := 740.0 if fmod(t, 0.12) < 0.06 else 880.0
			return sin(TAU * alt * t) * exp(-t * 9.0) * 0.70
		"ui_click":
			return sin(TAU * 1120.0 * t) * exp(-t * 85.0) * 0.50
		"ui_confirm":
			return sin(TAU * 880.0 * t) * exp(-t * 48.0) * 0.55
		"ambience_hum":
			return (0.65 * sin(TAU * 60.0 * t) + 0.35 * sin(TAU * 120.0 * t)) * 0.18
	return 0.0
