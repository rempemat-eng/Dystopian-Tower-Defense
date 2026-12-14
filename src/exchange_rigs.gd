extends RefCounted
## The signal stands across the sleepers, facing the dispatcher. Its lamps
## and arm are readable even if the train approaches from behind the mast.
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
const JADE := Color("6e9982")
const SEA := Color("487371")
const CYAN := Color("85aea8")
const GLOW := Color("67cba1")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const TILT := -.753
const YAW := .484
const WHEEL := .218

class Counter extends Node3D:
	var plinth:MeshInstance3D
	var head:MeshInstance3D
	var blade:MeshInstance3D
	var reply:MeshInstance3D
	var treadles:MeshInstance3D
	var needle:MeshInstance3D
	var lamps:Array[MeshInstance3D]=[]
	var previous := -1
	var fired := -INF
	var arm := .0

	func advance(ticks:int,shots:int,time:float,dt:float):
		# The third lamp latches briefly as the brass treadle bottoms out.
		# A wave resets shots to zero. That is not a third axle.
		if previous>=0 and shots>previous: fired=time
		if shots<previous: fired=-INF
		previous=shots
		var age := time-fired
		for i in lamps.size(): lamps[i].visible = i<ticks or age<.226
		var lift := .103+.38*ticks
		arm = lerpf(arm,lift,1.0-exp(-dt*21))
		var kick := 1.-smoothstep(.045,.308,age)
		blade.rotation.z = arm-.43*kick
		treadles.position.y = .327-.108*kick
		if needle: needle.rotation.z = 1.08-arm*2.84-1.91*kick
		if reply:
			var echo := smoothstep(.092,.143,age)*(1.-smoothstep(.195,.395,age))
			reply.rotation.z = arm*.76+.24-.52*echo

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

func counter(level:int,branch:int) -> Counter:
	var rig := Counter.new()
	rig.rotation.y = YAW
	rig.name = "Axle"+str(level)+("A" if branch==0 else "B" if branch==1 else "")
	var height := 1.42+.211*(level-1)
	rig.plinth = _part(rig,"Plinth",Vector3.ZERO,_sleepers.bind(level),str(level))
	rig.head = _part(rig,"Head",Vector3(0,height,0),_frame.bind(level,branch),rig.name)
	var pivot := Vector3(-.247,.051,.023)
	rig.blade = _part(rig.head,"Signal",pivot,_arm)
	var bank := _part(rig.head,"Counter",Vector3(0,-.394,.274),_bank)
	bank.rotation.x = TILT
	for i in 3:
		var lamp := _part(bank,"Lens"+str(i),Vector3((i-1)*.307,0,.081),_lens.bind(i==2),str(i==2),true)
		rig.lamps.append(lamp)
	if level>1 and branch==1:
		rig.reply = _part(rig.head,"Return",Vector3(.068,.164,-.241),_answer)
		rig.reply.rotation.y = PI
	if level==3 and branch==0:
		var gauge := _part(rig.head,"Scale",Vector3(-.48,.143,-.078),_gauge)
		gauge.rotation.x = TILT
		rig.needle = _part(gauge,"Needle",Vector3(0,0,.094),_needle)
	var paired := level>1 and branch==0
	rig.treadles = _part(rig.plinth,"Treadle",Vector3(0,.327,.39),_pedals.bind(paired),str(paired))
	for lamp in rig.lamps: lamp.visible = false
	return rig

# Two lengths of salvaged rail bolted onto creosote sleepers.
static func _sleepers(p:P,level:int):
	var reach := .544+.061*(level-1)
	for s in [-1.,1.]:
		var x:float = reach*.61*s
		p.box(Vector3(x,.084,0),Vector3(.212,.208,reach*2),INK)
		p.box(Vector3(x,.203,.498*s),Vector3(.211,.068,.105),JADE)
		var z:float = s*reach*.492
		p.box(Vector3(0,.237,z),Vector3(2*reach,.091,.123),COPPER)
		for i in [-1.,1.]:
			var toe := Vector3((reach-.031)*i,.112,z)
			p.box(toe,Vector3(.184,.258,.273),PINE)
			Iron._drum(p,toe+Y*.128,.067,.068,AMBER,-1,6)
		# Orange rust collects against the chairs, leaving the running face bright.
		var rail := Vector3(0,.289,z)
		p.line(rail-X*reach*.79,rail+X*reach*.79,.102,SILVER)
		p.line(rail-X*reach*.72+Y*.007,rail+X*reach*.72+Y*.007,.04,WHITE)
	p.box(Vector3(0,.293,-.081),Vector3(.552,.288,.432),PINE)
	if level>=2:
		for side in [-1.,1.]:
			var brace := Vector3(side*reach,.274,-.317)
			Iron._brace(p,brace,Vector3(0,.615,-.079),.094,JADE)

static func _frame(p:P,level:int,branch:int):
	var foot := -.99-.211*(level-1)
	p.box(Vector3(0,foot*.5,-.137),Vector3(.244,-foot+.16,.225),PINE)
	for s in [-1.,1.]:
		p.box(Vector3(.127*s,foot*.5,-.115),Vector3(.044,-foot,.233),JADE)
		Iron._brace(p,Vector3(.113*s,-.629,-.123),Vector3(.434*s,-.378,.264),.062,INK)
	for i in level+1:
		p.box(Vector3(0,foot+.15+.201*i,-.121),Vector3(.302,.094,.264),WHITE if i%2==0 else COPPER)
	p.box(Vector3(-.014,.016,-.113),Vector3(.72,.203,.224),INK)
	# Weathered fasteners, a welded foot and the loop of the returning wire.
	for s in [-1.,1.]:
		Iron._shaft(p,Vector3(.249*s,.081,-.113),Vector3(.249*s,.161,-.113),.059,SILVER,-1,6)
		Iron._brace(p,Vector3(.102*s,foot,-.228),Vector3(.188*s,foot,-.076),.038,COPPER)
	Iron._brace(p,Vector3(-.209,-.393,.133),Vector3(-.247,foot+.24,-.14),.056,INK)
	Iron._brace(p,Vector3(-.247,foot+.24,-.14),Vector3(-.122,foot+.152,-.154),.056,INK)
	if level<2:return
	if branch==0:
		# A second treadle adds an amber weight on each side of the mast.
		for s in [-1.,1.]:
			var a := Vector3(.489*s,foot+.152,-.079)
			Iron._shaft(p,a,a+Y*.517,.08,COPPER)
			Iron._shaft(p,a+Y*.26,a+Y*.544,.159,AMBER)
			Iron._shaft(p,a+Y*.348,a+Y*.437,.167,INK)
			if level==3: Iron._shaft(p,a+Y*.538,a+Y*.648,.143,WHITE,-1,6)
			Iron._brace(p,a+Y*.562,Vector3(.097*s,-.557,-.115),.071,SILVER)
	else:
		# The return wire loops over porcelain standoffs. Track circuit
		# encloses the mast with a second pickup at sleeper level.
		for s in [-1.,1.]:
			var leg := Vector3(.516*s,foot+.154,-.218)
			Iron._shaft(p,leg,leg+Y*.615,.077,COPPER)
			for i in 3:
				Iron._drum(p,leg+Y*(.269+i*.095),.067,.121,WHITE,.094)
		if level==3:
			for i in 2:
				Iron._rim(p,Vector3(0,foot+.136+i*.162,-.134),Y,.61,.078,JADE if i else COPPER)
			Iron._brace(p,Vector3(-.612,foot+.141,-.135),Vector3(-.612,foot+.31,-.135),.105,JADE)

static func _arm(p:P):
	# Red-and-ivory semaphore blade with a heavy heel at the pivot.
	p.box(Vector3(.381,0,0),Vector3(1.096,.193,.171),INK)
	p.box(Vector3(.453,.005,.028),Vector3(.916,.204,.173),FIRE)
	p.box(Vector3(.696,.005,.028),Vector3(.146,.213,.184),WHITE)
	# Flakes along the leading edge and a riveted patch at the tip.
	p.triangle(Vector3(.284,.102,.123),Vector3(.48,.102,.123),Vector3(.32,.023,.123),COPPER)
	p.triangle(Vector3(.29,.102,.131),Vector3(.404,.102,.131),Vector3(.333,.066,.131),SILVER)
	p.box(Vector3(.873,.022,.126),Vector3(.096,.143,.031),RAIL)
	Iron._shaft(p,Vector3(.872,.047,.13),Vector3(.872,.047,.174),.032,SILVER,-1,5)
	Iron._shaft(p,-.122*Z,.135*Z,.171,INK)
	Iron._shaft(p,.135*Z,.194*Z,.105,AMBER,-1,6)

static func _answer(p:P):
	p.box(Vector3(.363,0,0),Vector3(1.101,.206,.181),INK)
	p.box(Vector3(.41,.015,-.024),Vector3(.998,.215,.185),JADE)
	for x in [.628,.81]:
		p.box(Vector3(x,.014,-.024),Vector3(.092,.229,.204),WHITE)
	Iron._shaft(p,-Z*.131,Z*.163,.131,INK)

static func _bank(p:P):
	p.box(Vector3.ZERO,Vector3(1.046,.416,.167),INK)
	p.box(Y*.198,Vector3(1.054,.054,.231),JADE)
	p.box(Vector3(-.362,.211,.061),Vector3(.187,.061,.145),COPPER)
	p.box(Vector3(.368,.211,.061),Vector3(.131,.061,.145),SILVER)
	for i in 3:
		var a := X*((i-1)*.307)
		# One open-backed bezel with a dark recessed socket. The bank
		# already masks the back, so don't build the buried end caps.
		var lip := Iron._loop(a+.129*Z,Z,.143,8)
		var inner := Iron._loop(a+.118*Z,Z,.113,8)
		p.band(Iron._loop(a+.082*Z,Z,.143,8),lip,SILVER)
		p.band(lip,inner,SILVER)
		p.cap(inner,PINE)

static func _lens(p:P,third:bool):
	# The whole jewel sits in front of the socket. Only the two visible
	# facets need to exist when the lamp switches on.
	var front := Iron._loop(Z*.11,Z,.076,8)
	p.band(Iron._loop(Z*.054,Z,.123,8),front,AMBER if third else GLOW)
	p.cap(front,WHITE)

static func _pedals(p:P,paired:bool):
	for x in ([-.266,.266] if paired else [0.]):
		p.box(Vector3(x,0,0),Vector3(.442,.209,.367),INK)
		p.box(Vector3(x,.103,0),Vector3(.396,.082,.339),AMBER if paired else JADE)
		for i in 3:
			p.box(Vector3(x+.111*(i-1),.144,0),Vector3(.049,.027,.26),COPPER if paired else PINE)

static func _gauge(p:P):
	Iron._shaft(p,-Z*.076,Z*.046,.326,INK,-1,12)
	Iron._shaft(p,Z*.047,Z*.069,.275,WHITE,-1,12)
	for i in 7:
		var a := Y.rotated(Z,(i-3)*.523)
		var across := a.cross(Z)*.014
		var inner := Z*.077+a*.199
		var outer := Z*.077+a*.251
		p.quad(inner-across,outer-across,outer+across,inner+across,FIRE if i==0 else INK)

static func _needle(p:P):
	Iron._brace(p,-Y*.082,Y*.236,.047,FIRE)
	Iron._shaft(p,-Z*.04,Z*.04,.054,INK,-1,6)

func flatbed() -> Flatbed:
	var truck := Flatbed.new()
	truck.name = "Flatbed"
	_part(truck,"Paint",Vector3.ZERO,_body)
	truck.front = _part(truck,"Front",Vector3(.733,WHEEL,0),_wheels)
	truck.rear = _part(truck,"Rear",Vector3(-.485,WHEEL,0),_wheels)
	truck.ramp = _part(truck,"Ramp",Vector3(-.642,.431,0),_ramp)
	truck.beacon = _part(truck,"WorkLight",Vector3(.182,1.136,0),_beacon,"",true)
	truck.advance(0,false,0,0)
	return truck

const Shop = preload("res://src/buggy.gd")

static func _body(p:P):
	# A short cab-over with a narrow bed and an exposed winch drum.
	p.box(Vector3(.197,.278,0),Vector3(1.586,.163,.607),INK)
	p.box(Vector3(.629,.536,0),Vector3(.754,.347,.821),SEA)
	p.box(Vector3(.587,.783,0),Vector3(.648,.222,.842),INK)
	p.box(Vector3(.953,.765,0),Vector3(.074,.211,.663),PINE)
	p.box(Vector3(.59,.934,0),Vector3(.745,.14,.925),SEA)
	p.box(Vector3(.419,1.008,0),Vector3(.144,.026,.856),WHITE)
	p.box(Vector3(.668,1.008,0),Vector3(.266,.022,.732),SILVER)
	p.box(Vector3(.976,.759,0),Vector3(.056,.212,.042),RAIL)
	Shop.wear(p,Vector3(.891,1.005,.436),-Z*.208,-X*.071,COPPER)
	Shop.wear(p,Vector3(.388,1.023,-.38),Z*.138,X*.103,RAIL)
	Shop.wear(p,Vector3(.596,1.021,.348),X*.145,-Z*.207,SEA)
	for i in 3:
		p.box(Vector3(.634+(.068*i),1.025,-.109),Vector3(.036,.025,.361),SEA)
	p.box(Vector3(1.014,.323,0),Vector3(.127,.156,.863),RAIL)
	p.box(Vector3(1.013,.546,0),Vector3(.069,.184,.435),INK)
	for i in 2:
		p.box(Vector3(1.052,.508+.07*i,0),Vector3(.014,.023,.407),SILVER)
	for s in [-1.,1.]:
		p.box(Vector3(.364,.788,s*.417),Vector3(.105,.276,.041),SEA)
		p.box(Vector3(.881,.768,s*.417),Vector3(.064,.276,.051),SILVER)
		p.box(Vector3(.629,.594,s*.429),Vector3(.374,.173,.049),PINE if s>0 else COPPER)
		Shop.seal(p,Vector3(.641,.599,s*.457),Z*s,Y,.088)
		p.box(Vector3(.217,.53,s*.438),Vector3(.256,.282,.107),COPPER)
		p.box(Vector3(.241,.53,s*.495),Vector3(.036,.277,.028),INK)
		Shop.wear(p,Vector3(.337,.656,s*.499),-X*.074,-Y*.16,RAIL)
		# Ratchet box below the rack, with twin hinged covers.
		p.box(Vector3(.045,.283,s*.442),Vector3(.379,.14,.025),SILVER)
		p.box(Vector3(.041,.271,s*.465),Vector3(.029,.158,.023),PINE)
		for x in [-.048,.141]:
			p.box(Vector3(x,.303,s*.462),Vector3(.066,.032,.026),INK)
		p.box(Vector3(.743,.464,s*.405),Vector3(.574,.077,.226),CYAN)
		p.box(Vector3(1.009,.546,s*.316),Vector3(.051,.159,.135),WHITE)
		p.box(Vector3(.917,.769,s*.474),Vector3(.063,.193,.101),RAIL)
		p.box(Vector3(.064,.265,s*.351),Vector3(.48,.197,.158),RAIL)
		p.box(Vector3(-.28,.432,s*.454),Vector3(.765,.093,.094),SEA)
		p.box(Vector3(-.629,.383,s*.391),Vector3(.073,.091,.138),FIRE)
	p.box(Vector3(-.239,.41,0),Vector3(.839,.083,.849),RAIL)
	for i in 6:
		p.box(Vector3(-.239,.459,(i-2.5)*.129),Vector3(.803,.025,.079),INK)
	# Crossed ratchet straps and their buckles.
	for s in [-1.,1.]:
		var a := Vector3(-.587,.49,-.388*s)
		var b := Vector3(.109,.486,.388*s)
		Iron._brace(p,a,b,.069,AMBER)
		Iron._brace(p,a.lerp(b,.188),a.lerp(b,.277),.098,SILVER)
	# Recovery rack and towing spool behind the cab.
	Iron._shaft(p,Vector3(.118,.626,-.293),Vector3(.118,.626,.293),.127,SILVER)
	for s in [-1.,1.]:
		var a := Vector3(.172,.423,.323*s)
		p.box(a+Y*.356,Vector3(.115,.712,.106),PINE)
		Iron._brace(p,a-.409*X,a+Y*.404,.072,COPPER)
		Iron._shaft(p,a+Y*.221-.051*X,a+Y*.221-.051*X+Z*.058*s,.15,AMBER)
	p.box(Vector3(.168,1.081,0),Vector3(.155,.126,.826),INK)
	Iron._drum(p,Vector3(.182,1.12,0),.092,.133,COPPER)

static func _ramp(p:P):
	p.box(Vector3(-.276,0,0),Vector3(.552,.052,.81),PINE)
	for s in [-1.,1.]:
		p.box(Vector3(-.277,.028,.37*s),Vector3(.555,.067,.076),CYAN)
		Shop.wear(p,Vector3(-.167,.038*s,.317),-Z*.252,-X*.095,SILVER)
		Shop.wear(p,Vector3(-.537,.038*s,-.311),Z*.123,X*.265,COPPER)
		# Diagonal hazard paint on both faces of the fold-out tail.
		for x in [-.439,-.211]:
			var a := Vector3(x,.032*s,0)
			for side in [-1.,1.]:
				var leg:Vector3 = Z*.325*side
				p.quad(a,a+X*.107,a+X*.228+leg,a+X*.121+leg,AMBER)
	Iron._shaft(p,-Z*.479,Z*.479,.052,RAIL)
	p.box(-X*.549,Vector3(.056,.068,.806),SILVER)

static func _wheels(p:P):
	for side in [-1.,1.]:
		var axis:Vector3=side*Z
		Iron._shaft(p,axis*.272,axis*.497,WHEEL,INK,-1,12)
		Shop.disk(p,axis*.501,axis,.161,RAIL,10)
		Shop.disk(p,axis*.507,axis,.105,SILVER,8)
		Shop.disk(p,axis*.512,axis,.047,INK,6)
		for i in 6:
			var a := Y.rotated(Z,i*TAU/6)*.21
			Iron._brace(p,a+.297*axis,a+.48*axis,.032,RAIL)

static func _beacon(p:P):
	Iron._drum(p,Vector3.ZERO,.278,.164,Color("db7526"),.147)
	Iron._drum(p,Y*.277,.037,.114,AMBER,.077)
	Iron._shaft(p,-X*.124+Y*.162,X*.173+Y*.162,.088,WHITE)
