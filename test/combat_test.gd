extends SceneTree
## Isolate decisions within range of one tower. Game supplies real enemy and
## refit state. Deliberate geometry below avoids coupling tests to wave order.
const Game = preload("res://src/game.gd")
var g: Game
var tower: Dictionary
var checks := 0
var failed := 0


func _initialize() -> void:
	quit(1)
	_priority()
	_snapshots()
	_ratchet()
	_spark()
	_stovepipe()
	_cover()
	_tow_hook()
	_burning_glass()
	_plates()
	print("Combat: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(what)


func setup(type: String, level := 1, branch := 0) -> void:
	g = Game.new()
	g.towers.clear()
	g._place(Vector2.ZERO, type)
	tower = g.towers[0]
	g.scrap = 10000
	for i in level - 1:
		g.upgrade(tower.id, branch)


func unit(key: String, x: float, hp := 1000) -> Dictionary:
	var enemy := g._make_enemy(Game.CONVOY[key], hp)
	enemy.x = x
	enemy.z = 0.0
	enemy.distance = 100.0 - enemy.id
	return enemy


func shoot() -> void:
	tower.cooldown = 0.0
	g._shoot(tower)


func _priority() -> void:
	setup("repeater")
	var lead := unit("r", 0.5, 90)
	var large := unit("h", 1.2, 140)
	var small := unit("b", 2.8, 40)
	var last := unit("s", tower.range, 78)
	var outside := unit("X", tower.range + 0.01, 800)
	var buried := unit("c", 2.0, 1)
	buried.burrowed = true
	var expected := {"first": lead, "last": last, "strongest": large, "weakest": small}
	for order in expected:
		check(g.set_priority(tower.id, order) and g._target(tower).id == expected[order].id,
			"Priority %s excludes buried and distant vehicles" % order)
	check(not g.set_priority(tower.id, "random") and tower.priority == "weakest" and not g.set_priority(-1, "last"),
		"Reject invalid choices and unavailable towers without mutation")
	large.hp = 19
	check(g._target(tower).id == large.id, "Weakest uses current HP")
	g.set_priority(tower.id, "strongest")
	check(g._target(tower).id == lead.id, "Strongest uses current HP")
	last.hp = lead.hp
	check(g._target(tower).id == lead.id, "HP ties favor the front")
	g.upgrade(tower.id, 1)
	check(tower.priority == "strongest", "Refit preserves target order")
	g._place(Vector2(0, 3), "arc")
	check(g.towers.back().priority == "first", "Priority is local to one tower")
	g.phase = "won"
	check(not g.set_priority(tower.id, "first"), "No orders after victory")
	for type in Game.TYPES:
		check(Game._targetable(type, unit("k", 2.0)) == (type != "mortar"), "Air target rules for " + type)
		check(Game._targetable(type, buried) == (type == "mortar"), "Soft ground cover against " + type)
		outside.x = Game.VISIBLE_FROM - 0.01
		check(not Game._targetable(type, outside), "Viewport gate for " + type)


func _snapshots() -> void:
	var names := {}
	for type in Game.TYPES:
		for branch in 2:
			var cap: Dictionary = Game.BRANCHES[type][branch]
			check(not names.has(cap.cap_name) and not cap.cap_description.is_empty(), "Distinct capstone " + cap.cap_name)
			names[cap.cap_name] = true
			for level in [1, 2, 3]:
				setup(type, level, branch)
				var victim := unit("r", tower.range)
				var hp: int = victim.hp
				shoot()
				var spec := Game.stats(type, level, branch)
				check(g.events.front().level == level and hp - victim.hp == spec.damage and spec.min_damage <= spec.damage and spec.max_damage >= spec.damage
					and is_equal_approx(tower.cooldown, 1.0 / spec.rate), "Live opening hit and cadence match %s level %s" % [type, level])


func _ratchet() -> void:
	setup("repeater", 2, 0)
	var target := unit("r", 1.0)
	for i in 4:
		shoot()
	check(g.events.size() == 4 and is_equal_approx(tower.rate, 1.25 * Game.stats("repeater", 2, 1).rate),
		"Redline accelerates, no extra hit at level two")
	setup("repeater", 3, 0)
	target = unit("r", 1.0)
	for i in 8:
		shoot()
	check(1000 - target.hp == tower.damage * 10 and g.events[4].extra == "repeat" and g.events[9].extra == "repeat",
		"Double clutch repeats every fourth shot")
	tower.shots = 3
	target.hp = 1
	shoot()
	check(g.events.back().kind == "kill" and g.ledger.bounty == target.reward, "Double clutch never strikes or pays a dead target twice")
	setup("repeater", 3, 1)
	var ground := unit("r", 0.1)
	var air := unit("k", 2.2)
	var other_air := unit("k", 1.5)
	var deep := unit("c", 2.1)
	deep.burrowed = true
	var far := unit("r", 4.61)
	g.set_priority(tower.id, "last")
	shoot()
	check(other_air.hp == 1000 - tower.damage * 2 and air.hp == 1000 and ground.hp == 1000,
		"Sky dish applies priority within Gliders and doubles only aerial damage")
	other_air.hp = 2
	shoot()
	check(ground.hp == 1000 - tower.damage and air.hp == 1000 and deep.hp == 1000 and far.hp == 1000,
		"Downwash triggers on Glider kill and hits nearby surface targets only")
	air.x = tower.range + 0.01
	shoot()
	check(far.hp == 1000 - tower.damage, "Ground fallback in expanded Sky dish reach")


func _spark() -> void:
	setup("arc")
	var victim := unit("r", 0.0)
	shoot()
	check(victim.drag == 0.5 and victim.slow == 1.6, "Stock Spark gap halves ground speed")
	for level in [2, 3]:
		setup("arc", level, 0)
		var first := unit("r", 1.0)
		var second := unit("r", 4.0, 1)
		var third := unit("b", 7.0)
		var fourth := unit("r", 7.1)
		shoot()
		check(first.drag == 0.7 and first.slow == 1.6 and first.hp == 1000 - tower.damage,
			"Twin posts trades slow strength for multi-target damage")
		check(second.hp <= 0 and third.hp == (1000 - tower.damage if level == 3 else 1000) and fourth.hp == 1000,
			"Bus bar can continue from a destroyed link to a third vehicle")
		if level == 3:
			check(g.events.back().x == second.x and g.events.back().tx == third.x, "Bus bar originates at the second hit")
	setup("arc", 3, 0)
	var first := unit("r", 1.0)
	var near := unit("k", 2.0)
	var far := unit("r", 5.01)
	shoot()
	check(first.hp == near.hp and far.hp == 1000 and near.slow == 0, "No bounce back, no leaps over 3 m, no airborne slow")
	setup("arc", 3, 1)
	first = unit("r", 1.0)
	near = unit("b", 3.4)
	far = unit("r", 3.41)
	shoot()
	check(first.drag == 0.35 and first.slow == 2.6 and near.slow == 0, "Cold start focuses on a lone target")
	first.jammed = true
	shoot()
	check(near.drag == 0.5 and near.slow == 1.0 and near.hp == 1000 and far.slow == 0, "Black ice spreads braking only from a jam")


func _stovepipe() -> void:
	setup("mortar", 2, 0)
	var lead := unit("r", 0.0)
	var second := unit("r", 3.5)
	var far := unit("r", 3.65)
	var air := unit("k", 0.4)
	second.jammed = true
	shoot()
	check(lead.hp == 1000 - 80 and second.hp == 1000 - 108 and far.hp == 1000 and air.hp == 1000,
		"Bell mouth uses a 3.6 m radius and the +35% bonus is per jammed victim")
	check(second.slow == 0, "Rumble strip not active until level three")
	g.upgrade(tower.id)
	shoot()
	check(lead.drag == 0.7 and second.drag == 0.7 and second.slow == 1.0 and far.slow == 0 and air.slow == 0,
		"Rumble strip slows the primary and splash victims inside the blast")
	setup("mortar", 2, 1)
	lead = unit("r", 1.0)
	second = unit("c", 3.0)
	second.burrowed = true
	far = unit("r", 3.41)
	lead.jammed = true
	shoot()
	check(lead.hp == 1000 - 216 and second.hp == 1000 - 40 and far.hp == 1000 and second.exposed == 0,
		"Peep sight doubles the direct hit before congestion and halves splash within 2.4 m")
	g.upgrade(tower.id)
	shoot()
	check(second.hp == 1000 - 40 - 66, "Core drill keeps half splash damage")
	check(second.exposed == 1.5 and Game._targetable("repeater", second) and Game._targetable("flare", second),
		"Core drill reveals buried Augers in the blast")
	second.exposed = 0
	check(not Game._targetable("repeater", second), "Expiry restores soft ground cover")


func _cover() -> void:
	for branch in 2:
		setup("mortar", 3, branch)
		var pump: Vector2 = g.map.SCENERY[3][1]
		tower.x = pump.x - 1.9
		tower.z = pump.y
		var lead := unit("r", pump.x + 1.9)
		var inside := unit("c", lead.x + tower.radius * 0.5 - 0.01)
		var edge := unit("c", lead.x + tower.radius * 0.5 + 0.01)
		for vehicle in g.enemies:
			vehicle.z = pump.y
			vehicle.burrowed = vehicle.type == "crawler"
		shoot()
		check(lead.hp == 1000 - tower.damage and inside.hp < 1000 and edge.hp == 1000,
			"Blind lob still lands but only hits within half radius")
		check(g.events.front().radius == tower.radius * 0.5 and not edge.slow and not edge.exposed,
			"Blast ring, slow and reveal all obey the cover boundary")
		tower.z -= 2.0
		for vehicle in g.enemies:
			vehicle.z -= 2.0
		shoot()
		check(edge.hp < 1000 and (edge.exposed > 0 if branch == 1 else edge.slow > 0),
			"Clear bearing restores both collateral damage and capstone reach")


func _tow_hook() -> void:
	setup("winch", 3, 0)
	var runner := unit("b", 0.5)
	var glider := unit("k", 1.0)
	var buggy := unit("r", 1.5)
	var scavenger := unit("s", 1.75)
	var tanker := unit("h", 2.0)
	var auger := unit("c", 3.0)
	shoot()
	check(tanker.hp < 1000 and tanker.marked == 2 and auger.marked == 0 and auger.hp == 1000 and tanker.sorted_load,
		"Mark priority and Sorting tray favor heavy vehicles")
	check(buggy.marked == 0 and scavenger.marked == 0 and glider.marked == 0 and runner.marked == 0,
		"Sorting tray never marks lighter targets")
	shoot()
	check(auger.marked==2 and not auger.has("sorted_load"),"Heavy mark without a second prepaid wreck")
	shoot()
	check(runner.hp < 1000 and runner.marked == 0 and runner.drag == 0.7, "Runners can be hit and slowed but never marked")
	g.enemies.erase(runner)
	shoot()
	check(glider.hp < 1000 and glider.marked == 0 and glider.slow == 0, "Gliders take Tow hook damage without marks or slow")
	for key in Game.CONVOY:
		for branch in [-1, 0, 1]:
			setup("winch", 1 if branch == -1 else 2, branch)
			unit(key, 0.5, 1)
			shoot()
			var expected := 2 if branch == 0 else 1
			if key not in ["h", "c", "X"]:
				expected = 0
			check(g.ledger.tags == expected, "Kill mark payout for %s, branch %d" % [key, branch])
	setup("winch")
	var lead := unit("h", 1.0)
	shoot()
	check(lead.marked == 1 and lead.drag == 0.7 and lead.slow == 1.0, "Stock Tow hook grants +1 and brakes ground targets")
	g.upgrade(tower.id, 0)
	var nearby := unit("c", 3.5)
	var far := unit("X", 4.1)
	shoot()
	check(lead.marked == 2 and nearby.marked == 0, "Parts bin improves the original mark once")
	g.upgrade(tower.id)
	shoot()
	check(nearby.marked == 2 and far.marked == 0 and far.hp == 1000, "Sorting tray only tags the struck vehicle")
	shoot()
	check(lead.marked == 2 and nearby.marked == 2, "Marks do not grow beyond the cap")
	setup("winch", 3, 0)
	lead = unit("h", 1.0)
	far = unit("c", 4.01)
	shoot()
	check(far.marked == 0, "No chain from the tray")
	g._hit(tower,lead,1500,false)
	check(g.wrecks[0].value==Game.WRECK_BASE+2*Game.WRECK_STEP and not g.ledger.salvage,"Sorted wreck starts with two paid crossings, still at risk")
	var w:=g.wrecks[0]
	check(g.collect(w.id) and g.ledger.salvage==30,"Take the sorted payout once")
	setup("winch",3,0)
	unit("h",1.0,1)
	shoot()
	check(g.wrecks[0].value==30,"A killing shot can also sort a Bowser")
	setup("winch", 2, 1)
	lead = unit("c", 0.5)
	lead.marked = 2
	shoot()
	check(lead.marked == 2, "Vice grip preserves an existing Parts bin mark")
	for hooked in [false, true]:
		setup("winch", 3, 1)
		lead = unit("h", 0.5)
		var picker := unit("s", 1.0)
		g._kill(g._make_enemy(Game.CONVOY.h, 1))
		var wreck := g.wrecks[0]
		wreck.value = Game.WRECK_BASE + Game.WRECK_STEP
		g._start_hook(picker, wreck)
		if hooked:
			picker.hook = -1
			picker.tow = wreck.id
			wreck.hooked = true
		shoot()
		check(picker.hook == -1 and picker.tow == -1 and not wreck.hooked and wreck.owner == -1 and wreck.value == Game.WRECK_BASE + Game.WRECK_STEP,
			"Cable shear breaks both hook and tow, preserving salvage")
		check(lead.hp == 1000 and picker.marked == 0 and picker.drag == 0.4 and picker.slow == 2.0,
			"Cable shear favors attached Pickers over unmarked heavies without granting a Picker mark")
		check(g.collect(wreck.id) and g.ledger.salvage == Game.WRECK_BASE + Game.WRECK_STEP, "Released load becomes collectible")


func _burning_glass() -> void:
	setup("flare")
	var victim := unit("r", 1.0)
	for i in 9:
		shoot()
	var hp: int = victim.hp
	shoot()
	check(hp - victim.hp == tower.base_damage * 2, "Stock heat stops at 2x")
	for level in [2, 3]:
		var totals := []
		for branch in 2:
			setup("flare", level, branch)
			victim = unit("r", 1.0)
			var neighbor := unit("r", 3.8)
			var running := []
			for shot in 6:
				shoot()
				running.append(1000 - victim.hp)
				if shot == 4:
					check(neighbor.hp == 1000, "No early fork before full heat")
			totals.append(running)
			var fork: bool = level == 3 and branch == 0
			check(neighbor.hp == (1000 - roundi(tower.max_damage * 0.5) if fork else 1000),
				"Only Split lens forks half damage to a nearby target at full heat")
			if branch == 1:
				check(victim.slow == (0.8 if level == 3 else 0.0), "Flashbulb applies on the first strike at level three")
		for shot in 6:
			check((totals[1][shot] > totals[0][shot]) if shot < 4 else (totals[0][shot] > totals[1][shot]),
				"Petal array overtakes First light at the fifth consecutive strike")
	setup("flare", 3, 1)
	var first := unit("r", 1.0)
	var second := unit("b", 2.0)
	shoot()
	first.slow = 0.0
	first.slows.clear()
	first.drag = 1.0
	g.set_priority(tower.id, "last")
	shoot()
	g.set_priority(tower.id, "first")
	shoot()
	check(first.hp == 1000 - tower.damage - tower.min_damage and second.hp == 1000 - tower.damage and first.slow == 0,
		"Switching back cannot reclaim the opener or flash on an old target")
	g._place(Vector2.ZERO, "flare")
	tower = g.towers.back()
	g.upgrade(tower.id, 1)
	g.upgrade(tower.id)
	shoot()
	check(first.hp == 1000 - 2 * tower.damage - tower.min_damage and first.slow == 0.8,
		"Another First light gets its own opener and ground flash")
	first.x = tower.range + 0.01
	check(g._target(tower).id == second.id, "An out-of-range heat lock yields")
	setup("flare", 3, 0)
	first = unit("r", 1.0, 60)
	second = unit("r", 1.5, 50)
	g.set_priority(tower.id, "strongest")
	shoot()
	check(g._target(tower).id == first.id and first.hp < second.hp, "Heat lock survives changes in enemy HP rank")
	first.burrowed = true
	shoot()
	check(tower.lock == second.id and tower.focus == 0, "Burrowing breaks a lock and resets the ramp")


func _plates() -> void:
	setup("mortar", 3, 1)
	var boss := unit("X", 1.0)
	boss.armor = 2
	boss.jammed = true
	for i in 2:
		shoot()
		check(boss.hp == 1000 and boss.armor == 1 - i and g.events.back().kind == "plate",
			"A scrap plate absorbs the entire hit and gives a break cue")
	shoot()
	check(boss.hp == 1000 - tower.max_damage and boss.armor == 0, "Unarmored Toll collector takes the jam bonus")
