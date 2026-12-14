extends RefCounted
## Recovery truck and material cache shared with heavy plant.
const P = preload("res://src/props.gd")
const Iron = preload("res://src/fittings.gd")
const INK := Color("232629")
const RAIL := Color("49484a")
const SILVER := Color("a6a79d")
const WHITE := Color("e2d5b4")
const FIRE := Color("ce5237")
const AMBER := Color("d6a049")
const COPPER := Color("a15e3a")
const PINE := Color("314d45")
const SEA := Color("487371")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const WHEEL := .157

class Flatbed extends Node3D:
	var front:MeshInstance3D
	var rear:MeshInstance3D
	var ramp:MeshInstance3D
	var beacon:MeshInstance3D
	var drop := 0.

	func advance(distance:float,working:bool,time:float,dt:float):
		front.rotation.z = -distance/WHEEL
		rear.rotation.z = front.rotation.z
		drop = move_toward(drop,1. if working else 0.,dt*3.9)
		ramp.rotation.z = lerpf(-1.34,.798,smoothstep(0,1,drop))
		# As the ramp unfolds the hinge slides forward in the deck runners.
		ramp.position.x = -.642+maxf(0.,.58*cos(ramp.rotation.z)-.41)
		beacon.visible = working
		if working:
			beacon.rotation.y = time*11.
			beacon.scale.y = .89+.21*cos(time*22.)

var meshes := {}
var paint := StandardMaterial3D.new()
var lights := StandardMaterial3D.new()

func _init():
	for mat in [paint,lights]:
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 1.
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	lights.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func _part(parent:Node,label:String,at:Vector3,bake:Callable,suffix:="",lit:=false) -> MeshInstance3D:
	var id := String(bake.get_method())+suffix
	if not meshes.has(id):
		var p := P.new()
		bake.call(p)
		for i in p.colors.size():
			p.colors[i]=p.colors[i].srgb_to_linear()
		var result := p.mesh(true)
		meshes[id] = result.mesh
		result.free()
	var part := MeshInstance3D.new()
	part.name = label
	part.position = at
	part.mesh = meshes[id]
	part.material_override = lights if lit else paint
	if lit: part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part

func flatbed() -> Flatbed:
	var truck := Flatbed.new()
	truck.name = "Flatbed"
	_part(truck,"Paint",Vector3.ZERO,_body)
	truck.front = _part(truck,"Front",Vector3(.776,WHEEL,0),_wheels)
	truck.rear = _part(truck,"Rear",Vector3(-.487,WHEEL,0),_wheels)
	truck.ramp = _part(truck,"Ramp",Vector3(-.642,.357,0),_ramp)
	truck.beacon = _part(truck,"WorkLight",Vector3(.272,.868,0),_beacon,"",true)
	truck.advance(0,false,0,0)
	return truck

const Shop = preload("res://src/buggy.gd")

const Works = preload("res://src/coachwork.gd")

static func _body(p:P):
	# Stubby cab-over leaves most of the chassis for the recovery bed.
	p.box(Vector3(.197,.218,0),Vector3(1.621,.122,.461),INK)
	Works.press(p,Vector3(.713,.448,0),Vector3(.602,.24,.661),SEA,.024)
	Works.screen(p,Vector3(.716,.639,0),Vector3(.568,.206,.649),.084,PINE)
	Works.press(p,Vector3(.666,.759,0),Vector3(.629,.071,.714),SEA,.025)
	p.box(Vector3(.648,.797,.178),Vector3(.536,.008,.121),WHITE)
	p.box(Vector3(.594,.808,-.072),Vector3(.289,.035,.197),PINE)
	for i in 5:
		p.box(Vector3(.492+.049*i,.828,-.078),Vector3(.02,.012,.153),RAIL)
	Shop.wear(p,Vector3(.931,.804,.218),-Z*.089,-X*.181,COPPER)
	Shop.wear(p,Vector3(.412,.797,-.317),Z*.154,X*.121,RAIL)
	Works.press(p,Vector3(1.013,.244,0),Vector3(.131,.122,.713),RAIL,.018)
	p.box(Vector3(1.016,.422,0),Vector3(.048,.152,.35),INK)
	for i in 4:
		p.box(Vector3(1.043,.364+.038*i,0),Vector3(.016,.014,.342),SILVER)
	for side:float in [-1.,1.]:
		var out:=Z*side
		var door:=Vector3(.685,.45,.333*side)
		p.box(door,Vector3(.391,.171,.031),PINE if side>0 else COPPER)
		Shop.seal(p,door+out*.02+X*.067,out,Y,.073)
		p.box(door+out*.026-X*.117+Y*.045,Vector3(.068,.017,.019),SILVER)
		p.box(Vector3(.501,.298,.341*side),Vector3(.157,.034,.087),SILVER)
		p.box(Vector3(1.023,.414,.258*side),Vector3(.04,.08,.114),WHITE)
		p.box(Vector3(1.023,.475,.258*side),Vector3(.04,.026,.114),AMBER)
		Iron._brace(p,Vector3(.858,.701,.296*side),Vector3(.906,.696,.389*side),.017,RAIL)
		p.box(Vector3(.911,.659,.391*side),Vector3(.041,.105,.062),INK)
		# Latches close the near side of the ratchet box.
		p.box(Vector3(.021,.213,.267*side),Vector3(.573,.168,.151),RAIL)
		p.box(Vector3(.014,.22,.345*side),Vector3(.519,.131,.023),SILVER)
		for x in [-.124,.158]:
			p.box(Vector3(x,.252,.36*side),Vector3(.057,.025,.016),INK)
		Works.arch(p,Vector3(.776,WHEEL,.384*side),.177,side,SEA)
		p.box(Vector3(-.153,.363,.349*side),Vector3(1.027,.068,.062),SEA)
		p.box(Vector3(-.637,.314,.307*side),Vector3(.066,.059,.097),FIRE)
		Shop.wear(p,Vector3(.303,.395,.383*side),-X*.276,-Y*.059,COPPER)
	p.box(Vector3(-.132,.347,0),Vector3(1.047,.074,.657),RAIL)
	for i in 8:
		p.box(Vector3(-.13,.385,(i-3.5)*.079),Vector3(1.022,.013,.044),INK)
	# Crossed ratchet straps tuck under the plate when the ramp slides up.
	for side:float in [-1.,1.]:
		var a := Vector3(-.593,.412,-.304*side)
		var b := Vector3(.18,.407,.304*side)
		Iron._brace(p,a,b,.042,AMBER)
		Iron._brace(p,a.lerp(b,.188),a.lerp(b,.277),.068,SILVER)
	# Recovery rack, cable guides and the drum brake behind the cab.
	Iron._shaft(p,Vector3(.238,.491,-.251),Vector3(.238,.491,.251),.089,SILVER,-1,12)
	for side:float in [-1.,1.]:
		var a := Vector3(.286,.399,.268*side)
		p.box(a+Y*.226,Vector3(.062,.471,.063),PINE)
		Iron._brace(p,a-.313*X,a+Y*.282,.035,COPPER)
		Iron._shaft(p,a+Y*.09-.051*X,a+Y*.09-.051*X+Z*.038*side,.111,AMBER)
	p.box(Vector3(.277,.819,0),Vector3(.108,.066,.627),INK)
	Works.collar(p,Vector3(.272,.847,0),.053,.081,COPPER,10)

static func _ramp(p:P):
	# A pair of perforated loading runners with daylight between them.
	for side:float in [-1.,1.]:
		var z:=.219*side
		p.box(Vector3(-.238,0,z),Vector3(.476,.029,.219),PINE)
		p.box(Vector3(-.238,.012,.331*side),Vector3(.476,.056,.035),SILVER)
		for i in 5:
			var x:float=-.073-i*.076
			p.box(Vector3(x,0,z),Vector3(.036,.037,.168),INK)
		for x in [-.418,-.226]:
			var a:=Vector3(x,-.022,.112*side)
			var b:=a+Vector3(.108,0,.208*side)
			p.quad(a,a+.082*X,b+.082*X,b,AMBER)
		Shop.wear(p,Vector3(-.437,.018,z),Z*.081,X*.166,COPPER)
	Iron._shaft(p,-Z*.364,Z*.364,.037,RAIL)
	p.box(-X*.47,Vector3(.044,.046,.69),SILVER)

static func _wheels(p:P):
	for side:float in [-1.,1.]:
		Works.wheel(p,Vector3.ZERO,side,WHEEL,.215,.362,SILVER,14)

static func _beacon(p:P):
	Works.collar(p,Vector3.ZERO,.151,.083,Color("db7526"),10,.069)
	Works.collar(p,Y*.15,.018,.069,AMBER,10,.055)
	Iron._shaft(p,-X*.079+Y*.086,X*.091+Y*.086,.042,WHITE)
