extends "res://src/rules/road.gd"

const Span:=preload("res://src/bank_span.gd")
var ticks:=0
var surge:=0
var pumped:=-1
var left:=0
var escaped:=0
var levels:=[0.,0.,0.]
const WALKS:=[
	[Vector2(4.974,15.17),Vector2(19.65,12.66)],
	[Vector2(21.04,10.976),Vector2(21.04,7.83)]]
const START:=360
const INTERVAL:=720
const LENGTH:=960
const PUMP_DURATION:=16*60

func challenge_met(_g)->bool:
	return escaped==0

func encode(_g)->Dictionary:
	return {"escaped":escaped}

func decode(g,state:Dictionary)->bool:
	var n=state.get("escaped",-1)
	if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or n!=int(n) or n<0 or n*g.convoy.t.damage>g.starting_water()+g.repairs-g.water:return false
	escaped=int(n)
	return true

func leak(_g,e:Dictionary)->void:
	if e.type=="tender":escaped+=1

func wait(i:int)->int:
	var first:=START+i*INTERVAL
	if ticks<first:return first-ticks
	return posmod(first-ticks,3*INTERVAL)

func flooded(i:int)->bool:
	if pumped==i and left>0:return false
	var since:=ticks-START-i*INTERVAL
	return surge>0 or (since>=0 and since%(3*INTERVAL)<LENGTH)

func tool_status(g)->String:
	if g.restriction=="dry":return "LOCKED"
	if pumped<0:return "READY" if g.phase=="wave" else "ON CALL"
	return "%d s"%ceili(left/60.) if left else "SPENT"

func pump(g,i:int)->bool:
	if g.restriction=="dry" or g.phase!="wave" or pumped>=0 or i<0 or i>=3:return false
	pumped=i
	left=PUMP_DURATION
	levels[i]=0.
	var at:Vector2=g.map.road[g.map.SPILL_SITES[i]]
	g._signal("pump",{"x":at.x,"z":at.y},i)
	return true

func nearest(g,p:Vector2)->int:
	var best:=INF
	var index:=-1
	for i in 3:
		var a:Vector2i=g.map.equipment.pockets[i]
		for j in range(a.x,a.y,2):
			var d:=p.distance_squared_to(g.map.road[j])
			if d<=10.24 and d<best:
				index=i
				best=d
	return index

func step(g)->void:
	ticks+=1
	left=maxi(0,left-1)
	surge=maxi(0,surge-1)
	for i in 3:
		var until:=wait(i)
		if until==180 and not surged_or_dry(i):
			var p:Vector2=g.map.road[g.map.SPILL_SITES[i]]
			g._signal("tide",{"x":p.x,"z":p.y},i)
		levels[i]=move_toward(levels[i],1. if flooded(i) else 0.,.04)
	for e in g.enemies:
		if e.type=="tender":
			channel(g,e)
			var track:float=1.41*g.map.equipment.sides[e.bank] if e.afloat else 0.
			e.weave=move_toward(e.weave,track,7.05*g.TICK)

func surged_or_dry(i:int)->bool:
	return surge>180 or (pumped==i and left>180)

func finish_wave(_g)->void:
	ticks=0
	surge=0
	pumped=-1
	left=0
	levels.fill(0.)

func windup(g,e:Dictionary)->bool:
	return e.distance>=g.map.distances[40] and e.distance<g.map.distances[Span.TOE] and not surge

func resolve(_g,e:Dictionary)->bool:
	if e.get("machine","")!="tug":return false
	surge=600
	return true

func pocket(g,e:Dictionary)->int:
	for i in 3:
		var a:Vector2i=g.map.equipment.pockets[i]
		if e.segment>=a.x and e.segment<a.y:return i
	return -1

func shoulder_clear(g,bike:Dictionary)->bool:
	var p:=pocket(g,bike)
	return p<0 or not flooded(p)

func rider_lane(g,bike:Dictionary)->float:
	# Cross to the dry verge before the first kerb peg, even if the
	# approaching Tender has not left the running lane yet.
	for i in 3:
		if not flooded(i):continue
		var zone:Vector2i=g.map.equipment.pockets[i]
		if bike.distance>=g.map.distances[zone.x]-2.9 and bike.distance<=g.map.distances[zone.y]+.47:
			return -g.map.shoulder*g.map.equipment.sides[i]
	return g.map.shoulder

func channel(g,e:Dictionary)->void:
	# Boats stay alongside their own chainage. Once drained they yield
	# off the carriageway until both the cab and any tow have passed.
	if e.afloat:
		var room:=true
		var passed:=false
		for other in g.enemies:
			if other==e or other.type=="kite" or other.get("afloat",false):continue
			if other.type=="bike" and other.weave*e.weave<0 and absf(other.weave)>.71:continue
			var dx:float=other.distance-e.distance
			if dx<0 and other.id==e.passing:passed=true
			if absf(dx)<g._gap(other,e)+(g.map.traffic.TRAILER if dx>=0 and other.tow>=0 else 0.)+.03:room=false
		if room and (passed or not flooded(e.bank) or e.edge-e.distance<.2):
			e.afloat=false
			return
		if not flooded(e.bank):e.edge=e.distance
		return
	var i:=pocket(g,e)
	if i<0 or not flooded(i) or e.get("last_bank",-1)==i:return
	var edge:float=g.map.distances[g.map.equipment.pockets[i].y]-.1
	if edge-e.distance<3.:return
	var trapped:=false
	for other in g.enemies:
		if other==e or other.type=="kite":continue
		if other.type=="bike":
			if absf(other.distance-e.distance)<g._gap(other,e)+.28 and other.weave*g.map.equipment.sides[i]>-.72:return
			continue
		var dx:float=other.distance-e.distance
		if other.get("afloat",false):
			if absf(dx)<g._gap(e,other)+.2:return
		elif dx>0. and dx<g._gap(e,other)+.9 and (other.jammed or other.velocity<e.speed*.85):
			trapped=true
			e.passing=other.id
	if not trapped:return
	e.afloat=true
	e.pushing=false
	e.bank=i
	e.last_bank=i
	e.edge=edge
	g._signal("launch_boat",e)

func on_quay(edges:Array,point:Vector2,radius:float)->bool:
	if point.x<13.25-radius or point.y<2.8-radius:return true
	var wet:=PackedVector2Array(edges)
	wet.append(Vector2(27.32,14.1))
	if Geometry2D.is_point_in_polygon(point,wet):return false
	for n in edges.size()-1:
		var a:Vector2=edges[n]
		var b:Vector2=edges[n+1]
		if point.distance_squared_to(Geometry2D.get_closest_point_to_segment(point,a,b))<radius*radius:return false
	return true

# Outboard bollards of the two projecting landings, measured at the
# concrete toe. The raised walkway itself sits above the low deck.
const LANDING_TOES:=[Vector2(-17.284,13.795),Vector2(-14.156,13.795),
	Vector2(3.716,-13.685),Vector2(6.844,-13.685),Vector2(4.734,13.915)]
func footing_reason(map,p:Vector2)->String:
	for toe in LANDING_TOES:
		if p.distance_to(toe)<1.09:return "Quay bollard"
	for walk in WALKS:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,walk[0],walk[1]))<1.47:return "Quay railing"
	if p.distance_to(Vector2(-26.21,-8.51))<1.1:return "Gate post"
	if p.distance_to(Geometry2D.get_closest_point_to_segment(p,Vector2(17.92,-6.242),Vector2(20.21,-6.241)))<.97:return "Penstock fence"
	for corner in [Vector2(13.91,-12.22),Vector2(22.13,-12.22)]:
		if p.distance_to(corner)<1.11:return "Penstock corner"
	# Service arms extend 47 cm each side beyond the access tracks.
	for i in [0,3,4,5]:
		var track:Array=map.equipment.tracks[i]
		var along:Vector2=track[0].direction_to(track[1])
		var centre:Vector2=track[0]+along*(2.517 if i==3 else 1.76)
		for side in [-.471,.471]:
			if p.distance_to(centre+along.orthogonal()*side)<1.12:return "Keep the service gates clear"
	for i in 3:
		var bank:Vector2i=map.equipment.pockets[i]
		for j in [bank.x,bank.y]:
			var normal:Vector2=map.road[j-1].direction_to(map.road[j+1]).orthogonal()
			var staff:Vector2=map.road[j]+normal*map.equipment.sides[i]*2.67
			if p.distance_to(staff)<1.21:return "Tide gauge"
	return ""


func build_reason(map,point:Vector2)->String:
	if point.x>Span.WEST-1. and point.x<Span.EAST+1. and absf(point.y-.4)<2.378:
		return "Keep the return walls clear"
	if point.x<-25.54 and point.y<4.:return "Cable trench"
	if not on_quay(map.equipment.inlet,point,1.05):return "Outside the sea wall"
	for walk in WALKS:
		if point.distance_squared_to(Geometry2D.get_closest_point_to_segment(point,walk[0],walk[1]))<1.27*1.27:return "Quay railing"
	if point.x<-21.74 and point.y>12.26:return "Feed manifold"
	if point.x<-24.2 and point.y< -11.54:return "Launch winch"
	for track in map.equipment.tracks:
		for n in track.size()-1:
			if point.distance_squared_to(Geometry2D.get_closest_point_to_segment(point,track[n],track[n+1]))<1.296*1.296:
				return "Keep the service gates clear"
	# Crest lights and the three valve caps have their own reserved footings.
	for i in 3:
		var valve:int=map.SPILL_SITES[i]
		var p:Vector2=map.road[valve]
		var offset:Vector2=map.road[valve-1].direction_to(map.road[valve+1]).orthogonal()*map.equipment.sides[i]
		if point.distance_squared_to(p+offset*2.69)<1.42*1.42 or point.distance_squared_to(p-offset*1.39)<1.1*1.1:
			return "Pump service space"
	# A tower footing must be legal at the highest water, even at low tide.
	for i in 3:
		var a:Vector2i=map.equipment.pockets[i]
		for j in range(a.x,a.y):
			var at:Vector2=map.road[j]
			var along:Vector2=map.road[j+1]-at
			var side:Vector2=along.normalized().orthogonal()*map.equipment.sides[i]
			var edge:=at+side*1.85
			if point.distance_squared_to(Geometry2D.get_closest_point_to_segment(point,edge,edge+along))<1.8*1.8:
				return "Keep the tidal channel clear"
	return ""

# Chainage keeps the two roads at the crossing unambiguous. Both the
# expansion joints and vehicle wheels sample this same vertical profile.
func elevation(map,distance:float)->float:
	return Span.above(map,distance)

func _trim(item:Dictionary)->void:
	if item.get("segment",-1)>=Span.TOE and item.segment<=Span.LEVEL and item.get("type","")!="kite":
		var wheelbase:float=item.get("length",1.8)*.74
		item.incline=Span.incline(item.x,wheelbase)
		item.axle_rise=Span.axle_rise(item.x,wheelbase)
	elif item.has("incline"):
		item.erase("incline")
		item.erase("axle_rise")

func after_move(g)->void:
	for e in g.enemies:
		if e.segment>=Span.TOE or e.has("incline"):_trim(e)
	for w in g.wrecks:
		if w.get("hooked",false):_trim(w)

func kill(_g,e:Dictionary,w:Dictionary)->void:
	if w and e.has("incline"):_trim(w)

func under_deck(_g,e:Dictionary)->bool:
	return e.type!="kite" and e.segment<Span.TOE and absf(e.x-Span.CROSS)<Span.ABUTMENT and absf(e.z-.4)<1.31
