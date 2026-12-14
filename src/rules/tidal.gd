extends "res://src/rules/road.gd"

var ticks:=0
var surge:=0
var pumped:=-1
var left:=0
var escaped:=0
var levels:=[0.,0.,0.]
const START:=360
const INTERVAL:=720
const LENGTH:=960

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
	left=16*60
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
	return e.distance>=g.map.distances[40] and e.distance<g.map.distances[319] and not surge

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

func channel(g,e:Dictionary)->void:
	# Boats stay alongside their own chainage. Once drained they yield
	# off the carriageway until both the cab and any tow have passed.
	if e.afloat:
		var room:=true
		var passed:=false
		for other in g.enemies:
			if other==e or other.type in ["bike","kite"] or other.get("afloat",false):continue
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
		if other==e or other.type in ["bike","kite"]:continue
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

func build_reason(map,point:Vector2)->String:
	# A tower footing must be legal at the highest water, even at low tide.
	for i in 3:
		var a:Vector2i=map.equipment.pockets[i]
		for j in range(a.x,a.y):
			var at:Vector2=map.road[j]
			var along:Vector2=map.road[j+1]-at
			var side:Vector2=along.normalized().orthogonal()*map.equipment.sides[i]
			var edge:=at+side*1.85
			if point.distance_squared_to(Geometry2D.get_closest_point_to_segment(point,edge,edge+along))<.95*.95:
				return "Keep the tidal channel clear"
	return ""

# Chainage keeps the two roads at the crossing unambiguous. Both the
# expansion joints and vehicle wheels sample this same vertical profile.
func elevation(map,distance:float)->float:
	var rise:=smoothstep(map.distances[288],map.distances[306],distance)
	var fall:=smoothstep(map.distances[324],map.distances[342],distance)
	return 2.48*rise*(1.-fall)
