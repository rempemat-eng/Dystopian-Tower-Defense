extends RefCounted
## Per-run map. Geometry, formation data and road rules are never shared by
## two games, including a paused game and its driving lesson.
const Pass=preload("res://src/maps/deadwater.gd")
const MAPS=[Pass,preload("res://src/maps/limekiln.gd")]
const ORIGIN := Vector2(640,337)
const SCALE := Vector2(32,24)
const STEP := 18
var id:String
var title:String
var start_site:Vector2
var sites:Array
var DEPOT:Vector2
var CACTI:Array
var SCENERY:Array
var BLOCKERS:Array
var LAKE:Vector2
var BASIN:Vector2
var SOFT_ZONES:Array
var SPILL_SITES:Array
var high_from:int
var shoulder_run:int
var shoulder:float
var bounds:Rect2
var clearance:float
var palette:Dictionary
var waves:Array
var convoy:Dictionary
var equipment:Dictionary
var goal:int
var star_water:int
var challenge:String
var objective:String
var road:Array[Vector2]=[]
var lower:Array[Vector2]=[]
var spans:=[]
var distances:Array[float]=[0.]
var lower_distances:Array[float]=[0.]
var merge:=-1.
var sky:Array[Vector2]=[]
var sky_distances:Array[float]=[0.]
var air_ratio:=1.
var ridge:Array[Vector2]=[]
var ridge_distances:Array[float]=[0.]
var ridge_ratio:=1.

func _init(index:=0,custom:Dictionary={}):
	var d:Dictionary=MAPS[index].definition() if custom.is_empty() else custom
	d=d.duplicate(true)
	id=d.id
	title=d.title
	start_site=d.start
	sites=d.sites
	DEPOT=d.depot
	CACTI=d.rocks
	SCENERY=d.scenery
	BLOCKERS=d.blocks
	LAKE=d.reservoir
	BASIN=d.basin
	SOFT_ZONES=d.soft
	SPILL_SITES=d.grates
	shoulder_run=d.shoulder_run
	shoulder=d.shoulder
	high_from=d.high_from
	bounds=d.bounds
	clearance=d.clearance
	waves=d.waves
	convoy=d.convoy
	equipment=d.equipment
	palette=d.palette
	star_water=d.star_water
	goal=d.goal
	challenge=d.challenge
	objective=d.objective
	_compile(d.road,road,distances)
	if d.has("lower"):
		_compile(d.lower,lower,lower_distances)
		# Shift the lower origin so both grades count the same metres to
		# the gate. Vehicles keep their own grade and never teleport.
		merge=distances.back()
		var shift:float=merge-lower_distances.back()
		for i in lower_distances.size():lower_distances[i]+=shift
		lower_distances[-1]=merge
		for i in range(0,lower.size()-1,2):spans.append([lower[i],lower[i+2]])
		var shared:Array[Vector2]=[]
		var lengths:Array[float]=[0.]
		_compile(d.out,shared,lengths)
		for i in range(1,shared.size()):
			road.append(shared[i])
			lower.append(shared[i])
			distances.append(merge+lengths[i])
			lower_distances.append(merge+lengths[i])
	_compile(d.sky,sky,sky_distances)
	_compile(d.ridge,ridge,ridge_distances)
	air_ratio=distances.back()/sky_distances.back()
	ridge_ratio=distances.back()/ridge_distances.back()
	for i in range(0,road.size()-1,2):
		spans.append([road[i],road[i+2]])

func glide_ratio(wave:int) -> float:
	return ridge_ratio if wave>=high_from else air_ratio

func route(grade:int) -> Array[Vector2]:
	return lower if grade else road

static func _compile(points:Array,out:Array[Vector2],lengths:Array[float]):
	_append_curve(out,points)
	out.append(points.back())
	for i in range(1,out.size()):
		lengths.append(lengths.back()+out[i-1].distance_to(out[i]))

static func _append_curve(out:Array[Vector2],points:Array) -> void:
	for i in points.size()-1:
		for j in STEP:
			out.append(points[i].cubic_interpolate(points[i+1],points[maxi(0,i-1)],
				points[mini(i+2,points.size()-1)],j/float(STEP)))

static func screen(p:Vector2) -> Vector2:
	return ORIGIN+p*SCALE

static func ground(p:Vector2) -> Vector2:
	return (p-ORIGIN)/SCALE

func distance_to_road(p:Vector2) -> float:
	var best := INF
	for seg in spans:
		best = minf(best,p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1])))
	return sqrt(best)

func reason(p:Vector2) -> String:
	if not p.is_finite() or p.x<bounds.position.x or p.x>bounds.end.x or p.y<bounds.position.y or p.y>bounds.end.y:
		return "Outside the quarry" if merge>=0 else "Outside the pass"
	if distance_to_road(p)<clearance: return "Keep the road clear"
	if BASIN!=Vector2.ZERO and ((p-LAKE)/(BASIN+Vector2(.85,.85))).length()<1: return "Reservoir"
	if equipment.has("fan") and p.distance_to(Vector2(equipment.fan.x,equipment.fan.z))<2.05:
		return "Keep the fan clear"
	for cactus in CACTI:
		if p.distance_to(cactus)<1.32: return "Too close to the rocks"
	for item in SCENERY:
		var d:Vector2 = (p-item[1]).rotated(item[3]).abs()-item[2]
		if d.max(Vector2.ZERO).length()<.92: return "Blocked by machinery"
	return ""

func buildable(p:Vector2) -> bool:
	return reason(p)==""

# Segment ranges are shared with the painted edge markers and Auger logic.

func soft(segment:int) -> bool:
	for zone in SOFT_ZONES:
		if segment >= zone.x and segment < zone.y: return true
	return false

const VALVE_REACH := 2.25

func valve(point:Vector2) -> int:
	for i in SPILL_SITES:
		if point.distance_squared_to(road[i]) <= VALVE_REACH*VALVE_REACH: return i
	return -1

func spill_site(point:Vector2) -> bool:
	return point.is_finite() and absf(point.x)<=19.25 and (valve(point)>=0 or distance_to_road(point)<=1.18)

# Low wrecks, thin poles and flags cast no targeting shadow. The footprints
# of the four tall machines and depot also drive the clipped range preview.

func sight_limit(start:Vector2,dir:Vector2,reach:float) -> float:
	for i in BLOCKERS:
		var p:Array=SCENERY[i]
		var offset:Vector2=p[1]-start
		var r:float=minf(p[2].x,p[2].y)*.92
		var along:=offset.dot(dir)
		if along<=0 or along>=reach+r: continue
		var side:=dir.cross(offset)
		if absf(side)<r:
			reach=minf(reach,maxf(0.,along-sqrt(r*r-side*side)))
	return reach

func line_clear(a:Vector2,b:Vector2) -> bool:
	var length:=a.distance_to(b)
	return sight_limit(a,a.direction_to(b),length)>=length-.00001
