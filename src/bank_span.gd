extends RefCounted
## Chainage for the Works return span. The outer survey dimensions are
## in metres, projected to the same foreshortened units as the harbour.
## The layout, asphalt, railings, contact shadows and tow all use this
## profile. A slot on the road below can never inherit an upper elevation.
const WEST := -12.88
const EAST := 22.8
const CROSS := 7.32
const ABUTMENT := 5.82
const RISE := 2.48
const TOE := 270 # Last bend before the crossing
const LEVEL := 360
const LEFT := CROSS - ABUTMENT
const RIGHT := CROSS + ABUTMENT

static func ramp_metres(run:float) -> float:
	var m := clampf(run,0.,140.)
	if m<20.: return .0015*m*m
	if m>120.: return 7.2-.0015*(140.-m)*(140.-m)
	return .6+.06*(m-20.)

static func height(x:float)->float:
	if x<=WEST or x>=EAST:return 0.
	if x>=LEFT and x<=RIGHT:return RISE
	var m := (x-WEST)/(LEFT-WEST) if x<LEFT else (EAST-x)/(EAST-RIGHT)
	return RISE*ramp_metres(140.*m)/7.2

static func above(map, distance:float)->float:
	if distance<=map.distances[TOE] or distance>=map.distances[LEVEL]: return 0.
	# The first straight cubic segment has a tiny crown in plan. Look up
	# its X rather than assuming its length equals horizontal travel.
	if distance<map.distances[TOE+18]:
		var i:int=map.distances.bsearch(distance)
		return height(lerpf(map.road[i-1].x,map.road[i].x,inverse_lerp(map.distances[i-1],map.distances[i],distance)))
	return height(map.road[LEVEL].x-(map.distances[LEVEL]-distance))

# At a ramp toe the chassis sits on the chord between the two contact
# patches, a little above the curved surface sampled below its centre.
static func axle_rise(x:float,wheelbase:float)->float:
	return maxf(0.,(height(x+wheelbase*.5)+height(x-wheelbase*.5))*.5-height(x))

static func incline(x:float, wheelbase:float)->float:
	return atan((height(x+wheelbase*.5)-height(x-wheelbase*.5))/wheelbase)
