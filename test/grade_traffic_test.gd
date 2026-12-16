extends SceneTree
## Fixed geometry isolates queue ordering from the map spline and spawner.
const Traffic = preload("res://src/grade_traffic.gd")
const Game = preload("res://src/game.gd")
const MERGE := 23.6
const LINE := MERGE - Traffic.THROAT
var checks := 0
var failures := 0


class Junction:
	var merge := MERGE
	var shoulder:=0.98
	func glide_ratio(_wave: int) -> float:
		return 1.8


class Road:
	const TICK = Game.TICK
	const HEAVIES = Game.HEAVIES
	var game := Game.new()
	var map := Junction.new()
	var wave := 1
	var enemies: Array[Dictionary] = []
	var entered := []
	var shunts := []
	var callbacks := {}
	var monotone := true
	var single_step := true

	func car(code: String, grade: int, at: float) -> Dictionary:
		var e := game._make_enemy(Game.CONVOY[code], 100)
		e.grade = grade
		e.distance = at
		enemies.append(e)
		return e

	func _jam(e: Dictionary) -> void:
		game._jam(e)

	func _bumper_contact(e: Dictionary, rear: Dictionary) -> void:
		game._bumper_contact(e, rear)
		shunts.append(game.events.back().front)

	func _wet(e: Dictionary) -> bool:
		return e.get("wet", false)

	func _gap(e: Dictionary, lead: Dictionary) -> float:
		return Game._gap(e, lead)

	func _credit_braking(e: Dictionary, lead: Dictionary) -> void:
		game._credit_braking(e, lead)

	func _advance_vehicle(e: Dictionary, next: float) -> void:
		if callbacks.has(e.id): single_step = false
		callbacks[e.id] = true
		if next < e.distance: monotone = false
		if e.type != "kite":
			if e.distance < MERGE and next >= MERGE: entered.append(e.id)
			e.delay = minf(Game.DELAY_LIMIT, e.delay + maxf(0.0, TICK - (next - e.distance) / e.speed))
		e.distance = next

	func step() -> void:
		for e in enemies:
			e.velocity = e.speed if e.delay >= Game.DELAY_LIMIT else e.speed * e.drag
			if e.hook >= 0: e.velocity = 0.0
			if e.tow >= 0: e.velocity = 2.2 if e.delay >= Game.DELAY_LIMIT else e.speed * 0.45
		enemies.sort_custom(func(a, b): return a.distance > b.distance)
		callbacks.clear()
		Traffic.advance(self)
		if callbacks.size() != enemies.size(): single_step = false


func _initialize() -> void:
	quit(1)
	_independent()
	_yield()
	_picker()
	_shoulder()
	_stress()
	print("Grade traffic: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _independent() -> void:
	var r := Road.new()
	var car := r.car("r", 0, 10.0)
	car.drag = 0.25
	var bowser := r.car("h", 1, 8.15)
	var bike := r.car("b", 0, 6.0)
	r.step()
	_check(not car.jammed and not bowser.jammed and r.shunts.is_empty(), "No contact or shunts across grades")
	_check(bike.weave == 0.0, "A truck on the other grade cannot send a rider onto the shoulder")
	bowser.grade = 0
	r.step()
	_check(car.jammed and bowser.jammed and car.velocity == bowser.velocity, "A heavy shunts its own queue")
	_check(bike.weave > 0.0 and r.shunts == [car.id], "One shunt cue and one visible pass")
	r.step()
	_check(r.shunts.size() == 1, "A continuous push makes one cue")
	car.distance = MERGE + 1.0
	bowser.distance = car.distance - Game._gap(car, bowser)
	bowser.grade = 1
	r.step()
	_check(car.pushing and car.velocity == bowser.velocity, "After admission a heavy shunts traffic from either grade")
	car.wet = true
	r.step()
	_check(not car.pushing, "A flooded vehicle resists even at the merge")


func _yield() -> void:
	var r := Road.new()
	var lower := r.car("h", 1, LINE)
	var upper := r.car("r", 0, LINE)
	var glider := r.car("k", 1, LINE)
	upper.brake_owner = {"braking": 0.0}
	upper.free_speed = upper.speed
	upper.brake_pace = upper.speed
	upper.drag = 0.5
	r.enemies.reverse()
	r.step()
	_check(lower.distance > LINE and upper.distance == LINE and upper.jammed, "Equal arrivals resolve by id independent of array order")
	_check(is_equal_approx(glider.distance - LINE, glider.speed * Game.TICK * 1.8) and not glider.jammed, "Air traffic ignores the junction")
	_check(upper.brake_owner.braking == 0.0, "No tower gets credit for the closed gate")
	var later := r.car("b", 1, LINE)
	later.id = 0 # Spawn order cannot override a longer wait.
	for i in 300: r.step()
	_check(r.entered == [lower.id, upper.id, later.id], "The rider cannot jump an older claim from the other grade")
	_check(upper.brake_owner.braking > 0.0, "Braking credit resumes after release")
	r = Road.new()
	var slowed := r.car("r", 0, LINE - 0.035)
	slowed.drag = 0.5
	slowed.brake_owner = {"braking": 0.0}
	slowed.free_speed = slowed.speed
	slowed.brake_pace = slowed.speed
	r.step()
	_check(is_equal_approx(slowed.brake_owner.braking, 0.5 * Game.TICK), "An empty gate never lowers braking credit")
	slowed.distance = LINE - 0.035
	r.car("h", 0, slowed.distance - Game._gap(slowed, Game.CONVOY.h))
	r.step()
	_check(slowed.distance > LINE, "A shunt can carry a vehicle into an open junction")


func _picker() -> void:
	var r := Road.new()
	var picker := r.car("s", 0, MERGE - 0.9)
	var rear := r.car("h", 0, picker.distance - Game._gap(picker, Game.CONVOY.h))
	var rival := r.car("r", 1, LINE)
	picker.hook = 7
	for i in 120: r.step()
	_check(not picker.pushing and picker.distance == MERGE - 0.9 and rival.distance == LINE, "Hook occupies the throat and resists shunting")
	picker.hook = -1
	picker.tow = 7
	for i in 60: r.step()
	_check(picker.distance > MERGE and rival.distance == LINE, "Hold the other grade until the trailer clears")
	_check(r.monotone, "Deploying a tow in a short gap cannot reverse a follower")
	for i in 180: r.step()
	_check(rival.distance > MERGE and rear.distance > MERGE, "Both queues restart after the tow")
	var nearest := maxf(rival.distance, rear.distance)
	_check(picker.distance - nearest >= Traffic.TRAILER + Game._gap(picker, rival) - 0.001, "A tow reserves room for the wreck")
	r = Road.new()
	picker = r.car("s", 0, MERGE - 1.0)
	picker.hook = 3
	rival = r.car("r", 1, LINE)
	r.step()
	r.enemies.erase(picker)
	r.step()
	_check(rival.distance > LINE, "Killing a stopped Picker frees the junction on the next tick")


func _shoulder() -> void:
	var r := Road.new()
	var truck := r.car("h", 0, MERGE + 3.0)
	var first := r.car("b", 0, MERGE + 1.4)
	var second := r.car("b", 1, MERGE)
	first.drag = 0.8
	for i in 240: r.step()
	_check(second.distance > truck.distance and second.weave > 0.0, "Both riders pass a truck after the merge")
	_check(first.distance - second.distance >= Game._gap(first, second) - 0.001, "Riders from both grades share one shoulder")


func _stress() -> void:
	for pair in [["hhhrccrh", "rrhhccrh"], ["bbbbbbrb", "bbbbbbbr"], ["Xbrbhcbh", "schbrbrr"]]:
		var r := Road.new()
		for grade in 2:
			for i in pair[grade].length():
				var e := r.car(pair[grade][i], grade, LINE - 2.85 * i)
				e.drag = 0.3
				if e.type == "scrapper": e.hook = 18
		var spaced := true
		var single := true
		for tick in 3000:
			if tick == 120:
				for e in r.enemies:
					if e.hook == 18:
						e.hook = -1
						e.tow = 18
			r.step()
			var fronts := {}
			var occupied := 0
			for e in r.enemies:
				if e.distance > LINE and e.distance < MERGE: occupied += 1
				var lane: int = (2 if e.distance >= MERGE else e.grade) + (3 if e.type == "bike" else 0)
				if fronts.has(lane) and fronts[lane].distance - e.distance < Game._gap(e, fronts[lane]) - 0.001:
					spaced = false
				fronts[lane] = e
			if occupied > 1: single = false
			if r.entered.size() == r.enemies.size(): break
		_check(r.entered.size() == r.enemies.size(), "Saturated queues drain under continuous slows " + str(pair))
		_check(r.monotone and r.single_step, "Everyone advances once per tick without reversing " + str(pair))
		_check(spaced and single, "No overlaps or double claims " + str(pair))
		_check(r.enemies.back().delay == Game.DELAY_LIMIT, "Waiting does not reset the delay budget " + str(pair))
