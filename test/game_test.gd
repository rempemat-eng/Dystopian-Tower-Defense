extends SceneTree

const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var checks := 0
var failures := 0


func _initialize() -> void:
	quit(1) # A script error must not leave a headless run waiting or reporting success.
	_economy()
	_timing()
	_routes()
	_specialists()
	_salvage()
	_defeat()
	_campaign()
	print("Game simulation: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _economy() -> void:
	var g := Game.new()
	_check(g.water == 20 and g.towers.size() == 1, "Starting outpost and free tower")
	_check(not g.build(Map.start_site, "arc") and not g.can_build(Map.LAKE), "Occupied or underwater")
	_check(not g.can_build(Map.routes[1][19]) and not g.can_build(Map.DEPOT), "Road and scenery")
	var near: Vector2 = Map.start_site + Vector2(2, 0)
	_check(Map.buildable(near) and not g.can_build(near), "Reject sites too close to another tower")
	var pos: Vector2 = Map.start_site + Vector2(2.11, 0)
	_check(not g.build(pos, "unknown") and g.scrap == 160, "Rejected orders cost nothing")
	_check(g.build(pos, "mortar") and g.scrap == 40, "Build at arbitrary ground coordinates")
	_check(not g.upgrade(2) and not g.build(Map.sites[1], "repeater"), "No overdraft")
	var refund: int = Game.stats("mortar", 1).refund
	_check(g.sell(2) and g.scrap == 40 + refund and not g.sell(2), "One refund per tower")
	_check(not g.upgrade(1, 2) and g.upgrade(1, 1), "Valid branch required")
	g.start_wave()
	g.step(60)
	_check(g.upgrade(1) and g.tower_at(1).branch == 1, "Top upgrade keeps specialization")
	_check(not g.upgrade(1) and g.tower_at(1).upgrade_cost == 0, "Level cap")
	g.sell(1)
	_check(g.build(pos, "arc") and g.tower_at(2).is_empty() and g.tower_at(3).type == "arc",
		"Rebuilding never reuses old IDs")


func _timing() -> void:
	var a := Game.new()
	var b := Game.new()
	var boosted := Game.new()
	for g in [a, b, boosted]:
		g.wave = 2 # The first buggy survives long enough to measure both firing rates.
		_check(not g.boost() and g.start_wave() and not g.start_wave(), "Wave state transitions")
		_check(g.build(Map.sites[1], "repeater"), "Player can reinforce during play")
	_check(boosted.boost() and not boosted.boost(), "One boost per wave")
	for i in 150:
		a.step(1.0 / 30)
		b.step(1.0 / 60)
		b.step(1.0 / 60)
		boosted.step(1.0 / 30)
	_check(a.events == b.events and a.enemies == b.enemies, "Deterministic across frame rates")
	_check(boosted.overdrive == 0 and not boosted.charged, "Boost expires after five seconds")
	var shot := func(event): return event.kind == "shot"
	_check(boosted.events.filter(shot).size() > a.events.filter(shot).size(), "Extra boost shots")
	boosted.step(60)
	_check(boosted.phase == "build" and boosted.wave == 3 and boosted.charged, "Boost recharges")


func _routes() -> void:
	var g := Game.new()
	g.sell(1)
	_check(g.switch_lane() and g.switch_lane() and g.switch_lane(), "Switch freely while building")
	g.start_wave()
	for i in 600:
		g.step(Game.TICK)
		if g.enemies[0].lane == 1:
			break
	var leader := g.enemies[0]
	var follower := g.enemies[1]
	_check(leader.lane == 1 and follower.lane == -1, "Vehicles commit at the fork")
	_check(g.switch_lane() and not g.switch_lane(), "Switch starts cooldown")
	for i in 239:
		g.step(Game.TICK)
	_check(not g.switch_lane() and leader.lane == 1 and follower.lane == 0, "No mid-lane rerouting")
	_check(follower.distance > leader.distance, "Furnace traffic can pass slower flood traffic")
	g.step(Game.TICK)
	_check(g.switch_lane(), "Switch unlocks after four seconds")
	g.step(60)
	_check(g.phase == "build" and g.switch_cd == 0, "Both lanes rejoin and finish")
	g = Game.new()
	g.sell(1)
	g.build(Map.sites[5], "mortar")
	g.start_wave()
	g.step(60)
	_check(g.events.any(func(e): return e.kind == "kill" and e.value == Game.CONVOY.b.reward + 4),
		"Furnace adds scrap for kills on the split")


# Isolate the first volley against a known formation for each specialization.
func _first_volley(type: String, branch: int, wave := 2) -> Game:
	var g := Game.new()
	g.wave = wave
	g.sell(1)
	g.build(Map.sites[1], type)
	if branch != -1:
		g.scrap = g.tower_at(2).upgrade_cost
		_check(g.upgrade(2, branch), "Upgrade %s, branch %d" % [type, branch])
	g.start_wave()
	for i in 600:
		g.step(Game.TICK)
		if not g.events.is_empty():
			break
	return g


func _specialists() -> void:
	var g := _first_volley("mortar", -1)
	var damaged := g.enemies.filter(func(e): return e.hp < e.max_hp)
	_check(g.events.size() == 1 and damaged.size() >= 2, "One mortar shot hits multiple vehicles")
	g = _first_volley("mortar", 0)
	_check(g.enemies.any(func(e): return e.id == 1), "Shockwave damages but does not eliminate the lead buggy")
	g = _first_volley("mortar", 1)
	_check(not g.enemies.any(func(e): return e.id == 1), "Direct-hit bonus finishes the buggy")
	g = _first_volley("arc", 0)
	_check(g.enemies.filter(func(e): return e.slow > 0).size() == 2, "Arc jumps between vehicles")
	g = _first_volley("arc", 1)
	_check(g.enemies.front().drag == 0.25, "Deep freeze slows by 75%")
	g = _first_volley("winch", 0)
	_check(g.enemies.front().marked == 5, "Recycler increases scrap marks")
	g = _first_volley("winch", 1)
	_check(g.enemies.front().marked == 2 and g.enemies.front().drag == 0.4, "Lockjaw trades scrap for slow")
	g = _first_volley("flare", 0)
	var before: int = g.enemies.front().hp
	g.step(0.2)
	_check(before - g.enemies.front().hp > g.towers[0].damage, "Beam gains damage on sustained focus")
	g = _first_volley("flare", 1)
	var target: Dictionary = g.enemies.front()
	_check(target.max_hp - target.hp == 2 * g.towers[0].damage, "Sunrise starts focused")
	g = _first_volley("repeater", 0, 9)
	var rate: float = g.towers[0].rate
	g = _first_volley("repeater", 1, 9)
	target = g.enemies.front()
	_check(rate > g.towers[0].rate and target.max_hp - target.hp == 2 * g.towers[0].damage,
		"Repeater specializes in speed or anti-air")
	g = _first_volley("arc", 1, 9)
	_check(g.enemies.front().type == "kite" and not g.enemies.front().slow, "Kites resist slow")
	g = _first_volley("mortar", -1, 9)
	_check(not g.events[0].flying and g.enemies[0].hp == g.enemies[0].max_hp, "Mortar cannot hit kites")
	g = Game.new()
	g.sell(1)
	g.wave = 5
	g.start_wave()
	g.step(3.2)
	target = g.enemies[0]
	_check(target.burrowed and not Game._targetable("arc", target) and Game._targetable("mortar", target),
		"Only mortars reach burrowed crawlers")
	g.step(1.5)
	_check(not target.burrowed, "Crawler resurfaces")


func _first_wreck(wave: int) -> Game:
	var g := Game.new()
	g.wave = wave
	g.build(Map.sites[1], "repeater")
	g.upgrade(1)
	g.start_wave()
	for i in 1800:
		g.step(Game.TICK)
		if not g.wrecks.is_empty():
			break
	_check(g.wrecks.size() == 1, "Destroyed hauler leaves a wreck")
	g.sell(1)
	g.sell(2)
	return g


func _salvage() -> void:
	var cleared := _first_wreck(2)
	var blocked := _first_wreck(2)
	var id: int = cleared.wrecks.front().id
	var before := cleared.scrap
	_check(cleared.collect(id) and not cleared.collect(id), "Wreck pays once")
	_check(cleared.scrap == before + 30 and cleared.wrecks.is_empty(), "Manual salvage pays full value")
	for i in 60:
		cleared.step(Game.TICK)
		blocked.step(Game.TICK)
	_check(cleared.enemies.front().distance > blocked.enemies.front().distance, "Wreck slows the queue")
	for i in 420:
		blocked.step(Game.TICK)
	_check(blocked.wrecks.is_empty() and blocked.scrap == before + 15, "Eight seconds pays half")
	var stolen := _first_wreck(3)
	before = stolen.scrap
	stolen.step(1)
	_check(stolen.wrecks.is_empty() and stolen.scrap == before and stolen.events.back().kind == "theft",
		"Scrapper steals unattended wrecks")


func _defeat() -> void:
	var g := Game.new()
	g.sell(1)
	g.start_wave()
	g.step(60)
	_check(g.water < 20 and g.phase == "build", "Escaped vehicles cost water")
	g.start_wave()
	g.step(60)
	_check(g.phase == "lost" and g.water == 0, "An undefended outpost falls")
	_check(not g.start_wave() and not g.build(Map.start_site, "repeater"), "Defeat is terminal")


func _campaign() -> void:
	# Spend only earned scrap. Strings indicate new tower types, numbers indicate branches.
	var g := Game.new()
	var orders := [
		[2, "repeater"], [3, "arc"], [5, "mortar"], [8, "flare"], [6, "mortar"],
		[9, "repeater"], [7, "arc"], [1, 1], [2, 0], [4, "flare"], [3, 1],
		[4, 1], [5, 1], [6, 1], [7, 0], [8, 0], [9, 1]
	]
	for wave in range(1, 11):
		while not orders.is_empty():
			var order: Array = orders.front()
			if order[1] is String:
				if not g.build(Map.sites[order[0]], order[1]):
					break
			elif not g.upgrade(order[0], order[1]):
				break
			orders.pop_front()
		var incoming := g.remaining
		g.events.clear()
		_check(g.wave == wave and g.start_wave(), "Start wave %d" % wave)
		g.step(90)
		var resolved := g.events.filter(func(e): return e.kind in ["kill", "leak"])
		_check(resolved.size() == incoming and g.enemies.is_empty(), "Resolve wave %d" % wave)
	_check(g.phase == "won" and g.water > 0 and g.remaining == 0, "Campaign can be won")
	_check(not g.start_wave() and not g.sell(1), "Victory is terminal")
