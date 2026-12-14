extends SceneTree

const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var checks := 0
var failed := 0


func _initialize() -> void:
	quit(1)
	_market()
	_locks()
	_unreinforced()
	_campaign()
	print("Stress: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)


func _market() -> void:
	# Buying both improvements and selling should never create money.
	for type in Game.TYPES:
		for branch in 2:
			var g := Game.new()
			var total: int = Game.TYPES[type].cost + Game.PRICES[type][0] + Game.PRICES[type][1]
			g.scrap = total
			_check(g.build(Map.sites[1], type) and g.upgrade(2, branch) and g.upgrade(2),
				"Both advertised upgrades affordable for %s branch %d" % [type, branch])
			_check(g.scrap == 0 and g.ledger.spent == total and g.tower_at(2).branch == branch,
				"Exact purchase price and choice preserved for %s branch %d" % [type, branch])
			var returned := floori(total * 0.65)
			_check(g.sell(2) and not g.upgrade(2) and not g.sell(2) and g.ledger.sales == returned
				and g.scrap == returned and returned < total, "Refund once at 65%% for %s" % type)


func _locks() -> void:
	var g := Game.new()
	g.sell(1)
	g.wave = 4
	g.start_wave()
	g.step(1.7)
	var lead := g.enemies[0]
	var glider := g.enemies[1]
	_check(lead.type == "buggy" and glider.type == "kite", "Mixed target fixture")
	var tower := {"x": lead.x, "z": lead.z, "range": 4.0, "type": "repeater", "branch": -1}
	_check(g._target(tower).id == lead.id, "Base tower prioritizes the front")
	tower.branch = 1
	_check(g._target(tower).id == glider.id, "Sky dish intentionally passes over the lead vehicle")
	tower.type = "flare"
	tower.lock = glider.id
	_check(g._target(tower).id == glider.id, "Beam retains a valid lock")
	tower.range = 0.1
	_check(g._target(tower).id == lead.id, "Out-of-range lock gives way to a valid target")
	tower.type = "winch"
	tower.range = 4.0
	lead.marked = 2
	_check(g._target(tower).id == glider.id, "Winch spreads its marks")
	tower.branch = 0
	_check(g._target(tower).id == lead.id, "Parts bin can improve existing marks")


func _unreinforced() -> void:
	# A player who leaves only the free tower in play should lose, and the
	# simulation must stop changing money or water once that happens.
	var g := Game.new()
	for wave in 3:
		if not g.start_wave():
			break
		g.step(90)
	_check(g.phase == "lost" and g.water == 0, "The starter cannot defend the depot indefinitely")
	var before := g.scrap
	var events := g.events.size()
	g.step(90)
	_check(not g.boost() and not g.sell(1) and before == g.scrap and g.events.size() == events,
		"Defeat freezes combat and purchases")


func _campaign() -> void:
	# Alternative to the ordinary campaign test: buy an income tower first,
	# collect wrecks during battle and time overdrive for the middle of a wave.
	var g := Game.new()
	var orders := [
		[2, "winch"], [3, "repeater"], [5, "mortar"], [6, "arc"], [8, "flare"],
		[1, 1], [2, 0], [3, 0], [4, 1], [5, 1],
		[9, "flare"], [4, "flare"], [7, "mortar"], [10, "repeater"],
		[1, 0], [2, 0], [3, 0], [4, 0], [8, 1], [9, 1]
	]
	var longest := 0.0
	var total := 0.0
	var peak := 0
	var seen := {}
	var bounty := 0
	var tags := 0
	var salvage := 0
	var units := 0
	for wave in range(1, Game.WAVES.size() + 1):
		while not orders.is_empty():
			var order: Array = orders.front()
			if order[1] is String:
				if not g.build(Map.sites[order[0]], order[1]):
					break
			elif not g.upgrade(order[0], order[1]):
				break
			orders.pop_front()
		var count := g.remaining
		units += count
		var bank := g.scrap
		var water := g.water
		var kills := 0
		var leaks := 0
		var movement_ok := true
		var shots_ok := true
		var count_ok := true
		var ticks := 0
		_check(g.start_wave() and g.wave == wave, "Start wave %d" % wave)
		while ticks < 450 and g.phase == "wave":
			if ticks == 40:
				_check(g.boost() and not g.boost(), "One boost in wave %d" % wave)
			for w in g.wrecks.duplicate():
				if w.value > Game.WRECK_BASE or w.time <= 3:
					g.collect(w.id)
			g.step(0.2)
			ticks += 1
			peak = maxi(peak, g.enemies.size())
			var ahead := INF
			for e in g.enemies:
				var last: float = seen.get(e.id, 0.0)
				if e.distance > ahead or e.distance < last or e.distance > last + 0.2 * e.speed + 0.00001:
					movement_ok = false
				seen[e.id] = e.distance
				ahead = e.distance
			for event in g.events:
				match event.kind:
					"kill":
						kills += 1
						bank += event.value
						bounty += event.value - event.tag_bonus
						tags += event.tag_bonus
					"salvage":
						bank += event.value
						salvage += event.value
					"leak":
						leaks += 1
						water -= event.value
					"shot":
						var tower := g.tower_at(event.tower_id)
						var distance := Vector2(event.x, event.z).distance_to(Vector2(event.tx, event.tz))
						var reach: float = 3.0 if event.jump else tower.range
						if distance > reach + 0.00001 or event.tx < Game.VISIBLE_FROM:
							shots_ok = false
						if tower.type != event.type or event.branch != tower.branch:
							shots_ok = false
						if event.flying and tower.type == "mortar":
							shots_ok = false
			if g.phase == "wave" and g.remaining + kills + leaks != count:
				count_ok = false
			g.events.clear()
		if g.phase == "build":
			bank += Game.CLEAR_BONUS
		_check(g.phase in ["build", "won"] and leaks + kills == count, "Resolve all vehicles in wave %d" % wave)
		_check(movement_ok, "Order, travel speed and forward motion in wave %d" % wave)
		_check(shots_ok, "Shot ownership, range and target type in wave %d" % wave)
		_check(count_ok, "Remaining count in wave %d" % wave)
		_check(bank == g.scrap and water == g.water, "Events agree with end balances in wave %d" % wave)
		longest = maxf(longest, 0.2 * ticks)
		total += 0.2 * ticks
		if g.phase != "build":
			break
	print("Campaign ran %.1fs, longest wave %.1fs, %d vehicles, %d peak, %d water left" % [
		total, longest, units, peak, g.water])
	_check(seen.size() == units, "Every incoming vehicle had a distinct identity")
	_check(bounty == g.ledger.bounty and tags == g.ledger.tags and salvage == g.ledger.salvage,
		"Combat events reconcile to each separate income category")
	_check(g.phase == "won" and g.ledger.tags > 0 and g.ledger.salvage > 0, "Win using both income sources")
