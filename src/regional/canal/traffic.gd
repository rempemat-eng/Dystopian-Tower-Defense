extends "res://src/rules/traffic.gd"
## The deck slides sideways. A pilot boards one consist at a time and waits
## until the last wheel is clear before hauling the empty deck back.
const NORTH:=Vector2(0.,-5.)
const SOUTH:=Vector2(0.,4.21)
const HALF_DECK:=3.09
const LOADED_TIME:=2.63
const EMPTY_TIME:=1.71
var near:=0.
var far:=0.
var opening:=0
var taking:=-1
var fraction:=0.
var held:=0.
var order:=false

func compile_approaches(map,data:Dictionary)->void:
	opening=map.road.size()-1
	near=map.distances.back()+HALF_DECK
	far=near+NORTH.distance_to(SOUTH)
	map.road.append(Vector2(-HALF_DECK*.5,NORTH.y))
	map.distances.append(near-HALF_DECK*.5)
	map.road.append(NORTH)
	map.distances.append(near)
	map.road.append(SOUTH)
	map.distances.append(far)
	var path:Array[Vector2]=[]
	var lengths:Array[float]=[0.]
	map._compile(data.out,path,lengths)
	for i in path.size():
		map.road.append(path[i])
		map.distances.append(far+HALF_DECK+lengths[i])

func heading(map,e:Dictionary,road:Array,lengths:Array)->float:
	if near-.05<=e.distance and e.distance<=far+.05:return 0.
	return super.heading(map,e,road,lengths)

func reset():
	taking=-1
	fraction=0.
	held=0.
	order=false

func release(g,e:Dictionary):
	if taking!=e.id:return
	taking=-1
	held=0.
	# A cab stopped at the bollards can be lost before the table moves.
	if fraction>0.:g.rules.return_stroke(g)

func advance(g)->void:
	if taking<0:fraction=move_toward(fraction,0.,g.TICK/EMPTY_TIME)
	super.advance(g)

func barrier(g,e:Dictionary,next:float)->float:
	if e.type=="kite":return next
	var room:float=HALF_DECK+.157+e.length*.5
	if e.distance>=far+room:return next
	var stop:=near-room
	if taking!=e.id:
		if next<stop:return next
		if taking>=0 or fraction>0.:
			g._jam(e)
			return maxf(e.distance,stop)
		taking=e.id
	# Last trolley works the shore brake. Apply it at the bollards while
	# the tractor is still within reach of the approach crew.
	if e.erase("bank_hold"):held+=LOADED_TIME
	if e.distance<near:
		if held>0.:
			held=maxf(0.,held-g.TICK)
			return maxf(e.distance,stop)
		return minf(next,near)
	if e.distance>=far:
		if next>=far+room:release(g,e)
		return next
	if order and g.line_contract<0:
		order=false
		held+=3.5
	if held>0.:
		held=maxf(0.,held-g.TICK)
		return e.distance
	fraction=move_toward(fraction,1.,g.TICK/(1.02 if e.get("clutched",false) else LOADED_TIME))
	return far if fraction>=1. else lerpf(near,far,fraction)

func reverse_limit(_map,distance:float)->float:
	# A recovery winch cannot drag a cab backwards across an absent deck.
	var apron:=HALF_DECK+3.04
	if distance<near-apron:return -INF
	return minf(distance,far+apron)
