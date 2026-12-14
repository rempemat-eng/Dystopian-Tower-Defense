extends RefCounted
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
const GREEN := Color("d0b257")
const TEAL := Color("396c67")
const BLACKTOP := Color("283f40")
const TIRE := .294
const HINGE := Vector3(-.879,.643,0)
const LIFT := Vector3(-.17,.396,0)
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
	rig.gate = _part(rig.bed,"Gate",Vector3(.013,.426,0),_gate)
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
	p.box(Vector3(0,.39,0),Vector3(1.97,.247,.715),COAL)
	for side in [-1.,1.]:
		var z:float = side*.352
		p.box(Vector3(-.28,.526,z),Vector3(1.32,.109,.086),RUST)
		p.box(Vector3(-.043,.32,z),Vector3(.532,.252,.194),IRON)
		p.box(Vector3(.112,.244,side*.489),Vector3(.343,.066,.109),OCHRE)
		p.box(Vector3(-.951,.491,z),Vector3(.094,.157,.192),IRON)
		p.box(Vector3(-1.006,.508,z),Vector3(.038,.085,.129),FIRE)
		p.box(Vector3(.665,.648,side*.423),Vector3(.719,.086,.309),FIRE)
	# Blunt bumper, deep radiator and recessed headlamps.
	p.box(Vector3(.996,.342,0),Vector3(.135,.17,1.034),IRON)
	p.box(Vector3(.711,.676,0),Vector3(.544,.54,.846),RUST)
	p.box(Vector3(.975,.677,0),Vector3(.058,.389,.57),COAL)
	for i in 3:
		p.box(Vector3(1.011,.55+i*.114,0),Vector3(.033,.038,.551),SILVER)
	for side in [-1.,1.]:
		p.box(Vector3(.996,.604,.391*side),Vector3(.034,.15,.125),WHITE)
		p.box(Vector3(.979,.884,.404*side),Vector3(.093,.162,.212),FIRE)
	# Tall windscreen and offset sun visor.
	p.box(Vector3(.652,.833,.237),Vector3(.553,.351,.501),FIRE)
	p.box(Vector3(.652,1.097,.237),Vector3(.519,.248,.463),Color("314847"))
	# Ladder rails flank the recessed cab step. A battered service panel
	# sits under the glass. Its seal is partly obscured by a chalk run.
	p.box(Vector3(.471,1.086,.474),Vector3(.105,.251,.056),RUST)
	p.box(Vector3(.645,.849,.493),Vector3(.424,.217,.049),OCHRE)
	p.box(Vector3(.506,.918,.521),Vector3(.093,.026,.027),IRON)
	Shop.seal(p,Vector3(.716,.843,.521),Vector3.BACK,Vector3.UP,.119)
	Shop.wear(p,Vector3(.798,.956,.523),Vector3.LEFT*.135,Vector3.DOWN*.12,FOG)
	for x in [.004,.281]:
		Steel._brace(p,Vector3(x,.201,.524),Vector3(x,.76,.524),.033,IRON)
	for i in 3:
		p.box(Vector3(.141,.329+i*.133,.534),Vector3(.329,.036,.064),SILVER)
	p.box(Vector3(.561,.776,-.503),Vector3(.32,.182,.057),SHALE)
	Shop.wear(p,Vector3(.702,.848,-.534),Vector3.LEFT*.163,Vector3.DOWN*.109,RUST)
	for side in [-1.,1.]:
		p.box(Vector3(.92,1.098,.236+side*.225),Vector3(.062,.283,.048),RUST)
	p.box(Vector3(.674,1.255,.233),Vector3(.633,.098,.564),FIRE)
	for i in 2:
		p.box(Vector3(.735,1.31,.131+i*.184),Vector3(.484,.019,.099),WHITE)
	# Chalk from the raised tray drifts onto the driver's visor.
	Shop.wear(p,Vector3(.436,1.308,.492),Vector3.RIGHT*.191,Vector3.FORWARD*.154,FOG)
	Shop.wear(p,Vector3(.974,1.307,.266),Vector3.FORWARD*.065,Vector3.LEFT*.189,RUST)
	Shop.wear(p,Vector3(.976,1.326,.284),Vector3.BACK*.075,Vector3.LEFT*.206,FIRE)
	Shop.wear(p,Vector3(1.068,.426,.497),Vector3.FORWARD*.187,Vector3.DOWN*.143,SILVER)
	Steel._drum(p,Vector3(.46,1.304,.233),.036,.093,IRON)
	Steel._drum(p,Vector3(.46,1.34,.233),.094,.067,OCHRE,.051)
	p.box(Vector3(.6,.98,-.231),Vector3(.505,.167,.379),IRON)
	for i in 4:
		p.box(Vector3(.445+.099*i,1.071,-.241),Vector3(.048,.029,.331),SILVER)
	Steel._drum(p,Vector3(.338,.64,-.397),.764,.065,IRON)
	Steel._drum(p,Vector3(.338,.839,-.397),.376,.091,SILVER)
	Steel._drum(p,Vector3(.338,1.4,-.397),.064,.083,COAL)

static func _axle(p:P):
	for side in [-1.,1.]:
		var along:Vector3 = Vector3.BACK*side
		Steel._shaft(p,.303*along,.59*along,TIRE,COAL,-1,12)
		Shop.disk(p,.595*along,along,.225,IRON,10)
		Shop.disk(p,.601*along,along,.158,OCHRE)
		Shop.disk(p,.607*along,along,.083,RUST,6)
		for i in 10:
			var grip := Vector3.UP.rotated(Vector3.BACK,TAU*i/10)*TIRE*.963
			Steel._brace(p,.319*along+grip,.573*along+grip,.057,Color("544b40"))

static func _ram(p:P):
	for z in [-.289,.289]:
		var a := Vector3(0,0,z)
		Steel._shaft(p,a,a+Vector3.RIGHT*.56,.067,OCHRE)
		Steel._shaft(p,a+Vector3.RIGHT*.56,a+Vector3.RIGHT,.042,WHITE)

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
		for fraction in [.04,.35,.66,.97]:
			Steel._brace(p,a.lerp(b,fraction),d.lerp(c,fraction),.079,FIRE)
		Steel._brace(p,d,c,.087,FIRE)
		# Pale deposits sit on the angle iron and trail down the tray.
		var streak:Vector3 = Vector3.BACK*.036*side
		Shop.wear(p,d.lerp(c,.59)+streak,(d-c)*.167,(a-d)*.551,FOG)
		Shop.wear(p,d.lerp(c,.84)+streak,(d-c)*.12,(b-c)*.332,SHALE)
		Shop.wear(p,d.lerp(c,.214)+streak,(d-c)*.139,(a-d)*.213,WHITE)
	p.box(Vector3(1.039,.314,0),Vector3(.09,.484,1.118),FIRE)
	# Broken limestone. Each shoulder of the load ends at a different height.
	for lump in [Vector4(.285,.073,.471,.379),Vector4(.704,-.117,.562,.361),
			Vector4(.82,.287,.467,.262),Vector4(.244,-.288,.397,.217),
			Vector4(.488,.271,.545,.182),Vector4(.446,-.192,.424,.168)]:
		var low := p.ring(lump.x,.135,lump.y,lump.w*1.114,lump.w,7)
		var high := p.ring(lump.x-.037,lump.z,lump.y,lump.w*.81,lump.w*.812,7)
		for i in 7:
			low[i] = low[i].clamp(Vector3(.054,0,-.421),Vector3(.941,1,.421))
			high[i] = high[i].clamp(Vector3(.054,0,-.509),Vector3(.941,1,.509))
		p.band(low,high,SHALE)
		for i in 7:
			var crown := Vector3(lump.x+.053,lump.z+lump.w*.492,lump.y+.021)
			p.triangle(high[i],high[(i+1)%7],crown,WHITE if i in [0,5,6] else FOG if i in [1,2,4] else SHALE)

static func _gate(p:P):
	p.box(Vector3(0,-.169,0),Vector3(.078,.372,1.04),RUST)
	p.box(Vector3(0,0,0),Vector3(.101,.084,1.179),FIRE)
	for i in 4:
		p.box(Vector3(-.043,-.189,-.434+i*.287),Vector3(.028,.271,.074),FIRE)

# A centrifugal fan lets the player read both the rotor speed and outlet
# direction from above, including when the nozzle points up the screen.
static func _stand(p:P):
	for i in 3:
		var yaw := TAU*i/3+.35
		var foot := Vector3.RIGHT.rotated(Vector3.UP,yaw)*.633
		p.box(foot+Vector3.UP*.101,Vector3(.443,.301,.426),IRON,yaw)
		p.box(foot+Vector3.UP*.273,Vector3(.383,.076,.412),TEAL,yaw)
		p.box(foot*1.344+Vector3.UP*.146,Vector3(.063,.164,.386),GREEN,yaw)
		Steel._brace(p,foot+Vector3.UP*.291,Vector3.UP*.576,.204,BLACKTOP)
		Steel._drum(p,foot*1.123+Vector3.UP*.312,.044,.066,FOG,-1,6)
	Steel._drum(p,Vector3.UP*.243,.253,.327,IRON)
	Steel._drum(p,Vector3.UP*.491,.145,.571,TEAL,.46,12)
	Steel._drum(p,Vector3.UP*.637,.052,.456,GREEN,-1,12)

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
	Steel._rim(p,AXIS+Vector3.UP*.115,Vector3.UP,.735,.072,FOG)
	# A paired drive box on the back of the casing.
	for side in [-1.,1.]:
		var pod := AXIS+Vector3(-.487,-.218,.529*side)
		p.box(pod,Vector3(.283,.33,.206),BLACKTOP)
		p.box(pod+Vector3.UP*.198,Vector3(.246,.08,.194),GREEN)
	# Flared outlet, open slats and a painted arrow above the streamers.
	p.box(Vector3(.633,.018,0),Vector3(.545,.476,.797),TEAL)
	p.box(Vector3(.916,.032,0),Vector3(.045,.36,.753),COAL)
	for side in [-1.,1.]:
		p.box(Vector3(.846,.041,.413*side),Vector3(.133,.485,.057),GREEN)
		p.box(Vector3(.94,.018,.187*side),Vector3(.034,.369,.058),IRON)
	# Recessed arrowhead high enough to read even facing upscreen.
	p.box(Vector3(.76,.387,0),Vector3(.396,.275,.656),BLACKTOP)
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
			p.quad(last_a,a,b,last_b,GREEN if j<2 else (FIRE if i==0 else WHITE))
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
