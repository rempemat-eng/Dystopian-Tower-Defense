extends "res://src/audio.gd"
## The noon bell interval is common to the three crews. The pipe gallery,
## dock capstan and thaw traps sound quite different beneath it. Bake once
## on entering the proving ground. Let the normal voice budget, ducking,
## mute, telegraph priority and real-time cooldowns do their usual work.

var reserve: String

func _init(stock := "water"):
	reserve = stock

func _ready():
	super()
	var previous := _rng.state
	_rng.seed = 6017
	for outgoing in [true, false]:
		var first := 588. if outgoing else 440.
		var second := 440. if outgoing else 588.
		var at := .061 if outgoing else .194
		match reserve:
			"oil":
				# Pressure-driven steam chime. The pilot vents a fraction
				# ahead of the two notes, then the plunger falls home.
				_air(at - .055, 3270., .421, .18)
				_steam(at, first)
				_steam(at + .204, second)
				_knock(at + .407, 154., .226, .139)
			"fuel":
				# A bronze bell rings over a pawl winding off the drum.
				for i in 4:
					var gap := [.0, .058, .126, .221][i] as float
					_plate(at - .048 + gap, 657. - i * 24., .109, .086)
				_knock(at + .135, 97., .28, .212)
				for tap in 2:
					var f := first if tap == 0 else second
					var t := at + .239 * tap
					_station_bell(t, f, .223)
					_tone(t + .006, f * .508, f * .507, .985, .116)
			_:
				# Double latch, hollow water pipe and an answering bell.
				_knock(at - .06, 153., .126, .184)
				_tick(at - .025, 673., .148)
				_tone(at + .052, 126., 82., .26, .137)
				_station_bell(at, first, .223)
				_station_bell(at + .189, second, .257)
				_air(at + .21, 1260., .345, .14)
		_finish("start" if outgoing else "clear")
	# The short debit has its own priority voice. Its mechanical component
	# still plays under a hook warning even when the siren is suppressed.
	match reserve:
		"oil":
			_plate(0., 463., .146, .15)
			_knock(.006, 133., .285, .267)
			_tone(.012, 122., 54., .449, .203)
			# Two uneven puffs from the failing steam trap.
			_air(.026, 3090., .38, .248)
			_air(.125, 1463., .462, .21)
			_tone(.123, 716., 521., .227, .084)
			_tick(.307, 573., .106)
		"fuel":
			_plate(0., 242., .22, .16)
			_knock(.008, 82., .288, .222)
			_tone(.017, 104., 46., .477, .199)
			# The diesel pump misses a compression stroke and runs down.
			for i in 6:
				var t := .048 + .038 * i + .0043 * i * i
				_knock(t, 172. - 13. * i, .15, .168 - .012 * i)
				_air(t + .006, 875., .115, .15)
			_plate(.324, 336., .23, .11)
		_:
			# Valve slam, reflected pressure pulse, bubbles drawing air.
			_plate(0., 243., .225, .173)
			_knock(.008, 103., .394, .255)
			_tone(.015, 137., 55., .373, .193)
			_air(.046, 1190., .533, .293)
			_knock(.118, 142., .25, .173)
			for i in 5:
				var t := .139 + .029 * i + .006 * i * i
				var f := 185. + 62. * ((3 * i) % 5)
				_tone(t, f, f * 1.76, .083, .106 - i * .012)
	_gate.stream = _record()
	_rng.state = previous

func _steam(t: float, hz: float):
	_air(t, 1840., .222, .182)
	_tone(t, hz * .491, hz * .506, .59, .247)
	_tone(t + .008, hz, hz * 1.008, .373, .134)
	_plate(t + .012, hz * 1.6, .172, .082)

func event(e: Dictionary) -> void:
	# Two arrivals can occur on the last tick. Once the tank is empty
	# the second receipt is for the ledger only.
	if e.kind == "leak" and e.get("lost", e.value) <= 0:
		return
	super(e)
