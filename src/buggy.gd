extends Node3D
## A fleet pickup with an improvised brake. The shared shell, axles and fabric are built
## once per world. Local +X is forward and the brake packs behind the seat.
const Batch = preload("res://src/props.gd")
const INK := Color("211f1d")
const RUBBER := Color("383530")
const STEEL := Color("918479")
const GOLD := Color("c78734")
const BLUE := Color("587e90")
const DEEP := Color("35515b")
const BONE := Color("dfd5b4")
const ORANGE := Color("d25c2d")
const RUST := Color("873820")
const WHITE := Color("ffefbb")
const FRONT := .175
const REAR := .229
const PACK := Vector3(-.416,.693,0)
var front:MeshInstance3D
var rear:MeshInstance3D
var brake:MeshInstance3D

func setup(cache:Dictionary):
	if cache.is_empty():
		cache.body = _body()
		cache.front = _tires(FRONT,.346,.153)
		cache.rear = _tires(REAR,.377,.212)
		cache.brake = _cloth()
	_part(cache.body,"Paint",Vector3.ZERO)
	front = _part(cache.front,"Front",Vector3(.465,FRONT,0))
	rear = _part(cache.rear,"Rear",Vector3(-.455,REAR,0))
	brake = _part(cache.brake,"DragChute",PACK)
	brake.visible = false
	brake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _part(data:Dictionary,label:String,at:Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = data.mesh
	node.material_override = data.paint
	node.position = at
	add_child(node)
	return node

func advance(metres:float,remaining:float,yaw:float):
	front.rotation.z = -metres/FRONT
	rear.rotation.z = -metres/REAR
	brake.visible = remaining>0
	if not brake.visible: return
	# The shrouds stay anchored at the pack. The hem opens after the initial
	# lift. Bias the canopy to the outer shoulder on north/south stretches,
	# keeping the next driver's roof and passing bikes visible.
	var t := maxf(0,1.5-remaining)
	var lift := lerpf(.08,1,smoothstep(0,.145,t)*smoothstep(0,.16,remaining))
	var spread := lerpf(.09,1,smoothstep(.037,.222,t)*smoothstep(.038,.143,remaining))
	var crosswind := absf(sin(yaw))
	var flutter := sin(t*23)*.055
	var upright := Vector3(.22*crosswind+flutter,1+.046*cos(t*18),.91*crosswind+flutter)
	brake.basis = Basis(Vector3.RIGHT*lift,upright*lift,Vector3(0,flutter,1)*spread)

static func _batch(p:Batch) -> Dictionary:
	for i in p.colors.size():
		p.colors[i] = p.colors[i].srgb_to_linear()
	var node := p.mesh(true)
	var data := {"mesh":node.mesh,"paint":node.material_override}
	node.free()
	return data

static func _tube(p:Batch,from:Vector3,to:Vector3,r:float,paint:Color,sides:=5):
	var axis := from.direction_to(to)
	var across := axis.cross(Vector3.UP if absf(axis.y)<.9 else Vector3.RIGHT).normalized()
	var rim := PackedVector3Array()
	var end := PackedVector3Array()
	for i in sides:
		var offset := across.rotated(axis,-TAU*i/sides)*r
		rim.append(from+offset)
		end.append(to+offset)
	p.band(rim,end,paint)
	rim.reverse()
	p.cap(rim,paint)
	p.cap(end,paint)

# Stamped hubcaps are flat at game scale. Only the surrounding tyre
# needs a second face. Reuse these disks on loaders and tracked rigs.
static func disk(p:Batch,at:Vector3,normal:Vector3,r:float,c:Color,sides:=8):
	var tangent := Vector3.UP if absf(normal.y)<.9 else Vector3.RIGHT
	var ring := PackedVector3Array()
	for i in sides:
		ring.append(at+tangent.rotated(normal,-TAU*i/sides)*r)
	p.cap(ring,c)

static func _tires(radius:float,width:float,tread:float) -> Dictionary:
	var p := Batch.new()
	for side in [-1.,1.]:
		var z:float = (width+tread*.5)*side
		var rim := Vector3.BACK*z
		_tube(p,rim-Vector3.BACK*(side*tread),rim,radius,INK,12)
		var axis:Vector3 = Vector3.BACK*side
		disk(p,rim+axis*.005,axis,radius*.677,RUBBER,10)
		disk(p,rim+axis*.01,axis,radius*.503,GOLD,8)
		disk(p,rim+axis*.015,axis,radius*.232,INK,6)
		for lug in 8:
			var a := Vector3.RIGHT.rotated(Vector3.BACK,lug*TAU/8)*radius*.976
			var b:Vector3 = Vector3.BACK*(width+tread*.391)*side
			var c:Vector3 = Vector3.BACK*(width-tread*.357)*side
			_tube(p,a+b,a+c,.024,RUBBER,4)
	return _batch(p)

# Interrupted drop stencil, cut through the waterline so the centre
# stays on the stencil. Seats against an arbitrary panel normal.
static func seal(p:Batch,at:Vector3,out:Vector3,up:Vector3,r:float):
	var u := up.cross(out)*r
	var v := up*r
	p.triangle(at+v,at+u*.674,at-u*.674,BONE)
	p.quad(at-u*.61-v*.166,at+u*.61-v*.166,at+u*.389-v*.627,at-u*.389-v*.627,Color("80c4b5"))

# Layer a few chipped edges over a single plate. The worn strip narrows
# away from its source. Tangents inherited from the plate keep its fold
# and normals intact even on curved panels.
static func wear(p:Batch,a:Vector3,u:Vector3,v:Vector3,rust:Color):
	p.triangle(a,a+u,a+v*.45,rust)
	p.quad(a+u*.06,a+u*.21,a+u*.19+v*.79,a+u*.09+v,rust)
	p.triangle(a+u*.61+v*.41,a+u*.82+v*.43,a+u*.65+v*.58,rust)
	p.triangle(a+u*.27+v*.68,a+u*.33+v*.64,a+u*.31+v*.79,rust)

static func _body() -> Dictionary:
	var p := Batch.new()
	var glass := Color("253237")
	var primer := Color("6c6653")
	p.box(Vector3(0,.213,0),Vector3(1.308,.138,.468),INK)
	p.box(Vector3(.017,.337,0),Vector3(1.287,.174,.552),DEEP)
	# Short fleet bed. A single tail lamp was replaced by bare sheet.
	p.box(Vector3(-.465,.452,0),Vector3(.427,.046,.646),INK)
	p.box(Vector3(-.649,.501,0),Vector3(.062,.14,.734),DEEP)
	p.box(Vector3(-.682,.45,0),Vector3(.04,.038,.314),STEEL)
	for s:float in [-1.,1.]:
		p.box(Vector3(-.451,.501,.347*s),Vector3(.405,.145,.073),BLUE if s>0 else primer)
		p.box(Vector3(-.447,.575,.351*s),Vector3(.387,.026,.075),STEEL)
		p.box(Vector3(-.689,.506,.298*s),Vector3(.036,.066,.097),ORANGE if s>0 else STEEL)
		p.box(Vector3(.013,.25,.321*s),Vector3(.398,.066,.128),INK)
		p.box(Vector3(.014,.229,.384*s),Vector3(.409,.032,.066),STEEL)
		p.box(Vector3(0,.397,.307*s),Vector3(.442,.209,.063),primer if s>0 else BLUE)
		p.box(Vector3(-.13,.459,.343*s),Vector3(.087,.028,.021),INK)
		seal(p,Vector3(.076,.394,.344*s),Vector3.BACK*s,Vector3.UP,.086)
	# Chopped hood, loose bonnet latch and a pair of punched louvers.
	p.box(Vector3(.46,.383,0),Vector3(.443,.146,.69),BLUE)
	p.box(Vector3(.651,.355,0),Vector3(.098,.154,.412),INK)
	p.box(Vector3(.677,.24,0),Vector3(.088,.087,.778),STEEL)
	p.box(Vector3(.702,.378,0),Vector3(.023,.02,.397),STEEL)
	for s:float in [-1.,1.]:
		p.box(Vector3(.452,.399,.358*s),Vector3(.449,.083,.064),DEEP)
		p.box(Vector3(.686,.394,.256*s),Vector3(.056,.102,.096),WHITE)
		p.box(Vector3(.68,.303,.256*s),Vector3(.049,.04,.088),GOLD)
	p.box(Vector3(.419,.467,0),Vector3(.468,.032,.438),BLUE)
	p.box(Vector3(.431,.491,-.104),Vector3(.448,.021,.107),BONE)
	p.box(Vector3(.603,.507,-.081),Vector3(.05,.016,.096),STEEL)
	for i in 3:
		p.box(Vector3(.338+.07*i,.486,.093),Vector3(.028,.018,.139),DEEP)
	wear(p,Vector3(.272,.484,.184),Vector3(.073,0,0),Vector3(0,0,.03),primer)
	wear(p,Vector3(.649,.503,-.057),Vector3(0,0,-.103),Vector3(-.092,0,0),primer)
	wear(p,Vector3(-.199,.447,.342),Vector3(0,.047,0),Vector3(.095,0,0),RUST)
	# Squared steel cab with a raked windscreen and mismatched A posts.
	p.box(Vector3(-.183,.591,0),Vector3(.097,.279,.621),DEEP)
	p.box(Vector3(-.026,.568,0),Vector3(.419,.194,.593),glass)
	for s:float in [-1.,1.]:
		var a := Vector3(.276,.479,.302*s)
		var b := Vector3(.139,.694,.279*s)
		_tube(p,a,b,.034,BLUE,4)
		p.box(Vector3(-.174,.591,.301*s),Vector3(.117,.274,.044),BLUE)
		_tube(p,Vector3(.182,.502,.278*s),Vector3(.182,.532,.387*s),.016,INK)
		p.box(Vector3(.184,.541,.394*s),Vector3(.052,.069,.048),STEEL)
	p.quad(Vector3(.275,.475,.295),Vector3(.135,.698,.285),Vector3(.135,.698,-.285),Vector3(.275,.475,-.295),glass)
	p.box(Vector3(-.032,.696,0),Vector3(.399,.073,.663),BLUE)
	p.box(Vector3(-.029,.741,-.104),Vector3(.386,.019,.107),BONE)
	wear(p,Vector3(.149,.735,.319),Vector3(-.147,0,0),Vector3(0,0,-.063),RUST)
	wear(p,Vector3(-.192,.752,-.154),Vector3(.169,0,0),Vector3(0,0,.075),primer)
	p.box(Vector3(-.103,.745,.191),Vector3(.159,.026,.208),DEEP,.071)
	p.box(Vector3(-.069,.76,.182),Vector3(.047,.017,.201),STEEL,.071)
	# Reflect the sky over the upper corners of the split windshield.
	for side:float in [-1.,1.]:
		var top := Vector3(.161,.66,.258*side)
		p.triangle(top,top+Vector3(.032,-.051,0),top-Vector3.BACK*.218*side,Color("52625d"))
	p.box(Vector3(.176,.657,0),Vector3(.016,.036,.557),DEEP)
	# Cargo clips hold the brake parcel in the bed.
	p.box(PACK-Vector3.UP*.111,Vector3(.241,.218,.568),ORANGE)
	for s:float in [-1.,1.]:
		p.box(PACK+Vector3(0,-.098,.137*s),Vector3(.252,.21,.065),BONE)
		p.box(PACK+Vector3(-.082,.016,.137*s),Vector3(.059,.023,.082),INK)
	return _batch(p)

# Each gore curves over the crown and back underneath the high outer lip.
# Two rows of shrouds share the same local origin as the packed fabric.
static func _cloth() -> Dictionary:
	var p := Batch.new()
	var sections := [
		Vector2(.033,.179),Vector2(-.212,.291),Vector2(-.278,.483),
		Vector2(-.18,.664),Vector2(.113,.714),Vector2(.191,.696)]
	var previous := PackedVector3Array()
	for i in 6:
		var panel := PackedVector3Array()
		var z := (i-2.5)*.211
		for xy in sections:
			panel.append(Vector3(xy.x+z*z*.382,xy.y-z*z*.584,z))
		if i>0:
			for j in sections.size()-1:
				var paint := BONE if i%2==0 else ORANGE
				if j==sections.size()-2: paint=RUST
				p.quad(previous[j],previous[j+1],panel[j+1],panel[j],paint)
		if i in [0,5]:
			for j in sections.size()-1:
				_tube(p,panel[j],panel[j+1],.017,RUST,4)
			_tube(p,Vector3.ZERO,panel[0],.018,BONE,4)
			_tube(p,Vector3.ZERO,panel[5],.016,INK,4)
		previous = panel
	return _batch(p)
