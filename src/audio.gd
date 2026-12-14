extends Node
## One-shot foley and short signals. Synthesize once, then play cached PCM.
const RATE := 18000
const COOLDOWN_MS := {
	"flare": 195, "winch": 195, "repeater": 85, "arc": 145, "mortar": 185,
	"kill": 125, "leak": 260, "salvage": 105, "select": 60, "error": 160,
	"theft": 270, "strip": 125,
}
const COMBAT := ["repeater", "arc", "mortar", "flare", "winch", "kill"]

var _clips: Dictionary[String, AudioStreamWAV] = {}
var _players: Array[AudioStreamPlayer] = []
var _next: Dictionary[String, int] = {}
var _muted := false
var _rng := RandomNumberGenerator.new()
var _mix := PackedFloat32Array()


func _ready() -> void:
	_rng.seed = 583
	for i in 12:
		var player := AudioStreamPlayer.new()
		player.volume_db = -9.0
		add_child(player)
		_players.append(player)

	_controls()
	_road()
	_signals()


func mute(muted: bool) -> void:
	_muted = muted
	if muted:
		for player in _players:
			player.stop()


func play(cue: String) -> void:
	var now := Time.get_ticks_msec()
	if _muted or not _clips.has(cue) or now < _next.get(cue, 0):
		return
	# Leave four voices free for feedback even at double speed.
	var battle := cue in COMBAT
	for i in (8 if battle else _players.size()):
		var player := _players[i]
		if not player.playing:
			_next[cue] = now + COOLDOWN_MS.get(cue, 50)
			player.stream = _clips[cue]
			player.pitch_scale = _rng.randf_range(0.92, 1.07) if battle else 1.0
			player.play()
			return


func _controls() -> void:
	# Selector detent, then the softer return of the spring.
	_tick(0, 1030, .29)
	_tick(.032, 555, .17)
	_finish("select")

	_plate(0, 138, .15, .26)
	_plate(.09, 109, .13, .24)
	_finish("error")

	# Air brake, heavy landing, then the latch.
	_air(0, 3300, .23, .24)
	_tone(.06, 190, 53, .39, .42)
	_plate(.064, 286, .31, .23)
	_tick(.201, 700, .27)
	_tick(.238, 1100, .2)
	_finish("build")

	# Three steps of the hoist, with a long bright final lock.
	_tick(0, 420, .29)
	_plate(.067, 338, .19, .22)
	_tick(.138, 680, .25)
	_plate(.18, 489, .19, .24)
	_tone(.21, 192, 491, .26, .13)
	_plate(.279, 729, .59, .24)
	_tone(.281, 147, 124, .34, .23)
	_finish("upgrade")

	_air(0, 1600, .27, .26)
	_tone(0, 380, 74, .31, .17)
	_plate(.116, 212, .21, .26)
	_tick(.196, 1170, .29)
	_plate(.242, 933, .22, .15)
	_finish("sell")

	# Loose coins hitting a tray in an uneven handful.
	_plate(0, 879, .19, .16)
	_plate(.061, 1031, .25, .15)
	_plate(.096, 879, .16, .12)
	_plate(.181, 1311, .31, .16)
	_tick(.226, 1014, .12)
	_finish("salvage")

	_tick(0, 706, .24)
	_tick(.046, 620, .14)
	_tick(.074, 547, .11)
	_finish("strip")

	# Ratchet accelerates into a broad, rising flywheel.
	for i in 6:
		_tick(i * (.061 - .005 * i), 510 + i * 71, .23)
	_air(.15, 1950, .47, .28)
	_horn(.145, 101, 206, .55, .17)
	_plate(.233, 407, .42, .19)
	_finish("boost")


func _road() -> void:
	_air(0, 2530, .071, .26)
	_tone(0, 231, 68, .116, .17)
	_tick(.036, 650, .103)
	_finish("repeater")

	_air(0, 3900, .067, .17)
	_tone(0, 1250, 103, .151, .104)
	_tone(.023, 928, 131, .192, .076)
	_air(.063, 2670, .081, .118)
	_finish("arc")

	_air(0, 1340, .31, .39)
	_tone(0, 125, 40, .44, .38)
	_plate(.04, 171, .23, .11)
	_tone(.151, 91, 43, .28, .095)
	_finish("mortar")

	_tone(0, 393, 114, .21, .12)
	for i in 4:
		_tick(.032 * i, 830 - 77 * i, .18 - .022 * i)
	_plate(.127, 183, .18, .099)
	_finish("winch")

	_air(0, 3900, .084, .21)
	_air(.026, 1030, .29, .28)
	_tone(.013, 288, 643, .239, .084)
	_finish("flare")

	# Rupture, loose glass and the last two pieces bouncing out of sight.
	_air(0, 3100, .19, .36)
	_tone(0, 128, 48, .4, .28)
	_air(.056, 580, .41, .26)
	_plate(.073, 406, .21, .095)
	_tick(.123, 1947, .119)
	_tick(.162, 1303, .107)
	_plate(.239, 873, .12, .068)
	_plate(.374, 346, .22, .046)
	_finish("kill")

	# Falling water pressure and a distant siren.
	_air(0, 1370, .52, .31)
	_horn(.021, 227, 127, .361, .205)
	_finish("leak")

	_tick(0, 474, .28)
	_tone(.034, 530, 197, .24, .16)
	_plate(.138, 140, .28, .21)
	_finish("theft")


func _signals() -> void:
	# A pair of freight horns, with the low rank coming in a fraction late.
	_air(0, 1240, .23, .29)
	_horn(.03, 148, 145, .29, .19)
	_horn(.064, 111, 109, .24, .16)
	_horn(.401, 147, 143, .59, .188)
	_horn(.44, 110, 107, .62, .175)
	_finish("start")

	_tick(0, 508, .28)
	_plate(.084, 293, .61, .21)
	_plate(.105, 442, .55, .165)
	_plate(.286, 883, .45, .092)
	_finish("clear")

	_tone(0, 139, 58, .44, .44)
	_plate(.03, 293, .73, .19)
	_horn(.078, 147, 149, .31, .17)
	_tone(.36, 142, 74, .61, .34)
	_horn(.394, 148, 147, .93, .19)
	_horn(.44, 219, 221, .83, .16)
	_plate(.587, 556, 1.06, .17)
	_finish("won")

	_plate(0, 163, .56, .21)
	_horn(.033, 111, 52, 1.14, .241)
	_horn(.116, 165, 83, .95, .156)
	_air(.65, 790, .93, .17)
	_tick(1.112, 410, .155)
	_finish("lost")

	# Title: a dragged chain, an offbeat double hit and a far-off answer.
	_air(0, 870, .58, .19)
	_plate(.042, 311, .38, .119)
	_tick(.146, 835, .17)
	_tick(.193, 638, .15)
	_tone(.301, 133, 51, .69, .39)
	_plate(.32, 147, .85, .17)
	_horn(.386, 75, 73, 1.16, .211)
	_horn(.5, 109, 111, .86, .105)
	_tick(.9, 804, .15)
	_tone(.979, 131, 60, .32, .209)
	_tone(1.106, 139, 47, .64, .36)
	_plate(1.127, 440, .915, .119)
	_horn(1.624, 149, 145, .618, .064)
	_plate(1.976, 220, .859, .064)
	_finish("menu")


func _tick(at: float, hz: float, gain: float) -> void:
	_air(at, 3400, .038, gain)
	_tone(at, hz, hz * .61, .061, gain * .7)


func _plate(at: float, hz: float, length: float, gain: float) -> void:
	# Inharmonic sheet metal modes. The high modes die first.
	_air(at, 2900, .052, gain * .94)
	_tone(at, hz, hz * .989, length, gain)
	_tone(at, hz * 1.58, hz * 1.58, length * .67, gain * .51)
	_tone(at, hz * 2.73, hz * 2.73, length * .38, gain * .34)


func _tone(at: float, hz: float, end: float, length: float, gain: float) -> void:
	var start := int(RATE * at)
	var count := int(RATE * length)
	_mix.resize(maxi(_mix.size(), start + count))
	var sweep := pow(end / hz, 1.0 / count)
	var decay := exp(-6.0 / count)
	var phase := 0.0
	for i in count:
		_mix[start + i] += sin(phase) * gain * minf(1.0, i / (RATE * .0015))
		phase += TAU * hz / RATE
		hz *= sweep
		gain *= decay


func _air(at: float, cutoff: float, length: float, gain: float) -> void:
	var start := int(RATE * at)
	var count := int(RATE * length)
	_mix.resize(maxi(_mix.size(), start + count))
	var decay := exp(-6.0 / count)
	var coefficient := 1.0 - exp(-TAU * cutoff / RATE)
	var sample := 0.0
	for i in count:
		sample = lerpf(sample, _rng.randf_range(-1.0, 1.0), coefficient)
		_mix[start + i] += sample * gain * minf(1.0, i / (RATE * .0009))
		gain *= decay


func _horn(at: float, hz: float, end: float, length: float, gain: float) -> void:
	var start := int(RATE * at)
	var count := int(RATE * length)
	_mix.resize(maxi(_mix.size(), start + count))
	var phase := 0.0
	for i in count:
		var t := float(i) / count
		var breath := minf(1.0, t * 6.0) * minf(1.0, (1.0 - t) * 1.6)
		var reed := sin(phase) + .42 * sin(phase * 2.0) + .28 * sin(phase * 3.0)
		_mix[start + i] += reed * gain * breath
		phase += TAU * lerpf(hz, end, t) * (.965 + .035 * breath) / RATE


func _finish(cue: String) -> void:
	var pcm := PackedByteArray()
	pcm.resize(_mix.size() * 2)
	for i in _mix.size():
		pcm.encode_s16(i * 2, int(clampf(_mix[i], -1.0, 1.0) * 32767))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = pcm
	_clips[cue] = clip
	_mix.clear()
