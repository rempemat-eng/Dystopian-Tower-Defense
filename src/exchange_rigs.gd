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
const WHEEL := .388*.277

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
	truck.front = _part(truck,"Front",Vector3(1.535*.277,WHEEL,0),_wheels)
	truck.rear = _part(truck,"Rear",Vector3(-1.405*.277,WHEEL,0),_wheels)
	truck.ramp = _part(truck,"Ramp",Vector3(-.642,.357,0),_ramp)
	truck.beacon = _part(truck,"WorkLight",Vector3(-.242,.597,0),_beacon,"",true)
	truck.advance(0,false,0,0)
	return truck

const Shop = preload("res://src/buggy.gd")

const Works = preload("res://src/coachwork.gd")

static func _body(p:P):
	Shop.shell(p,true)
	# The slide sits in removable saddles over the pickup rails. Expose
	# the timber pallet and crossed straps between the two steel runners.
	p.box(Vector3(-.415,.343,0),Vector3(.471,.048,.571),RAIL)
	for i in 6:
		Shop.plate(p,Vector3(-.428,.394,(i-2.5)*.074),X*.172,Z*.028,COPPER)
	for side:float in [-1.,1.]:
		p.box(Vector3(-.415,.37,.268*side),Vector3(.487,.057,.028),PINE)
		var a:=Vector3(-.588,.404,-.208*side)
		var b:=Vector3(-.302,.404,.208*side)
		Iron._brace(p,a,b,.026,AMBER)
		Iron._brace(p,a.lerp(b,.182),a.lerp(b,.259),.039,SILVER)
		p.triangle(a,a-.048*X-.017*Z,a-.021*Z,AMBER)
		var post:=Vector3(-.242,.397,.26*side)
		p.box(post+Y*.079,Vector3(.042,.179,.039),SEA)
		Iron._brace(p,post-.177*X,post+Y*.139,.023,COPPER)
		Iron._shaft(p,post+Y*.064,post+Y*.064+Z*.031*side,.078,AMBER)
	Iron._shaft(p,Vector3(-.242,.461,-.243),Vector3(-.242,.461,.243),.063,SILVER,-1,8)
	p.box(Vector3(-.242,.565,0),Vector3(.064,.046,.579),INK)
	Works.collar(p,Vector3(-.242,.584,0),.025,.058,COPPER,7)

static func _ramp(p:P):
	# A pair of perforated loading runners with daylight between them.
	for side:float in [-1.,1.]:
		var z:=.219*side
		p.box(Vector3(-.238,0,z),Vector3(.476,.029,.219),PINE)
		p.box(Vector3(-.238,.012,.331*side),Vector3(.476,.056,.035),SILVER)
		for i in 5:
			var x:float=-.073-i*.076
			for face:float in [-1.,1.]:
				Shop.plate(p,Vector3(x,.017*face,z),X*.018,Z*.084,INK)
		for x in [-.418,-.226]:
			var a:=Vector3(x,-.022,.112*side)
			var b:=a+Vector3(.108,0,.208*side)
			p.quad(a,a+.082*X,b+.082*X,b,AMBER)
		Shop.wear(p,Vector3(-.437,.018,z),Z*.081,X*.166,COPPER)
	Iron._shaft(p,-Z*.364,Z*.364,.037,RAIL)
	p.box(-X*.47,Vector3(.044,.046,.69),SILVER)

static func _wheels(p:P):
	Shop.axle(p,WHEEL/Shop.UNIT,.915,.255,Shop.GOLD,12)
	p.verts=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*Shop.UNIT),Vector3.ZERO)*p.verts

static func _beacon(p:P):
	Works.collar(p,Vector3.ZERO,.151,.083,Color("db7526"),7,.069)
	Works.collar(p,Y*.15,.018,.069,AMBER,7,.055)
	Iron._shaft(p,-X*.079+Y*.086,X*.091+Y*.086,.042,WHITE)
