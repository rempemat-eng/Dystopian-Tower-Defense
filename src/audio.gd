extends Node
## One-shot foley, traffic alerts and a synchronized pair of arrangements per stop.
const THEMES := [
	preload("res://art/music/windlass.ogg"),
	preload("res://art/music/cut_loose.ogg"),
]
const QUARRY := [
	preload("res://art/music/first_draw.ogg"),
	preload("res://art/music/wheel_slip.ogg"),
]
const EXCHANGE := [
	preload("res://art/music/glass_float.ogg"),
	preload("res://art/music/points_locked.ogg"),
]
const COAST := [
	preload("res://art/music/slack_water.ogg"),
	preload("res://art/music/breakers.ogg"),
]
const OUTFALL := preload("res://art/music/outfall.ogg")
const SCORES := {"deadwater": THEMES, "limekiln": QUARRY, "salt": EXCHANGE, "coast": COAST}
const RATE := 18000
const COOLDOWN_MS := {
	"watch": 270, "winch": 195, "repeater": 85, "mortar": 185, "impact": 185,
	"pitch": 240, "standpipe": 220, "flak": 155, "sight": 148, "rack": 149,
	"kill": 125, "leak": 260, "salvage": 105, "select": 60, "error": 160,
	"theft": 270, "strip": 125,
	"jam": 2850, "shunt": 810, "plate": 145, "crush": 215,
	"tow": 140, "drop": 115, "rush": 740, "aim_fan": 80, "scour": 1150,
	"comb": 148, "returned": 320, "crane": 880, "repair": 630, "pump": 1130, "tide": 1600,
}
const COMBAT := ["repeater", "mortar", "watch", "winch", "kill", "comb",
	"pitch", "standpipe", "flak", "sight", "rack", "impact"]
const ROAD := ["jam", "shunt", "plate", "crush", "strip", "tow", "drop", "rush", "scour", "returned"]

var _clips: Dictionary[String, AudioStreamWAV] = {}
# A second take on the same cue keeps the rotary train on Ratchet's cooldown.
var _rotary: AudioStreamWAV
var _players: Array[AudioStreamPlayer] = []
var _alerts: Dictionary[String, AudioStreamPlayer] = {}
# Only one warning can occupy the listener's foreground. The gap is
# measured in real seconds, including when the convoy runs at 2x.
const ALERT_GAP := .12
const HORNS := ["jam", "rush", "leak", "tide"]
var _active := ""
var _owner := -1
var _rest := 0.0
var _horn_wait := 0.0
var _next: Dictionary[String, int] = {}
var _muted := false
var _rng := RandomNumberGenerator.new()
var _mix := PackedFloat32Array()

var _score: AudioStreamSynchronized
var _site := "deadwater"
var _next_site := "deadwater"
var _fade_seconds := 1.25
var _music := AudioStreamPlayer.new()
var _music_level := 65
var _effects_level := 85
var _phase := ""
var _paused := false
var _blend := 0.0
var _gain := 0.0


func _ready() -> void:
	_rng.seed = 583
	for i in 12:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	# Reserve a voice for each telegraph even in a dense blast sequence.
	for cue in ["warning", "hook", "rebuild"]:
		var alert := AudioStreamPlayer.new()
		add_child(alert)
		_alerts[cue] = alert

	# A single playback clock keeps both arrangements in the same bar
	# through quick restarts, speed changes, long builds and trips to settings.
	add_child(_music)
	_load_score()
	set_levels(_music_level, _effects_level)

	_controls()
	_road()
	_traffic()
	_signals()
	_quarry_cues()
	# Preserve impact pitch variation on the first two stops.
	var pitch_state := _rng.state
	_exchange_cues()
	# A seated coupler, then water rising in a short section of pipe.
	_tick(0, 260, .31)
	_air(.045, 812, .346, .31)
	for i in 4:
		_tone(.076 + .084 * i, 216 + 71 * i, 334 + 96 * i, .159, .136)
	_plate(.363, 582, .25, .117)
	_finish("repair")
	_coast_cues()
	_crew_cues()
	_rng.state = pitch_state


func set_levels(music: int, effects: int) -> void:
	_music_level = clampi(music, 0, 100)
	_effects_level = clampi(effects, 0, 100)
	var db := -9.0 + linear_to_db(maxf(0.00001, _effects_level / 100.0))
	for player in _players:
		player.volume_db = db
	for alert in _alerts.values():
		alert.volume_db = db
	_apply_levels()


func mute(muted: bool) -> void:
	_muted = muted
	_apply_levels()


func _apply_levels() -> void:
	if _muted or _effects_level == 0:
		reset_traffic()
		for player in _players:
			player.stop()
	_music.stream_paused = _muted or _music_level == 0
	_music.volume_db = _music_db()


func _music_db() -> float:
	return -6.0 + linear_to_db(maxf(.00001, _gain * _music_level / 100.0))


func _load_score() -> void:
	_music.stop()
	_site = _next_site
	var pair: Array = [OUTFALL] if _site == "outfall" else SCORES[_site]
	_score = AudioStreamSynchronized.new()
	_score.stream_count = pair.size()
	for i in pair.size():
		_score.set_sync_stream(i, pair[i])
	_fade_seconds = 120.0 / pair[0].bpm
	_blend = 1.0 if _phase == "wave" else 0.0
	if pair.size() == 2:
		_score.set_sync_stream_volume(0 if _phase == "wave" else 1, -100)
	_gain = 0.0
	_music.stream = _score
	_music.volume_db = _music_db()


func sync_music(phase: String, paused: bool, map_id: String = "") -> void:
	_phase = phase
	if phase in ["ending", "credits"]:
		_paused = false
		_next_site = "outfall"
	else:
		_paused = paused
		_next_site = map_id if phase != "menu" and map_id in SCORES else "deadwater"
	if _site != _next_site and (_muted or not _music.playing or _music_level == 0):
		_load_score()
	if not _muted and _music_level > 0 and not _music.playing:
		_music.play()


func _process(delta: float) -> void:
	_rest = maxf(0., _rest - delta)
	_horn_wait = maxf(0., _horn_wait - delta)
	if _muted or _music_level == 0 or _phase.is_empty():
		return
	# The stops have different meters. Fade out before changing downbeats
	# and decode only the two arrangements for the current stop.
	if _site != _next_site:
		_gain = move_toward(_gain, 0.0, delta * 5.0)
		_music.volume_db = _music_db()
		if _gain == 0.0:
			_load_score()
			_music.play()
		return
	# Fade between arrangements over two beats. Never pitch-shift the
	# music when doubling speed. Only telegraphs follow the convoy clock.
	var blend := move_toward(_blend, 1.0 if _phase == "wave" else 0.0, delta / _fade_seconds)
	if blend != _blend:
		_blend = blend
		var angle := _blend * PI * .5
		_score.set_sync_stream_volume(0, linear_to_db(maxf(.00001, cos(angle))))
		_score.set_sync_stream_volume(1, linear_to_db(maxf(.00001, sin(angle))))
	# Keep the winch, ram and rebuild signals in front of the band.
	var target := 1.0
	if _phase in ["lost", "won"]:
		target = .35
	elif _paused and _phase != "menu":
		target = .52
	elif _active != "":
		target = .6
	if _gain != target:
		_gain = move_toward(_gain, target, delta * (5.0 if target < _gain else 1.35))
		_music.volume_db = _music_db()


func _quiet_horns() -> void:
	if _horn_wait <= 0.:
		return
	for player in _players:
		if not player.playing:
			continue
		for cue in HORNS:
			if player.stream == _clips[cue]:
				player.stop()
				break
	_horn_wait = 0.


func reset_traffic() -> void:
	_quiet_horns()
	if _active != "":
		_alerts[_active].stop()
	_active = ""
	_owner = -1
	_rest = 0.


func sync_traffic(enemies: Array, speed: int, paused: bool) -> void:
	# Resolve once after movement. A hook that was interrupted in the
	# same frame never reaches the mixer, even with multiple 2x ticks.
	if paused or _muted or _effects_level == 0:
		reset_traffic()
		return
	var boss := {}
	var picker := {}
	var flatbed := {}
	var soonest := INF
	for e in enemies:
		if e.warning > 0 and (not boss or e.warning < boss.warning):
			boss = e
		if e.hook >= 0:
			# Safety cable and Relief can change hook length independently.
			var left: float = e.get("hook_seconds", 2.) - e.hook_time
			if left < soonest:
				soonest = left
				picker = e
		if e.get("working", false) and (not flatbed or e.repair > flatbed.repair):
			flatbed = e
	if boss:
		# A local machine can give more notice than a Drought charge.
		var rate: float = 2. / boss.get("warning_seconds", 2.)
		_follow("warning", boss.id, 2. - boss.warning * rate, speed * rate)
	elif picker:
		var rate: float = 2. / picker.get("hook_seconds", 2.)
		_follow("hook", picker.id, picker.hook_time * rate, speed * rate)
	elif flatbed:
		_follow("rebuild", flatbed.id, flatbed.repair, speed)
	else:
		_follow("", -1, 0., 1.)


func _follow(cue: String, owner: int, elapsed: float, speed: float) -> void:
	if _active != "" and (_active != cue or _owner != owner):
		_alerts[_active].stop()
		_active = ""
		_owner = -1
		_rest = ALERT_GAP
	if cue == "":
		return
	_quiet_horns()
	# Cut directly to a boss warning. Otherwise leave a breath between
	# handoffs, then seek to live progress instead of replaying old cues.
	if _rest > 0. and cue != "warning":
		return
	var player := _alerts[cue]
	player.pitch_scale = speed
	if _active == "":
		player.stream = _clips[cue]
		player.play(maxf(elapsed, 0.))
		_active = cue
		_owner = owner


func play(cue: String, branch := -1) -> void:
	var now := Time.get_ticks_msec()
	if _muted or _effects_level == 0 or not _clips.has(cue) or now < _next.get(cue, 0):
		return
	if cue in _alerts:
		# sync_traffic chooses the highest-priority action after movement.
		return
	if cue in HORNS and (_active != "" or _rest > 0. or _horn_wait > 0.):
		return
	# Repeated impacts and road noise cannot take all the player feedback slots.
	var battle := cue in COMBAT
	var limit := 8 if battle else (10 if cue in ROAD else _players.size())
	for i in limit:
		var player := _players[i]
		if not player.playing:
			_next[cue] = now + COOLDOWN_MS.get(cue, 50)
			if cue in HORNS:
				_horn_wait = _clips[cue].get_length() + ALERT_GAP
			player.stream = _rotary if cue == "repeater" and branch == 0 else _clips[cue]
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
	_knock(.06, 96, .39, .235)
	_plate(.064, 286, .31, .204)
	_knock(.097, 148, .186, .135)
	_tick(.201, 700, .27)
	_tick(.238, 1100, .2)
	_finish("build")

	# The chain bites three teeth, then the carriage drops into its socket.
	_knock(0, 176, .21, .111)
	for at in [0., .092, .165]:
		_tick(at, 713, .185)
		_knock(at + .022, 369, .083, .097)
	_air(.181, 1130, .26, .17)
	_plate(.279, 729, .59, .209)
	_knock(.281, 111, .34, .236)
	_plate(.328, 314, .29, .108)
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

	# The sluice drops with a clunk. Water pounds the road, then spatters.
	_plate(0, 247, .23, .3)
	_tone(.025, 185, 59, .41, .31)
	_air(.048, 4600, .54, .29)
	_air(.13, 460, 1.21, .62)
	_air(.251, 1450, .96, .31)
	for i in 17:
		var at := .25 + i * .048 + _rng.randf_range(-.02, .02)
		var hz := _rng.randf_range(390, 1000)
		_tone(at, hz, hz * 2.6, .064, .086 - .0035 * i)
		_air(at, 3050, .11, .096)
	_finish("spill")


func _road() -> void:
	# Ratchet. The case skips off the base 104 ms after the flash.
	for rotary in [false, true]:
		_air(0, 4180, .036, .25)
		_knock(0, 139 if rotary else 174, .126, .193 if rotary else .126)
		_air(.012, 1160, .117, .208 if rotary else .162)
		if rotary:
			# A coarse clutch catches and spins down between bursts.
			for i in 4:
				_knock(.035 + .014 * i + .002 * i * i, 366, .042, .133 - .015 * i)
		else:
			_plate(.039, 517, .078, .084)
		_plate(.104, 1760, .067, .061)
		if rotary:
			_rotary = _record()
		else:
			_finish("repeater")

	# Lob and landing follow separate simulation events. Pausing the game
	# during the flight also postpones the second report.
	_air(0, 1620, .155, .218)
	_knock(0, 154, .202, .267)
	_tone(.007, 198, 222, .136, .076)
	_plate(.064, 314, .12, .108)
	_finish("mortar")

	_air(0, 3570, .127, .341)
	_knock(0, 91, .44, .254)
	_tone(.004, 88, 46, .384, .195)
	_plate(.044, 217, .194, .15)
	_air(.071, 845, .34, .251)
	_knock(.116, 174, .186, .094)
	for at in [.134, .173, .236, .259]:
		_air(at, 2310, .055, .083)
	_finish("impact")

	# Winch. Teeth accelerate, the line takes load and the brake catches.
	_knock(0, 168, .171, .131)
	for at in [.006, .052, .091, .126, .153]:
		_tick(at, 608, .133)
	_plate(.17, 315, .108, .199)
	_knock(.173, 156, .114, .119)
	_air(.181, 1280, .106, .123)
	_finish("winch")

	# A pair of opposed shutter blades bracket a brief hiss of hot dust.
	_tick(0, 1187, .147)
	_knock(.005, 438, .071, .074)
	_air(.016, 2700, .169, .194)
	_air(.051, 4730, .129, .113)
	_knock(.095, 723, .086, .061)
	_finish("watch")

	# Engine mounts tear. A door lands on its hinges, then glass scatters.
	_air(0, 3100, .148, .312)
	_knock(0, 115, .321, .199)
	_air(.039, 581, .298, .178)
	_plate(.074, 347, .21, .123)
	_knock(.081, 168, .213, .081)
	for at in [.123, .136, .178, .214, .289]:
		_tick(at, _rng.randf_range(1300, 2590), .155 - .38 * at)
	_finish("kill")

	# Falling water pressure and a distant siren.
	_air(0, 1370, .52, .31)
	_horn(.021, 227, 127, .361, .205)
	_finish("leak")

	_tick(0, 474, .28)
	_tone(.034, 530, 197, .24, .16)
	_plate(.138, 140, .28, .21)
	_finish("theft")


func _crew_cues() -> void:
	# Road comb. A tyre slaps the first two links and the tail rattles free.
	_knock(0, 136, .091, .231)
	_knock(.049, 116, .105, .191)
	for i in 5:
		_tick(.056 + .024*i, 920 - 53*i, .16 - .014*i)
	_plate(.119, 419, .114, .123)
	_finish("comb")

	# Sight. A short report, its reflection and the returned slide.
	_knock(0, 182, .074, .201)
	_air(0, 4620, .041, .284)
	_plate(.011, 418, .058, .13)
	_air(.068, 1180, .138, .155)
	_tick(.177, 951, .1)
	_knock(.214, 305, .057, .109)
	_finish("sight")

	# Pitch. An uneven, low billow follows the pilot catching.
	_tick(0, 482, .134)
	_air(.008, 3280, .041, .139)
	_knock(.022, 102, .178, .119)
	for at in [.025, .06, .112, .16, .219]:
		_air(at, 556 + 1280*at, .19, .216 - .307*at)
	_finish("pitch")

	# Foam carries a much higher, longer spray than the burner. End on
	# the short knock of the valve seating, with two trailing droplets.
	_knock(0, 178, .12, .169)
	_tone(.004, 182, 111, .14, .063)
	_air(.016, 2830, .323, .207)
	_air(.077, 4700, .27, .158)
	_plate(.261, 291, .111, .122)
	for at in [.299, .341]:
		_tone(at, 910, 1140, .039, .036)
	_finish("standpipe")

	# A pair of off-beat clacks distinguish the flak crew at 2x.
	for at in [0.,.074]:
		_air(at, 2210, .112, .228)
		_knock(at, 218, .114, .193)
		_plate(at + .041, 712, .085, .079)
	_finish("flak")

	# Rack. Brief hiss over a hollow, descending metallic note.
	_knock(0, 242, .062, .189)
	_air(.009, 2560, .234, .246)
	_tone(.02, 326, 164, .161, .092)
	_knock(.089, 96, .201, .195)
	_plate(.163, 237, .129, .093)
	_finish("rack")


func _traffic() -> void:
	# Picker. Seat the hook, then pull cable with an accelerating loose pawl.
	_plate(0, 637, .22, .29)
	_tick(.073, 1185, .22)
	_horn(.09, 182, 324, 1.91, .049)
	for i in 23:
		var at := .133 + .109 * i - .0013 * i * i
		_tick(at, 597 + 13 * i, .15)
		if i % 3 == 0:
			_plate(at + .016, 401 + 8 * i, .108, .088)
	_finish("hook")

	# A loaded cable snaps taut, followed by the skid of the wreck.
	_plate(0, 168, .26, .25)
	_tick(.052, 727, .22)
	_air(.09, 730, .56, .31)
	_knock(.126, 167, .33, .104)
	_knock(.188, 253, .155, .066)
	_finish("tow")

	# Slack chain falls in a loose pile.
	_tick(0, 1703, .24)
	_tone(.012, 367, 89, .24, .24)
	_plate(.074, 313, .29, .18)
	_plate(.12, 798, .23, .125)
	_tick(.201, 1074, .14)
	_finish("drop")

	# Crushed salvage folds in two beats, then scatters down the shoulder.
	_knock(0, 99, .401, .185)
	_air(.009, 1060, .42, .31)
	_plate(.032, 175, .24, .23)
	_plate(.153, 278, .35, .19)
	for i in 7:
		_tick(.18 + .011 * i * i, 725 + i * 84, .14 - .014 * i)
	_finish("crush")

	# Jam. Soft brake hiss and a quick impatient high double toot.
	_air(0, 2600, .28, .16)
	_horn(.042, 329, 320, .108, .102)
	_horn(.202, 323, 317, .159, .087)
	_finish("jam")

	# Buffers compress, the frame buckles and a tyre drags.
	_knock(0, 112, .206, .194)
	_plate(.024, 222, .128, .096)
	_knock(.066, 181, .139, .083)
	_air(.074, 550, .22, .164)
	_finish("shunt")

	# Toll collector. Three paired low horns close together as the ram nears.
	for at in [0.0, .85, 1.47]:
		_horn(at, 93, 107, .53, .153)
		_horn(at + .037, 139, 160, .466, .133)
		_air(at, 875, .255, .167)
	_finish("warning")

	# The gearbox rises and catches in a lower register.
	_air(0, 1080, .69, .32)
	_horn(0, 76, 210, .51, .129)
	_horn(.336, 119, 201, .58, .101)
	_finish("rush")

	_knock(0, 176, .165, .107)
	_plate(0, 471, .307, .149)
	_plate(.033, 556, .184, .104)
	_tick(.128, 710, .109)
	_finish("plate")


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


func _quarry_cues() -> void:
	# Pull the pin, pass two notches and seat it in the new bearing.
	_tick(0, 875, .17)
	_tone(.028, 158, 360, .23, .21)
	_tick(.045, 1330, .11)
	_tick(.083, 1200, .097)
	_plate(.146, 214, .21, .23)
	_tick(.161, 783, .2)
	_finish("aim_fan")

	# Three blades come up to speed. The last carries a spray of lime grains.
	for at in [0.0, .12, .21]:
		_air(at, 870, .55, .22)
		_tone(at, 147, 95, .29, .092)
	_air(.204, 4270, .63, .17)
	for i in 16:
		var at := .205 + .009 * i + .001 * i * i
		var pitch := _rng.randf_range(1280, 3720)
		_tone(at, pitch, .61 * pitch, .043, .065 - i * .003)
	_finish("scour")


func _exchange_cues() -> void:
	# The ramp seats before the welder starts. Three progressively shorter
	# seams. Traffic sync stops the arc as soon as a lift is interrupted.
	_plate(0, 189, .22, .24)
	_tick(.035, 450, .17)
	for pass_at in [.1, 1.075, 1.88]:
		var length := .86 if pass_at < 1 else (.705 if pass_at < 1.5 else .62)
		_horn(pass_at, 231, 237, length, .074)
		var n := floori(length * 20)
		for i in n:
			var spark: float = pass_at + (.05 * i) + _rng.randf_range(0, .019)
			_air(spark, 4800, .048, _rng.randf_range(.115, .235))
			_tone(spark, 1240, 353, .043, .053)
	_finish("rebuild")

	# The replacement engine turns over twice before it catches.
	_tone(0, 172, 76, .19, .24)
	_tone(.119, 195, 89, .17, .22)
	_horn(.21, 102, 249, .462, .15)
	_air(.253, 710, .4, .28)
	_finish("returned")

	# The lifting magnet bites. The cable sings under load. A two-note
	# cab bell clears the line, above the coins landing in the tray.
	_plate(0, 179, .26, .26)
	_tone(.01, 150, 49, .4, .23)
	_horn(.052, 188, 431, .81, .102)
	for at in [.142, .31, .444, .54, .613]:
		_tick(at, 527, .123)
	_plate(.72, 713, .43, .128)
	_plate(.837, 952, .51, .111)
	_finish("crane")


func _coast_cues() -> void:
	# Check valve rattles twice as the impeller catches.
	_plate(0, 139, .36, .24)
	_tick(.088, 337, .23)
	_horn(.05, 55, 164, .81, .143)
	for i in 8:
		var at := .038 + .136 * i - .006 * i * i
		_air(at, 550 + 72 * i, .314, .196)
		_tone(at + .028, 89, 57, .153, .136)
	_plate(.781, 318, .312, .135)
	_finish("pump")

	# Buoy bell: the return stroke is a little sharp.
	_air(0, 670, .79, .164)
	for at in [0., .317]:
		var hz := 685.0 if at == 0. else 697.0
		_plate(at, hz, .75, .205)
		_tone(at + .012, hz * .5, hz * .5, .695, .156)
	_finish("tide")


func _tick(at: float, hz: float, gain: float) -> void:
	_air(at, 3400, .038, gain)
	_tone(at, hz, hz * .61, .061, gain * .7)


func _plate(at: float, hz: float, length: float, gain: float) -> void:
	# Inharmonic sheet metal modes. The high modes die first.
	_air(at, 2900, .052, gain * .94)
	_tone(at, hz, hz * .989, length, gain)
	_tone(at, hz * 1.58, hz * 1.58, length * .67, gain * .51)
	_tone(at, hz * 2.73, hz * 2.73, length * .38, gain * .34)


# A damped casing struck once, then excited by friction in the joint.
# The pole radius follows the pitch, so heavy parts ring for longer.
# This runs only when baking the mono clips, never on the audio thread.
func _knock(at: float, hz: float, length: float, gain: float) -> void:
	var start := int(RATE * at)
	var count := int(RATE * length)
	_mix.resize(maxi(_mix.size(), start + count))
	var angle := TAU * hz / RATE
	var radius := exp(-angle / 6.0)
	var ring := 2.0 * radius * cos(angle)
	var drag := radius * radius
	var drive := sin(angle) * sqrt(6.0 * (1.0 - drag))
	var decay := exp(-6.0 / count)
	var previous := -sin(angle) / radius
	var sample := 0.0
	for i in count:
		var next := ring * sample - drag * previous + _rng.randf_range(-drive, drive)
		previous = sample
		sample = next
		_mix[start + i] += gain * sample
		gain *= decay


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
	_clips[cue] = _record()


func _record() -> AudioStreamWAV:
	var pcm := PackedByteArray()
	pcm.resize(_mix.size() * 2)
	for i in _mix.size():
		pcm.encode_s16(i * 2, int(clampf(_mix[i], -1.0, 1.0) * 32767))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = pcm
	_mix.clear()
	return clip
