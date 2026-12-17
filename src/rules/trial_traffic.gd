extends "res://src/rules/pass_traffic.gd"
## Pass right of way with a long tractor, one-stroke buffers and a single
## authorised shoulder escort. All changes in chainage use the normal
## advance callback, including braking credit, wreck crossings and gate loss.
const STROKE:=1.
const FLAG_SECONDS:=2.
const MERGE_LENGTH:=1.5
const ESCORT_OFFSET:=.95
var laybys:Array[Vector2]=[]
var bend:=PackedFloat32Array()
var inside:=PackedFloat32Array()

func compile_approaches(map,data:Dictionary)->void:
	super.compile_approaches(map,data)
	# Three shoulder runs on the canyon bench, straight reservoir bank
	# and last approach. Never try to squeeze a wide escort through the
	# kiln hairpin, the two narrow cuts or the live junction.
	for pair in [Vector2i(3,8),Vector2i(12,16),Vector2i(31,35)]:
		laybys.append(Vector2(map.distances[18*pair.x],map.distances[18*pair.y]))
	# Look through the next two car lengths. Along an inside bend the
	# centre line overstates the space between riders. Angular change
	# times shoulder offset gives the missing arc. Straight gaps stay put.
	var heading:=PackedFloat32Array()
	for i in map.road.size()-1:heading.append(map.road[i].angle_to_point(map.road[i+1]))
	for i in heading.size():
		var turn:=0.
		var inward:=0.
		var j:=i+1
		while j<heading.size() and map.distances[j]-map.distances[i]<3.2:
			var angle:=angle_difference(heading[i],heading[j])
			turn=maxf(turn,absf(angle))
			inward=maxf(inward,-angle)
			j+=1
		bend.append(minf(.18,.40*turn))
		inside.append(minf(1.35,1.25*inward+.16*turn))

static func rear_edge(e:Dictionary)->float:
	if e.has("tail"):return e.tail
	return e.distance-e.length*.5-(TRAILER if e.tow>=0 else 0.)

func entry_gap(_game,unit:Dictionary,rear:Dictionary)->float:
	return unit.length*.5+.12+rear.distance-rear_edge(rear)

func _right_of_way(g):
	var occupied:=-1
	var waiting:=0
	for e in g.enemies:
		if e.type=="kite":continue
		for arm in cuts.size():
			var offset:float=e.distance-cuts[arm]
			var clears:float=STOP+(TRAILER if e.tow>=0 else 0.)
			if e.has("tail"):clears=STOP+e.distance-e.tail
			if offset> -STOP and offset<clears:occupied=arm
			elif offset> -STOP-.4 and offset<= -STOP:waiting|=1<<arm
	if occupied>=0:closed=1-occupied
	elif waiting!=3:closed=-1
	elif closed!=-1:closed=1-closed

# Store a pulse of extra travel, never a new position. Spend it on this
# leader only. A queue, closed crossing or wet lane can absorb the pulse.
static func _buffer(g,rear:Dictionary,lead:Dictionary):
	# The western holding lane lies beyond the last legal Spillway aim.
	# Keep the first shove available until the player can see and wet it.
	if rear.x<g.VISIBLE_FROM:return
	if rear.get("spent",false):return
	if not rear.compression:
		rear.spent=true
		if lead.type not in ["breaker","scrapper","chief","buggy","service"] or lead.tow>=0 or lead.hook>=0:return
		rear.contact=lead.id
		rear.spent=false
	if rear.contact!=lead.id or g._wet(rear) or rear.velocity<=0. or rear.drag<=.45 or lead.tow>=0 or lead.hook>=0:
		rear.compression=0.
		rear.spent=true
		return
	rear.compression=minf(1.,rear.compression+g.TICK)
	if rear.compression<1.-.000001:return
	rear.compression=0.
	rear.spent=true
	if lead.warning>0. or g._wet(lead) or lead.velocity<=0. or Queue.cancel_shunt(g,rear):return
	lead.pulse=STROKE
	g._signal("shunt",lead)

func _pressure(g):
	var rear:={}
	var force:=0.
	for i in range(g.enemies.size()-1,-1,-1):
		var e:Dictionary=g.enemies[i]
		if e.type in ["kite","bike"] or e.get("passing",false):continue
		e.pushing=false
		if rear and rear.get("burrowed",false)==e.get("burrowed",false) and rear_edge(e)-rear.distance<=rear.length*.5+.33+bend[rear.segment]:
			g._jam(e)
			g._jam(rear)
			if rear.type=="breaker":_buffer(g,rear,e)
			if force>e.velocity and e.hook<0 and e.tow<0 and not g._wet(e) and not Queue.cancel_shunt(g,rear):
				e.velocity=force
				e.pushing=true
		elif rear and rear.get("compression",0.)>0.:
			rear.compression=0.
			rear.spent=true
		if not e.pushing:force=0.
		if e.type in g.HEAVIES and e.velocity>=2.:force=maxf(force,e.velocity)
		rear=e
	if rear and rear.get("compression",0.)>0.:
		rear.compression=0.
		rear.spent=true

func _clear(g,escort:Dictionary,lane:bool)->bool:
	for other in g.enemies:
		if other.id==escort.id or other.type=="kite" or other.get("burrowed",false):continue
		if lane:
			if other.type!="bike" and not other.get("passing",false):continue
			if absf(other.distance-escort.distance)<3.5:return false
		else:
			if other.type=="bike" or other.get("passing",false):continue
			var gap:float=rear_edge(other)-escort.distance-escort.length*.5 if other.distance>escort.distance else rear_edge(escort)-other.distance-other.length*.5
			if gap<.12+bend[escort.segment]:return false
	return true

func _call(g,chief:Dictionary,index:int):
	if chief.has("yield_to"):
		for other in g.enemies:
			if other.id==chief.yield_to and other.passing and other.distance-chief.distance<2.3:
				chief.velocity=minf(chief.velocity,1.1)
				return
		chief.erase("yield_to")
	if chief.flag_used:return
	var escort:Dictionary={}
	for i in range(index+1,g.enemies.size()):
		var next:Dictionary=g.enemies[i]
		if next.type=="kite" or next.type=="bike":continue
		if next.type=="breaker" and not next.passing and chief.distance-next.distance<=4.25:escort=next
		break
	if chief.flag>0.:
		if not escort or escort.id!=chief.escort or g._wet(chief) or chief.velocity<=0.:
			chief.flag=0.
			chief.flag_used=true
			return
		chief.flag=maxf(0.,chief.flag-g.TICK)
		if chief.flag>.000001:return
		chief.flag=0.
		chief.flag_used=true
		if not _clear(g,escort,true) or g._wet(escort) or escort.distance>=chief.limit-3.:return
		escort.passing=true
		escort.limit=chief.limit
		# The flag car opens a slot for its own escort. The outside
		# vehicle still has exactly its normal speed, damage and armour.
		chief.yield_to=escort.id
		escort.compression=0.
		escort.spent=true
		g._signal("shunt",escort)
		return
	if not chief.jammed or not escort or g._wet(chief) or chief.velocity<=0.:return
	for stretch in laybys:
		if escort.distance>=stretch.x and chief.distance<=stretch.y-10.:
			chief.flag=FLAG_SECONDS
			chief.escort=escort.id
			chief.limit=stretch.y
			g._signal("jam",chief)
			return

func _rider_lane(g,bike:Dictionary)->float:
	for e in g.enemies:
		if e.type in ["bike","kite"]:continue
		if rear_edge(e)-bike.distance<3.1 and bike.distance-e.distance<3.45:
			return g.map.shoulder
	return 0.

func advance(g):
	_right_of_way(g)
	for e in g.enemies:
		e.was_jammed=e.jammed
		e.jammed=false
	_pressure(g)
	for i in g.enemies.size():
		var e:Dictionary=g.enemies[i]
		if e.type=="chief":_call(g,e,i)
		if e.get("passing",false) and e.distance>=e.limit-MERGE_LENGTH and _clear(g,e,false):
			e.passing=false
	var previous:=INF
	var overtaken:=false
	var lane:={}
	var shoulder:={}
	for e in g.enemies:
		var next:float=e.distance+e.velocity*g.TICK
		if e.type=="kite":
			next=e.distance+e.velocity*g.map.glide_ratio(g.wave)*g.TICK
		else:
			if e.has("pulse"):
				var extra:=minf(3.*g.TICK,e.pulse)
				if e.velocity>0. and not g._wet(e):next+=extra
				e.pulse-=extra
				if e.pulse<.000001:e.erase("pulse")
			var outside:bool=e.type=="bike" or e.get("passing",false)
			if e.has("brake_owner"):g._credit_braking(e,shoulder if outside else lane)
			if outside:
				if shoulder:next=minf(next,shoulder.distance-g._gap(e,shoulder)-inside[e.segment])
				shoulder=e
				if e.type=="bike":
					# Leave room for a rider to clear the entry lane before
					# overtaking. Reserve the same space on resurfacing.
					var held:bool=e.distance<e.get("lane_lock",-INF) and e.delay<g.DELAY_LIMIT
					var offset:=_rider_lane(g,e)
					e.weave=move_toward(e.weave,offset,4.2*g.TICK)
					if lane and (held or e.weave<.9):
						var limit:float=rear_edge(lane)-e.length*.5-.12-bend[e.segment]
						if next>limit:g._jam(e)
						next=minf(limit,next)
				else:
					next=minf(next,e.limit)
					e.weave=move_toward(e.weave,ESCORT_OFFSET,4.2*g.TICK)
					# During a lane change the car occupies both queues.
					if e.weave<ESCORT_OFFSET:
						if lane:next=minf(next,rear_edge(lane)-e.length*.5-.12-bend[e.segment])
						lane=e
			else:
				if lane:next=minf(next,rear_edge(lane)-e.length*.5-.12-bend[e.segment])
				lane=e
				if e.weave>0.:
					if shoulder:next=minf(next,shoulder.distance-g._gap(e,shoulder)-inside[e.segment])
					shoulder=e
					e.weave=move_toward(e.weave,0.,4.2*g.TICK)
			next=barrier(g,e,maxf(e.distance,next))
		g._advance_vehicle(e,next)
		if next>previous:overtaken=true
		previous=next
	if overtaken:g.enemies.sort_custom(g._ahead)
