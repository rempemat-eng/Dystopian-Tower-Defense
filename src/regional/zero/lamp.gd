extends "res://src/rules/road.gd"
## A mechanically indexed searchlight scans the three gates. A beam
## reveals the cab while present. It never grants extra damage or pierces
## the sheds. Killing the tender or flooding the repair still cuts the line.
const Duty=preload("res://src/regional/return/duty.gd")
const Patch=preload("res://src/regional/mill/shutters.gd")
const SECONDS:=5.
const GATES:=["Bore","Quarry","Camp"]
const BASE:=Vector2(9.38,-3.14)
const REACH:=15.0
const FACES:=[Vector2(-3.1,-1.11),Vector2(-1.25,-9.),Vector2(-.2,5.42)]
var pump:=Patch.new()
var beam:=0
var lock:=SECONDS
var swept:=0
const TILT_TIME:=.36
const CONE:=.243
func heading()->float:
	var current:=BASE.angle_to_point(FACES[beam])
	return lerp_angle(current,BASE.angle_to_point(FACES[(beam+1)%3]),1.-smoothstep(0.,TILT_TIME,lock))

# Below the head house the pump and the riser have short exposed
# service runs. Keep their maintenance corridors free of new footings.
const RETURN_PIPE:=[
	[Vector2(19.84,-9.84),Vector2(19.84,-5.29)],
	[Vector2(19.84,-5.29),Vector2(22.59,-2.85)],
	[Vector2(24.09,.81),Vector2(29.24,.82)],
	[Vector2(8.09,-8.71),Vector2(9.66,-8.71)]]

func build_reason(_m,p:Vector2)->String:
	if p.y< -10.95 or p.y>11.14:return "Sandstone edge"
	if p.x>14.89 and p.y>6.4:return "Red gorge"
	if p.x< -12.1 and p.y< -6.42:return "Sandstone shelf"
	if p.x< -17.55 and p.y>-.08 and p.y<4.51:return "Bore wall"
	for segment in RETURN_PIPE:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,segment[0],segment[1]))<1.08:
			return "Keep the main clear"
	return ""

func commission_cycle(g)->void:
	beam=0 if g.challenge else (maxi(g.wave-1,0)%3)
	lock=SECONDS

func tool_status(g)->String:
	if g.challenge:return "Lamp fixed on bore road"
	return "%s lamp   /   %s next   %.1f s"%[GATES[beam],GATES[(beam+1)%3],lock]

func step(g)->void:
	if not g.challenge:
		lock-=g.TICK
		if lock<=.00001:
			beam=(beam+1)%3
			lock=SECONDS
	Duty.Sorting.unroll_felt(g)
	for e in g.enemies:
		if e.type=="service":pump._repair(g,e)
		if e.type=="press" and not e.get("turned",false):
			e.turned=true
			e.armor=4

func lit(g,e:Dictionary)->bool:
	if e.grade!=beam or e.distance>=g.map.merge:return false
	var pos:=Vector2(e.x,e.z)
	if pos.distance_squared_to(BASE)>REACH*REACH:return false
	if BASE.direction_to(pos).dot(Vector2.from_angle(heading()))<cos(CONE):return false
	return g.map.line_clear(BASE,pos)

func after_move(g)->void:
	for e in g.enemies:
		if e.type!="dray":continue
		if lit(g,e):
			if not e.get("lit",false):swept+=1
			e.lit=true
		else:e.lit=false
		e.concealed=g.concealed(e)

func remove(g,e:Dictionary):
	if e.get("working",false):pump.remove(g,e)

func finish_wave(g)->void:
	beam=0 if g.challenge else g.wave%3
	lock=SECONDS

func decode(g,state:Dictionary)->bool:
	if not state.is_empty():return false
	commission_cycle(g)
	return true

func challenge_met(g)->bool:return g.water>0
