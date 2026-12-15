extends RefCounted
## Last Draw prototype. Route distances always increase towards the depot.
## The tractor follows its front axle. Two tracking dollies and the rear axle
## follow that axle's own trace, even when another road crosses underneath.
# Longitudinal workshop stations. Forward is negative X. BOUNDS is the
# exact extents of the full bake, checked on import, including the reel.
const BOUNDS:=AABB(Vector3(-13.268772,-.002482947,-1.7927481),Vector3(26.233572,5.923483,3.5854962))
const LENGTH:=6.55
const FRONT:=-10.686
const HITCH:=-3.977
const PITCH:=8.8
const REAR:=2.357
const ANCHOR:=[FRONT,HITCH,HITCH+PITCH,HITCH+PITCH*1.5+REAR]
const APPROACH:=LENGTH*2.
var road:PackedVector2Array
var chain:=PackedFloat64Array()
var length:float
var scale:float
var floor_y:float
var station:=PackedFloat64Array([0.,0.,0.,0.])
var point:=PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])

func _init(route:Array[Vector2],bounds:=BOUNDS,size:=LENGTH,origin:=0.):
	scale=size/bounds.size.x
	floor_y=.041-bounds.position.y*scale
	# Extrapolate tangents, never clamp a trailing body to the entry or exit.
	road.append(route[0]+route[1].direction_to(route[0])*APPROACH)
	chain.append(-APPROACH)
	road.append(route[0])
	chain.append(0.)
	for i in range(1,route.size()):
		length+=route[i-1].distance_to(route[i])
		road.append(route[i])
		chain.append(length)
	road.append(route[-1]+route[-2].direction_to(route[-1])*APPROACH)
	chain.append(length+APPROACH)
	# At a two-road merge both approaches count down to the same gate.
	# Offset every pin, including the extrapolated entry and exit.
	if origin:
		for i in chain.size():chain[i]+=origin

func _preceding(center:Vector2,at:float,r:float)->float:
	# First circle intersection going upstream. Chord length, not the arc
	# length, sets the distance between pins. Never snap to a nearest lane.
	var i:=chain.bsearch(at)-1
	while i>=0 and road[i].distance_squared_to(center)<r*r:i-=1
	if i<0:return -INF
	var dir:=road[i].direction_to(road[i+1])
	var v:=center-road[i]
	var h:=dir.cross(v)
	return chain[i]+dir.dot(v)-sqrt(maxf(0.,r*r-h*h))

func _sample(at:float)->Vector2:
	var i:=chain.bsearch(at)
	return road[i-1].lerp(road[i],inverse_lerp(chain[i-1],chain[i],at))

func _solve(at:float)->bool:
	if at<=chain[0] or at>chain[-1]:return false
	station[0]=at
	point[0]=_sample(at)
	for k in 3:
		station[k+1]=_preceding(point[k],station[k],(ANCHOR[k+1]-ANCHOR[k])*scale)
		if station[k+1]<=chain[0]:return false
		point[k+1]=_sample(station[k+1])
	return true

# Tank centres measured along the driven route, in arrival order. Keep
# negative stations on approach so the beds can enter the gate separately.
func train_axles(at:float)->Array[float]:
	if not _solve(at):return []
	return [at,(station[1]+station[2])*.5,lerpf(station[2],station[3],PITCH*.5/(PITCH*.5+REAR))]

# Chainage of the rearmost surviving coupling or rear ladder.
func tail(at:float,tanks:int)->float:
	if not _solve(at):return at-LENGTH
	match tanks:
		0:return station[1]-.218*scale
		1:return station[2]-.218*scale
	return station[3]-(BOUNDS.end.x-ANCHOR[3])*scale

func follow(at:float)->Array[Transform3D]:
	var out:Array[Transform3D]=[]
	if not _solve(at):return out
	for k in 3:
		var rear:=point[k+1]-point[k]
		var basis:=Basis(Vector3.UP,-rear.angle()).scaled(Vector3.ONE*scale)
		var contact:=Vector3(point[k].x,floor_y,point[k].y)
		out.append(Transform3D(basis,contact-basis*Vector3(ANCHOR[k],0,0)))
	return out
