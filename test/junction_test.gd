extends SceneTree
## Exercise Limekiln's real spline, spawn offsets, wrecks and gate in one clock.
const Game = preload("res://src/game.gd")
const Traffic = preload("res://src/grade_traffic.gd")
var checks := 0
var failed := 0


func _initialize() -> void:
	quit(1)
	_entrances()
	_benches()
	_wrecks()
	_hook_and_drop()
	_tow_to_exit()
	_pressure()
	_delay()
	_stopped_tipper()
	_shoulder()
	_full_train()
	print("Junction: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)


func _car(g: Game, code: String, grade: int, at: float) -> Dictionary:
	var e := g._make_enemy(g.convoy[code], 100, grade)
	e.distance = at
	g._position(e)
	g.enemies.sort_custom(Game._ahead)
	return e


func _wreck(g: Game, grade: int, at: float) -> Dictionary:
	g._kill(_car(g, "h", grade, at))
	return g.wrecks.back()


func _entrances() -> void:
	var g := Game.new(1)
	g.waves[0].formation = "rhr"
	g.waves[0].grades = "101"
	for i in 3:
		g._spawn_in = 0.0
		g._spawn()
	_check(g.enemies.size() == 2 and g._cursor == 2, "Spawn gates share the clock but block only their own queue")
	for e in g.enemies:
		_check(Vector2(e.x,e.z).is_equal_approx(g.map.route(e.grade)[0]), "A shifted distance still starts on its own road")
	_check(g.enemies[0].distance > g.enemies[1].distance, "The shorter route has less distance left at entry")
	g = Game.new(1)
	var load := _wreck(g, 1, 1.65)
	var picker := _car(g, "s", 1, 0.3)
	var start: float = load.distance
	for i in 122: g._move()
	_check(picker.tow == load.id and load.distance <= start, "A tow at the lower entrance cannot push the wreck ahead (%.2f to %.2f)" % [start, load.distance])


func _wrecks() -> void:
	for grade in 2:
		var g := Game.new(1)
		var load := _wreck(g, grade, 10.0)
		var picker := _car(g, "s", 1 - grade, 9.0)
		g._move()
		_check(load.owner < 0 and picker.velocity == picker.speed, "No remote hooks or wreck slows across grades")
		g.enemies.clear()
		var boss := _car(g, "X", 1 - grade, 9.99)
		g._move()
		_check(not boss.warning and g.wrecks.size() == 1, "A wreck on another approach cannot trigger a charge or crush")
		g.enemies.clear()
		_car(g, "c", grade, 9.99)
		g._move()
		_check(g.wrecks.is_empty() and g.pickups.crushed == 1, "A crossing on the correct grade crushes once")
		load = _wreck(g, grade, g.map.merge)
		var bike := _car(g, "b", 1 - grade, g.map.merge - 0.01)
		for i in 4: g._move()
		_check(load.value == Game.WRECK_BASE + Game.WRECK_STEP and load.passed.has(bike.id), "Both grades strip a shared wreck exactly once at the seam")


func _hook_and_drop() -> void:
	var g := Game.new(1)
	var m := g.map.merge
	var line := m - Traffic.THROAT
	var load := _wreck(g, 0, m + 0.37)
	var picker := _car(g, "s", 1, m - 0.9)
	var bowser := _car(g, "h", 0, line)
	for i in 120: g._move()
	_check(picker.hook == load.id and load.owner == picker.id and bowser.distance == line, "A shared wreck can be hooked from either grade and blocks admission")
	for i in 48: g._move()
	_check(load.hooked and load.grade == 1 and load.distance < m and picker.distance > m, "The tow follows its Picker's grade while the cable spans the junction")
	_check(bowser.distance == line and bowser.jammed, "Neither a stalled hook nor its trailer allows clipping")
	g.phase = "wave"
	_check(g.use_spill(Vector2(picker.x, picker.z)) and load.owner == -1 and not load.hooked, "Water cuts the tow inside the merge")
	g.spill.clear()
	for i in 120: g._move()
	_check(bowser.distance > m and g.wrecks.size() == 1 and load.value == Game.WRECK_BASE, "Released traffic cannot crush a dropped wreck on the other grade")
	_check(g.collect(load.id) and g.ledger.salvage == Game.WRECK_BASE, "The released wreck keeps its full value")


func _tow_to_exit() -> void:
	var g := Game.new(1)
	var finish: float = g._distances.back()
	_wreck(g, 0, finish - 3.5)
	var picker := _car(g, "s", 1, finish - 4.2)
	var water := g.water
	for i in 300: g._move()
	_check(g.wrecks.is_empty() and g.enemies.is_empty() and g.pickups.stolen == 1, "A cross-grade theft resolves once at the common exit")
	_check(g.water == water - picker.damage and g.ledger.salvage == 0, "The tow itself costs no extra water and pays no scrap")


func _pressure() -> void:
	var g := Game.new(1)
	var m := g.map.merge
	var load := _wreck(g, 0, m + 4.2)
	var picker := _car(g, "s", 1, m + 4.0)
	for i in 121: g._move()
	var boss := _car(g, "X", 0, picker.distance - Traffic.gap(g, g.convoy.X, picker))
	boss.rush = 3.0
	var bounded := true
	for i in 90:
		g._move()
		if picker.distance - load.distance > Traffic.TRAILER + 0.001 or boss.distance >= load.distance:
			bounded = false
	_check(picker.pushing and picker.velocity == boss.velocity, "A charge from either grade can shunt a shared tow")
	_check(bounded, "The cable stays taut even when a charge outruns normal reeling")


func _delay() -> void:
	var g := Game.new(1)
	var m := g.map.merge
	var load := _wreck(g, 0, m + 0.4)
	var picker := _car(g, "s", 0, m - 0.8)
	var buggy := _car(g, "r", 1, m - Traffic.THROAT)
	buggy.delay = Game.DELAY_LIMIT - Game.TICK * 0.5
	g._slow(buggy, 0.35, 10.0, g.towers[0])
	g._move()
	_check(buggy.delay == Game.DELAY_LIMIT and buggy.jammed and g.towers[0].braking == 0.0, "The gate spends the last delay budget without crediting the tower")
	g._kill(picker)
	g._move()
	_check(load.owner == -1 and buggy.velocity == buggy.speed and buggy.distance > m - Traffic.THROAT, "A kill releases the slot immediately and the exhausted vehicle ignores slows")
	for i in 100: g._move()
	_check(buggy.distance > m and buggy.delay == Game.DELAY_LIMIT and buggy.velocity == buggy.speed, "No new slow budget after joining the common lane")


func _stopped_tipper() -> void:
	var g := Game.new(1)
	var m := g.map.merge
	g.aim_fan(PI / 2.0)  # Aim away from both north-facing inlets.
	_wreck(g, 0, m + 0.4)
	var picker := _car(g, "s", 0, m - 0.8)
	var tipper := _car(g, "t", 1, m - Traffic.THROAT)
	for i in 45: g._move()
	_check(tipper.jammed and tipper.distance == m - Traffic.THROAT and g.dust.is_empty(), "A stopped tipper cannot keep shedding dust through its closed gate (%d clouds)" % g.dust.size())
	g._kill(picker)
	for i in 40: g._move()
	_check(tipper.distance > m - Traffic.THROAT and not g.dust.is_empty(), "Dust resumes when the tipper moves again")


func _shoulder() -> void:
	for grade in 2:
		var g := Game.new(1)
		var m := g.map.merge
		var truck := _car(g, "h", 1 - grade, m + 0.2)
		var bike := _car(g, "b", grade, m - 1.15)
		var jump := 0.0
		var held := true
		var passed := false
		for i in 240:
			var before := Vector2(bike.x, bike.z)
			g._move()
			if bike.distance >= m and bike.distance <= m+Traffic.SCALE_EXIT:
				held = held and bike.distance < truck.distance and bike.weave == 0.
			if bike.distance > truck.distance and bike.weave > .9:
				passed = true
			jump = maxf(jump, before.distance_to(Vector2(bike.x, bike.z)))
		_check(held, "Riders take the weighbridge in single file")
		_check(passed, "A rider can overtake an opposite-grade truck after clearing the deck")
		_check(jump < 0.3, "Grade %d shoulder must not teleport at the seam (max %.3f m in one tick)" % [grade, jump])


func _full_train() -> void:
	var g := Game.new(1, 2)
	g.wave = g.waves.size()
	g.water = 1000
	g.towers.clear()
	var count := g.remaining
	g.start_wave()
	var spaced := true
	var budget := true
	var exclusive := true
	var previous := {}
	for tick in 9000:
		g.step(Game.TICK)
		var leaders := {}
		var occupied := 0
		for e in g.enemies:
			if e.type == "kite": continue
			if e.distance > g.map.merge - Traffic.THROAT and e.distance < g.map.merge: occupied += 1
			if e.delay < previous.get(e.id, 0.0) or e.delay > Game.DELAY_LIMIT: budget = false
			previous[e.id] = e.delay
			var lane: int = (2 if e.distance >= g.map.merge else e.grade) + (3 if e.type == "bike" else 0)
			if leaders.has(lane) and leaders[lane].distance - e.distance < Game._gap(e, leaders[lane]) - 0.001:
				spaced = false
			leaders[lane] = e
		if occupied > 1: exclusive = false
		if g.phase != "wave": break
	_check(spaced and exclusive and budget, "Full Drought finale preserves both shoulder gaps, the single admission and each delay budget")
	_check(g.phase == "won" and g.final_leaks == count and not g.challenge_met(), "Every unopposed vehicle reaches the depot exactly once")

func _benches() -> void:
	var g := Game.new(1)
	var m := g.map
	_check(m.road[0].x < Game.VISIBLE_FROM and m.lower[0].x > -Game.VISIBLE_FROM, "The grades enter from opposite rims")
	for grade in 2:
		var lane := m.route(grade)
		var lengths := m.lengths(grade)
		var t := _car(g, "t", grade, lengths[0])
		_check(not Game._targetable("repeater",t) and not m.spill_site(lane[0]), "No targeting beyond the rim on grade %d" % grade)
		t.velocity = t.speed
		g._dust_step()
		_check(g.dust.is_empty(), "No dust emission beyond the rim")
		t.distance += 6.
		g._position(t)
		g._dust_step()
		_check(Game._targetable("repeater",t) and g.dust.size()==1, "A tipper crossing the rim is live and visible")
		g.enemies.clear()
		g.dust.clear()
	var vents: Array = m.rules.rake_sites(m)
	var fan := Vector2(g.fan.x,g.fan.z)
	for p in vents:
		_check(g.fan_covers(p,fan.angle_to_point(p)), "Every chalk valve is reachable")
	_check(not g.fan_covers(vents[1],fan.angle_to_point(vents[0])), "One grade can be cleared independently")
	for i in [0,1]:
		var from: Vector2 = m.sites[1] if i==0 else m.sites[5]
		var runs := 0
		var near := false
		for p in m.road:
			var hit := from.distance_to(p) <= 4.3
			if hit and not near: runs += 1
			near = hit
		_check(runs>=2,"A tower on terrace %d covers two separated passes" % (i+1))

	# Pull one load through both bends. The trailer must sample the
	# same arc even where two sections return to within sight.
	var load := _wreck(g,1,m.merge+9.)
	var picker := _car(g,"s",0,load.distance-.2)
	var bounded := true
	var previous: float = load.distance
	for i in 3000:
		g._move()
		if picker.distance > m.distances.back()-6.: break
		if absf(load.distance - previous) > .12: bounded=false
		previous = load.distance
		var gap := Vector2(picker.x,picker.z).distance_to(Vector2(load.x,load.z))
		if load.hooked and gap > Traffic.TRAILER+.11: bounded=false
	_check(bounded and load.hooked and picker.distance > m.distances.back()-6., "Both hairpins keep the same trailer on the road")
