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
static func target_rise(e:Dictionary,air:bool)->float:
	if air:return 0.
	if e.type in ["bike","trike"]:return .14
	if e.type in ["buggy","chief","breaker"]:return .22
	return .32

static func contact(e:Dictionary,air:bool,t:Dictionary)->Vector3:
	var site:=Map.anchor(e)-Vector2(t.x,t.z)
	var height:float=target_rise(e,air)+e.get("height",0.)+e.get("deck_rise",0.)+e.get("axle_rise",0.)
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
static func clearance(turn:float,marks:Array[Vector3])->float:
	var n:=marks.size()
	var clear:=1.
	for i in n:
		if not marks[i].is_finite():continue
		var from:=seat(i,n)
		var delta:=marks[i].rotated(Vector3.UP,turn)-from
		var yaw:=sight(delta).x
		var out:=Vector2.from_angle(yaw)
		var shoulder:=Vector2(-out.y,out.x)*SHOULDER.z
		for j in n:
			if i==j:continue
			var gap:=seat(j,n)-from
			var rel:=Vector2(gap.x,gap.z)-shoulder
			if rel.dot(out)<0.:continue
			clear=minf(clear,absf(rel.cross(out)))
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
