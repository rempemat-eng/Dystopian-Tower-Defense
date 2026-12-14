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
const WHEEL := .157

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

const Stock = preload("res://src/yard_steel.gd")

# Irregular sleepers carry twin lengths of rail and a folding service step.
static func _sleepers(p:P,level:int):
	var reach:=.621+.061*(level-1)
	for i in 4:
		var foot:=Vector3((i-1.5)*reach*.496,.064,.023*sin(i*3.87))
		p.box(foot,Vector3(.166,.128,reach*1.715),Stock.WOOD if i%2 else Stock.BARK,.016*sin(i))
		for s:float in [-1.,1.]:
			var chair:=foot+Y*.067+Z*.275*s
			Stock._face(p,chair,X*.097,-Z*.106,INK)
			Stock._disk(p,chair+Y*.006+Z*.077*s,Y,.023,SILVER,5)
	for s:float in [-1.,1.]:
		var rail:=Z*.271*s
		p.box(rail+Y*.187,Vector3(reach*2,.115,.052),Stock.RUST)
		Stock._face(p,rail+Y*.251,X*reach,-Z*.057,SILVER)
		Stock._face(p,rail+Y*.256,X*reach*.743,-Z*.017,WHITE)
		Stock._strut(p,Vector3(.456*s,.117,-.451),Vector3(0,.42,-.093),.055,RAIL)
	p.box(Vector3(0,.245,-.104),Vector3(.535,.224,.347),PINE)
	Stock._panel(p,Vector3(0,.38,-.089),X*.293,-Z*.213,.046,SEA)
	if level>1:
		Stock._case(p,Vector3(-.444,.269,-.423),.119,.092,.127,PINE)
		for s:float in [-1.,1.]:
			Stock._strut(p,Vector3(.506*s,.268,-.251),Vector3(.133*s,.41,-.067),.077,AMBER)

static func _frame(p:P,level:int,branch:int):
	var foot:=-1.045-.211*(level-1)
	# Spaced uprights and alternating diagonals frame the visible counter.
	for s:float in [-1.,1.]:
		var end:=Vector3(.151*s,.049,-.137)
		var toe:=Vector3(.208*s,foot,-.133)
		Stock._strut(p,toe,end,.089,PINE)
		Stock._strut(p,toe+Z*.035,end+Z*.031,.038,JADE)
		Stock._strut(p,Vector3(.113*s,-.63,-.12),Vector3(.431*s,-.379,.25),.043,INK)
		Stock._strut(p,toe,Vector3(.333*s,foot,-.311),.061,COPPER)
	for i in 5:
		var y:=foot+i*(-foot/5)
		var x:=.17*(1 if i%2 else -1)
		Stock._strut(p,Vector3(x,y,-.14),Vector3(-x,y-foot/5,-.14),.051,RAIL if i%2 else SEA)
		Stock._strut(p,Vector3(-.189,y,-.087),Vector3(.189,y,-.087),.023,SILVER)
	Stock._panel(p,Vector3(-.033,.028,-.018),X*.342,Y*.108,.199,INK)
	Stock._wire(p,[Vector3(-.19,-.341,.127),Vector3(-.332,-.65,.087),Vector3(-.285,foot+.168,-.093),Vector3(-.126,foot+.088,-.133)],.034,INK)
	Stock._panel(p,Vector3(.214,.016,.011),X*.107,Y*.072,.011,PINE)
	Stock._stamp(p,Vector3(.214,.016,.019),X*.069,Y*.044,"06")
	if level<2:return
	if branch==0:
		for s:float in [-1.,1.]:
			var weight:=Vector3(.459*s,foot+.027,-.103)
			Stock._turn(p,weight,Y,[[0,.058],[.219,.052],[.238,.113],[.433,.118],[.497,.068]],
				[COPPER,RAIL,AMBER,INK],8)
			Stock._wire(p,[weight+Y*.482,weight+Y*.569,Vector3(.104*s,-.643,-.117)],.032,SILVER)
			if level==3:
				Stock._turn(p,weight+Y*.344,Y,[[0,.131],[.064,.129]],[WHITE],8,false)
				Stock._strut(p,weight+Y*.593,Vector3(.306*s,-.215,-.156),.038,RAIL)
	else:
		for s:float in [-1.,1.]:
			var stand:=Vector3(.473*s,foot+.023,-.208)
			Stock._turn(p,stand,Y,[[0,.053],[.579,.041]],[COPPER],8)
			for i in 3:
				Stock._turn(p,stand+Y*(.247+i*.094),Y,[[0,.11],[.061,.062]],[WHITE],8,false)
			Stock._wire(p,[stand+Y*.559,stand+Y*.661,Vector3(.155*s,-.346,-.163)],.031,INK)
		if level==3:
			for i in 2:
				var a:=Vector3(-.617,foot+.098+i*.161,-.416)
				Stock._wire(p,[a,a+Z*.581,a+Z*.718+X*.115,a+Z*.718+X*1.112,a+X*1.233+Z*.58,a+X*1.233],.052,JADE if i else COPPER)
			for s:float in [-1.,1.]:
				Stock._strut(p,Vector3(.616*s,foot-.126,-.194),Vector3(.616*s,foot+.274,-.194),.062,PINE)

static func _arm(p:P):
	Stock._panel(p,Vector3(.38,.006,.117),X*.581,Y*.113,.079,FIRE,.18)
	Stock._face(p,Vector3(.677,.007,.122),X*.079,Y*.112,WHITE)
	Stock._face(p,Vector3(.834,.008,.126),X*.039,Y*.093,RAIL)
	Stock._turn(p,Vector3.ZERO,Z,[[-.094,.142],[.147,.147],[.182,.081]],[INK,AMBER],10)
	Stock._disk(p,Z*.184,Z,.046,RAIL,6)
	Stock._disk(p,Vector3(.837,.048,.13),Z,.021,SILVER,5)

static func _answer(p:P):
	Stock._panel(p,Vector3(.354,.006,.037),X*.559,Y*.114,.087,JADE,.19)
	for x:float in [.597,.767]:
		Stock._face(p,Vector3(x,.006,.043),X*.043,Y*.115,WHITE)
	Stock._turn(p,Vector3.ZERO,Z,[[-.131,.124],[.132,.123],[.152,.079]],[INK,COPPER],9)

static func _bank(p:P):
	Stock._panel(p,Z*.086,X*.535,Y*.219,.187,INK,.112)
	Stock._strut(p,Vector3(-.503,.21,.088),Vector3(.504,.21,.088),.058,JADE)
	for s:float in [-1.,1.]:
		Stock._disk(p,Vector3(.481*s,.146,.093),Z,.019,SILVER,6)
		Stock._disk(p,Vector3(.481*s,-.146,.093),Z,.019,COPPER,6)
	for i in 3:
		var a:=X*((i-1)*.307)
		Stock._turn(p,a,Z,[[.085,.148],[.132,.144],[.133,.116],[.091,.111]],[RAIL,SILVER,PINE],8)

static func _lens(p:P,third:bool):
	var front:=Iron._loop(Z*.11,Z,.076,8)
	p.band(Iron._loop(Z*.054,Z,.123,8),front,AMBER if third else GLOW)
	p.cap(front,WHITE)

static func _pedals(p:P,paired:bool):
	for x:float in ([-.239,.239] if paired else [0.]):
		Stock._panel(p,X*x+Y*.137,X*.217,-Z*.163,.113,AMBER if paired else JADE)
		for i in 3:
			var at:=X*(x+.105*(i-1))+Y*.142
			Stock._face(p,at,X*.021,-Z*.126,COPPER if paired else PINE)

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
