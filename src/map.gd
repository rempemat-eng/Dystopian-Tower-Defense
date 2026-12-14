extends RefCounted
## Deadwater Pass. All coordinates in the simulation are (X, Z) on the ground.
const ORIGIN := Vector2(640, 337)
const SCALE := Vector2(32, 24)
const start_site := Vector2(-11, 0)
const DEPOT := Vector2(18, 4.5)
const STEP := 18
const CACTI := [Vector2(-18.9,-2.55),Vector2(-18.7,5.64),Vector2(-7.4,-8.9),
			Vector2(3.63,-9.04),Vector2(7.25,9.9),Vector2(16.9,8.6),Vector2(-4.6,9.7),
			Vector2(-8.0,-5.2),Vector2(16.72,-8.25),Vector2(-3.83,3.26)]
const SCENERY := [
	# Model, position, footprint radii, yaw in radians.
	["yard",Vector2(.0,8.66),Vector2(1.9,.95),.09],
	["derrick",Vector2(6.24,-7.62),Vector2(1.24,.86),.14],
	["flag",Vector2(-17.7,-7.25),Vector2(.8,.7),.15],
	["pump",Vector2(-10.5,-5.2),Vector2(2.05,1),-.23],
	["boiler",Vector2(0,-8.23),Vector2(1.7,1.1),-.1],
	["wreck",Vector2(-15.8,7.5),Vector2(1.7,.9),.23],
	["mill",Vector2(17.4,-6.6),Vector2(.9,.8),-.19],
	["pole",Vector2(18.5,-3.6),Vector2(.35,.35),0],
	["pole",Vector2(18.9,.2),Vector2(.35,.35),.05],
	["valve",Vector2(2.11,2.05),Vector2(1.2,.9),-.35],
	["buoy",Vector2(-1.35,1.12),Vector2(.6,.6),.4],
	["depot",DEPOT,Vector2(1.9,1.85),0],
]
const LAKE := Vector2(-.65, 1.45)
const BASIN := Vector2(3.55, 2.32)
# Example locations for automated playtests only. Play uses continuous coordinates.
const sites = [
	start_site, Vector2(-16,0), Vector2(-10.35,2.65), Vector2(-8.7,-1.35),
	Vector2(-3,-2),Vector2(.1,-2.25),Vector2(7.05,-.3),
	Vector2(8.2,2.35),Vector2(12.97,-2.5),Vector2(13.45,1.45),Vector2(17.95,-1.76),
	Vector2(-6.21,-6.25),Vector2(5.55,-5.36),Vector2(12.7,6.3),
	Vector2(-4,6.2),Vector2(-9,8.1),Vector2(3.24,8.43),Vector2(8.8,8.2)
]
# One freight road. The first bowl, long dam wall and narrow final switchback
# offer different trade-offs between single-pass range and repeated coverage.
static var road: Array[Vector2] = []
static var spans := []

static func _static_init():
	var points := [
		Vector2(-22,-5.65),Vector2(-17.4,-5.45),Vector2(-15.2,-4.1),
		Vector2(-13.96,-1.3),Vector2(-13.6,3.55),Vector2(-12.15,5.68),
		Vector2(-9.47,5.74),Vector2(-6.6,4.36),Vector2(-5.68,2.23),
		Vector2(-5.94,-1.56),Vector2(-5.03,-3.95),Vector2(-2.3,-5.49),
		Vector2(1.1,-5.27),Vector2(3.45,-3.42),Vector2(4.36,-.91),
		Vector2(4.9,3.93),Vector2(6.45,6.13),Vector2(9.42,5.39),
		Vector2(11.04,3.65),Vector2(10.7,1.02),Vector2(8.97,-3.2),
		Vector2(10.14,-5.56),Vector2(14.0,-6.6),Vector2(15.9,-4.88),
		Vector2(15.7,-1.85),Vector2(15.52,1.64),Vector2(16.2,3.72),
		Vector2(17.5,4.5)
	]
	_append_curve(road,points)
	road.append(points.back())
	for i in range(0,road.size()-1,2):
		spans.append([road[i],road[i+2]])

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
	for cactus in CACTI:
		if p.distance_to(cactus)<1.32: return "Too close to the rocks"
	for item in SCENERY:
		var d:Vector2 = (p-item[1]).rotated(item[3]).abs()-item[2]
		if d.max(Vector2.ZERO).length()<.92: return "Blocked by machinery"
	return ""

static func buildable(p:Vector2) -> bool:
	return reason(p)==""

# Segment ranges are shared with the painted edge markers and Auger logic.
const SOFT_ZONES := [Vector2i(57,80),Vector2i(150,186),Vector2i(331,365)]

static func soft(segment:int) -> bool:
	for zone in SOFT_ZONES:
		if segment >= zone.x and segment < zone.y: return true
	return false

static func spill_site(point:Vector2) -> bool:
	return point.is_finite() and absf(point.x)<=19.25 and distance_to_road(point)<=1.18
