extends SceneTree
## Short rule fixtures by default. Add -- 0, -- 1, -- 2 or -- 3 for the full Drought
## comparison on one road, with the same active orders and spill switch.
const Game = preload("res://src/game.gd")
const Defense = preload("res://test/defense.gd")
const Matrix = preload("res://test/matrix_test.gd")
# A counterfactual, identical orders with a disabled scrapyard. Refuse
# the final collection transaction so neither tool can bypass the control.
class NoSalvage extends "res://src/game.gd":
	func toggle_reel(_id:int)->bool:
		return false
	func collect(_id: int, _by_hand:=true) -> bool:
		return false

var failed := 0
var checks := 0


func _initialize() -> void:
	quit(1)
	_first_warning()
	_missed()
	_washed()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		_replays(int(args[0]))
	print("Drought: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)


func _road(stop := 0, mode := 2) -> Game:
	var g := Game.new(stop, mode)
	g.towers.clear()
	g.wave = g.waves.size()
	g.start_wave()
	g._spawn_in = 120.0
	return g


func _place(g: Game, key: String, travelled: float, grade := 0) -> Dictionary:
	var e := g._make_enemy(g.convoy[key], 999, grade)
	e.distance += travelled
	g._position(e)
	return e


func _first_warning() -> void:
	for mode in [0, 1]:
		var ordinary := _road(0, mode)
		var e := _place(ordinary, "X", Game.DROUGHT_LINE)
		ordinary.step(0.5)
		check(e.warning == 0 and not e.has("drought_line"), "No forced warning on lighter modes")
	var g := _road()
	g._kill(_place(g, "h", 12.0))
	var boss := _place(g, "X", 9.0)
	g.step(Game.TICK)
	check(boss.warning == 0, "A wreck cannot spend the first warning before the line")
	for entry in [[0, 0], [1, 0], [1, 1]]:
		g = _road(entry[0])
		boss = _place(g, "X", Game.DROUGHT_LINE, entry[1])
		boss.x = Game.VISIBLE_FROM - 1.0
		g._boss(boss)
		check(boss.warning == 0 and g.events.is_empty(), "No offscreen warning")
		g._position(boss)
		g.step(Game.TICK)
		check(boss.warning == Game.WARNING_SECONDS and g.events.back().kind == "warning",
			"Each grade measures the line from its own entrance")


func _missed() -> void:
	var g := _road()
	var boss := _place(g, "X", Game.DROUGHT_LINE)
	g.step(Game.WARNING_SECONDS)
	check(boss.warning > 0 and boss.rush == 0 and boss.armor == 0, "Full windup before plating")
	g.step(Game.TICK)
	check(boss.rush == Game.DROUGHT_RUSH and boss.armor == Game.DROUGHT_PLATES,
		"Missed warning grants armor and a longer ram")
	g._kill(_place(g, "h", boss.distance + 0.05))
	g.step(Game.TICK)
	check(not g.wrecks and boss.armor == Game.DROUGHT_PLATES+4, "Four doors deploy independently of Drought plates")
	check(g.use_spill(Vector2(boss.x, boss.z)) and boss.rush == 0 and boss.armor == Game.DROUGHT_PLATES+4,
		"Late water stops the ram but leaves the plates")


func _washed() -> void:
	var g := _road()
	var boss := _place(g, "X", 6.0)
	check(g.use_spill(Vector2(boss.x, boss.z)), "Early water placed")
	g.step(Game.SPILL_SECONDS + 0.1)
	check(boss.has("drought_line") and not boss.warning and not g._wet(boss),
		"A spill that dried up early cannot spend the warning")
	boss.distance = Game.DROUGHT_LINE
	g._position(boss)
	g.step(Game.TICK)
	check(boss.warning == Game.WARNING_SECONDS, "First warning survives an early wash")
	g = _road()
	boss = _place(g, "X", Game.DROUGHT_LINE)
	g.step(1.0)
	var before:=g.scrap
	check(g.use_spill(Vector2(boss.x, boss.z)) and g.water == 15 and g.scrap == before - g.spill_cost(),
		"A paid wash clears the warning without draining water")
	g.step(2.0)
	check(not boss.has("drought_line") and not boss.warning and not boss.rush and not boss.armor,
		"No delayed plating or repeated special warning")
	g.step(Game.SPILL_SECONDS + 3.5)
	g._kill(_place(g, "h", boss.distance + 5.0))
	g.step(Game.TICK)
	check(boss.warning == Game.WARNING_SECONDS, "Subsequent warnings still react to wrecks")
	g.step(Game.WARNING_SECONDS)
	check(boss.rush == 3.0 and not boss.armor, "Subsequent rams have ordinary duration and no bonus")
	g = _road()
	boss = _place(g, "X", Game.DROUGHT_LINE - 0.1)
	check(g.use_spill(Vector2(boss.x, boss.z)), "Place water just before the line")
	g.step(3.0)
	check(not boss.has("drought_line") and not boss.armor and not boss.rush, "A wet road catches the warning")


func _replays(stop: int) -> void:
	var table: Dictionary = [Defense.PLANS, Defense.QUARRY, Defense.SALT,Defense.COAST][stop]
	var wins := [0, 0, 0]
	for name in Matrix.ACTIVE[stop]:
		for variant in ["active","dry","no_salvage"]:
			var spill:bool=variant!="dry"
			var d := Defense.new(table[name], true)
			d.g = NoSalvage.new(stop, 2) if variant=="no_salvage" else Game.new(stop, 2)
			d.use_spills = spill
			d.run()
			check(d.g.phase in ["won", "lost"] and (spill or d.spills == 0), "Replay terminates with selected policy")
			if variant=="no_salvage":check(not d.g.ledger.salvage and not d.g.pickups.saved,"Salvage disabled")
			if d.g.phase == "won": wins[2 if variant=="no_salvage" else int(spill)] += 1
			print("%s %s %s wave=%d water=%d" % [name, variant, d.g.phase, d.g.wave, d.g.water])
	check(not wins[2] and not wins[0] and wins[1] >= 2 and wins[1] < Matrix.ACTIVE[stop].size(), "Timely spills give multiple builds a viable clear")
