extends Node3D
## All roadway warnings and spill hardware are part of a single static mesh.
static var Map := preload("res://src/map.gd").new()
const Batch = preload("res://src/props.gd")
const STEEL := Color("373634")
const INK := Color("1f2425")
const AMBER := Color("edb93e")
const PIPE := Color("2a747e")
const DARK_BLUE := Color("20444f")
const WATER := Color("71c6bd")
const DRAIN := Color("315863")
const ENAMEL := Color("eee7cf")
const UP := Vector3.UP
const RIGHT := Vector3.RIGHT
# Tilt each enamel face toward the orthographic camera.
const FACE := Vector3(0,.75,.661438)
const RISE := Vector3(0,.661438,-.75)

var _layout

func _init(layout=Map):
	_layout=layout

# Shared normals at each joint keep the outer rim continuous around bends.
static func edge(i:int,path:Array=Map.road) -> Vector3:
	var a:Vector2 = path[maxi(0,i-1)]
	var b:Vector2 = path[mini(i+1,path.size()-1)]
	return Vector3(b.x-a.x,0,b.y-a.y).normalized().cross(UP)

static func _point(i:int,path:Array=Map.road) -> Vector3:
	var p:Vector2 = path[i]
	return Vector3(p.x,0,p.y)

static func spill_anchor(i:int,layout=Map) -> Vector3:
	# At the final crest the pipe faces uphill. Tuck it closer to the kerb
	# so the entire projected cap still falls inside the spill snap radius.
	var offset := -1.31 if i==layout.SPILL_SITES.back() else 1.49
	if layout.equipment.has("sides"):offset=layout.equipment.get("service_offset",1.39)*layout.equipment.sides[layout.SPILL_SITES.find(i)]
	return _point(i,layout.road)+edge(i,layout.road)*offset

static func warning_anchor(zone:Vector2i,path:Array=Map.road,layout=Map) -> Vector3:
	var i := zone.x+1
	var side := -1 if zone==layout.SOFT_ZONES[1] else 1
	return _point(i,path)+edge(i,path)*float(layout.equipment.get("service_offset",1.43))*side

func _ready():
	var b := preload("res://src/fieldworks.gd").new()
	if _layout.airfield:
		const Strip=preload("res://src/air_strip.gd")
		Strip.strip(b,_layout,true)
		Strip.strip(b,_layout,false)
	for zone in _layout.SOFT_ZONES:
		_wash(b,zone,_layout.road)
		_warning(b,warning_anchor(zone,_layout.road,_layout))
		if not _layout.lower.is_empty() and _layout.lower[zone.x]!=_layout.road[zone.x]:
			_wash(b,zone,_layout.lower)
			_warning(b,warning_anchor(zone,_layout.lower,_layout))
	for i in _layout.SPILL_SITES:
		_spillway(b,i)
	for i in b.colors.size():
		b.colors[i] = b.colors[i].srgb_to_linear()
	add_child(b.mesh())

func _wash(b:Batch,zone:Vector2i,path:Array):
	# Old trench margins remain visible, but the replacement surface still
	# carries the road paint, brake scars, aggregate and the underlying repairs.
	var roll := RandomNumberGenerator.new()
	roll.seed = zone.x*97
	_ramp(b,path,zone.x,1.)
	_ramp(b,path,zone.y,-1.)
	var lane := path.slice(zone.x,zone.y+1)
	var wear := preload("res://src/asphalt.gd").new(true)
	wear.tracks(b,lane,.062,Color("504942"),Color("2d2925"),zone.x,true)
	for i in range(zone.x,zone.y):
		var start := _point(i,path)+UP*.063
		var end := _point(i+1,path)+UP*.063
		var along := start.direction_to(end)
		var n := edge(i,path)
		var m := edge(i+1,path)
		for side in [-1.,1.]:
			var a:Vector3 = start+n*.9*side
			var z:Vector3 = end+m*.9*side
			var outer_a:Vector3 = a+n*.117*side
			var outer_z:Vector3 = z+m*.117*side
			b.quad(a,z,outer_z,outer_a,INK)
			var lift := UP*.005
			var length := a.distance_to(z)
			var count := maxi(1,roundi(length/.38))
			for k in count:
				var t := k/float(count)
				var head := a.lerp(z,t)+lift
				var tail := a.lerp(z,t+roll.randf_range(.36,.65)/count)+lift
				var off_n:Vector3 = n*side*roll.randf_range(.081,.122)+along*.044
				b.quad(head,tail,tail+off_n,head+off_n,AMBER)
				if roll.randf()<.56:
					var pit := head.lerp(tail,.48)+UP*.002
					b.triangle(pit,pit+off_n*.71+along*.029,pit+along*.056,Color("74523a"))
			if roll.randf()<.6:
				var chip:Vector3 = a.lerp(z,roll.randf())-n*side*roll.randf_range(.044,.227)+UP*.005
				b.triangle(chip,chip+along*.093,chip+n*.036,Color("937450"))
			# A pair of short angled bars marks each end of the broken kerb.
			if i in [zone.x,zone.y-1]:
				for j in 2:
					var tip := a.lerp(z,.23+j*.36)+UP*.011
					b.line(tip,tip-n*side*.166+along*.085,.054,Color("e5c58a"))

# Flush sliding lids over each end of the inspection ramp. The dark
# reveal and paired track guides are let into the paving. Surface wheels
# and trailers keep the full width, even through a posted gallery.
func _ramp(b:Batch,path:Array,index:int,sign_dir:float):
	var p:=_point(index,path)+UP*.07
	var n:=edge(index,path)
	var t:=UP.cross(n)*sign_dir
	var hinge:=p+t*.494
	b.line(p-t*.117,hinge+t*.189,1.554,INK)
	for i in 4:
		var seam:=p+t*(.612-i*.126)+UP*.004
		b.line(seam-n*.743,seam+n*.743,.111,STEEL.lightened(.038*i))
	for side:float in [-1.,1.]:
		var a:=p+n*.612*side+UP*.009
		b.line(a,a+t*.64,.034,Color("a99476"))
		for i in 3:
			var tooth:=a+t*.168*i
			b.line(tooth,tooth+t*.079-n*.131*side,.063,AMBER)
		var lamp:=p+n*.798*side
		b.box(lamp,Vector3(.163,.063,.153),STEEL)
		b.box(lamp+UP*.039,Vector3(.113,.019,.101),Color("ffcc71"))
		b.line(p+t*.032+n*.629*side+UP*.018,p+t*.032+n*.139*side+UP*.018,.047,ENAMEL)

# A hand-cut hazard sign, the same symbol at every soft-ground entrance.
func _warning(b:Batch,p:Vector3):
	b.box(p+UP*.046,Vector3(.32,.15,.23),STEEL)
	b.box(p+UP*.35,Vector3(.11,.64,.09),INK)
	b.box(p+UP*.17,Vector3(.132,.09,.1),AMBER)
	var center := p+UP*.67
	for layer in [[0.,.49,INK],[.038,.425,AMBER]]:
		var mid:Vector3 = center+FACE*layer[0]
		var r:float = layer[1]
		b.quad(mid+RISE*r,mid+RIGHT*r,mid-RISE*r,mid-RIGHT*r,layer[2])
	# Chipped lower corners, with two fixing bolts clear of the chevrons.
	for side in [-1.,1.]:
		var pit:Vector3 = center+FACE*.05+RIGHT*.279*side
		var rust := Color("6b472d")
		b.triangle(pit-RISE*.084,pit+RIGHT*.049,pit+RISE*.036,rust)
		var bolt := pit+FACE*.004
		b.quad(bolt+RISE*.017,bolt+RIGHT*.048+RISE*.017,bolt+RIGHT*.048-RISE*.039,bolt-RISE*.039,STEEL)
	for row in 2:
		var v := center+FACE*.06+RISE*(.046-.155*row)
		for side in [-1,1]:
			var arm:Vector3 = v+RIGHT*.19*side+RISE*.11
			b.quad(v,arm,arm-RISE*.095,v-RISE*.095,INK)

# Reinforced blue feed, mechanical couplings and a recessed drain through
# the driving lane. The paint sits below the tyres and contact shadows.
func _spillway(b:Batch,i:int):
	var p := _point(i,_layout.road)
	var pipe := spill_anchor(i,_layout)
	var side := p.direction_to(pipe)
	var along := side.cross(UP)
	var line := p+UP*.054
	b.line(line-side*1.07,line+side*1.09,.78,INK)
	for s in [-1,1]:
		var stripe:Vector3 = line+along*.324*s+UP*.004
		b.line(stripe-side*1.05,stripe+side*1.06,.069,WATER)
		var rail:Vector3 = line+along*.421*s+UP*.004
		b.line(rail-side*.88,rail+side*.88,.057,PIPE)
	for slot in range(-5,6):
		var center := line+side*.17*slot+UP*.005
		b.line(center-along*.24,center+along*.24,.093,DRAIN)
		var tip := center+along*.24+UP*.003
		b.line(center-along*.24+UP*.003,tip,.036,Color("68837f"))
		if slot%3==1:
			b.triangle(tip+side*.049,tip-side*.049,tip-along*.154+UP*.003,Color("a06443"))
	var end := p+side*(1.419 if _layout.equipment.has("service_offset") else 1.06)
	_tube(b,end+UP*.109,pipe+UP*.109,.128,PIPE)
	_tube(b,end+side*.05+UP*.109,end+side*.15+UP*.109,.166,STEEL)
	for s in [-1,1]:
		var q:Vector3 = pipe+along*.67*s
		_tube(b,q-UP*.068,q+UP*.166,.14,DARK_BLUE)
		_tube(b,pipe+UP*.15,q+UP*.15,.17,PIPE)
		_tube(b,q-along*.11*s+UP*.15,q+UP*.15,.19,STEEL)
		_tube(b,q-along*.04*s+UP*.15,q+UP*.15,.195,WATER)
	_tube(b,pipe-UP*.06,pipe+UP*.25,.33,STEEL,8)
	_tube(b,pipe+UP*.12,pipe+UP*.35,.3,PIPE,8)
	var top := pipe+UP*.35
	_tube(b,top-FACE*.1,top+FACE*.027,.431,INK,12)
	_tube(b,top+FACE*.027,top+FACE*.072,.397,WATER,12)
	_tube(b,top+FACE*.072,top+FACE*.083,.335,DARK_BLUE,12)
	# Repeat the HUD water drop in enamel on the tilted valve cap.
	var seal := top+FACE*.165
	var lip := seal-RISE*.047
	b.triangle(seal+RISE*.288,lip+RIGHT*.183,lip-RIGHT*.183,ENAMEL)
	for j in 8:
		var a := PI*j/8.
		var next := PI*(j+1)/8.
		b.triangle(lip,lip+(RIGHT*cos(a)-RISE*sin(a))*.183,
			lip+(RIGHT*cos(next)-RISE*sin(next))*.183,ENAMEL)

func _tube(b:Batch,start:Vector3,end:Vector3,radius:float,paint:Color,sides:=6):
	var axis := start.direction_to(end)
	var u := RIGHT if absf(axis.x)<.001 else axis.cross(UP).normalized()
	var v := u.cross(axis)
	var lower := PackedVector3Array()
	var upper := PackedVector3Array()
	for j in sides:
		var angle := (j+.5)*TAU/sides
		var offset := (u*cos(angle)+v*sin(angle))*radius
		lower.append(start+offset)
		upper.append(end+offset)
	b.band(lower,upper,paint)
	b.cap(upper,paint)
