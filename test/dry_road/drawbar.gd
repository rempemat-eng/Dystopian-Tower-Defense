extends RefCounted
## Last Draw prototype. Route distances always increase towards the depot.
## The tractor follows its front axle. Two tracking dollies and the rear axle
## follow that axle's own trace, even when another road crosses underneath.
const Train=preload("res://test/dry_road/train.gd")
const ANCHOR:=[Train.FRONT,Train.HITCH,Train.HITCH+Train.PITCH,Train.HITCH+Train.PITCH*1.5+Train.REAR]
const APPROACH:=Train.LENGTH*2.
var road:PackedVector2Array
var chain:=PackedFloat64Array()
var length:float
var scale:float
var floor_y:float
var station:=PackedFloat64Array([0.,0.,0.,0.])
var point:=PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])

func _init(route:Array[Vector2],bounds:AABB,size:=Train.LENGTH):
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

func follow(at:float)->Array[Transform3D]:
	var out:Array[Transform3D]=[]
	if at<=chain[0] or at>chain[-1]:return out
	station[0]=at
	point[0]=_sample(at)
	for k in 3:
		station[k+1]=_preceding(point[k],station[k],(ANCHOR[k+1]-ANCHOR[k])*scale)
		if station[k+1]<=chain[0]:return []
		point[k+1]=_sample(station[k+1])
		var rear:=point[k+1]-point[k]
		var basis:=Basis(Vector3.UP,-rear.angle()).scaled(Vector3.ONE*scale)
		var contact:=Vector3(point[k].x,floor_y,point[k].y)
		out.append(Transform3D(basis,contact-basis*Vector3(ANCHOR[k],0,0)))
	return out
