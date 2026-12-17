extends "res://src/rules/road.gd"
## A closed scale stops the tailgate. Use actual travel after queuing,
## never the vehicle's requested speed, to decide whether to emit dust.
# Cast lamp blocks on the outboard edges of the two scale beams.
const LAMP_OUTSET:=1.729
const Fan = preload("res://src/rules/fan.gd")


static func lamp_run(side:float)->float:
	return .975 if side<0 else 2.

func setup(game) -> void:
	game.fan = game.map.equipment.fan.duplicate()


# A cam on the extractor dwells on each chalk vent, then sweeps
# smoothly to the opposite bench. Fixed bearing pins the cam at the
# high-grade vent. Use the same home bearing on the saved build board.
const BEARINGS:=[-2.45,-1.48]
const STROKE:=5.2
const SWING:=1.15
var bench:=0
var next_sweep:=STROKE

func commission_cycle(g):
	bench=0
	next_sweep=STROKE
	g.map.equipment.fan.angle=BEARINGS[0]
	g.fan.angle=BEARINGS[0]

func step(g):
	if g.line_contract<0:return
	if g.restriction=="fixed":
		g.fan.angle=BEARINGS[0]
		return
	next_sweep-=g.TICK
	if next_sweep<=.000001:
		next_sweep=STROKE
		bench=1-bench
	g.fan.angle=lerpf(BEARINGS[1-bench],BEARINGS[bench],smoothstep(0.,SWING,next_sweep))

func tool_status(g)->String:
	if g.restriction=="fixed":return "Fixed high"
	return "%s  %.1f s"%["High to rail" if bench==0 else "Rail to high",ceilf(next_sweep*10.)/10.]

func build_reason(map, point: Vector2) -> String:
	var fan: Dictionary = map.equipment.fan
	if point.distance_to(Vector2(fan.x, fan.z)) < 2.05: return "Keep the fan clear"
	if point.x < -18.59 and point.y > 8.43: return "Filling bay"
	if point.y > 10.38 and point.x > 10.4: return "Mineral siding"
	if point.x > 15.05 and point.x < 17.38 and point.y > -3.6: return "Wash main"
	if point.x > 16.05 and point.y > -6.87: return "Slaker services"
	if point.x < -24.53 and point.y < -6.71: return "Adit portal"
	if point.x < -23.01 and point.y < -11.28:return "Launch winch"
	if point.distance_squared_to(Vector2(-19.35,-3.32))<1.31*1.31:return "Switch house motor"
	if point.distance_squared_to(Vector2(-18.09,9.17))<.91:return "Windsock"
	return _scale_clearance(map,point,false)


func footing_reason(map,point:Vector2)->String:
	# The uphill catwalk behind the kiln and the ladder to the conveyor
	# remain accessible above their old narrow ground-level plinths.
	var kiln:Vector2=map.SCENERY[0][1]
	var walk:=kiln-Vector2(1.784,1.94)
	if point.distance_to(Geometry2D.get_closest_point_to_segment(point,walk,walk+Vector2(3.66,0)))<1.01:return "Kiln catwalk"
	var ladder:Vector2=map.SCENERY[1][1]+Vector2(-.1,-.94)
	if point.distance_to(ladder)<1.17:return "Conveyor ladder"
	# The adit, slaker pipe and return sleeve protrude past their pads.
	if point.x< -24.29 and point.y< -6.71:return "Adit portal"
	if point.distance_to(Vector2(17.06,-5.17))<1.17:return "Slaker services"
	for sleeve in [Vector2(5.12,13.72), Vector2(10.69,13.72)]:
		if point.distance_to(sleeve)<1.09:return "Wash main"
	if point.distance_to(Vector2(2.76,-2.14))<1.07:return "Quarry face"
	return _scale_clearance(map,point,true)


func _scale_clearance(map,point:Vector2,heads:bool)->String:
	var i:int=map.distances.bsearch(map.merge)
	if i+26>=map.road.size():return ""
	var d:Vector2=map.road[i].direction_to(map.road[i+26])
	var seam:Vector2=map.road[i]+d*preload("res://src/grade_traffic.gd").SCALE_ENTRY
	for side:float in [-1.,1.]:
		var beam:=seam-d.orthogonal()*side*LAMP_OUTSET
		var tip:=beam+d*lamp_run(side)
		if heads:
			# The lamp heads are wider than the beam. Only the two ends
			# need this extra clearance, leaving the inside of the bend free.
			for cap:Vector2 in [beam,tip]:
				var delta:Vector2=(point-cap).abs()
				if delta.x<1.1 and delta.y<1.01:return "Scale lamps"
		elif point.distance_squared_to(Geometry2D.get_closest_point_to_segment(point,beam,tip))<1.17:return "Scale lamps"
	return ""


func before_advance(game, enemy: Dictionary, next: float) -> void:
	if enemy.type == "tipper":
		enemy.velocity = (next - enemy.distance) / game.TICK


func after_move(game) -> void:
	Fan.step(game)


func shoulder_clear(game, bike: Dictionary) -> bool:
	return not Fan.covers(game.fan, Vector2(bike.x, bike.z), game.fan.angle)


func obscured(game, tower: Dictionary, enemy: Dictionary) -> bool:
	return game.line_contract<0 and not game.dust.is_empty() and Fan.obscured(game, tower, enemy)


func crew_hold(game, wreck:Dictionary) -> String:
	if game.dust.is_empty() or Fan.covers(game.fan, Vector2(wreck.x, wreck.z), game.fan.angle):
		return ""
	return "Chalk in yard    /    Crew stays under fan"


func finish_wave(game) -> void:
	game.dust.clear()
	if game.line_contract>=0:commission_cycle(game)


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
	for offset in [4.75, 2.4]:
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
