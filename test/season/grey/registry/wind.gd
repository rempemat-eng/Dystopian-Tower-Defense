extends "res://src/rules/road.gd"
## Sand blows across the north cut after each lull. It closes the passing
## shoulder, never the road itself. The rake buys one last open interval.
const CYCLE:=17.
const OPEN:=9.
var clock:=0.
var ploughed:=0.

func finish_wave(_game)->void:
	clock=0.
	ploughed=0.

func drift()->bool:
	return ploughed<=0. and fmod(clock,CYCLE)>=OPEN

func shoulder_clear(g,e:Dictionary)->bool:
	return e.distance>g.map.traffic.fork and not (e.grade and drift() and -11.<e.x and e.x<10.)

func step(g)->void:
	clock+=g.TICK
	ploughed=maxf(0.,ploughed-g.TICK)
	for e in g.enemies:
		if e.type=="bike" and not shoulder_clear(g,e):
			e.lane_lock=maxf(e.get("lane_lock",-INF),e.distance+.15)

func tool_status(_g)->String:
	var phase:=fmod(clock,CYCLE)
	if ploughed>0.:return "Rake clear · %d s"%ceili(ploughed)
	if drift():return "Shoulder buried · %d s"%ceili(CYCLE-phase)
	return "Drift in %d s"%ceili(OPEN-phase)

func windup(g,e:Dictionary)->bool:
	return e.distance>=g.map.merge*.38 and not e.get("ploughed",false)

func resolve(_g,e:Dictionary)->bool:
	e.ploughed=true
	ploughed=9.
	# Use the ordinary three-second rush, without also starting its rest timer.
	return false

func build_reason(_map,p:Vector2)->String:
	if ((p-Vector2(-4.,.4125))/Vector2(5.8,2.1)).length()<1.:return "Thin lake crust"
	return ""
