extends RefCounted
const Flight=preload("res://src/flight.gd")
## Extra traffic issued by the linked route. Keep the local final machine
## on its own letter and preserve unlinked contracts and older saves.
const Queue=preload("res://src/grade_traffic.gd")
const BREAKER:={"name":"Breaker","type":"breaker","trial":"breaker","length":1.59,
	"hp":84,"speed":3.2,"reward":2,"damage":2,"compression":0.,"passing":false,
	"hint":"Shoves after 1 s in a queue. Wash the buffer first."}
const CHIEF:={"type":"chief","name":"Road boss","trial":"chief","speed":3.45,"length":1.8,
	"hp":128,"damage":4,"reward":4,"flag":0.,"flag_used":false,
	"hint":"Flags an escort past a jam. Wash the car during the signal."}
const DRAW:={"type":"boss","machine":"draw","name":"Last Draw","trial":"train","speed":2.05,"length":2.42,
	"hp":340,"damage":20,"reward":50,"hint":"Cut 8 from the raid per trailer. The cab takes 4."}

static func apply(g):
	if g.map.id not in ["limekiln","canal","mill","salt","coast","dock","thaw"]:return
	g.dry_orders=true
	g.convoy.z=BREAKER.duplicate()
	if g.map.id!="limekiln":g.convoy.o=CHIEF.duplicate()
	if g.map.id=="dock":
		# The workshop has its own code. Remove the unissued Pass boss,
		# or the manifest counts the train under both X and D.
		g.convoy.erase("X")
		g.convoy.D=DRAW.duplicate()

# The Breaker shares the Pass's one-second buffer and combines with
# ordinary rear-gap checks. An extra metre is spent over a third of a
# second, never by teleporting a cab through a barrier or another vehicle.
const Buffer=preload("res://src/rules/trial_traffic.gd")
const SIGNAL:=2.

static func _same_lane(g,a:Dictionary,b:Dictionary)->bool:
	return a.grade==b.grade or minf(a.distance,b.distance)>=g.map.merge

static func _next(g,cab:Dictionary,index:int,direction:int)->Dictionary:
	var i:=index+direction
	while i>=0 and i<g.enemies.size():
		var e:Dictionary=g.enemies[i]
		if not Flight.airborne(e) and not Queue.outside(e) and not e.get("afloat",false) and _same_lane(g,cab,e):
			return e
		i+=direction
	return {}

static func _contact(g,e:Dictionary,i:int):
	var lead:=_next(g,e,i,-1)
	if lead and not lead.get("gallery",false) and lead.distance-e.distance<=Queue.gap(g,e,lead)+.24:
		Buffer._buffer(g,e,lead)
	elif e.compression:
		e.spent=true
		e.compression=0.

# Never reserve an overtaking lane through a shared scale or a transfer
# gate. The escort can wait for a safe return gap before the stop line.
static func _limit(g,e:Dictionary)->float:
	if g.map.merge>=0.:
		if g.map.id=="dock" and e.grade==0 and e.distance<g.map.merge:return -INF
		if e.distance<g.map.merge+5.:return g.map.merge-5.4
	if g.map.id=="canal" and e.distance<g.map.traffic.far+5.:
		return g.map.traffic.near-5.5
	return g.map.distances.back()

static func _clear(g,e:Dictionary,leaving:bool)->bool:
	for other in g.enemies:
		if e.id==other.id or Flight.airborne(other) or not _same_lane(g,e,other):continue
		if leaving:
			if (Queue.outside(other) or other.get("afloat",false)) and absf(other.distance-e.distance)<3.5:return false
		elif not Queue.outside(other) and not other.get("afloat",false):
			var ahead:bool=other.distance>e.distance
			var room:=Queue.gap(g,e,other) if ahead else Queue.gap(g,other,e)
			if absf(other.distance-e.distance)<room+.07:return false
	return true

static func _flag(g,cab:Dictionary,index:int):
	if cab.has("yield_to"):
		for other in g.enemies:
			if other.id==cab.yield_to and other.passing and other.distance-cab.distance<2.3:
				cab.velocity=minf(cab.velocity,1.1)
				return
		cab.erase("yield_to")
	if cab.flag_used or cab.x<g.VISIBLE_FROM:return
	var rear:=_next(g,cab,index,1)
	var paired:bool=not rear.is_empty() and rear.type=="breaker" and cab.distance-rear.distance<=4.25
	var wet:bool=g._wet(cab) or (paired and g._wet(rear))
	if cab.flag>0.:
		if not paired or rear.id!=cab.escort or wet or cab.velocity<=0.:
			cab.flag=0.
			cab.flag_used=true
			return
		cab.flag=maxf(0.,cab.flag-g.TICK)
		if cab.flag>.000001:return
		cab.flag=0.
		cab.flag_used=true
		if not _clear(g,rear,true) or rear.distance>=cab.limit-3.:return
		cab.yield_to=rear.id
		rear.passing=true
		rear.limit=cab.limit
		rear.pass_until=rear.distance+5.
		rear.spent=true
		rear.compression=0.
		g._signal("shunt",rear)
	elif paired and cab.jammed and not wet and g.rules.shoulder_clear(g,rear):
		var limit:=_limit(g,cab)
		if limit-cab.distance<8.:return
		cab.limit=limit
		cab.flag=SIGNAL
		cab.escort=rear.id
		g._signal("jam",cab)

static func tick(g):
	for i in g.enemies.size():
		var cab:Dictionary=g.enemies[i]
		if cab.type=="chief":_flag(g,cab,i)
		elif cab.type=="breaker":
			if cab.passing:
				if (cab.distance>=cab.pass_until or cab.distance>=cab.limit-1.) and _clear(g,cab,false):
					cab.passing=false
					cab.erase("limit")
			elif not cab.get("spent",false):_contact(g,cab,i)
			if not cab.passing and cab.weave:cab.weave=move_toward(cab.weave,0.,4.2*g.TICK)
	for cab in g.enemies:
		if cab.has("pulse"):
			var extra:=minf(3.*g.TICK,cab.pulse)
			if cab.velocity>0. and not g._wet(cab):cab.velocity+=extra/g.TICK
			cab.pulse-=extra
			if cab.pulse<.000001:cab.erase("pulse")
