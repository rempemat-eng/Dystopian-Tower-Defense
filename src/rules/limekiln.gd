extends "res://src/rules/road.gd"
## A closed scale stops the tailgate. Use actual travel after queuing,
## never the vehicle's requested speed, to decide whether to emit dust.
const Fan = preload("res://src/rules/fan.gd")


func setup(game) -> void:
	game.fan = game.map.equipment.fan.duplicate()


func build_reason(map, point: Vector2) -> String:
	var fan: Dictionary = map.equipment.fan
	return "Keep the fan clear" if point.distance_to(Vector2(fan.x, fan.z)) < 2.05 else ""


func before_advance(game, enemy: Dictionary, next: float) -> void:
	if enemy.type == "tipper":
		enemy.velocity = (next - enemy.distance) / game.TICK


func after_move(game) -> void:
	Fan.step(game)


func shoulder_clear(game, bike: Dictionary) -> bool:
	return not Fan.covers(game.fan, Vector2(bike.x, bike.z), game.fan.angle)


func obscured(game, tower: Dictionary, enemy: Dictionary) -> bool:
	return not game.dust.is_empty() and Fan.obscured(game, tower, enemy)


func finish_wave(game) -> void:
	game.dust.clear()


# Saved at the turn between the last two trains. A rewind to the start
# of train ten must not repair a leak on the penultimate train.
var approach_leaked := false

func leak(game, _enemy:Dictionary) -> void:
	if game.wave == game.waves.size()-1: approach_leaked = true

func encode(_game) -> Dictionary:
	return {"approach_leaked":approach_leaked}

func decode(game, state:Dictionary) -> bool:
	var lost = state.get("approach_leaked")
	if state.size()!=1 or typeof(lost)!=TYPE_BOOL: return false
	if lost and game.wave<game.waves.size(): return false
	approach_leaked = lost
	return true

func challenge_met(game) -> bool:
	return game.wave >= game.waves.size()-1 and not approach_leaked and game.final_leaks == 0


func windup(g,e:Dictionary)->bool:
	# The leading rake operates a manifold along both grades, even when
	# queued behind another truck at the scales.
	return e.distance>=g.map.merge-9. and e.distance<g.map.merge+8.


# Use metres from the seam so a longer run-in never pushes the outer
# chalk vents out of fan range. The rake and its warning share these.
func rake_sites(map) -> Array[Vector2]:
	var sites:Array[Vector2] = []
	for offset in [4.25, 2.1]:
		for grade in 2:
			var lengths: Array = map.lengths(grade)
			sites.append(map.route(grade)[lengths.bsearch(map.merge-offset)])
	sites.append(map.road[map.distances.bsearch(map.merge)])
	return sites


func resolve(g,e:Dictionary)->bool:
	if e.get("machine","")!="rake":return false
	for p in rake_sites(g.map):
		if Fan.covers(g.fan,p,g.fan.angle):
			g.events.append({"kind":"scour","x":p.x,"z":p.y})
		else:
			g.dust.append({"x":p.x,"z":p.y,"time":Fan.DUST_TIME})
	return true
