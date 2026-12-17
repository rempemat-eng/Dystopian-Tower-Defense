extends RefCounted
## Per-run map. Geometry, formation data and road rules are never shared by
## two games, including a paused game and its driving lesson.
const Pass=preload("res://src/maps/deadwater.gd")
const MAPS=[Pass,preload("res://src/maps/limekiln.gd"),preload("res://src/maps/salt.gd"),preload("res://src/maps/coast.gd")]
const Rules = preload("res://src/rules/road.gd")
const Traffic = preload("res://src/rules/traffic.gd")
var rules: Rules
var traffic: Traffic
var outside: String
const ORIGIN := Vector2(640,337)
# One basis for both orthographic cameras, their painted ground and height
# cues, the projection of mesh points and the inverse pointer transform.
const PITCH := deg_to_rad(35.)
const EYE := Vector3(0.,sin(PITCH),cos(PITCH))
const GROUND_PLANE := Vector2(1.,EYE.y)
const SCALE := GROUND_PLANE*(32./1.4)

# Only the live game owns a presentation state. Route previews, replays
# and the simulation operate in metres and never drive the projection.
static var magnification := 1.
static var translation := Vector2.ZERO

# The Fit plan has one scale along both road axes. A single affine stage
# keeps the diagonal straight, equal road widths and round tank lids. The
# camera pitch controls the visible rise of every upright. Gradually return
# to the physical orthographic ratio for inspection, without ever zooming
# *out* in depth during a zoom in. No terrain or texture is resampled.
const TILTS:=[PITCH,deg_to_rad(48.),deg_to_rad(29.)]
static var pitch:=PITCH
const FIT_DEPTH:=1.
const PLAY_ZOOM:=1.65
const FIT_SCALE:=Vector2.ONE*SCALE.x

static func eye()->Vector3:
	return Vector3(0.,sin(pitch),cos(pitch))

static func pixels(zoom:=magnification) -> Vector2:
	if zoom==1.:return FIT_SCALE
	if zoom>=3.:return Vector2(1.,sin(pitch))*SCALE.x*zoom
	var high:=pitch>=PITCH
	var travel:=inverse_lerp(PITCH,TILTS[1] if high else TILTS[2],pitch)
	var play:=lerpf(1.16,1.30 if high else 1.10,travel)
	var height:=lerpf(1.,play,(zoom-1.)/(PLAY_ZOOM-1.)) if zoom<=PLAY_ZOOM else lerpf(play,3.*sin(pitch),(zoom-PLAY_ZOOM)/(3.-PLAY_ZOOM))
	return Vector2(zoom,height)*SCALE.x

static func plane(zoom:=magnification) -> Vector2:
	var px:=pixels(zoom)
	return px/px.x

static func depth(zoom:=magnification)->float:
	if zoom>=3.:return 1.
	return plane(zoom).y/sin(pitch)

static func stage(point:Vector3,zoom:=magnification)->Vector3:
	return Vector3(point.x,point.y,point.z*depth(zoom))

# At fit, recover a few pixels of machinery on the enlarged boards.
# Only the art and its attachment points change. Travel stays in metres.
static func fit_boost(zoom:=magnification) -> float:
	return 1.0 - smoothstep(1.65,2.5,zoom)

static func tower_scale(zoom:=magnification) -> float:
	return 1.0 + .12*fit_boost(zoom)

static func vehicle_height(zoom:=magnification) -> float:
	return 1.0 + .07*fit_boost(zoom)

static func model_scale() -> float:
	return pixels().x/32.

const ENTRY_LIMIT := 27.0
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
var backdrop:String
var objective:String
var road:Array[Vector2]=[]
var lower:Array[Vector2]=[]
var third:Array[Vector2]=[]
var third_distances:Array[float]=[0.]
var spans:=[]
var distances:Array[float]=[0.]
var lower_distances:Array[float]=[0.]
var merge:=-1.
var airfield:Dictionary={}
var hydrants:=PackedVector2Array()
var sky:Array[Vector2]=[]
var sky_distances:Array[float]=[0.]
var air_ratio:=1.
var ridge:Array[Vector2]=[]
var ridge_distances:Array[float]=[0.]
var ridge_ratio:=1.

func _init(index:=0,custom:Dictionary={}):
	var d:Dictionary=MAPS[index].definition() if custom.is_empty() else custom
	d=d.duplicate(true)
	rules = d.get("rules", Rules).new()
	traffic = d.get("traffic", Traffic).new()
	outside = d.get("outside", "Outside the roadworks")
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
	backdrop=d.get("backdrop","")
	objective=d.objective
	_compile(d.road,road,distances)
	traffic.compile_approaches(self, d)
	airfield=d.get("airfield",{})
	_compile(d.sky,sky,sky_distances)
	_compile(d.ridge,ridge,ridge_distances)
	air_ratio=distances.back()/sky_distances.back()
	ridge_ratio=distances.back()/ridge_distances.back()
	for i in range(0,road.size()-1,2):
		spans.append([road[i],road[i+2]])

	# The Standpipe draws from the buried main below each pumping station
	# or directly from one of the connected works.
	if equipment.has("pressure"):
		for asset in SCENERY:
			if asset[0] in equipment.pressure.plant:hydrants.append(asset[1])
		for station in equipment.get("bank_stations",[]):hydrants.append(road[station])

func glide_ratio(wave:int) -> float:
	return ridge_ratio if wave>=high_from else air_ratio

func grade_count()->int:
	return 3 if third else (2 if lower else 1)

func lengths(grade: int) -> Array[float]:
	if grade==2:return third_distances
	return lower_distances if grade else distances

func route(grade:int) -> Array[Vector2]:
	if grade==2:return third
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
	return ORIGIN+p*pixels()+translation

static func ground(p:Vector2) -> Vector2:
	return (p-ORIGIN-translation)/pixels()

static func lift(height:float) -> Vector2:
	return Vector2(0,height*cos(pitch)*pixels().x)

# Intersection of the viewing ray through a raised part with the ground.
static func projected_foot(p:Vector3,zoom:=magnification)->Vector2:
	return Vector2(p.x,p.z-p.y*cos(pitch)/plane(zoom).y)

# A Glider's model floats above its route altitude. Its fabric, reactions
# and hit markers share the same nominal support height at either airstrip.
static func glider_height(flight:float)->float:
	return lerpf(.024,1.7,flight)

static func glider_lift(flight:float)->float:
	return lift(glider_height(flight)+.51*vehicle_height()).y

# The tow eye follows the traffic path. The load pivots inboard as the
# Picker passes alongside. Use this anchor for the rig and survey marks.
static func anchor(item:Dictionary)->Vector2:
	var p:=Vector2(item.x,item.z)
	if item.get("sightline",0.):p+=Vector2.from_angle(item.angle).orthogonal()*item.sightline
	if item.has("drag_offset"):p+=item.drag_offset
	if item.get("hooked",false):
		p-=Vector2.from_angle(item.get("angle",0.)).orthogonal()*(.12/.9)*item.get("weave",0.)
	return p

static func actor(item:Dictionary) -> Vector2:
	return screen(anchor(item))-lift(item.get("height",0.)+item.get("deck_rise",0.)+item.get("axle_rise",0.))

# A salvage receipt is always the first target, even on overlapping
# decks. At Play and close zoom the fallen tanker projects well beyond
# that fixed-size label. Also accept the centre of its rolled hull.
static func wreck_score(w:Dictionary,offset:Vector2)->float:
	var d:=offset.length_squared()
	if d<484. or (absf(offset.x)<=15. and offset.y>=4. and offset.y<=19.):
		return d
	var angle:float=w.get("angle",0.)
	var slope:float=w.get("incline",0.)
	var axis:=Vector2.from_angle(angle)*pixels()*cos(slope)-lift(sin(slope))
	var middle:=-lift(.31)
	var half:=axis*.62
	var spine:=Geometry2D.get_closest_point_to_segment(offset,middle-half,middle+half)
	if offset.distance_squared_to(spine)>pow(.30*pixels().x,2.):return INF
	return 600.+d

func distance_to_road(p:Vector2) -> float:
	var best := INF
	for seg in spans:
		best = minf(best,p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1])))
	return sqrt(best)

func feed_at(p:Vector2)->Vector2:
	var near:=Vector2.INF
	if hydrants.is_empty():return near
	var remaining:float=equipment.pressure.reach*equipment.pressure.reach
	for supply in hydrants:
		var d:=p.distance_squared_to(supply)
		if d<=remaining:
			near=supply
			remaining=d
	return near

# Placement uses the same exact road segments as before. Bucket by
# neighbourhood so a whole terrain survey can afford to test each one.
const FIELD_CELL:=3.0
var _street:={}
var _contact:={}

static func _index(cells:Dictionary,a:Vector2,b:Vector2,padding:float,id:int):
	var edge:=Vector2.ONE*padding
	var lo:=Vector2i(((a.min(b)-edge)/FIELD_CELL).floor())
	var hi:=Vector2i(((a.max(b)+edge)/FIELD_CELL).floor())
	for y in range(lo.y,hi.y+1):
		for x in range(lo.x,hi.x+1):
			var tile:=Vector2i(x,y)
			if not cells.has(tile):cells[tile]=[]
			cells[tile].append(id)

func road_contact(p:Vector2,reach:float,grade:int)->Array:
	var id:=Vector2(reach,grade)
	if not _contact.has(id):
		var cells:={}
		var path:=route(grade)
		for i in path.size()-1:
			if grade and lengths(grade)[i]>=merge:break
			_index(cells,path[i],path[i+1],reach+.001,i)
		_contact[id]=cells
	return _contact[id].get(Vector2i((p/FIELD_CELL).floor()),[])

func blocks_footing(p:Vector2)->bool:
	if _street.is_empty():
		for i in spans.size():_index(_street,spans[i][0],spans[i][1],clearance+.001,i)
	for i:int in _street.get(Vector2i((p/FIELD_CELL).floor()),[]):
		var seg:Array=spans[i]
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1]))<clearance:return true
	return false

func reason(p:Vector2, installed:=false) -> String:
	if not p.is_finite() or p.x<bounds.position.x or p.x>bounds.end.x or p.y<bounds.position.y or p.y>bounds.end.y:
		return outside
	if not installed and equipment.has("ultra_closed") and equipment.ultra_closed.has_point(p):return "Yard closed"
	if airfield:
		for path in [sky,ridge]:
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p,path[0],path[0].move_toward(path[16],2.09)))<1.84 or p.distance_to(Geometry2D.get_closest_point_to_segment(p,path[-1],path[-1].move_toward(path[-17],1.89)))<1.84:
				return "Glider strip"
	if blocks_footing(p): return "Keep the road clear"
	if BASIN!=Vector2.ZERO and ((p-LAKE)/(BASIN+Vector2(.85,.85))).length()<1: return "Reservoir"
	var blocked := rules.build_reason(self, p)
	if not blocked.is_empty(): return blocked
	for cactus in CACTI:
		if p.distance_to(cactus)<1.32: return "Too close to the rocks"
	for item in SCENERY:
		var center:Vector2=equipment.get("former_centres",{}).get(item[0],item[1]) if installed else item[1]
		var d:Vector2 = (p-center).rotated(item[3]).abs()-item[2]
		if d.max(Vector2.ZERO).length()<.92: return "Blocked by machinery"
	return "" if installed else rules.footing_reason(self,p)

func buildable(p:Vector2) -> bool:
	return reason(p)==""

func spill_site(point:Vector2) -> bool:
	return point.is_finite() and absf(point.x)<=ENTRY_LIMIT and distance_to_road(point)<=1.18

# Clip both the survey arc and live sight lines against the oriented
# footprint of each high structure. The old inscribed circles let fire
# pass through the ends of a shed. An exactly tangent ray is clear.
func sight_limit(start:Vector2,dir:Vector2,reach:float) -> float:
	for i in BLOCKERS:
		var block:Array=SCENERY[i]
		var extent:Vector2=block[2]
		var relative:Vector2=start-block[1]
		if relative.length_squared()>pow(reach+extent.x+extent.y,2):continue
		var local:=relative.rotated(block[3])
		var ray:=dir.rotated(block[3])
		var near:=0.
		var far:=reach
		if absf(ray.x)<.000001:
			if absf(local.x)>=extent.x-.000001:continue
		else:
			var a:=(-extent.x-local.x)/ray.x
			var b:=(extent.x-local.x)/ray.x
			near=maxf(near,minf(a,b))
			far=minf(far,maxf(a,b))
			if near>=far:continue
		if absf(ray.y)<.000001:
			if absf(local.y)>=extent.y-.000001:continue
		else:
			var a:=(-extent.y-local.y)/ray.y
			var b:=(extent.y-local.y)/ray.y
			near=maxf(near,minf(a,b))
			far=minf(far,maxf(a,b))
		if far>near+.000001:reach=near
	return reach

func line_clear(a:Vector2,b:Vector2) -> bool:
	var length:=a.distance_to(b)
	return sight_limit(a,a.direction_to(b),length)>=length-.00001
