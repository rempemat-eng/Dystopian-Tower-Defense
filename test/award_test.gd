extends SceneTree
## Award credit is based on resolved combat, time and money. No inputs,
## projected bonuses or overlapping timers should be counted twice.
const Game = preload("res://src/game.gd")
const Profile = preload("res://src/profile.gd")
var Map := preload("res://src/map.gd").new()
var checks := 0
var failures := 0


func _initialize() -> void:
	quit(1)
	_braking()
	_marks()
	_rescues()
	_reeling()
	_checkpoint()
	print("Award: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func unit(g: Game, code: String, distance := 10.0) -> Dictionary:
	var e := g._make_enemy(Game.CONVOY[code], 500)
	e.distance = distance
	g._position(e)
	return e


func wreck(g: Game) -> Dictionary:
	g._kill(unit(g, "h"))
	return g.wrecks.back()


func _braking() -> void:
	var g := Game.new()
	g._place(Map.sites[2], "comb")
	g._place(Map.sites[3], "comb")
	var a := g.tower_at(2)
	var b := g.tower_at(3)
	var e := unit(g, "r")
	Game._slow(e, 0.5, 1.0, a)
	Game._slow(e, 0.4, 0.5, b)
	for tick in 60:
		g._move()
	check(is_equal_approx(a.braking, 0.25) and is_equal_approx(b.braking, 0.30), "Only the strongest active effect earns lost travel")
	check(Game.award_score(a) == 90 and Game.award_score(b) == 108, "Seconds score by speed reduction, not duration alone")
	g.tower_at(1).dealt = 29
	check(g.run_summary().best.type == "comb", "Road comb can win on control")
	for tick in 420:
		Game._slow(e, 0.4, 1.0, b)
		g._move()
	check(is_equal_approx(a.braking + b.braking, Game.BRAKING_CAP), "Shared three-second cap survives repeated refreshes")
	var before: float = b.braking
	g.enemies.clear()
	var lead := unit(g, "r")
	var rear := unit(g, "r")
	rear.distance -= Game._gap(lead, rear)
	Game._slow(lead, 0.2, 1.0)
	Game._slow(rear, 0.5, 1.0, b)
	for tick in 20:
		g._move()
	check(b.braking == before, "No time credited for an already blocked queue")
	g.enemies.clear()
	e = unit(g, "r")
	g.spill = {"x": e.x, "z": e.z, "radius": Game.SPILL_RADIUS}
	Game._slow(e, 0.35, 1.0, b)
	g._move()
	check(b.braking == before, "A stronger water slow awards no tower credit")
	g.spill.clear()
	e.delay = Game.DELAY_LIMIT
	g._move()
	check(b.braking == before, "Immune traffic earns no delay credit")
	g.enemies.clear()
	e = unit(g, "k")
	Game._slow(e, 0.5, 1.0, b)
	g._move()
	check(b.braking == before, "Gliders cannot award braking points")
	g.enemies.clear()
	e = unit(g, "r")
	var heavy := unit(g, "h")
	heavy.distance -= Game._gap(e, heavy)
	Game._slow(e, 0.35, 1.0, b)
	g._move()
	check(is_equal_approx(b.braking - before, Game.TICK * (1 - heavy.speed / e.speed)), "Shunts reduce the credited seconds")


func _marks() -> void:
	var g := Game.new()
	g._place(Map.sites[2], "winch")
	g._place(Map.sites[3], "winch")
	var regular := g.tower_at(2)
	var parts := g.tower_at(3)
	g.upgrade(3, 0)
	var hauler := unit(g, "h")
	g._hit(regular, hauler, 8)
	g._hit(regular, hauler, 8)
	g._hit(parts, hauler, 8)
	g._hit(parts, hauler, 8)
	check(regular.marks == 0 and parts.marks == 0, "No award for unpaid or repeated marks")
	g.sell(2)
	g._kill(hauler)
	check(regular.marks == 1 and parts.marks == 1 and g.ledger.tags == 2, "Each paid scrap goes to its contributing source")
	check(g.sold_best.score == 266 and g.sold_best.marks == 1, "Mark payout still counts after a sale")
	var boss := unit(g, "X")
	boss.armor = 1
	var points := Game.award_score(parts)
	g._hit(parts, boss, 500)
	check(Game.award_score(parts) == points and boss.marked == 0, "A plate absorbs the entire hit")
	g._hit(parts, boss, 9999)
	check(parts.dealt == 516 and parts.marks == 3 and parts.kills == 1, "Count actual HP and a lethal High line mark")
	check(g.run_summary().best.score == 1266, "Support, damage and kill tiebreak remain separate")


func _rescues() -> void:
	var g := Game.new()
	g._place(Map.sites[2], "winch")
	g._earn("bounty", 200)
	g.upgrade(2, 1)
	g.upgrade(2)
	var cutter := g.tower_at(2)
	var w := wreck(g)
	w.x=cutter.x
	w.z=cutter.z
	g.toggle_reel(2)
	var picker := unit(g, "s", 9.0)
	g._start_hook(picker, w)
	g._hit(cutter, picker, 1)
	check(cutter.rescues == 1 and w.owner == -1 and g._wreck(w.id).is_empty(), "Right of way banks a load before attachment")
	var second := unit(g, "s", 9.0)
	g._hit(cutter, second, 1)
	check(not g.collect(w.id) and cutter.salvage==Game.WRECK_BASE,"A banked load cannot pay twice")
	check(cutter.rescues == 1, "Repeated attempts on one wreck cannot farm rescue credit")
	w = wreck(g)
	w.hooked = true
	w.owner = picker.id
	picker.tow = w.id
	g._hit(g.tower_at(1), picker, 900)
	check(g.tower_at(1).rescues == 1 and w.owner == -1, "Any tower killing a towing Picker gets the rescue")
	g._hit(cutter, second, 900)
	check(cutter.rescues == 1, "No rescue for a detached Picker")
	w = wreck(g)
	g._start_hook(unit(g, "s", 9.0), w)
	g.collect(w.id)
	check(g.tower_at(1).rescues == 1 and cutter.rescues == 1, "A manual click never grants a tower rescue")


func _reeling() -> void:
	var g := Game.new()
	g._place(Map.sites[2], "winch")
	var t := g.tower_at(2)
	g.toggle_reel(2)
	var w := wreck(g)
	w.x = t.x
	w.z = t.z
	w.value = Game.WRECK_CAP
	for tick in roundi(Game.REEL_SECONDS / Game.TICK) - 1:
		g._reel()
	check(t.salvage == 0 and g.run_summary().best.is_empty(), "No credit for partially wound lines")
	g._reel()
	g._reel()
	check(t.salvage == Game.WRECK_CAP and t.salvage == g.ledger.salvage, "Count a finished reel once at the actual paid value")
	g.tower_at(1).dealt = t.salvage * Game.POINTS_PER_SCRAP - 1
	check(g.run_summary().best.type == "winch", "A Tow hook can win on recovered material")
	g.tower_at(1).dealt += 1
	check(g.run_summary().best.type == "repeater", "Equal scores prefer damage, then kills")
	g._credit_salvage(t, 9999)
	check(t.salvage == Game.WRECK_CAP * 2, "An individual reel cannot exceed the cap")


func _checkpoint() -> void:
	var g := Game.new()
	g.build(Map.sites[2], "winch")
	g.toggle_reel(2)
	var t := g.tower_at(2)
	t.braking = 1.25
	t.marks = 3
	t.rescues = 1
	t.salvage = Game.WRECK_BASE
	var old := Profile._encode(g)
	var restored := Profile._decode(old)
	check(restored.run_summary() == g.run_summary() and restored.tower_at(2).reel, "All support counters and reel toggle round-trip")
	var bad := old.duplicate(true)
	bad.towers[0].reel = true
	check(Profile._decode(bad) == null, "Reject a reel on a non-winch")
	bad = old.duplicate(true)
	bad.towers[1].marks = -1
	check(Profile._decode(bad) == null, "Invalid support values cannot enter the award")
	g.sell(2)
	var sold := Profile._encode(g)
	sold.sold_best.score = 9000000
	check(Profile._decode(sold).run_summary() == g.run_summary(), "Sold support persists, and score is recomputed")
	for key in ["reel", "braking", "marks", "rescues", "salvage"]:
		var incomplete := old.duplicate(true)
		incomplete.towers[1].erase(key)
		check(Profile._decode(incomplete) == null, "Require a complete support record including " + key)
	old.sold_best = {"type": "comb", "level": 1, "branch": -1, "damage": 40, "kills": 1}
	check(Profile._decode(old) == null, "Sold support needs all award counters too")
	check(Profile._decode(old, 0, 1) == null, "Pre-roadwork awards cannot restore a displaced board")
