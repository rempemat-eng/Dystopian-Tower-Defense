extends RefCounted
## A damage event arms a drill. The chassis keeps its place in traffic,
## even below ground, so it never comes up inside the truck in front.
const TWICE:=false
const RUN:=5.
const SECONDS:=2.
const Span=preload("res://src/bank_span.gd")
const Scale=preload("res://src/grade_traffic.gd")
const Pass=preload("res://src/pass_service.gd")

static func struck(g,e:Dictionary,previous:int):
	if e.hp<=0:return
	# Track spent thresholds independently of repairs. A single impact
	# may spend two thresholds but never queues back-to-back dives.
	var armed:=false
	var used:int=e.get("dig_used",0)
	for limit in ([67,33] if g.auger_twice else [50]):
		var bit:=2 if limit==33 else 1
		if (used&bit)==0 and previous*100>e.max_hp*limit and e.hp*100<=e.max_hp*limit:
			used|=bit
			armed=true
	if not armed or e.burrowed:return
	e.dig_used=used
	e.dig_due=true
	start(g,e)

static func clear_run(m,e:Dictionary)->bool:
	var start:float=e.distance
	var finish:=start+RUN
	var lane:Array=m.lengths(e.grade)
	# Leave room for the entire machine to rise before the depot.
	if finish>lane.back()-3.:return false
	match m.id:
		"deadwater":
			if e.x<Pass.WEIGHBRIDGE.end.x+.3:return false
			for at in m.traffic.cuts:
				if start<=at+1.55 and finish>=at-1.55:return false
		"limekiln":
			if start<=m.merge+Scale.SCALE_EXIT and finish>=m.merge-.4:return false
		"salt":
			for i in m.equipment.crossings:
				if start<=lane[i]+2.55 and finish>=lane[i]-2.85:return false
		"coast":
			if start<=lane[Span.LEVEL] and finish>=lane[Span.TOE]:return false
		"canal":
			if start<=m.traffic.far+m.traffic.HALF_DECK and finish>=m.traffic.near-m.traffic.HALF_DECK:return false
		"dock":
			if e.grade==0 and start<=preload("res://src/regional/dock/rules.gd").MID+2.5:return false
	return true

static func start(g,e:Dictionary):
	if e.burrowed or not e.get("dig_due",false) or not clear_run(g.map,e):return
	e.dig_due=false
	e.inspected=false
	e.burrowed=true
	e.dig_start=e.distance
	e.dig_end=e.distance+RUN
	e.dig_time=SECONDS
	e.digs=e.get("digs",0)+1
	e.spot=0.
	e.burn=0.

static func advance(e:Dictionary,dt:float):
	if not e.burrowed:return
	e.dig_time-=dt
	if e.dig_time<.000001 or e.distance>=e.dig_end-.000001:
		e.burrowed=false
		e.inspected=false

static func at(m,e:Dictionary,dist:float)->Vector2:
	var ds:Array=m.lengths(e.grade)
	var lane:Array=m.route(e.grade)
	var i:=clampi(ds.bsearch(dist)-1,0,lane.size()-2)
	return lane[i].lerp(lane[i+1],clampf(inverse_lerp(ds[i],ds[i+1],dist),0.,1.))
