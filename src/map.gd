extends RefCounted
## Deadwater Pass. All coordinates in the simulation are (X, Z) on the ground.
const ORIGIN := Vector2(640, 337)
const SCALE := Vector2(32, 24)
const start_site := Vector2(-11, 0)
const DEPOT := Vector2(18, 4.5)
const STEP := 18
const fork := 8 * STEP
const join := fork + 8 * STEP
const SCENERY := [
	# Model, position, footprint radii, yaw in radians.
	["flag",Vector2(-17.7,-7.25),Vector2(.8,.7),.15],
	["pump",Vector2(-10.8,-5.9),Vector2(2.05,1),-.23],
	["boiler",Vector2(0,-8.23),Vector2(1.7,1.1),-.1],
	["wreck",Vector2(-15.8,7.5),Vector2(1.7,.9),.23],
	["mill",Vector2(16.4,-5.6),Vector2(.9,.8),-.19],
	["pole",Vector2(18.5,-3.6),Vector2(.35,.35),0],
	["pole",Vector2(18.9,.2),Vector2(.35,.35),.05],
	["valve",Vector2(2.45,2.0),Vector2(1.2,.9),-.35],
	["buoy",Vector2(-1.35,1.12),Vector2(.6,.6),.4],
	["depot",DEPOT,Vector2(1.9,1.85),0],
]
const LAKE := Vector2(-.3, 1.05)
const BASIN := Vector2(3.15, 2.02)
# Example locations for automated playtests only. Play uses continuous coordinates.
const sites = [
	start_site, Vector2(-16,0), Vector2(-10.8,2.7), Vector2(-8.75,-.3),
	Vector2(-3,-1.8),Vector2(0,-3.05),Vector2(3,-1.85),
	Vector2(8.6,.4),Vector2(11.3,-2.95),Vector2(12,1),Vector2(16.25,1.15),
	Vector2(-6,-5.7),Vector2(6,-5.7),Vector2(6,5.7),
	Vector2(-6,5.7),Vector2(-9,8.1),Vector2(2,8.1),Vector2(10.7,4.25)
]
static var routes := []
static var spans := []

static func _static_init():
	var entry := [
		Vector2(-22,-5.65),Vector2(-17.2,-5.4),Vector2(-14.6,-3.9),
		Vector2(-14,-.25), Vector2(-13.35,3.8),Vector2(-11,5.85),
		Vector2(-8.3,5.05),Vector2(-7.1,1.3),Vector2(-6,0)
	]
	var split := [
		Vector2(-6,0),Vector2(-5.22,-1.85),Vector2(-4.28,-4.15),
		Vector2(-2.6,-5.32),Vector2(0,-5.55),Vector2(2.6,-5.32),
		Vector2(4.28,-4.15),Vector2(5.22,-1.85),Vector2(6,0)
	]
	var exit := [
		Vector2(6,0),Vector2(7.35,-1.4),Vector2(8.1,-4.9),
		Vector2(10.5,-6.24),Vector2(13.15,-5.35),Vector2(13.95,-2.75),
		Vector2(14.05,1.9),Vector2(15.48,4.12),Vector2(17.15,4.5)
	]
	for lane in 2:
		var route:Array[Vector2] = []
		_append_curve(route,entry)
		var arc := split.duplicate()
		if lane == 1:
			for i in arc.size(): arc[i].y *= -1
		_append_curve(route,arc)
		_append_curve(route,exit)
		route.append(exit.back())
		routes.append(route)
		for i in range(fork if lane else 0,join if lane else route.size()-1,3):
			spans.append([route[i],route[i+3]])

static func _append_curve(out:Array[Vector2],points:Array) -> void:
	for i in points.size()-1:
		for j in STEP:
			out.append(points[i].cubic_interpolate(points[i+1],points[maxi(0,i-1)],
				points[mini(i+2,points.size()-1)],j/float(STEP)))

static func screen(p:Vector2) -> Vector2:
	return ORIGIN+p*SCALE

static func ground(p:Vector2) -> Vector2:
	return (p-ORIGIN)/SCALE

static func distance_to_road(p:Vector2) -> float:
	var best := INF
	for seg in spans:
		best = minf(best,p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1])))
	return sqrt(best)

static func reason(p:Vector2) -> String:
	if not p.is_finite() or absf(p.x)>18.35 or p.y< -8.35 or p.y>9.1:
		return "Outside the pass"
	if distance_to_road(p)<1.94: return "Keep the road clear"
	if ((p-LAKE)/(BASIN+Vector2(.85,.85))).length()<1: return "Reservoir"
	for item in SCENERY:
		var d:Vector2 = (p-item[1]).rotated(item[3]).abs()-item[2]
		if d.max(Vector2.ZERO).length()<.92: return "Blocked by machinery"
	return ""

static func buildable(p:Vector2) -> bool:
	return reason(p)==""
