extends SceneTree
## Exercise a recovery crew through the real movement, pickup and combat
## callbacks. Reuse both existing roads independently of any new map.
const Game = preload("res://src/game.gd")
const Recovery = preload("res://src/rules/recovery.gd")
const Cut = preload("res://src/maps/limekiln.gd")
var checks := 0
var failed := 0


class Crew:
	extends "res://src/rules/road.gd"
	var rebuilds := 0

	func step(g) -> void:
		rebuilds += Recovery.step(g)

	func can_collect(g, wreck: Dictionary) -> bool:
		return not Recovery.reserved(g, wreck)

	func remove(g, enemy: Dictionary) -> void:
		Recovery.remove(g, enemy)


func _initialize() -> void:
	quit(1)
	_approach()
	_ownership()
	_spill()
	_rebuild()
	_simultaneous()
	_departure()
	_train()
	print("Recovery: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(detail)


func _road(mode := 1, junction := false) -> Game:
	var spec := (Cut.definition() if junction else Game.Map.Pass.definition()).duplicate(true)
	spec.rules = Crew
	spec.convoy.d = {"type": "flatbed", "name": "Test carrier", "hp": 102, "speed": 2.7,
		"length": 2.0, "reward": 5, "damage": 4}
	var g := Game.new(0, mode, 0, spec)
	g.wave = 4
	g.start_wave()
	return g


func _car(g: Game, code: String, at: float, grade := 0) -> Dictionary:
	var e := g._make_enemy(g.convoy[code], 50, grade)
	e.distance = at
	g._position(e)
	g.enemies.sort_custom(Game._ahead)
	return e


func _load(g: Game, at: float, grade := 0) -> Dictionary:
	g._kill(_car(g, "h", at, grade))
	var w: Dictionary = g.wrecks.back()
	w.value = Game.WRECK_BASE + Game.WRECK_STEP * 2
	return w


func _events(g: Game, kind: String) -> int:
	var total := 0
	for event in g.events:
		total += int(event.kind == kind)
	return total


func _approach() -> void:
	for row in [[-0.1, false], [0.0, false], [0.01, true], [1.55, true], [1.5501, false]]:
		var road := _road()
		var wreck := _load(road, 10.0 + row[0])
		var truck := _car(road, "d", 10.0)
		Recovery.step(road)
		check(Recovery.reserved(road, wreck) == row[1] and truck.get("working", false) == row[1],
			"Flatbed must be behind and within 1.55 m (%s)" % row[0])
	var g := _road()
	var far := _load(g, 11.4)
	var near := _load(g, 10.6)
	var bed := _car(g, "d", 10.0)
	Recovery.step(g)
	check(near.owner == bed.id and far.owner == -1, "Nearest reachable wreck wins regardless of creation order")
	check(g.collect(far.id) and not g.collect(near.id) and bed.working, "A recovery crew locks only its own wreck")
	g = _road(1, true)
	var other := _load(g, 10.5, 1)
	bed = _car(g, "d", 10.0)
	Recovery.step(g)
	check(other.owner == -1, "Cannot work across separate grades")
	var shared := _load(g, g.map.merge + 0.25, 1)
	bed.distance = g.map.merge - 0.25
	g._position(bed)
	Recovery.step(g)
	check(shared.owner == bed.id, "Either approach can reach a load on the shared road")


func _ownership() -> void:
	var g := _road()
	var w := _load(g, 11.0)
	var picker := _car(g, "s", 10.0)
	g._start_hook(picker, w)
	var bed := _car(g, "d", 9.5)
	Recovery.step(g)
	check(w.owner == picker.id and not Recovery.reserved(g, w), "An existing Picker hook stays attached")
	check(g.collect(w.id) and picker.hook == -1, "A Picker hook still permits manual recovery")
	g = _road()
	w = _load(g, 10.5)
	bed = _car(g, "d", 9.5)
	var initial: int = w.value
	g._place(Vector2(w.x, w.z), "winch")
	g.toggle_reel(2)
	g._reel()
	check(w.wound > 0.0, "A reel can start before the work crew arrives")
	w.safe_time = Game.SWEEP_SECONDS
	Recovery.step(g)
	check(w.owner == bed.id and w.reeling == -1 and w.wound == 0.0 and not w.has("safe_time"), "Claim resets both automatic pickups")
	picker = _car(g, "s", 10.0)
	g._drive(picker)
	check(picker.hook == -1 and w.owner == bed.id, "Picker cannot take an occupied wreck")
	var heavy := _car(g, "h", 9.0)
	g._cross(heavy, 11.0)
	g._reel()
	g._sweep()
	check(not g.collect(w.id) and not g.pickups.saved and not g.pickups.crushed, "Clicks, reel, sweep and rams cannot spend the occupied load")
	g._hit(g.tower_at(1), bed, 1000)
	Recovery.remove(g, bed)
	check(w.owner == -1 and w.value == initial and _events(g, "drop") == 1, "Destroying the worker frees its original value exactly once")
	check(g.pickups.stolen == 0 and g.ledger.bounty == g.convoy.d.reward, "Interruption pays just the flatbed bounty")
	check(g.collect(w.id) and not g.collect(w.id) and g.ledger.salvage == initial, "The restored load pays the original balance once")


func _spill() -> void:
	var g := _road()
	var w := _load(g, 11.0)
	var bed := _car(g, "d", 10.0)
	g.spill = {"x": bed.x, "z": bed.z}
	Recovery.step(g)
	check(w.owner == -1 and not bed.attempted, "A wet vehicle cannot start a job")
	g.spill.clear()
	g._move()
	for tick in 149: g._move()
	check(bed.working and bed.repair > 2.48, "Work still interruptible on the last tick")
	check(g.use_spill(Vector2(bed.x, bed.z)), "Real Spillway action reaches the worker")
	g._move()
	check(not bed.working and w.owner == -1 and w.value == 30 and g.pickups.stolen == 0, "Water wins the tie and saves the entire load")
	g.spill.clear()
	g._move()
	check(bed.distance > 10.0 and bed.distance < w.distance and w.owner == -1, "The same worker drives on without immediately reclaiming the wreck")
	check(_events(g, "drop") == 1 and _events(g, "returned") == 0 and _events(g, "rebuild") == 1, "Cancellation has a single visible outcome")


func _rebuild() -> void:
	for mode in 3:
		var g := _road(mode)
		var w := _load(g, 11.0)
		var bed := _car(g, "d", 10.0)
		var rear := _car(g, "h", 7.88)
		var id: int = bed.id
		var before := g.ledger.duplicate()
		bed.hp = 1
		bed.delay = 0.5
		bed.credited_delay = 0.125
		bed.counted = true
		Game._slow(bed, 0.8, 6.0)
		g._move()
		check(bed.working and bed.repair == 0.0 and bed.velocity == 0.0, "Contact begins a stationary repair")
		for tick in 149: g._move()
		check(bed.type == "flatbed" and is_equal_approx(bed.repair, 149.0 / 60.0), "No early return")
		check(bed.distance == 10.0 and rear.jammed and not bed.pushing, "An approaching heavy cannot shunt a workshop")
		check(is_equal_approx(bed.delay, 3.0) and w.owner == id, "Stopped ticks count toward delay debt")
		var position := Vector2(bed.x, bed.z)
		var next_id := g._next_id
		check(Recovery.step(g) == 1 and not Recovery.step(g), "Exactly one completion after 2.5 seconds")
		check(g.enemies.size() == 2 and is_same(bed, g.enemies[0]) and bed.id == id and g._next_id == next_id, "Same entity, queue position and ID")
		check(Vector2(bed.x, bed.z) == position and bed.distance == 10.0 and bed.counted, "No teleport or duplicate accounting")
		check(is_equal_approx(bed.delay, 3.0) and bed.credited_delay == 0.125 and bed.drag == 0.8, "Control and scoring history survive")
		var hp := maxi(1, roundi(g.convoy.r.hp * g.waves[g.wave - 1].scale))
		check(bed.type == "buggy" and bed.max_hp == hp and bed.hp == 1 and not bed.working, "Detaching the slide preserves damage on mode %d" % mode)
		check(bed.speed == g.convoy.r.speed and bed.length == g.convoy.r.length and bed.damage == g.convoy.r.damage, "Use actual Buggy travel and leak stats")
		check(g.ledger == before and g.wrecks.is_empty() and g.pickups.rebuilt == 1 and g.pickups.stolen == 0 and g.run_summary().lost == 1, "Spend the load once without paying a bounty")
		check(_events(g, "rebuild") == 1 and _events(g, "returned") == 1 and _events(g, "drop") == 0, "One start and one success signal")
		g._jam(bed)
		check(bed.chute_used and bed.chute > 0.0, "Returned Buggy can deploy its brake board")
		g._hit(g.tower_at(1), bed, 9999)
		check(g.ledger.bounty == g.convoy.r.reward and g.tower_at(1).kills == 1, "Only killing the Buggy awards its bounty")


func _simultaneous() -> void:
	var g := _road()
	var lone := _load(g, 11.0)
	var first := _car(g, "d", 10.0)
	var second := _car(g, "d", 9.6)
	Recovery.step(g)
	check(lone.owner == first.id and not second.attempted, "The frontmost worker reserves a contested load alone")
	g = _road()
	_load(g, 15.0)
	_load(g, 11.0)
	_car(g, "d", 14.0)
	_car(g, "d", 10.0)
	for tick in 151: g._move()
	check((g.rules as Crew).rebuilds == 2 and g.pickups.rebuilt == 2 and g.pickups.stolen == 0, "Two independent crews may complete on the same tick")
	check(g.wrecks.is_empty() and g.enemies.all(func(e): return e.type == "buggy"), "No duplicated or stranded load")


func _departure() -> void:
	var g := _road()
	var w := _load(g, 11.0)
	var bed := _car(g, "d", 10.0)
	Recovery.step(g)
	bed.distance = g._distances.back()
	g._departures()
	check(w.owner == -1 and g.last_leak == "Test carrier", "Forced departure clears work even after the entity leaves the list")
	bed = _car(g, "d", 10.0)
	Recovery.step(g)
	w.owner = 999
	Recovery.step(g)
	check(not bed.working and w.owner == 999, "An obsolete worker cannot release a different owner")


func _train() -> void:
	var g := _road()
	g.waves[g.wave - 1].formation = "d"
	g.towers.clear()
	_load(g, 11.0)
	g.step(120.0)
	check(g.phase == "build" and g.wave == 5 and not g.enemies, "A real train ends without a stranded worker")
	check(g.last_leak == "Buggy" and g.water == 20 - g.convoy.r.damage, "The replacement leaks as a Buggy")
	check(g.pickups.rebuilt == 1 and g.pickups.stolen == 0 and not g.ledger.bounty and not g.ledger.salvage, "No phantom earnings on a rebuilt leak")
