extends Node
## Short, synthesized mono effects. No external sound files or audio server setup.

const RATE := 22050
const COOLDOWN_MS := {
	"flare": 180, "winch": 160, "repeater": 75, "arc": 130, "mortar": 160, "kill": 100,
	"leak": 220, "salvage": 90, "select": 60, "error": 150,
}

var _clips: Dictionary[String, AudioStreamWAV] = {}
var _players: Array[AudioStreamPlayer] = []
var _next: Dictionary[String, int] = {}
var _muted := false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 583
	for i in 12:
		var player := AudioStreamPlayer.new()
		player.volume_db = -9.0
		add_child(player)
		_players.append(player)

	# Each voice specifies waveform, start Hz, end Hz, seconds and gain.
	_notes("switch",[260,520,390],.05,.21)
	_notes("theft",[320,160,80],.08,.25)
	_clip("winch",[["noise",2100,340,.13,.15],["sine",490,220,.14,.1]])
	_clip("flare",[["triangle",370,790,.16,.08]])
	_clip("select", [["sine", 810, 510, 0.08, 0.18]])
	_clip("build", [
		["noise", 3500, 260, 0.19, 0.47],
		["triangle", 240, 70, 0.24, 0.35],
		["sine", 587, 587, 0.2, 0.2],
		["sine", 880, 880, 0.2, 0.2, 0.08],
	])
	_clip("boost", [
		["noise", 350, 5500, 0.55, 0.33],
		["triangle", 145, 1160, 0.67, 0.37],
		["sine", 290, 1740, 0.51, 0.21, 0.08],
	])
	_clip("repeater", [
		["noise", 3000, 390, 0.105, 0.3],
		["triangle", 250, 65, 0.12, 0.19],
	])
	_clip("arc", [
		["triangle", 970, 90, 0.19, 0.14],
		["sine", 1650, 170, 0.14, 0.095],
	])
	_clip("mortar", [
		["sine", 155, 40, 0.48, 0.48],
		["noise", 1200, 140, 0.35, 0.52],
	])
	_clip("kill", [
		["noise", 3300, 170, 0.48, 0.39],
		["triangle", 128, 45, 0.33, 0.28],
	])
	_clip("error", [["triangle", 155, 84, 0.22, 0.3]])
	_notes("start", [147, 220, 294], 0.11, 0.55)
	_notes("leak", [220, 147], 0.14, 0.37)
	_notes("salvage", [880, 1175], 0.067, 0.21)
	_notes("clear", [440, 587, 740], 0.095, 0.39)
	_notes("won", [294, 370, 440, 587, 740, 880], 0.14, 0.86)
	_notes("lost", [294, 220, 175, 147, 73], 0.23, 1.2)


func mute(muted: bool) -> void:
	_muted = muted
	if muted:
		for player in _players:
			player.stop()


func play(cue: String) -> void:
	var now := Time.get_ticks_msec()
	if _muted or not _clips.has(cue) or now < _next.get(cue, 0):
		return
	for player in _players:
		if not player.playing:
			_next[cue] = now + COOLDOWN_MS.get(cue, 50)
			player.stream = _clips[cue]
			player.pitch_scale = _rng.randf_range(0.93, 1.07) if cue == "repeater" else 1.0
			player.play()
			return


func _notes(cue: String, pitches: Array, spacing: float, duration: float) -> void:
	var voices := []
	for i in pitches.size():
		voices.append(["triangle", pitches[i], pitches[i], duration, 0.27, spacing * i])
	_clip(cue, voices)


func _clip(cue: String, voices: Array) -> void:
	var mix := PackedFloat32Array()
	for voice in voices:
		var wave: String = voice[0]
		var hz: float = voice[1]
		var count := int(RATE * voice[3])
		var delay := int(RATE * voice[5]) if voice.size() > 5 else 0
		var gain: float = voice[4]
		mix.resize(maxi(mix.size(), count + delay))
		var sweep := pow(voice[2] / hz, 1.0 / count)
		var decay := exp(-6.0 / count)
		var phase := 0.0
		var sample := 0.0
		for i in count:
			phase += hz / RATE
			match wave:
				"noise":
					# Low-pass filtered grit for impacts, with a moving cutoff.
					var cutoff := 1.0 - exp(-TAU * hz / RATE)
					sample = lerpf(sample, _rng.randf_range(-1.0, 1.0), cutoff)
				"triangle":
					sample = 4.0 * absf(phase - floorf(phase + 0.5)) - 1.0
				"sine":
					sample = sin(TAU * phase)
			mix[delay + i] += sample * gain * minf(1.0, i / (0.004 * RATE))
			hz *= sweep
			gain *= decay
	var pcm := PackedByteArray()
	pcm.resize(mix.size() * 2)
	for i in mix.size():
		pcm.encode_s16(i * 2, int(clampf(mix[i], -1.0, 1.0) * 32767))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = pcm
	_clips[cue] = clip
