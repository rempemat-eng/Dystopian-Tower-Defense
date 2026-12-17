extends RefCounted
## Portable quarry and yard gear. The same elapsed shift time drives the
## moving hardware and the ember on its fuse, including a paused camera.
const Map=preload("res://src/map.gd")
const Shop=preload("res://src/fieldworks.gd")
const Chips=preload("res://src/road_debris.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const BLACK:=Color("272425")
const IRON:=Color("554d43")
const RUBBER:=Color("242424")
const RUST:=Color("8f4d2c")
const PAINT:=Color("486863")
const CANVAS:=Color("d7b578")
const CHIP:=Color("c5b49b")
const MARK:=Color("d39536")
const RED:=Color("a93e25")
const SPARK:=Color("ffdf86")
const CORD:=Vector3(.036,.284,0.)
const THROW:=.26
const DRAG:=.38
var bundle:MeshInstance3D
var cord:MeshInstance3D
var chassis:MeshInstance3D
var cable:MeshInstance3D
var runner:MeshInstance3D
var block_shadow:MeshInstance3D
var charge_shadow:MeshInstance3D

# Four short cartridges in a stitched canvas cradle, held by two straps.
# The spark advances along the angled cord until it meets the collar.
static func _bundle()->MeshInstance3D:
	var b:=Shop.new()
	b.block(Y*.047,Vector3(.48,.086,.289),.038,IRON)
	for k in 2:
		for s:float in [-1.,1.]:
			var p:=Y*(.114+k*.113)+Z*.063*s
			b.pipe(p-X*.24,p+X*.24,.066,RED if s>0 else Color("813121"),10)
			b.pipe(p-X*.243,p-X*.236,.051,CHIP,10)
			b.pipe(p+X*.236,p+X*.243,.051,RUST,10)
	for s:float in [-1.,1.]:
		var p:=X*.14*s
		b.beam(p+Y*.292-Z*.127,p+Y*.292+Z*.127,.049,.018,CANVAS)
		for t:float in [-1.,1.]:
			var q:=p+Z*.126*t
			b.beam(q,q+Y*.295,.02,.049,CANVAS)
	b.pipe(CORD-Y*.084,CORD+Y*.047,.047,BLACK)
	b.pipe(CORD+Y*.029,CORD+Y*.051,.044,MARK)
	return b.finish("QuarrySatchel")

# A stripped short-wheelbase recovery truck. The taut haul attaches at
# the tow eye, with the open cab opposite the sand-loaded rear axle.
static func _chassis()->MeshInstance3D:
	var b:=Shop.new()
	for s:float in [-1.,1.]:
		var beam:=Y*.197+Z*.146*s
		b.beam(beam-X*.869,beam+X*.854,.065,.097,IRON)
		b.beam(beam-X*.81+Y*.047,beam+X*.81+Y*.047,.054,.016,CHIP)
		var axle:=X*.58*s+Y*.179
		b.pipe(axle-Z*.31,axle+Z*.31,.041,BLACK)
		for t:float in [-1.,1.]:
			var wheel:=axle+Z*.241*t
			var face:=Z*t
			b.pipe(wheel-face*.075,wheel+face*.075,.179,RUBBER,14)
			b.pipe(wheel+face*.074,wheel+face*.082,.099,IRON,11)
			b.pipe(wheel+face*.081,wheel+face*.092,.057,RUST,10)
			for i in 5:
				var stud:=wheel+face*.083+X.rotated(Z,i*TAU/5.)*.075
				b.pipe(stud,stud+face*.007,.011,CHIP,5)
		var end:=X*.829*s
		b.beam(end-Z*.299+Y*.19,end+Z*.299+Y*.19,.068,.112,RUST)
		# Distorted windscreen posts, roof sawn away.
		var sill:=Z*.211*s
		b.beam(sill+X*.281+Y*.29,sill+X*.18+Y*.692,.034,.031,PAINT)
		b.beam(sill-X*.122+Y*.273,sill-X*.095+Y*.675,.032,.034,IRON)
		b.beam(sill+X*.18+Y*.689,sill-X*.095+Y*.674,.039,.031,IRON)
		b.block(sill+X*.064+Y*.369,Vector3(.338,.191,.029),.011,PAINT)
		b.beam(sill+X*.221+Y*.459,sill-X*.106+Y*.459,.036,.024,CHIP)
		b.beam(sill-X*.771+Y*.372,sill-X*.126+Y*.372,.041,.177,RUST)
	# Bonnet, open radiator, three bent ribs. The void in the cab and
	# missing roof make the silhouette different from a live convoy cab.
	b.block(Vector3(.511,.345,0.),Vector3(.494,.201,.415),.041,PAINT)
	b.block(Vector3(.773,.336,0.),Vector3(.039,.143,.323),.013,BLACK)
	for j in 5:
		var rib:=Vector3(.796,.292,.052*(j-2))
		b.beam(rib,rib+Y*.092,.013,.012,IRON)
	b.beam(Vector3(.18,.692,-.235),Vector3(.18,.692,.235),.046,.038,CHIP)
	b.beam(Vector3(-.095,.675,-.235),Vector3(-.095,.675,.235),.038,.043,IRON)
	b.block(Vector3(-.447,.284,0),Vector3(.634,.068,.409),.031,BLACK)
	for i in 3:
		var sack:=Vector3(-.676+i*.214,.398,.017*cos(i*2.4))
		b.block(sack,Vector3(.199,.162,.365),.05,CANVAS.darkened(.083*i),.09*sin(i*4.1))
		b.beam(sack-Z*.157+Y*.078,sack+Z*.154+Y*.078,.038,.022,IRON)
	# A bolted salvage rail faces the queue. Two faded bands on the
	# beam mark its ends and continue round its exposed top edge.
	for s:float in [-1.,1.]:
		var upright:=X*.365*s
		b.beam(upright+Y*.217+Z*.133,upright+Y*.441+Z*.317,.052,.049,IRON)
		b.beam(upright+Y*.294+Z*.291,upright+Y*.514+Z*.328,.033,.058,RUST)
	var rail:=Y*.452+Z*.32
	b.beam(rail-X*.865,rail+X*.856,.072,.156,MARK)
	b.beam(rail-X*.865+Y*.087,rail+X*.856+Y*.087,.075,.021,CHIP)
	for s:float in [-1.,1.]:
		var end:=rail+X*.639*s
		b.beam(end-X*.116,end+X*.068,.074,.161,BLACK)
		b.pipe(rail+X*.365*s+Z*.032,rail+X*.365*s+Z*.047,.021,IRON,7)
		var slot:=rail+X*.786*s+Z*.044
		b.block(slot,Vector3(.104,.074,.022),.01,RED)
	b.pipe(X*.832+Y*.193,X*.901+Y*.193,.049,IRON,8)
	return b.finish("SalvageChassis")

static func _shadow(size:Vector2)->MeshInstance3D:
	var b:=Shop.new()
	b.pool(Vector3.ZERO,size,Color(BLACK,.79))
	var shade:=b.finish("Contact")
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return shade

static func _rope(radius:float,color:Color)->MeshInstance3D:
	var b:=Shop.new()
	b.pipe(Vector3.ZERO,X,radius,color,7)
	return b.finish("Line")

static func _anchor()->MeshInstance3D:
	var b:=Shop.new()
	b.block(Y*.042,Vector3(.164,.083,.233),.019,IRON)
	for s:float in [-1.,1.]:
		var cheek:=Z*.08*s
		b.beam(cheek,cheek+Y*.247,.038,.098,RUST)
	b.pipe(Y*.182-Z*.113,Y*.182+Z*.113,.051,CHIP,9)
	return b.finish("Fairlead")

static func _mount(rigs,part:MeshInstance3D):
	rigs.world.add_child(part)
	rigs.finish.surface(part)

static func _seat(a:Dictionary)->Vector3:
	return Vector3(a.x,a.get("height",0.)+.035,a.z)

static func flight(a:Dictionary)->Transform3D:
	var age:=maxf(0.,a.duration-a.time)
	var t:=minf(age/THROW,1.)
	var toss:=Vector3(-1.06,.64,.221)*(1.-t)+Y*(2.46*t*(1.-t))
	var bounce:=clampf((age-THROW)/.135,0.,1.)
	toss.y+=.29*bounce*(1.-bounce)
	var turn:=Basis(Y,.21+2.16*(1.-t))*Basis(Z,-.84*(1.-t))
	return Transform3D(turn,_seat(a)+toss)

static func fuse(a:Dictionary)->Vector3:
	var left:=clampf(a.time/(a.duration-THROW),0.,1.)
	return Vector3(.202,.242,.014)*left+Y*.046

static func haul(a:Dictionary)->Transform3D:
	var age:=maxf(0.,a.duration-a.time)
	var t:=smoothstep(0.,DRAG,age)
	var r:=Basis(Y,-a.angle-PI*.5)
	var damaged:=1.-clampf(a.strength/float(a.maximum),0.,1.)
	var recoil:=sin(age*17.)*.023*damaged
	var roll:=Basis(Y,.37*(1.-t)-.072*damaged+recoil)
	var pos:=Vector3(-.61*(1.-t),.017*sin(t*PI),-.066*damaged)
	return Transform3D(r*roll.scaled_local(Vector3(1.,1.,.75)),_seat(a)+r*pos)

static func _tie(mesh:MeshInstance3D,start:Vector3,end:Vector3):
	var direction:=start.direction_to(end)
	var up:=Z.cross(direction).normalized() if absf(direction.z)<.94 else Y.cross(direction).normalized()
	mesh.transform=Transform3D(Basis(end-start,up,direction.cross(up)),start)

func sync(rigs,g):
	var a:Dictionary=g.charge
	if a:
		if not bundle:
			bundle=_bundle()
			cord=_rope(.016,BLACK)
			charge_shadow=_shadow(Vector2(.396,.242))
			_mount(rigs,bundle)
			_mount(rigs,cord)
			rigs.world.add_child(charge_shadow)
		var pose:=flight(a)
		bundle.transform=pose
		_tie(cord,pose*CORD,pose*(CORD+fuse(a)))
		charge_shadow.position=_seat(a)+Y*.003
		charge_shadow.position.x=pose.origin.x
		charge_shadow.position.z=pose.origin.z
	if bundle:
		bundle.visible=not a.is_empty()
		cord.visible=bundle.visible
		charge_shadow.visible=bundle.visible
	var block:Dictionary=g.blockade
	if block:
		if not chassis:
			chassis=_chassis()
			runner=_anchor()
			cable=_rope(.013,BLACK)
			block_shadow=_shadow(Vector2(1.09,.478))
			_mount(rigs,chassis)
			_mount(rigs,runner)
			_mount(rigs,cable)
			rigs.world.add_child(block_shadow)
		var pose:=haul(block)
		chassis.transform=pose
		block_shadow.transform=Transform3D(pose.basis,pose.origin+Y*.01)
		var bearing:=Basis(Y,-block.angle-PI*.5)
		runner.transform=Transform3D(bearing,_seat(block)+bearing*X*1.036)
		_tie(cable,pose*Vector3(.895,.193,0.),runner.position+Y*.182)
	if chassis:
		chassis.visible=not block.is_empty()
		runner.visible=chassis.visible
		cable.visible=chassis.visible
		block_shadow.visible=chassis.visible

static func _screen(q:Vector3)->Vector2:
	return Map.screen(Vector2(q.x,q.z))-Map.lift(q.y)

static func paint(f,g):
	var a:Dictionary=g.charge
	if a:
		var pose:=flight(a)
		var at:=_screen(pose*(CORD+fuse(a)))
		var age:float=a.duration-a.time
		var unit:=clampf(Map.pixels().x/35.,.7,1.86)
		var urgency:=1.-smoothstep(0.,.46,a.time)
		f._puff(at,(2.39+urgency+sin(age*58.)*.46)*unit,Color("ed6626"))
		f._puff(at,unit*1.34,Color("fff4c1"))
		# Five staggered flecks over the short sputtering fuse.
		for i in 5:
			var t:=fposmod(age*7.+.264*i,1.)
			var angle:=sin(i*8.31+floorf(age*7.+.264*i)*3.2)*1.22
			var dir:=Vector2.UP.rotated(angle)
			var q:=at+dir*t*(6.+urgency*3.)*unit+Vector2.DOWN*5.*t*t*unit
			f._streak(q,q+dir*(1.+t*2.)*unit,.94,Color(SPARK,1.-t))
		for i in 2:
			var t:=fposmod(age*2.6+.5*i,1.)
			f._puff(at+Vector2(4,-9)*t*unit,(1.8+3.*t)*unit,Color(f._road_dust,.55*(1.-t)))
		var fall:float=(age-THROW)/.165
		if fall>=0. and fall<1.:f._contact(_screen(pose.origin),fall,unit)
	var block:Dictionary=g.blockade
	if block:
		var pose:=haul(block)
		var age:float=block.duration-block.time
		if age<DRAG:
			for s:float in [-1.,1.]:
				var q:=_screen(pose*Vector3(.59*s,.013,.251))
				f._contact(q,age/DRAG,1.)
		# Brake paint on the exposed ends. A hard shove spits filings.
		if block.strength<block.maximum and fposmod(age,.67)<.118:
			var face:=_screen(pose*Vector3(.38,.436,.365))
			f._sparks(face,Vector2.UP,fposmod(age,.67)/.118,SPARK,3,18.)

static func end_effect(f,event:Dictionary,at:Vector2):
	var seed:=Chips.seed_for(event.x,event.z)
	var t:=clampf(event.age/Chips.LIFE,0.,1.)
	if event.kind=="detonate":
		f._shell_cloud(at,event.age,f._pressure(at),seed)
		if t<1.:
			for i in 3+f._count(4):f._fragment(at,t,seed,i,.136,false)
	else:
		# Separate the two axles instead of another fireball.
		var width:=Vector2.from_angle(event.get("angle",0.)+PI*.5)*Map.pixels()*.56
		for s:float in [-1.,1.]:
			var q:=at+width*s
			f._contact(q,t,1.28)
			f._sparks(q-Map.lift(.27),Vector2.UP,minf(1.,2.67*t),SPARK,5,28.)
			for i in 2+f._count(2):f._fragment(q,t,seed+s,i,.39,true)
