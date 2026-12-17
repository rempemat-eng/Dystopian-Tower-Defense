extends RefCounted
## A revolving steel walk carries the rank. Each pair of boots turns
## independently on the walk. All distances here are local to the post.
const Map=preload("res://src/map.gd")
const BASE:=.014
const SHOULDER:=Vector3(0.,.435,.167)
const WALK:=1.104
const KICK:=.036
const BURST:=.746

static func seat(index:int,count:int)->Vector3:
	var lane:=index-(count-1)*.5
	return Vector3(.047 if index%2 else -.047,WALK,lane*(.447 if count==5 else .485 if count==4 else .561))

# Aim for the cab or rider above the wheel centre. A tall truck's
# windscreen sits higher than a bike tank, and aircraft use the wing.
static func target_rise(e:Dictionary,air:bool,reach:float)->float:
	if air:return 0.
	# At point blank aim above the rim for the rider's chest, not the tank.
	if e.type in ["bike","trike"]:return .14+.13*(1.-smoothstep(1.62,2.2,reach))
	if e.type in ["buggy","chief","breaker"]:return .22
	return .32

static func contact(e:Dictionary,air:bool,t:Dictionary)->Vector3:
	var site:=Map.anchor(e)-Vector2(t.x,t.z)
	var height:float=target_rise(e,air,site.length())+e.get("height",0.)+e.get("deck_rise",0.)+e.get("axle_rise",0.)
	return Vector3(site.x,height+(Map.glider_height(e.get("flight",1.)) if air else 0.),site.y)

static func raised(point:Vector3,air:bool)->Vector3:
	return point+Vector3.UP*(Map.vehicle_height()*(.51 if air else .30)-BASE)

# Correct parallax at the shoulder. Bearing to the centre of the gunner
# would leave the whole burst travelling a hand's width beside the mark.
static func sight(delta:Vector3)->Vector2:
	var reach:=sqrt(maxf(.00001,delta.x*delta.x+delta.z*delta.z-SHOULDER.z*SHOULDER.z))
	return Vector2(atan2(delta.z,delta.x)-atan2(SHOULDER.z,reach),atan2(delta.y-SHOULDER.y,reach))

static func mount(pitch:float,kick:float)->Transform3D:
	var axes:=Basis(Vector3.BACK,pitch)
	return Transform3D(axes,SHOULDER-axes.x*(KICK*kick))

static func tip(place:Vector3,angles:Vector2,span:float,kick:float)->Vector3:
	return place+(mount(angles.y,kick)*(Vector3.RIGHT*(span+.004))).rotated(Vector3.UP,-angles.x)

# Prefer the nearest safe orientation of the walk. A target well to
# either side is allowed when that gun points outboard. A shot across
# another position has to clear the helmet and both shoulders.
static func aisle(i:int,turn:float,mark:Vector3,n:int)->float:
	var clear:=1.
	var foot:=seat(i,n)
	var delta:=mark.rotated(Vector3.UP,turn)-foot
	var out:=Vector2.from_angle(sight(delta).x)
	var shoulder:=Vector2(-out.y,out.x)*SHOULDER.z
	for j in n:
		if i==j:continue
		var gap:=seat(j,n)-foot
		var rel:=Vector2(gap.x,gap.z)-shoulder
		if rel.dot(out)<0.:continue
		clear=minf(clear,absf(rel.cross(out)))
	return clear

static func clearance(turn:float,marks:Array[Vector3])->float:
	var clear:=1.
	for i in marks.size():
		if not marks[i].is_finite():continue
		clear=minf(clear,aisle(i,turn,marks[i],marks.size()))
		if clear<.015:return clear
	return clear

static func traverse(prior:float,marks:Array[Vector3])->float:
	var score:=clearance(prior,marks)
	if score>=.25:return prior
	var best:=prior
	for k in range(1,19):
		for side:float in [-1.,1.]:
			var next:=prior+k*side*(PI/18.)
			var margin:=clearance(next,marks)
			if margin>=.31:return next
			if margin>score:
				score=margin
				best=next
	return best


static func cover(costs:Array,best:Dictionary,path:Array,cost:float):
	if path.size()==costs.size():
		best.cost=cost
		best.match=path.duplicate()
		return
	var row:Array=costs[path.size()]
	for i in row.size():
		if i in path or cost+row[i]>=best.cost:continue
		path.append(i)
		cover(costs,best,path,cost+row[i])
		path.pop_back()

static func obstacles(a:Vector3,b:Vector3)->float:
	var len:=a.distance_to(b)
	var u:=a.direction_to(b)
	var risk:=0.
	for center:Vector3 in [Vector3(1.,.91,.34),Vector3(1.,.91,-.34),Vector3(1.,.91,0.),Vector3(.1,.85,-1.12),Vector3(.91,.78,-.78),Vector3(-.875,.78,-.704)]:
		var nearest:=a+u*clampf(u.dot(center-a),0.,len)
		if center.distance_squared_to(nearest)<.034:risk+=7.
	if b.y<1.03:
		var edge:=a.lerp(b,clampf((a.y-.98)/maxf(.001,a.y-b.y),0.,1.))
		if maxf(absf(edge.x),absf(edge.z))<.85:risk+=5.
	return risk
