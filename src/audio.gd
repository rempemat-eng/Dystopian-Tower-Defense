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
const NORTH := [
	preload("res://src/music/north_rest.ogg"),
	preload("res://src/music/north_run.ogg"),
]
const TOWN := [
	preload("res://src/music/town_rest.ogg"),
	preload("res://src/music/town_run.ogg"),
]
const MARSH := [
	preload("res://src/music/marsh_rest.ogg"),
	preload("res://src/music/marsh_run.ogg"),
]
const SCORES := {"deadwater": THEMES, "limekiln": QUARRY, "salt": EXCHANGE, "coast": COAST,
	"thaw": NORTH, "draw": TOWN, "beds": MARSH}
const DISTRICT_SCORE := {"canal":"deadwater", "mill":"limekiln", "dock":"coast",
	"siphon":"deadwater", "registry":"salt", "ferry":"coast",
	"gallery":"thaw", "zero":"limekiln", "taps":"draw"}
const RATE := 18000
const COOLDOWN_MS := {
	"ball": 275, "ferry_hand": 154, "bore": 297,
	"blade":201,"nest":74,"gang":212,"scale":229,"bell":380,"condenser":291,
	"block":222,"sorter":272,"capstan":206,"grit":258,"decant":260,
	"watch": 270, "winch": 195, "repeater": 85, "mortar": 185, "impact": 185,
	"pitch": 240, "standpipe": 220, "flak": 155, "sight": 148, "rack": 149,
	"kill": 160, "wreck": 370, "leak": 430, "salvage": 105, "select": 60, "error": 160,
	"theft": 270, "strip": 125,
	"jam": 2850, "shunt": 810, "plate": 145, "crush": 215,
	"drill_in": 260, "drill_out": 175,
	"tow": 140, "drop": 115, "rush": 740, "aim_fan": 80, "scour": 1150,
	"comb": 148, "returned": 320, "crane": 880, "repair": 630, "pump": 1130, "tide": 1600,
}
const COMBAT := ["ball","bore","ferry_hand","blade","nest","gang","scale","bell","condenser","block","sorter","capstan","grit","decant","repeater", "mortar", "watch", "winch", "kill", "comb",
	"pitch", "standpipe", "flak", "sight", "rack", "impact", "wreck"]
const ROAD := ["jam", "shunt", "plate", "crush", "strip", "tow", "drop", "rush", "scour", "returned", "drill_in", "drill_out"]
const DISPATCH := ["start", "clear", "won", "lost", "menu"]
const CUE_TRIM_DB := {
	"ball": 4., "ferry_hand": 3., "bore": 3.,
	"charge": 4., "detonate": 9.8, "blockade": 5.4, "breach": 5.8,
	"drill_in": 5., "drill_out": 5.8,
	"repeater": 3.5, "sight": 4., "nest": 3.5, "flak": 3., "rack": 3.,
	"mortar": 4.8, "impact": 10.1, "kill": 1.5, "wreck": 8.5, "plate": 3.,
	# Keep work sounds behind the firearms but above the plant bed.
	"watch": 2.5, "condenser": 4., "grit": 3., "sorter": 1.5,
	"decant": 2.5, "standpipe": 1.5, "capstan": 1., "pitch": 1.5,
}
# The searchlight shutter is mechanical. It should neither steal a
# simultaneous gun report nor fall silent when it marks a busy convoy.
const REPORTS := ["bore","ferry_hand","nest", "repeater", "sight", "flak"]

var _clips: Dictionary[String, AudioStreamWAV] = {}
# A second take on the same cue keeps the rotary train on Ratchet's cooldown.
var _rotary: AudioStreamWAV
var _players: Array[AudioStreamPlayer] = []
# The depot itself is audible under a traffic warning. Its siren, like
# every other horn, must wait for the foreground to be free.
var _gate := AudioStreamPlayer.new()
var _dispatch: AudioStreamPlayer
var _combat_streams := {}
var _trim: Dictionary[AudioStream, float] = {}
var _effects_db := 0.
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


# The title, training and regional shifts can share an output. Keep a
# single limiter across those transitions, scoped to the game's voices.
const OUTPUT := &"Dustline"
const BED := &"Plant and traffic"


static func _ensure_buses() -> void:
	if AudioServer.get_bus_index(OUTPUT) >= 0:
		return
	var mix := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(mix, OUTPUT)
	var limiter := AudioEffectHardLimiter.new()
	# Leave room for intersample peaks and AAC encoding in the review clips.
	limiter.ceiling_db = -1.72
	limiter.release = .067
	AudioServer.add_bus_effect(mix, limiter)
	var bed := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bed, BED)
	AudioServer.set_bus_send(bed, OUTPUT)
	# Roll the low-mid engine notes out of the score and gearbox bed.
	# Leave the warning horn, release bell and impacts on the dry return.
	var eq := AudioEffectEQ10.new()
	eq.set_band_gain_db(2, -6.) # 125 Hz
	eq.set_band_gain_db(3, -4.) # 250 Hz
	AudioServer.add_bus_effect(bed, eq)


func _ready() -> void:
	_ensure_buses()
	_recording = not Engine.get_write_movie_path().is_empty()
	_music.bus = BED
	_gate.bus = OUTPUT
	_rng.seed = 583
	for i in 12:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	add_child(_gate)
	# Reserve a voice for each telegraph even in a dense blast sequence.
	for cue in ["warning", "hook", "rebuild"]:
		var alert := AudioStreamPlayer.new()
		alert.bus = OUTPUT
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
	_yard_cues()
	_road_kit()
	# Contact is a separate event from the winch beginning its stroke.
	# The heavy strike is followed by a descending rattle of slack chain.
	_knock(.0, 94., .31, .41)
	_plate(.011, 312., .36, .24)
	_air(.007, 2880., .118, .17)
	for i in 5:
		_plate(.083 + .041 * i, 889. - 106. * i, .071, .14 - .016 * i)
	_finish("ball")
	# Single discharge and the two quick notes of the breech returning
	# to battery. Keep both shorter than the cradle's fastest refit.
	_air(.0, 3680., .053, .27)
	_knock(.006, 164., .177, .25)
	_tone(.024, 711., 164., .11, .093)
	_tick(.121, 841., .16)
	_tick(.149, 1211., .122)
	_finish("ferry_hand")
	# Compressed air escaping the collar, then the spent shaft guide seats.
	_air(.0, 4470., .066, .23)
	_knock(.004, 106., .205, .28)
	_tone(.018, 995., 219., .127, .098)
	_air(.04, 1984., .26, .117)
	_plate(.184, 641., .122, .14)
	_tick(.247, 917., .106)
	_finish("bore")
	_rng.state = pitch_state
	for cue in CUE_TRIM_DB:
		_trim[_clips[cue]] = CUE_TRIM_DB[cue]
	_trim[_rotary] = _trim[_clips.repeater]
	for cue in COMBAT:
		_combat_streams[_clips[cue]] = true
	_combat_streams[_rotary] = true


func set_levels(music: int, effects: int) -> void:
	_music_level = clampi(music, 0, 100)
	_effects_level = clampi(effects, 0, 100)
	_effects_db = -9.0 + linear_to_db(maxf(0.00001, _effects_level / 100.0))
	_gate.volume_db = _effects_db
	_balance()
	for alert in _alerts.values():
		alert.volume_db = _effects_db
	_apply_levels()


# Keep the bottom end of a landing clear for a fraction of a beat.
# Fixed gain on UI, safety calls and the impact itself.
var _duck:=0.0
var _recording := false
var _movie_ms := 0.
const RELEASE := .245


func _bed_db(stream: AudioStream) -> float:
	var level: float = _effects_db + _trim.get(stream, 0.)
	if not _combat_streams.has(stream):
		return level
	if _active != "":
		level -= 6.
	if stream == _clips.impact or stream == _clips.wreck:
		return level
	return level - 6.5 * smoothstep(.0, RELEASE, _duck)


func _balance() -> void:
	# Lower only the combat bed. Upgrade, salvage and tool feedback stay
	# at the player's chosen level throughout an urgent winch or warning.
	for player in _players:
		player.volume_db = _bed_db(player.stream)


func mute(muted: bool) -> void:
	_muted = muted
	_apply_levels()


func _apply_levels() -> void:
	if _muted or _effects_level == 0:
		reset_traffic()
		_gate.stop()
		_next.erase("volley")
		for player in _players:
			player.stop()
	_music.stream_paused = _muted or _music_level == 0
	_music.volume_db = _music_db()


func _music_db() -> float:
	return -9.0 - 6.0*smoothstep(.0,RELEASE,_duck) + linear_to_db(maxf(.00001, _gain * _music_level / 100.0))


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
		map_id = DISTRICT_SCORE.get(map_id, map_id)
		_next_site = map_id if phase != "menu" and map_id in SCORES else "deadwater"
	if _site != _next_site and (_muted or not _music.playing or _music_level == 0):
		_load_score()
	if not _muted and _music_level > 0 and not _music.playing:
		_music.play()


func _process(delta: float) -> void:
	if _recording:
		_movie_ms += delta * 1000.
	if _duck>0.:
		_duck=maxf(0.,_duck-delta)
		_balance()
		if _music.playing:_music.volume_db=_music_db()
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
	elif _gate.playing:
		# Briefly clear the low end for the pressure pulse, including
		# consecutive leaks where no siren is allowed to restart.
		target = .72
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
	var restore_mix := _duck > 0. or _active != ""
	_duck = 0.
	_quiet_horns()
	if _active != "":
		_alerts[_active].stop()
		_active = ""
	if restore_mix:
		_balance()
		_music.volume_db = _music_db()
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
		if e.get("working", false) and e.has("repair") and (not flatbed or e.repair > flatbed.repair):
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
		_balance()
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
		_balance()


## One pass over the same event batch the renderer sees. Secondary arcs and
## ricochets share their source's report, even at double speed.
func event(e: Dictionary) -> void:
	match e.kind:
		"shot":
			if not e.get("jump", false):
				play(e.type, e.get("branch", -1))
		"act": play(e.type)
		"wash": play("standpipe")
		"kill": play("wreck" if e.get("leave_wreck", false) else "kill")
		_: play(e.kind)


func play(cue: String, branch := -1) -> void:
	# In Movie Maker the audio advances by rendered frames, which can
	# each cost seconds of wall time. Keep volley cooldowns tied to the mix.
	var now := roundi(_movie_ms) if _recording else Time.get_ticks_msec()
	if _muted or _effects_level == 0 or not _clips.has(cue) or now < _next.get(cue, 0):
		return
	if cue in _alerts:
		# sync_traffic chooses the highest-priority action after movement.
		return
	if cue == "leak":
		# Several vehicles can arrive during one double-speed tick.
		if _gate.playing:
			return
		_gate.play()
	if cue in HORNS and (_active != "" or _rest > 0. or _horn_wait > 0.):
		return
	# One short report per near-simultaneous volley. Landings and wrecks
	# retain their own slots even under sustained fire.
	if cue in REPORTS and now < _next.get("volley", 0):
		return
	var signal_change := cue in DISPATCH
	if signal_change:
		reset_traffic()
		if _dispatch:
			_dispatch.stop()
			_dispatch = null
		if cue in ["menu", "start"]:
			_gate.stop()
	var battle := cue in COMBAT
	var limit := 8 if battle else (10 if cue in ROAD else _players.size())
	if battle and cue not in ["impact", "wreck", "kill"]:
		limit = 5
	for i in limit:
		var player := _players[i]
		if not player.playing or (signal_change and i == limit - 1):
			if player == _dispatch:
				_dispatch = null
			if signal_change:
				_dispatch = player
			_next[cue] = now + COOLDOWN_MS.get(cue, 50)
			if cue in REPORTS:
				_next.volley = now + 42
			if cue in HORNS:
				_horn_wait = _clips[cue].get_length() + ALERT_GAP
			player.bus = BED if cue in ROAD and cue not in HORNS and cue != "plate" else OUTPUT
			player.stream = _rotary if cue == "repeater" and branch == 0 else _clips[cue]
			if cue in ["impact","wreck","detonate"]:
				_duck=RELEASE
				_balance()
				if _music.playing:_music.volume_db=_music_db()
			player.volume_db=_bed_db(player.stream)
			player.pitch_scale = _rng.randf_range(0.92, 1.07) if battle else 1.0
			player.play()
			return


# Separate the mechanically driven starts from their outcomes. The
# report and the break-up only sound on the corresponding simulation tick.
func _road_kit():
	_air(0.,1328.,.195,.32)
	_air(.031,4091.,.136,.19)
	for i in 13:
		var at:=.081+.041*i+_rng.randf_range(-.009,.009)
		_air(at,5700.,.061,.19)
		_tick(at,2881.+i*61.,.049)
	_knock(.24,143.,.122,.33)
	_plate(.26,637.,.074,.161)
	_finish("charge")

	# Close crack through grit followed by a slap off the quarry face.
	_air(.0,5300.,.084,.44)
	_tone(.008,146.,54.,.216,.261)
	_knock(.009,100.,.286,.24)
	_plate(.062,368.,.207,.14)
	_air(.137,1266.,.437,.24)
	_knock(.175,332.,.23,.183)
	_fragments(.209,.151)
	_finish("detonate")

	# Ratchet teeth, a chain dragged across the paving and the pawl
	# locking against the salvage chassis.
	_knock(0.,219.,.166,.221)
	_air(.011,964.,.323,.31)
	for i in 7:
		var at:=.022+.017*i+.0041*i*i
		_plate(at,681.-32.*i,.095,.109)
		_tick(at,1694.-57.*i,.107)
		_air(at,2474.,.089,.156)
	_plate(.326,286.,.174,.223)
	_knock(.354,126.,.228,.226)
	_finish("blockade")

	_tone(.0,1215.,718.,.124,.137)
	_air(.004,4630.,.058,.29)
	_plate(.016,237.,.212,.206)
	_knock(.034,154.,.179,.233)
	_plate(.099,357.,.182,.13)
	_fragments(.127,.096)
	_finish("breach")

	# Chatter slows and dulls as the cutter bites below the asphalt.
	_knock(0., 144., .17, .22)
	_tone(.009, 346., 145., .49, .13)
	for i in 11:
		var at := .017 * i + .0016 * i * i
		var gain := .23 - .011 * i
		_knock(at, 950. - 48. * i, .065, gain)
		_air(at, 4610. - 310. * i, .085, gain)
	_air(.245, 430., .21, .22)
	_finish("drill_in")

	# One slab breaking up, then smaller stones dropping back onto the road.
	_air(0., 4410., .058, .4)
	_knock(.007, 124., .19, .24)
	_air(.023, 936., .33, .34)
	_knock(.037, 401., .085, .19)
	for at in [.091, .144, .173, .266, .327]:
		_tick(at, _rng.randf_range(1340., 2960.), .174 - .36 * at)
		_knock(at, _rng.randf_range(480., 1210.), .079, .148 - .31 * at)
	_finish("drill_out")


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
		_knock(0, 139 if rotary else 174, .126, .22 if rotary else .16)
		_tone(.002, 132, 74, .121, .114)
		_air(.012, 1160, .117, .208 if rotary else .162)
		# A short answer off the vehicle body and a quieter return stroke.
		_knock(.029, 368, .062, .072)
		if rotary:
			# A coarse clutch catches and spins down between bursts.
			for i in 4:
				_knock(.035 + .014 * i + .002 * i * i, 366, .042, .133 - .015 * i)
		else:
			_plate(.039, 517, .078, .098)
			_tick(.062, 1208, .082)
		_plate(.104, 1760, .067, .061)
		if rotary:
			_report("repeater")
			_rotary = _record()
		else:
			_finish("repeater")

	# Lob and landing follow separate simulation events. Pausing the game
	# during the flight also postpones the second report.
	_air(0, 1620, .155, .218)
	_knock(0, 154, .202, .267)
	_tone(.006, 106, 68, .189, .151)
	_air(.036, 680, .142, .154)
	_plate(.13, 314, .105, .139)
	_tick(.164, 606, .132)
	_finish("mortar")

	_air(0, 3570, .127, .341)
	_knock(0, 91, .251, .148)
	_tone(.004, 108, 50, .253, .13)
	_plate(.044, 217, .194, .15)
	_air(.071, 845, .34, .251)
	_knock(.116, 174, .186, .094)
	# A piece of rim bounces faster as it settles. The small gravel lands
	# between those rebounds, after the low body of the impact.
	_fragments(.135, .119)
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

	# Give the last hit its own attack before the door and tyres land.
	_air(.024, 3100, .116, .287)
	_knock(.026, 123, .319, .201)
	_air(.051, 581, .234, .264)
	_plate(.099, 347, .204, .135)
	_knock(.104, 168, .201, .113)
	_fragments(.137, .071)
	_finish("kill")

	# The hollow tank and its loose retaining chain identify a wreck that
	# remains on the road. Other kills never sound the salvage cue.
	_knock(.022, 83, .27, .152)
	_air(.033, 817, .38, .294)
	_plate(.085, 132, .51, .234)
	_knock(.097, 169, .294, .198)
	_tone(.089, 80, 58, .348, .114)
	_plate(.216, 784, .201, .151)
	_plate(.278, 651, .257, .139)
	_tick(.336, 1493, .13)
	_tick(.372, 1077, .094)
	_finish("wreck")

	# The gate valve slams and a pressure pulse returns up the pipe.
	# This short mechanical layer has a dedicated voice even at 2x.
	_plate(0., 245, .204, .165)
	_knock(.007, 105, .432, .264)
	_tone(.012, 127, 51, .397, .193)
	_air(.044, 1190, .53, .315)
	_knock(.119, 137, .254, .191)
	_plate(.125, 214, .324, .111)
	_gate.stream = _record()

	# A distant descending siren is optional when a hook is in progress.
	_horn(.097, 264, 164, .363, .167)
	_finish("leak")

	_tick(0, 474, .28)
	_tone(.034, 530, 197, .24, .16)
	_plate(.138, 140, .28, .21)
	_finish("theft")


func _fragments(at: float, level: float) -> void:
	for gap in [0., .152, .253, .317]:
		_plate(at + gap, 522., .126, level)
		_knock(at + gap + .004, 281, .087, level * .64)
		_tick(at + gap + .032, _rng.randf_range(1430, 2510), level * .76)
		level *= .61


func _crew_cues() -> void:
	# Road comb. A tyre slaps the first two links and the tail rattles free.
	_knock(0, 136, .091, .231)
	_knock(.049, 116, .105, .191)
	for i in 5:
		_tick(.056 + .024*i, 920 - 53*i, .16 - .014*i)
	_plate(.119, 419, .114, .123)
	_finish("comb")

	# Sight. A short report, its reflection and the returned slide.
	_knock(0, 182, .094, .217)
	_air(0, 4620, .041, .284)
	_plate(.024, 418, .072, .151)
	_tone(.002, 157, 94, .159, .131)
	_air(.068, 1180, .138, .155)
	_tick(.164, 951, .135)
	_knock(.221, 305, .064, .128)
	_plate(.232, 628, .103, .115)
	_finish("sight")

	# Pitch. An uneven, low billow follows the pilot catching.
	_tick(0, 482, .134)
	_air(.008, 3280, .041, .139)
	_knock(.022, 102, .178, .164)
	for at in [.025, .06, .112, .16, .219]:
		_air(at, 556 + 1280*at, .19, .267 - .354*at)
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
	_tick(.187, 1030, .141)
	_knock(.222, 316, .097, .108)
	_finish("flak")

	# Rack. Brief hiss over a hollow, descending metallic note.
	_knock(0, 242, .062, .189)
	_air(.009, 2560, .234, .246)
	_tone(.02, 326, 164, .161, .092)
	_knock(.089, 96, .201, .195)
	_plate(.163, 237, .129, .093)
	_tick(.245, 736, .13)
	_knock(.289, 167, .143, .131)
	_finish("rack")


# Give the new posts different envelopes even at double dispatch speed.
# Keep the call short and dry so the long traffic alarms have priority.
func _yard_cues():
	_knock(0,173,.12,.21)
	_tone(.012,876,442,.324,.093)
	_air(.011,3380,.261,.184)
	for j in 5:_tick(.022+j*.031,1600-91*j,.104)
	_plate(.244,432,.152,.149)
	_finish("blade")
	_knock(0,238,.08,.164)
	_air(0,3982,.052,.218)
	_tick(.068,817,.113)
	_finish("nest")
	_plate(0,581,.18,.164)
	for i in 4:_knock(.031+.05*i,256-26*i,.078,.109)
	_finish("gang")
	_knock(0,199,.091,.19)
	_plate(.036,783,.127,.177)
	_tick(.21,372,.172)
	_finish("scale")
	_station_bell(0.,711.,.176)
	_finish("bell")
	_air(0,1511,.251,.202)
	_tone(.031,224,462,.173,.081)
	_air(.189,414,.212,.21)
	_finish("condenser")
	_knock(0,112,.18,.285)
	_knock(.075,183,.122,.122)
	_tick(.256,677,.128)
	_finish("block")
	for i in 3:
		_air(.066*i,1180,.089,.241)
		_knock(.068*i,167,.117,.141)
	_finish("sorter")
	_knock(0,157,.108,.179)
	_tone(.019,272,611,.26,.077)
	for i in 4:_tick(.032+.048*i,632,.144)
	_plate(.276,454,.142,.124)
	_finish("capstan")
	for i in 7:_tick(.004+i*.029,1900.+(i%3)*240.,.084)
	_air(.062,5400,.192,.149)
	_finish("grit")
	_tick(0,680,.168)
	_air(.008,622,.236,.224)
	for i in 4:_tone(.051*i+.029,214+i*52,154,.09,.092)
	_plate(.204,316,.124,.113)
	_finish("decant")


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

	# Armour takes the hit but does not break. A high ringing rebound
	# contrasts with the falling pitch and low slam of a disabled vehicle.
	_knock(.022, 176, .165, .137)
	_knock(.022,3590.,.041,.282)
	_plate(.023, 471, .307, .194)
	_plate(.056, 556, .184, .131)
	_tick(.151, 710, .109)
	_finish("plate")


func _station_bell(at: float, hz: float, level: float) -> void:
	_plate(at, hz, .42, level * .71)
	_tone(at + .008, hz * .5, hz * .5, .84, level)
	_tone(at + .003, hz * 2.05, hz * 2.05, .39, level * .31)


func _signals() -> void:
	# The station bell drops a fourth on dispatch as the barrier unlocks.
	# Keep the road horns exclusive to hazards and the boss telegraph.
	_knock(0., 148, .19, .174)
	_tick(.044, 675, .136)
	_air(.061, 1240, .371, .306)
	_station_bell(.071, 588., .239)
	_station_bell(.248, 440., .282)
	_knock(.319, 109, .336, .193)
	_finish("start")

	# The answer rises, leaving space for a final wreck or gate slam.
	_tick(.164, 508, .18)
	_station_bell(.216, 440., .228)
	_station_bell(.423, 588., .244)
	_finish("clear")

	_tone(0, 139, 58, .44, .44)
	_plate(.03, 293, .73, .19)
	_horn(.078, 147, 149, .31, .17)
	_tone(.36, 142, 74, .61, .34)
	_horn(.394, 148, 147, .93, .19)
	_horn(.44, 219, 221, .83, .16)
	_plate(.587, 556, 1.06, .17)
	_finish("won")

	# The final debit already supplied the valve slam. Let the pump spin
	# down into an empty line, then cut out on one lonely contactor.
	_plate(.148, 163, .56, .194)
	_horn(.204, 119, 49, 1.04, .193)
	_horn(.246, 179, 78, .883, .109)
	_air(.533, 790, .84, .227)
	_knock(.858, 91, .359, .137)
	_tick(1.281, 410, .161)
	_plate(1.308, 271, .276, .095)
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


# Three layers printed once into the mono cues. The upper partial of
# the punch stays audible on small speakers. Two returns decay into air.
func _report(cue:String):
	var blast:=cue in ["impact","wreck","detonate"]
	var heavy:=blast or cue in ["mortar","kill"]
	var time:=.49 if blast else (.32 if heavy else .178)
	var low:=51. if blast else (67. if heavy else 93.)
	# A light magazine gun has very little receiver mass. Use a
	# shorter body and a higher return than the belt-fed Ratchet.
	if cue == "nest":
		low = 151.
	elif cue == "sight":
		low = 73.
	var weight:=.162 if heavy else .098
	_air(0.,6600.,.013,.48 if heavy else .39)
	_tone(.002,low*2.34,low,time*.59,weight)
	_tone(.013,low*1.28,low*.83,time*.77,weight*.62)
	_knock(.009,low*3.42,time*.57,weight*.77)
	_air(.029,690.,time,.48 if heavy else .27)
	_air(.053,2650.,time*.27,.14)
	_air(.101,1430.,time*.52,.084)
	if blast:
		_air(.146,693.,.36,.25)
		_knock(.073,385.,.19,.093)
	# Steel crack. A short pair of inharmonic
	# resonances, followed by a second glance off the road surface.
	var f := 2360. if blast else (2800. if heavy else 3350.)
	if cue == "sight": f = 4040.
	if cue == "nest": f = 2450.
	var gain := .255 if blast else (.19 if heavy else .232)
	_knock(0.,f,.047,gain)
	_knock(.003,f*1.38,.066,gain*.58)
	_tone(.012,f*1.19,f*1.16,.103,gain*.23)
	_knock(.020,614.,.075,.132)
	_air(.025,4750.,.081,.153)
	if blast:
		_knock(.033,3470.,.059,.216)
		_knock(.019,559.,.135,.196)
		_tone(.065,1742.,1634.,.22,.068)
	# End the three hand-fed reports differently. The magazine latch
	# is part of a shot, never a second report on a different target.
	var state := _rng.state
	match cue:
		"repeater":
			_knock(.049, 329, .026, .174)
			_plate(.107, 1884, .086, .119)
		"nest":
			# Stop the light receiver ringing well before the next gun.
			# Shorten the release after synthesis so the noise generator
			# still gives the same takes to every subsequent crew.
			_mix.resize(int(RATE * .16))
			for i in range(int(RATE * .081),_mix.size()):
				_mix[i] *= 1. - smoothstep(.081, .16, float(i) / RATE)
			_plate(.031, 1096, .088, .215)
			_knock(.057, 767, .065, .139)
		"flak":
			_knock(.074, 235, .129, .148)
			_plate(.082, 935, .085, .143)
		"sight":
			_air(.091, 1906., .218, .3)
			_knock(.102, 370., .108, .135)
			_plate(.204, 1253., .116, .154)
			_knock(.236, 249., .111, .149)
	_rng.state = state
	for i in _mix.size():_mix[i]=.94*tanh(_mix[i]*1.66)


# Foley sits in the same mono buffer as the primary action. No extra
# mixer voices and no deferred sounds that could fire after a pause.
func _work_sound(cue: String) -> void:
	match cue:
		"watch":
			# Lens shutter closes. The carbon arc spits before it seats.
			_air(.026, 6200, .095, .177)
			_plate(.096, 1319, .081, .134)
		"rack":
			# Two bottles chatter against the guide as the rack rocks.
			_tone(.043, 1732, 1707, .17, .106)
			_tone(.102, 2116, 2085, .093, .087)
		"pitch":
			# Primer cough, then flame catches in the shroud.
			_air(.07, 1437, .21, .225)
			_knock(.145, 218, .209, .152)
			_air(.194, 2297, .132, .134)
		"standpipe":
			# The wet tail of the jet breaks into separate drops.
			for i in 5:
				_tone(.116 + .019*i, 610.+79*i, 1451.+181*i, .048, .085)
		"blade":
			# Lateral vibration of the disc dies away as the teeth bite.
			_tone(.023, 2019, 1268, .24, .128)
			_tone(.161, 1491, 1053, .19, .09)
			for i in 9:
				_knock(.058 + .011*i + .0012*i*i, 2654.-153*i, .055, .085)
		"block":
			# Steel wedge kicks up and latches after the heavy thud.
			_plate(.078, 342, .155, .146)
			_tick(.12, 2321, .181)
		"gang":
			# Slack shortens link by link. The last link hits the hook.
			for i in 4:
				_plate(.031+.058*i, 1722.-81*i, .067, .09)
			_knock(.217, 289, .085, .151)
		"capstan":
			# A rope under tension sings against a timber bollard.
			_horn(.054, 293, 441, .196, .068)
			_air(.116, 962, .221, .208)
		"scale":
			# Grab closes, then the empty scale beam rings in its socket.
			_tone(.049, 1383, 1371, .197, .111)
			_plate(.172, 404, .157, .122)
		"decant":
			# Last gulp and the rubber seal being forced home.
			_tone(.145, 431, 801, .124, .149)
			_knock(.235, 173, .128, .166)
		"condenser":
			# Three impeller passes under a long escaping plume.
			for i in 3:
				_air(.064 + .066*i, 4610, .184, .216 - .035*i)
				_tone(.064 + .066*i, 585, 528, .111, .066)
		"sorter":
			# Canvas tears in short dry fibres over the three roll beats.
			for i in 11:
				_air(.019*i, 4890, .05, .168 - .004*i)
		"grit":
			# Stones patter down the chute and bounce off one mudguard.
			for i in 7:
				_knock(.007*i + .003*i*i, 449. + (i*197)%510, .056, .077)
			_plate(.168, 992, .082, .093)
		"bell":
			# Wheeze of the rocker. One low answer, distinct from the
			# two pitched dispatch bells at wave start and clear.
			_knock(.007, 360, .08, .124)
			_tone(.029, 1092, 1087, .486, .076)

func _finish(cue: String) -> void:
	if cue in ["repeater","nest","sight","flak","mortar","impact","kill","wreck","detonate"]:_report(cue)
	if cue in COMBAT:
		# Keep the unrelated random takes and pitch sequence unchanged.
		var state := _rng.state
		_work_sound(cue)
		_rng.state = state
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
