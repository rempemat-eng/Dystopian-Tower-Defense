extends SceneTree
## A test double overrides the rules on the existing survey. No new map,
## registration, global stat mutation or second copy of the simulation.
const Game = preload("res://src/game.gd")
const Pass = Game.Map.Pass
const Cut = preload("res://src/maps/limekiln.gd")

var checks := 0
var failed := 0


class Probe:
	extends "res://src/rules/road.gd"
	var log := []
	var collected := 0

	func setup(_game) -> void:
		tower_specs.test = {"name": "Test", "cost": 40}
		paths.test = [{"name": "A"}, {"name": "B"}]

	func tower_stats(_type: String, level: int, branch: int) -> Dictionary:
		return {"damage": 10 * level, "rate": 2.0, "range": 4.0, "radius": 0.0, "shots": 0,
			"refund": 15 * level, "upgrade_cost": 0 if level == 3 else 20 + maxi(branch, 0)}

	func can_target(_game, tower: Dictionary, enemy: Dictionary) -> bool:
		return tower.type != "test" or enemy.get("wanted", false)

	func fire(game, tower: Dictionary, enemy: Dictionary) -> void:
		game._hit(tower, enemy, tower.damage)

	func step(game) -> void:
		log.append("before")
		for wreck in game.wrecks:
			if wreck.owner == -1:
				wreck.occupied = true

	func after_move(_game) -> void:
		log.append("after")

	func can_collect(_game, wreck: Dictionary) -> bool:
		return not wreck.get("occupied", false)

	func collect(game, wreck: Dictionary) -> void:
		collected += 1
		if not game._wreck(wreck.id):
			wreck.value += 1

	func kill(_game, _enemy: Dictionary, wreck: Dictionary) -> void:
		log.append("load" if wreck else "kill")

	func leak(_game, _enemy: Dictionary) -> void:
		log.append("leak")

	func remove(_game, _enemy: Dictionary) -> void:
		log.append("remove")

	func finish_wave(_game) -> void:
		log.append("done")

	func challenge_met(_game) -> bool:
		return collected >= 1


func _initialize():
	quit(1)
	_dispatch()
	_removal()
	_collection()
	_tower()
	print("Local rules: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func check(condition: bool, detail: String) -> void:
	checks += 1
	if not condition:
		failed += 1
		push_error(detail)


func _trial() -> Game:
	var data := Pass.definition()
	data.rules = Probe
	return Game.new(0, 1, 0, data)


func _dispatch() -> void:
	# Swap rule scripts without changing the route ID or geometry.
	var mixed := Cut.definition()
	mixed.rules = Pass.definition().rules
	var grade := Game.new(1, 2, 0, mixed)
	check(grade.map.merge > 0 and grade.fan.is_empty(), "The merge does not implicitly select a fan")
	check(grade.waves[1].grades.length() == grade.waves[1].formation.length(), "Reinforcement preserves the assigned grade")
	grade.pickups.saved = grade.map.goal
	check(grade.challenge_met(), "Goal belongs to the rule script")
	var flat := Pass.definition()
	flat.rules = Cut.definition().rules
	flat.equipment = Cut.definition().equipment
	flat.convoy = Cut.definition().convoy
	var single := Game.new(0, 1, 0, flat)
	check(single.map.merge < 0 and single.aim_fan(0.0), "A fan is independent of traffic topology")
	check(not single.map.buildable(Vector2(single.fan.x, single.fan.z)), "Local equipment protects its footprint")
	var truck := single._make_enemy(single.convoy.t, 100)
	truck.distance = 5.0
	single._position(truck)
	single._move()
	check(not single.dust.is_empty() and grade.dust.is_empty(), "Local tick runs on a single road and never crosses games")
	single.wave = single.waves.size()
	check(single.challenge_met(), "Final clean train uses its local condition")
	truck.distance = single._distances.back()
	single._departures()
	check(not single.challenge_met(), "Departure hook sees a leak")
	single._finish_wave()
	check(single.dust.is_empty(), "Local cleanup follows the final wave")


func _removal() -> void:
	var g := _trial()
	var rule := g.rules as Probe
	var car := g._make_enemy(g.convoy.r, 10)
	car.distance = g._distances.back() - 0.001
	g._move()
	check(rule.log == ["before", "after", "leak", "remove"], "Step surrounds movement and escape unlinks once")
	g._kill(g._make_enemy(g.convoy.b, 1))
	g._kill(g._make_enemy(g.convoy.h, 1))
	check(rule.log.slice(4) == ["kill", "remove", "load", "remove"], "Deaths distinguish an empty road from a new wreck")
	g._finish_wave()
	check(rule.log.back() == "done", "Local state can close at an ordinary wave boundary")


func _collection() -> void:
	var g := _trial()
	var rule := g.rules as Probe
	var other := _trial()
	g._kill(g._make_enemy(g.convoy.h, 1))
	var w: Dictionary = g.wrecks.front()
	g._move()
	check(w.occupied and not g.collect(w.id), "Occupied loads reject manual salvage")
	g._place(Vector2(w.x, w.z), "winch")
	g.toggle_reel(2)
	w.occupied = false
	for tick in 50: g._reel()
	check(w.wound > 0.0, "An available load can start winding")
	g._move()
	for tick in 150: g._reel()
	check(w.wound == 0.0 and w.reeling == -1, "A newly occupied load releases the line")
	check(g.pickups.saved == 0 and rule.collected == 0 and not g.challenge_met(), "Reel respects the same veto without partial credit")
	w.occupied = false
	for tick in 150: g._reel()
	check(g.pickups.saved == 1 and rule.collected == 1 and not g.collect(w.id), "Released load pays exactly once")
	check(g.ledger.salvage == Game.WRECK_BASE + 1 and g.tower_at(2).salvage == g.ledger.salvage, "Payout and award agree after the collection hook")
	g._kill(g._make_enemy(g.convoy.h, 1))
	check(g.collect(g.wrecks.front().id) and rule.collected == 2, "Click invokes the same successful collection hook")
	check(g.challenge_met() and not other.challenge_met(), "Each run owns its local objective state")


func _tower() -> void:
	var game := _trial()
	var normal := Game.new()
	var pos: Vector2 = game.map.sites[2]
	check("test" in game.tower_types() and "test" not in normal.tower_types(), "Local catalog never changes common towers")
	check(game.tower_paths("test")[1].name == "B" and game.tower_spec("test").cost == 40, "Local specs and paths")
	check(game.tower_stats("sight", 3, 1) == Game.stats("sight", 3, 1) and game.tower_paths("sight") == Game.BRANCHES.sight, "Common upgrades are unchanged")
	check(not normal.build(pos, "test") and game.build(pos, "test"), "Only the equipped route can buy the local tower")
	var tower := game.tower_at(2)
	check(game.scrap == Game.START_SCRAP - 40 and game.upgrade(2, 1) and game.upgrade(2), "New tower uses ordinary transactions")
	check(tower.branch == 1 and tower.damage == 30 and not game.upgrade(2), "Local capstone and branch lock")
	var lead := game._make_enemy(game.convoy.b, 45)
	var target := game._make_enemy(game.convoy.r, 45)
	for e in game.enemies:
		e.x = tower.x + 1.0
		e.z = tower.z
	target.wanted = true
	game._shoot(tower)
	check(lead.hp == 45 and target.hp == 15 and tower.dealt == 30, "Local target filter and shot still award real damage")
	check(game.sell(2) and game.ledger.sales == 45 and game.run_summary().best.type == "test", "Sold local tower retains its award")
