extends RefCounted
const Ticket = preload("res://src/dispatch.gd")
## Limekiln Cut machinery. All shells in the convoy and the HUD share meshes,
## but each set of hinges, axles and streamers moves independently.
const P = preload("res://src/props.gd")
const Shop = preload("res://src/buggy.gd")
const Steel = preload("res://src/fittings.gd")
const IRON := Color("474440")
const COAL := Color("242321")
const SILVER := Color("978b7b")
const WHITE := Color("e2d7bd")
const FOG := Color("c5c0a9")
const SHALE := Color("8c8070")
const FIRE := Color("b35834")
const RUST := Color("773924")
const OCHRE := Color("d59236")
const GREEN := Color("b28952")
const TEAL := Color("396c67")
const BLACKTOP := Color("283f40")
const Works = preload("res://src/coachwork.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const TIRE := .213
const HINGE := Vector3(-.879,.493,0)
const LIFT := Vector3(-.17,.294,0)
const AXIS := Vector3(-.166,.378,0)
const SEAT := Vector3(0,.772,0)

class Tipper extends Node3D:
	var front: MeshInstance3D
	var rear: MeshInstance3D
	var bed: MeshInstance3D
	var piston: MeshInstance3D
	var gate: MeshInstance3D
	var lift := 0.0
	var last_distance := 0.0
	var still := 1.0

	func advance(distance:float,dt:float):
		front.rotation.z = -distance/TIRE
		rear.rotation.z = front.rotation.z
		# On the road the loaded tray seesaws slightly on its hydraulic ram.
		# A stationary truck settles on the chassis and the tailgate closes.
		# A 120 Hz display can render a simulation sample twice. Wait for
		# several missed motion samples before lowering the load.
		still = 0.0 if distance>last_distance else still+dt
		last_distance = distance
		var rolling := still<.067
		lift = move_toward(lift,1.0 if rolling else 0.0,dt*(2.4 if rolling else 4.2))
		bed.rotation.z = .033+lift*(.224+.046*sin(distance*3.9))
		gate.rotation.z = -lift*(.306+.041*sin(distance*9.3))
		var end := bed.transform * Vector3(.909,0,0)
		var rod := end-LIFT
		piston.rotation.z = atan2(rod.y,rod.x)
		piston.scale.x = rod.length()

class Fan extends Node3D:
	var head: MeshInstance3D
	var wheel: MeshInstance3D
	var strips: Array[MeshInstance3D] = []
	var speed := 0.0
	var angle := 0.0

	func advance(aim:float,running:bool,dt:float):
		# The painted arrow follows the actual wind vector, even on pause.
		# Only the impeller coasts. Cotton scraps droop as it loses speed.
		head.rotation.y = -aim
		speed = move_toward(speed,9.5 if running else .78,dt*(24 if running else 8))
		angle = fposmod(angle+speed*dt,TAU)
		wheel.rotation.y = angle
		var taut := smoothstep(1,8,speed)
		for i in strips.size():
			var wave := angle*3+i*2.9
			strips[i].rotation = Vector3(.215*cos(wave),.193*sin(wave),lerpf(-1.22,.062,taut)+.125*sin(wave*2))

var _meshes := {}
var _paint := StandardMaterial3D.new()

func _init():
	_paint.vertex_color_use_as_albedo = true
	_paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	_paint.roughness = .95

func _part(parent:Node,label:String,at:Vector3,draw:Callable) -> MeshInstance3D:
	var key := draw.get_method()
	if not _meshes.has(key):
		var p := P.new()
		draw.call(p)
		for i in p.colors.size(): p.colors[i] = p.colors[i].srgb_to_linear()
		var mesh := p.mesh(true)
		_meshes[key] = mesh.mesh
		mesh.free()
	var result := MeshInstance3D.new()
	result.name = label
	result.mesh = _meshes[key]
	result.material_override = _paint
	result.position = at
	parent.add_child(result)
	return result

func tipper() -> Tipper:
	var rig := Tipper.new()
	rig.name = "Tipper"
	_part(rig,"Paint",Vector3.ZERO,_cab)
	rig.front = _part(rig,"Front",Vector3(.625,TIRE,0),_axle)
	rig.rear = _part(rig,"Rear",Vector3(-.657,TIRE,0),_axle)
	rig.piston = _part(rig,"Ram",LIFT,_ram)
	rig.bed = _part(rig,"Tray",HINGE,_tray)
	rig.gate = _part(rig.bed,"Gate",Vector3(.013,.35,0),_gate)
	rig.advance(0,0)
	return rig

func fan() -> Fan:
	var rig := Fan.new()
	rig.name = "Fan"
	_part(rig,"Plinth",Vector3.ZERO,_stand)
	rig.head = _part(rig,"Head",SEAT,_blower)
	rig.wheel = _part(rig.head,"Impeller",AXIS,_impeller)
	for side in [-1,1]:
		var strip := _part(rig.head,"Streamer"+str(side),Vector3(.938,.173,.226*side),_ribbon)
		if side<0: strip.scale.x=.68
		rig.strips.append(strip)
	return rig

# A quarry hauler with a half cab. The radiator occupies the driver's right.
static func _cab(p:P):
	p.box(Vector3(0,.273,0),Vector3(1.947,.153,.539),COAL)
	p.box(Vector3(-.286,.382,0),Vector3(1.29,.098,.602),RUST)
	Works.press(p,Vector3(.675,.553,0),Vector3(.667,.238,.723),FIRE,.031)
	Works.press(p,Vector3(.967,.241,0),Vector3(.17,.129,.834),IRON,.018)
	p.box(Vector3(.993,.47,0),Vector3(.055,.314,.451),COAL)
	for i in 5:
		p.box(Vector3(1.024,.365+i*.055,0),Vector3(.018,.013,.422),SILVER)
	for side:float in [-1.,1.]:
		var z:=Z*side
		p.box(Vector3(-.03,.246,side*.307),Vector3(.52,.208,.126),IRON)
		p.box(Vector3(-.97,.383,side*.297),Vector3(.073,.096,.17),IRON)
		p.box(Vector3(-1.011,.387,side*.297),Vector3(.02,.047,.116),FIRE)
		p.box(Vector3(.672,.482,side*.352),Vector3(.68,.047,.225),RUST)
		p.box(Vector3(1.009,.48,.311*side),Vector3(.041,.081,.098),WHITE)
		p.box(Vector3(.991,.588,.316*side),Vector3(.039,.049,.091),OCHRE)
		# Angled outriggers keep the steel mudguards clear of the tyres.
		for x in [-.657,.625]:
			Works.arch(p,Vector3(x,TIRE,0)+z*.448,.236,side,RUST if x<0 else FIRE)
			p.box(Vector3(x-.248,.315,.366*side),Vector3(.023,.286,.139),COAL)
		Shop.wear(p,Vector3(.258,.342,.373*side),-X*.232,-Y*.094,SHALE)
	# Offset cab with a deep sun shade over the windscreen.
	Works.press(p,Vector3(.633,.629,.197),Vector3(.544,.179,.416),FIRE,.019)
	Works.screen(p,Vector3(.639,.818,.197),Vector3(.493,.22,.398),.098,RUST)
	Works.press(p,Vector3(.632,.947,.197),Vector3(.571,.063,.451),FIRE,.018)
	p.box(Vector3(.624,.98,.289),Vector3(.501,.006,.09),WHITE)
	p.box(Vector3(.621,.626,.411),Vector3(.386,.158,.023),TEAL)
	p.box(Vector3(.502,.67,.427),Vector3(.081,.018,.018),IRON)
	Ticket.ticket(p,Vector3(.714,.996,.064),X*.129,Z*.097,7)
	Shop.wear(p,Vector3(.768,.702,.427),-X*.13,-Y*.079,FOG)
	Shop.wear(p,Vector3(.405,.98,.367),X*.125,-Z*.113,FOG)
	Shop.wear(p,Vector3(.871,.985,.331),-Z*.072,-X*.156,RUST)
	Steel._brace(p,Vector3(.767,.898,.385),Vector3(.836,.902,.473),.017,IRON)
	p.box(Vector3(.841,.866,.474),Vector3(.046,.103,.047),COAL)
	# Four treads up to the catwalk. The side gate opens towards the bed.
	p.box(Vector3(.267,.462,.398),Vector3(.398,.035,.145),SILVER)
	for x in [.077,.288]:
		Steel._brace(p,Vector3(x,.114,.424),Vector3(x,.67,.424),.018,IRON)
	for i in 4:
		p.box(Vector3(.183,.145+i*.101,.425),Vector3(.224,.023,.066),SILVER)
	# A return grab rail above the top tread joins the door jamb.
	Works.tube(p,Vector3(.077,.669,.424),Vector3(.383,.669,.424),.013,SILVER)
	p.box(Vector3(.363,.637,.405),Vector3(.079,.084,.058),RUST)
	Works.collar(p,Vector3(.444,.978,.091),.021,.057,IRON,8)
	Works.collar(p,Vector3(.444,.999,.091),.06,.039,OCHRE,8,.031)
	# Louvered radiator and the blackened top of a wrapped stack.
	Works.press(p,Vector3(.648,.713,-.188),Vector3(.505,.107,.301),IRON,.019)
	for i in 6:
		p.box(Vector3(.486+.066*i,.77,-.189),Vector3(.027,.014,.238),SILVER)
	var foot:=Vector3(.363,.57,-.328)
	Works.collar(p,foot,.476,.039,IRON)
	Works.collar(p,foot+.117*Y,.221,.061,SILVER)
	Shop.disk(p,foot+.479*Y,Y,.032,COAL,10)

static func _axle(p:P):
	for side:float in [-1.,1.]:
		Works.wheel(p,Vector3.ZERO,side,TIRE,.233,.428,OCHRE,16)
		for i in 12:
			var n:=Y.rotated(Z,TAU*i/12)
			var at:=n*TIRE+Z*.248*side
			var far:=at+Z*.173*side+n.cross(Z)*.043
			var w:=n.cross(Z)*.012
			p.quad(at-w,at+w,far+w,far-w,Color("4b453d"))

static func _ram(p:P):
	for z in [-.225,.225]:
		var a := Vector3(0,0,z)
		Steel._shaft(p,a,a+Vector3.RIGHT*.56,.043,OCHRE)
		Steel._shaft(p,a+Vector3.RIGHT*.56,a+Vector3.RIGHT,.026,WHITE)

static func _tray(p:P):
	p.box(Vector3(.493,.053,0),Vector3(1.107,.122,.957),IRON)
	for side in [-1.,1.]:
		# Splayed pressed steel and sunlit ribs. The tray pivots at its tail.
		var a := Vector3(-.046,.038,.441*side)
		var b := Vector3(1.037,.038,.441*side)
		var c := Vector3(1.155,.539,.574*side)
		var d := Vector3(-.005,.418,.574*side)
		p.quad(a,b,c,d,RUST)
		var offset:Vector3 = Vector3.BACK*.012*side
		p.quad(a.lerp(d,.52)+offset,b.lerp(c,.52)+offset,b.lerp(c,.76)+offset,a.lerp(d,.76)+offset,FOG)
		for fraction in [.04,.264,.49,.74,.97]:
			Steel._brace(p,a.lerp(b,fraction),d.lerp(c,fraction),.052,FIRE)
		Steel._brace(p,d,c,.059,FIRE)
		# Pale deposits sit on the angle iron and trail down the tray.
		var streak:Vector3 = Vector3.BACK*.036*side
		Shop.wear(p,d.lerp(c,.59)+streak,(d-c)*.167,(a-d)*.551,FOG)
		Shop.wear(p,d.lerp(c,.84)+streak,(d-c)*.12,(b-c)*.332,SHALE)
		Shop.wear(p,d.lerp(c,.214)+streak,(d-c)*.139,(a-d)*.213,WHITE)
	p.box(Vector3(1.039,.314,0),Vector3(.09,.484,1.118),FIRE)
	# Uneven scree between the tray sides. A single shared surface prevents
	# intersecting chunks and leaves the chalk slope readable at a distance.
	var rng:=RandomNumberGenerator.new()
	rng.seed=704
	var last:=PackedVector3Array()
	var load_start:=p.verts.size()
	for i in 10:
		var row:=PackedVector3Array()
		for j in 9:
			var x:=.061+i*.102
			var z:=(j-4)*.115
			var h:=.401+.072*x+.21*sin(PI*i/9.)*sin(PI*j/8.)
			if i in [0,9] or j in [0,8]: h-=.076
			row.append(Vector3(x+rng.randf_range(-.032,.032),h+rng.randf_range(-.027,.028),z+rng.randf_range(-.031,.031)))
			if i and j:
				p.triangle(last[j-1],row[j-1],row[j],FOG.lerp(WHITE,rng.randf()))
				p.triangle(row[j],last[j],last[j-1],FOG.lerp(SHALE,rng.randf()*.273))
		last=row
	# Chalk is powdery. Soften the small slopes and keep the tray edges hard.
	for i in range(load_start,p.normals.size()):
		p.normals[i]=p.normals[i].lerp(Y,.61).normalized()
	# Ragged two-piece cover held at the side boards. Tailward gap
	# exposes the stone, with fines trailing from the loose clasp.
	for side:float in [-1.,1.]:
		var a:=Vector3(.082,.505,.494*side)
		var c:=Vector3(.159,.625,.284*side)
		for i in 7:
			var x:=.095+.13*(i+1)
			var b:=Vector3(x,.522+.032*x,.495*side)
			var flap:=Vector3(x,.54+.186*sin(PI*x),side*(.23+.099*sin(i*2.61+side)))
			p.quad(a,b,flap,c,GREEN if i!=4 else SHALE)
			if i%2==0:p.triangle(c,flap,c.lerp(flap,.49)+Vector3(.037,-.043,-.052*side),SHALE)
			a=b
			c=flap
	Works.form(p,Vector3(1.,.816,.759))

static func _gate(p:P):
	Works.press(p,Vector3(0,-.14,0),Vector3(.058,.312,.808),RUST,.012)
	p.box(Vector3(0,0,0),Vector3(.068,.057,.882),FIRE)
	for i in 4:
		p.box(Vector3(-.035,-.152,-.337+i*.222),Vector3(.022,.235,.044),FIRE)
	for i in 4:
		var tip:=Vector3(-.048,-.073,.024+.016*i)
		p.triangle(tip,tip+Z*.021,tip-Y*(.16+.021*(i%2)),FOG if i else WHITE)

# A centrifugal fan lets the player read both the rotor speed and outlet
# direction from above, including when the nozzle points up the screen.
static func _stand(p:P):
	# A steel pallet with channels for forks and a detachable motor box.
	for x in [-.552,.552]:
		p.box(Vector3(x,.19,0),Vector3(.155,.096,1.24),TEAL)
	for s:float in [-1.,1.]:
		p.box(Vector3(0,.066,.441*s),Vector3(1.452,.151,.176),IRON)
		p.box(Vector3(0,.133,.441*s),Vector3(1.501,.028,.212),SILVER)
		p.box(Vector3(.751,.084,.441*s),Vector3(.013,.071,.138),COAL)
		Steel._brace(p,Vector3(-.553,.205,.414*s),Vector3(.024,.546,.174*s),.079,IRON)
		Steel._brace(p,Vector3(.553,.205,.414*s),Vector3(.024,.546,.174*s),.079,IRON)
		for x in [-.552,.552]:
			Works.collar(p,Vector3(x,.238,.421*s),.044,.045,SILVER,6)
	Works.press(p,Vector3(0,.283,0),Vector3(.797,.262,.505),BLACKTOP,.034)
	Works.collar(p,Vector3(0,.408,0),.246,.318,IRON,16,.37)
	Works.collar(p,Vector3(0,.639,0),.074,.427,TEAL,16)
	Works.collar(p,Vector3(0,.704,0),.063,.341,SILVER,16)
	Works.press(p,Vector3(-.204,.278,.501),Vector3(.427,.261,.237),RUST,.026)
	Shop.seal(p,Vector3(-.208,.284,.624),Z,Y,.119)

static func _blower(p:P):
	# Rebuilt pump casing, deep black throat and one red service latch.
	Steel._drum(p,AXIS-Vector3.UP*.511,.206,.537,BLACKTOP,.777,16)
	Steel._drum(p,AXIS-Vector3.UP*.308,.341,.781,TEAL,-1,16)
	Steel._drum(p,AXIS-Vector3.UP*.071,.112,.677,COAL,-1,16)
	Steel._drum(p,AXIS+Vector3.UP*.041,.009,.636,BLACKTOP,-1,16)
	for i in 6:
		var yaw := PI*(i*2+1)/6
		var u := Vector3.RIGHT.rotated(Vector3.UP,yaw)
		p.box(AXIS+u*.737,Vector3(.144,.239,.129),SILVER if i else FIRE,yaw)
	Works.rim(p,AXIS+Y*.115,Y,.735,.044,SILVER)
	# A fixed pair of guards and one repaired vane expose the rotor speed.
	for z in [-.224,.224]:
		Steel._brace(p,AXIS+Vector3(-.644,.266,z),AXIS+Vector3(.644,.266,z),.018,SILVER)
		for x in [-.644,.644]:
			Steel._brace(p,AXIS+Vector3(x,.063,z),AXIS+Vector3(x,.263,z),.022,IRON)
	for i in 3:
		p.box(Vector3(.944,-.071+i*.105,0),Vector3(.022,.024,.684),SILVER)
	Shop.wear(p,Vector3(.733,.538,.293),-X*.114,-Z*.164,RUST)
	# A paired drive box on the back of the casing.
	for side in [-1.,1.]:
		var pod := AXIS+Vector3(-.487,-.218,.529*side)
		p.box(pod,Vector3(.283,.33,.206),BLACKTOP)
		p.box(pod+Vector3.UP*.198,Vector3(.246,.08,.194),GREEN)
	# Flared outlet, open slats and a painted arrow above the streamers.
	Works.press(p,Vector3(.633,.018,0),Vector3(.545,.476,.797),TEAL,.049)
	p.box(Vector3(.916,.032,0),Vector3(.045,.36,.753),COAL)
	for side in [-1.,1.]:
		p.box(Vector3(.846,.041,.413*side),Vector3(.133,.485,.057),GREEN)
		p.box(Vector3(.94,.018,.187*side),Vector3(.034,.369,.058),IRON)
	# Recessed arrowhead high enough to read even facing upscreen.
	Works.press(p,Vector3(.758,.389,0),Vector3(.429,.285,.663),BLACKTOP,.036)
	for side in [-1.,1.]:
		p.quad(Vector3(.58,.542,.301*side),Vector3(.78,.542,.301*side),Vector3(1.012,.542,0),Vector3(.81,.542,0),WHITE)
		p.box(Vector3(.853,.372,.35*side),Vector3(.18,.175,.062),TEAL)
	p.box(Vector3(.859,.246,0),Vector3(.114,.056,.88),GREEN)
	p.box(Vector3(.886,-.192,0),Vector3(.07,.067,.88),BLACKTOP)

# Curved impeller vanes, each cut from three panels. A single patched tip
# breaks the fivefold symmetry so the rotation remains legible at 2× speed.
static func _impeller(p:P):
	for i in 5:
		var yaw := i*TAU/5
		var last_a := Vector3(.134,.166,-.066).rotated(Vector3.UP,yaw)
		var last_b := Vector3(.134,.153,.066).rotated(Vector3.UP,yaw)
		for j in 3:
			var r:float = [.341,.54,.661][j]
			var angle:float = yaw+[.09,.292,.459][j]
			var a := Vector3(r,.233,-.119).rotated(Vector3.UP,angle)
			var b := Vector3(r,.088,.113).rotated(Vector3.UP,angle)
			p.quad(last_a,a,b,last_b,SILVER if j<2 else (FIRE if i==0 else WHITE))
			p.quad(last_a-Vector3.UP*.062,a-Vector3.UP*.062,a,last_a,TEAL)
			last_a = a
			last_b = b
	Steel._drum(p,Vector3.UP*.05,.172,.207,IRON,.187,10)
	Steel._drum(p,Vector3.UP*.224,.143,.168,OCHRE,.076,8)
	Steel._drum(p,Vector3.UP*.367,.019,.07,WHITE,-1,6)

static func _ribbon(p:P):
	var a := Vector3(0,0,-.061)
	var b := Vector3(0,0,.061)
	for i in 3:
		var seam := Vector3((i+1)*.148,.043*(1 if i==1 else -1),0)
		var c := seam+Vector3(0,0,-.058)
		var d := seam+Vector3(.065 if i==2 else 0.,0,.061)
		p.quad(a,c,d,b,WHITE if i==1 else FIRE)
		a=c
		b=d
