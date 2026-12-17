extends SceneTree
## Arm the drill at a crossing. The first tooth and the broken surface
## must sound at the two ends of the real run, even if the start waits.
const Game = preload("res://src/game.gd")
var checks := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(message)

func cues(g: Game) -> Array:
	return g.events.filter(func(e): return e.kind in ["drill_in", "drill_out"])

func _initialize() -> void:
	quit(1)
	var g := Game.new()
	g.towers.clear()
	g.start_wave()
	g._spawn_in = 120.
	var drill := g._make_enemy(Game.CONVOY.c, 100)
	drill.distance = g.map.traffic.cuts[0]
	g._position(drill)
	g._hit({"id": 1, "type": "repeater"}, drill, 55, false)
	g.step(.7)
	check(drill.dig_due and cues(g).is_empty(), "Pending drill should stay silent")
	g.step(.25)
	var start := cues(g)
	check(drill.burrowed and start.size() == 1 and start[0].kind == "drill_in", "One bite after the crossing")
	g.step(3.)
	var pair := cues(g)
	check(not drill.burrowed and pair.size() == 2 and pair[1].kind == "drill_out", "Only one surface break")
	if pair.size() == 2:
		var offset := Vector2(pair[1].x - pair[0].x, pair[1].z - pair[0].z)
		check(offset.length() > Game.Drill.RUN * .9, "Break comes from the exit")
	print("Auger sound: %d checks, %d failed" % [checks, failed])
	quit(int(failed > 0))
