extends "res://src/rules/road.gd"
## The lorry occupies its lane. A following heavy can shunt it out of
## its parking bay. A friendly crew can fire past an end or over the top.
const HOLD:=4.5
const RAISE:=.62
const APPROACH:=15.35
var curtains:={}
var seen:=0
var pushed:=0

func step(g)->void:
	for e in g.enemies:
		if e.type!="shutter":continue
		if not e.parked:
			if e.distance<g.map.distances.back()-APPROACH:continue
			e.parked=true
			e.bay=e.distance
			e.parking=true
			e.until=e.age+HOLD
			curtains[e.id]=e
			seen+=1
		if e.parking:
			if absf(e.distance-e.bay)>.12 or g._wet(e) or e.age>=e.until:
				if e.age<e.until:pushed+=1
				e.parking=false
				curtains.erase(e.id)
		e.screen=move_toward(e.screen,1. if e.parking else 0.,g.TICK/RAISE)

func remove(_g,e:Dictionary)->void:
	curtains.erase(e.id)

func can_target(g,t:Dictionary,e:Dictionary)->bool:
	if not curtains or g.airborne(e) or t.type in ["ball","mortar","comb","block"]:return true
	for p in curtains.values():
		if p.id==e.id or p.grade!=e.grade or p.screen<.66 or absf(p.distance-p.bay)>.12:continue
		var axis:=Vector2.from_angle(p.angle)
		var centre:Vector2=g._point(p)-axis*.38-axis.orthogonal()*.40
		if Geometry2D.segment_intersects_segment(g._point(t),g._point(e),centre-axis*1.24,centre+axis*1.24)!=null:return false
	return true

func tool_status(g)->String:
	for e in curtains.values():
		return "%s screen   %.1f s"%["Freight" if e.grade else "Market",maxf(0.,e.until-e.age)]
	for e in g.enemies:
		if e.has("nets"):return "Ward breaker   /   %d nets left"%e.nets
	return "Market west    /    Freight north"

func finish_wave(_g)->void:
	curtains.clear()
