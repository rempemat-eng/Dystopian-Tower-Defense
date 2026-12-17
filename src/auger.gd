extends RefCounted
## A damage event arms a drill. The chassis keeps its place in traffic,
## even below ground, so it never comes up inside the truck in front.
const TWICE:=false
const RUN:=5.
const SECONDS:=2.
const Span=preload("res://src/bank_span.gd")
const Scale=preload("res://src/grade_traffic.gd")
const Pass=preload("res://src/pass_service.gd")
const Lift=preload("res://src/regional/dock/rules.gd")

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
	if not armed:return
	e.dig_used=used
	if e.burrowed:return
	e.dig_due=true
	start(g,e)

static func clear_run(m,e:Dictionary)->bool:
	# Test the swept chassis, from the rear tread at entry through the
	# drill nose at emergence. Deck joints are not safe digging ground.
	var half:float=e.length*.5
	var start:float=e.distance-half
	var finish:float=e.distance+RUN+half
	var lane:Array=m.lengths(e.grade)
	# Leave room for the entire machine to rise before the depot.
	if finish>lane.back()-3.:return false
	match m.id:
		"deadwater":
			# The three scales are on separate straight sections. Protect
			# the full length of the dig in either direction of traffic.
			var tail:=at(m,e,start)
			var sweep:=Rect2(tail,at(m,e,finish)-tail).abs()
			for deck:Rect2 in Pass.WEIGHBRIDGES:
				if deck.intersects(sweep,true):return false
			for at in m.traffic.cuts:
				if start<=at+1.55 and finish>=at-1.55:return false
		"limekiln":
			if start<=m.merge+Scale.SCALE_EXIT and finish>=m.merge-.4:return false
		"salt":
			for i in m.equipment.crossings:
				if start<=lane[i]+2.55 and finish>=lane[i]-2.85:return false
		"coast":
			if start<=lane[Span.LEVEL] and finish>=lane[Span.TOE]:return false
			# The lower road passes under the span on the sixth straight.
			# Keep the same protected width as tidal.under_deck.
			var approach:int=6*m.STEP
			var exit:int=approach+m.STEP
			if start<=lane[exit] and finish>=lane[approach]:
				if at(m,e,start).y<=.4+1.31 and at(m,e,finish).y>=.4-1.31:return false
		"canal":
			if start<=m.traffic.far+m.traffic.HALF_DECK and finish>=m.traffic.near-m.traffic.HALF_DECK:return false
		"dock":
			if e.grade==0 and start<=Lift.MID+Lift.EDGE:return false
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
	# In the Regional Line only the cutter bites into the road. The
	# armoured cab, and hence the lamp's mark, remain above it.
	if g.line_contract>=0:e.cut_shield=true
	else:e.spot=0.
	if e.has("burn"):e.burn=0.
	# A hit may arm the drill on a bridge. Sound the teeth only when
	# the machine actually enters the road.
	g._signal("drill_in",e)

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
