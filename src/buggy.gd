extends Node3D
## A stripped salt-flat racer. The shared shell, axles and fabric are built
## once per world. Local +X is forward and the brake packs behind the seat.
const Batch = preload("res://src/props.gd")
const INK := Color("221c26")
const RUBBER := Color("34303a")
const STEEL := Color("918479")
const GOLD := Color("ffb63a")
const BLUE := Color("45baff")
const DEEP := Color("19508e")
const BONE := Color("fff0bc")
const ORANGE := Color("ed381d")
const RUST := Color("aa301b")
const WHITE := Color("fff9e2")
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
	var node := p.mesh()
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

static func _tires(radius:float,width:float,tread:float) -> Dictionary:
	var p := Batch.new()
	for side in [-1.,1.]:
		var z:float = (width+tread*.5)*side
		var rim := Vector3.BACK*z
		_tube(p,rim-Vector3.BACK*(side*tread),rim,radius,INK,12)
		_tube(p,rim,rim+Vector3.BACK*side*.016,radius*.677,RUBBER,10)
		_tube(p,rim,rim+Vector3.BACK*side*.023,radius*.503,GOLD,8)
		_tube(p,rim,rim+Vector3.BACK*side*.034,radius*.232,INK,6)
		for lug in 8:
			var a := Vector3.RIGHT.rotated(Vector3.BACK,lug*TAU/8)*radius*.976
			var b:Vector3 = Vector3.BACK*(width+tread*.391)*side
			var c:Vector3 = Vector3.BACK*(width-tread*.357)*side
			_tube(p,a+b,a+c,.024,RUBBER,4)
	return _batch(p)

static func _body() -> Dictionary:
	var p := Batch.new()
	# Exposed wheels, steel lower rails and two unpainted shocks.
	p.box(Vector3(0,.22,0),Vector3(1.18,.143,.49),INK)
	p.box(Vector3(-.11,.343,0),Vector3(.89,.205,.58),DEEP)
	for side in [-1.,1.]:
		var z:float = side*.26
		_tube(p,Vector3(-.35,.267,z),Vector3(.51,.168,side*.342),.035,STEEL)
		_tube(p,Vector3(.199,.381,z*.613),Vector3(.474,.189,side*.346),.044,GOLD)
		p.box(Vector3(.053,.237,side*.325),Vector3(.453,.08,.114),GOLD)
		p.box(Vector3(.021,.408,z),Vector3(.462,.188,.081),BLUE)
	# Chopped nose with an off-center salvage stripe down the bonnet.
	var nose := Vector3(.648,.345,0)
	p.box(nose,Vector3(.12,.169,.448),INK)
	_tube(p,Vector3(.684,.183,-.284),Vector3(.684,.183,.284),.038,STEEL)
	for i in [-1.,1.]:
		_tube(p,nose+Vector3(0,.046,.138*i),nose+Vector3(.069,.046,.138*i),.062,WHITE,8)
	var cuts := [-.214,-.135,-.033,.214]
	for j in 3:
		var a := Vector3(.164,.53,cuts[j])
		var b := Vector3(.621,.427,cuts[j]*.9)
		var c := Vector3(.621,.427,cuts[j+1]*.9)
		var d := Vector3(.164,.53,cuts[j+1])
		p.quad(a,b,c,d,BONE if j==1 else BLUE)
		if j==0: p.quad(a-Vector3.UP*.243,b-Vector3.UP*.193,b,a,DEEP)
		if j==2: p.quad(c-Vector3.UP*.193,d-Vector3.UP*.243,d,c,DEEP)
	# A replacement hinge and a pair of punched louvers in the hood.
	p.box(Vector3(.589,.446,-.081),Vector3(.048,.016,.1),STEEL)
	for slit in 2:
		p.box(Vector3(.291+.076*slit,.504-.017*slit,.096),Vector3(.03,.022,.167),DEEP)
	# Open cab. A yellow helmet peeks through the sun-bleached cage.
	p.box(Vector3(-.06,.498,0),Vector3(.441,.15,.433),INK)
	_tube(p,Vector3(-.094,.551,0),Vector3(-.094,.747,0),.137,GOLD,8)
	p.box(Vector3(.014,.664,0),Vector3(.081,.086,.227),INK)
	for side in [-1.,1.]:
		var apex := Vector3(-.213,.814,side*.218)
		_tube(p,Vector3(.225,.441,.249*side),apex,.038,BONE)
		_tube(p,apex,Vector3(-.429,.426,.265*side),.042,BONE)
		_tube(p,Vector3(-.568,.364,.211*side),Vector3(-.647,.607,.231*side),.046,STEEL)
		p.box(Vector3(-.599,.409,.254*side),Vector3(.077,.095,.091),ORANGE)
	_tube(p,Vector3(-.213,.814,-.224),Vector3(-.213,.814,.224),.048,BONE)
	# The orange parcel opens into the same striped cloth under braking.
	p.box(Vector3(-.431,.456,0),Vector3(.386,.086,.593),INK)
	p.box(PACK-Vector3.UP*.091,Vector3(.247,.19,.572),ORANGE)
	for side in [-1.,1.]:
		p.box(PACK+Vector3(0,-.078,.137*side),Vector3(.253,.193,.069),BONE)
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
