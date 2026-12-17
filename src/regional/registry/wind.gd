extends "res://src/rules/road.gd"
## Sand blows across the north cut after each lull. It closes the passing
## shoulder, never the road itself. The rake buys one last open interval.
const CYCLE:=17.
const OPEN:=9.
var clock:=0.
var ploughed:=0.
var switch_at:=0.
var reversed:=false

func phase()->float:
	# The eye arrives at the middle of the unloading schedule. The
	# shoulder has one full open window before the reverse gust.
	return fmod(clock-switch_at if reversed else clock,CYCLE)

func finish_wave(_game)->void:
	clock=0.
	switch_at=0.
	reversed=false
	ploughed=0.

func drift()->bool:
	return ploughed<=0. and phase()>=OPEN

func shoulder_clear(g,e:Dictionary)->bool:
	return e.distance>g.map.traffic.fork and not (e.grade and drift() and -11.<e.x and e.x<10.)

func step(g)->void:
	clock+=g.TICK
	if g.challenge:
		if switch_at<=0.:
			var w:Dictionary=g.dispatch()
			var gaps:int=w.formation.count(" ")
			switch_at=(w.spacing*(w.formation.length()-gaps-1)+w.gap*gaps)*.5
		reversed=clock>=switch_at
	ploughed=maxf(0.,ploughed-g.TICK)
	for e in g.enemies:
		if e.type=="bike" and not shoulder_clear(g,e):
			e.lane_lock=maxf(e.get("lane_lock",-INF),e.distance+.15)

func tool_status(_g)->String:
	var phase:=self.phase()
	if ploughed>0.:return "Rake clear · %d s"%ceili(ploughed)
	if switch_at>0. and not reversed:return "Wind turns in %d s"%ceili(switch_at-clock)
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
	# The sampling gangway rests on firm ground just beyond the thin salt.
	if (p-p.clamp(Vector2(-6.12,-2.29),Vector2(-5.32,.78))).length()<.92:return "Sampling pier"
	if ((p-Vector2(-4.,.4125))/Vector2(5.8,2.1)).length()<1.:return "Thin lake crust"
	return ""
