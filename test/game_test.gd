extends SceneTree

const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var checks := 0
var failures := 0


func _initialize() -> void:
	quit(1) # A script error must not leave a headless run waiting or reporting success.
	_economy()
	_timing()
	_traffic()
	_edge_targets()
	_specialists()
	_overlapping_slows()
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


func _ledger_matches(g: Game) -> bool:
	var l := g.ledger
	return g.scrap == Game.START_SCRAP + l.bounty + l.tags + l.salvage + l.waves + l.sales - l.spent


func _economy() -> void:
	var g := Game.new()
	_check(g.water == 20 and g.towers.size() == 1, "Starting outpost and free tower")
	_check(not g.build(Map.start_site, "arc") and not g.can_build(Map.LAKE), "Occupied or underwater")
	_check(not g.can_build(Map.road[19]) and not g.can_build(Map.DEPOT), "Road and scenery")
	var near: Vector2 = Map.start_site + Vector2(2, 0)
	_check(Map.buildable(near) and not g.can_build(near), "Reject sites too close to another tower")
	var pos: Vector2 = Map.start_site + Vector2(2.05, 0)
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
	_check(_ledger_matches(g) and g.ledger.sales > 0 and g.ledger.spent > 0, "Purchases, upgrades and sales reconcile")
	g = Game.new()
	g.build(Map.sites[2], "winch")
	g.start_wave()
	g.step(60)
	_check(g.ledger.tags > 0 and g.ledger.bounty > 0 and _ledger_matches(g), "Tag bonuses are separate from bounties")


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


func _edge_targets() -> void:
	# The second hauler is inside the blast but still outside the viewport.
	for type in ["mortar", "arc"]:
		var g := Game.new()
		g.sell(1)
		g.wave = 8
		_check(g.build(Vector2(-17.25, -2.65), type), "Place tower near entry")
		g.scrap = g.tower_at(2).upgrade_cost
		g.upgrade(2)
		g.start_wave()
		for frame in 120:
			g.step(Game.TICK)
			if g.events:
				break
		_check(g.events.size() == 1 and g.events[0].tx >= -19.25, "No offscreen primary hit")
		_check(g.enemies[1].x < -19.25 and g.enemies[1].hp == g.enemies[1].max_hp,
			"No offscreen splash or jump")
		var tower := g.towers[0]
		var remaining: float = tower.cooldown * tower.rate
		g.scrap = tower.upgrade_cost
		g.upgrade(tower.id)
		_check(is_equal_approx(tower.cooldown * tower.rate, remaining), "Upgrade keeps relative reload progress")


func _traffic() -> void:
	var g := Game.new()
	g.sell(1)
	g.wave = 6
	g.start_wave()
	var queue_ok := true
	var previous := {}
	for tick in 1200:
		g.step(Game.TICK)
		var ahead := {}
		for enemy in g.enemies:
			if enemy.type == "kite":
				continue
			if not ahead.is_empty() and ahead.distance - enemy.distance < Game._gap(ahead, enemy) - 0.000001:
				queue_ok = false
			if enemy.distance < previous.get(enemy.id, 0.0):
				queue_ok = false
			previous[enemy.id] = enemy.distance
			ahead = enemy
	_check(queue_ok, "Ground vehicles neither overlap nor move backwards")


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
	_check(g.enemies.any(func(e): return e.id == 1), "Bell mouth damages but does not eliminate the lead buggy")
	g = _first_volley("mortar", 1)
	_check(not g.enemies.any(func(e): return e.id == 1), "Direct-hit bonus finishes the buggy")
	g = _first_volley("arc", 0)
	_check(g.enemies.filter(func(e): return e.slow > 0).size() == 2, "Arc jumps between vehicles")
	var jump := g.events[1]
	_check(jump.jump and jump.x == g.events[0].tx and jump.z == g.events[0].tz,
		"Chain starts at the first vehicle")
	g = _first_volley("arc", 1)
	_check(g.enemies.front().drag == 0.35, "Cold start slows by 65%")
	g = _first_volley("winch", 0)
	_check(g.enemies.front().marked == 4, "Parts bin increases scrap marks")
	g = _first_volley("winch", 1)
	_check(g.enemies.front().marked == 2 and g.enemies.front().drag == 0.4, "Vice grip trades scrap for slow")
	g = _first_volley("flare", 0)
	var before: int = g.enemies.front().hp
	g.step(0.2)
	_check(before - g.enemies.front().hp > g.towers[0].damage, "Beam gains damage on sustained focus")
	g = _first_volley("flare", 1)
	var target: Dictionary = g.enemies.front()
	_check(target.max_hp - target.hp == g.towers[0].damage and g.towers[0].damage == 2 * g.towers[0].base_damage, "First light starts focused")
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
	_check(cleared.scrap == before + 24 and cleared.wrecks.is_empty(), "Manual salvage pays full value")
	for i in 70:
		cleared.step(Game.TICK)
		blocked.step(Game.TICK)
	_check(cleared.enemies.front().distance > blocked.enemies.front().distance, "Wreck slows the queue")
	_check(blocked.wrecks[0].value == 28 and blocked.scrap == before, "First crossing increases value without paying yet")
	for i in 410:
		blocked.step(Game.TICK)
	var totals := blocked.events.filter(func(e): return e.kind == "strip").map(func(e): return e.value)
	_check(totals == [28, 32, 36, 40, 44], "One increase per passing vehicle up to the cap")
	_check(_ledger_matches(cleared) and _ledger_matches(blocked), "Both salvage timings reconcile")
	_check(blocked.wrecks.is_empty() and blocked.scrap == before + 12, "Eight seconds pays half")
	var grown := _first_wreck(2)
	grown.step(7.0)
	_check(grown.collect(grown.wrecks[0].id) and grown.ledger.salvage == 44, "Manual collection credits the grown amount")
	var flying := _first_wreck(2)
	flying.enemies.front().type = "kite"
	flying.step(0.75)
	_check(flying.wrecks[0].value == 24 and flying.enemies.front().distance > flying.wrecks[0].distance,
		"Flying traffic cannot strip wrecks")
	var stolen := _first_wreck(3)
	before = stolen.scrap
	stolen.step(1)
	_check(stolen.wrecks.is_empty() and stolen.scrap == before and stolen.events.back().kind == "theft",
		"Scrapper steals unattended wrecks")
	_check(stolen.ledger.salvage == 0, "No income from theft")
	for final in [false, true]:
		var ending := _first_wreck(2)
		# End immediately after a final kill, with a fresh wreck still on the road.
		ending.wave = Game.WAVES.size() if final else 2
		ending._cursor = Game.WAVES[ending.wave - 1].formation.length()
		ending.enemies.clear()
		ending.step(Game.TICK)
		_check(ending.wrecks.is_empty() and ending.ledger.salvage == 12 and _ledger_matches(ending),
			"Outstanding wrecks settle even on victory")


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
		_check(_ledger_matches(g) and g.wrecks.is_empty(), "Wave %d closes with no unsettled scrap" % wave)
		var resolved := g.events.filter(func(e): return e.kind in ["kill", "leak"])
		_check(resolved.size() == incoming and g.enemies.is_empty(), "Resolve wave %d" % wave)
	_check(g.phase == "won" and g.water > 0 and g.remaining == 0, "Campaign can be won")
	_check(not g.start_wave() and not g.sell(1), "Victory is terminal")

func _overlapping_slows() -> void:
	for order in [true,false]:
		var enemy := {"type":"bike","slows":{},"slow":0.0,"drag":1.0}
		if order: Game._slow(enemy,0.7,1.0)
		Game._slow(enemy,0.35,0.25)
		if not order: Game._slow(enemy,0.7,1.0)
		_check(enemy.drag == 0.35 and enemy.slow == 0.25, "Only the strongest slow applies")
		for tick in 15: Game._decay_slows(enemy)
		_check(enemy.drag == 0.7 and is_equal_approx(enemy.slow,0.75), "Weaker slow continues for its remaining duration")
		for tick in 45: Game._decay_slows(enemy)
		_check(enemy.slow == 0 and enemy.drag == 1 and enemy.slows.is_empty(), "Expiry restores normal speed")
