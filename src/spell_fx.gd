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
const SCORCH_LIFE:=5.
const THROW:=.39
const DRAG:=.53
var bundle:MeshInstance3D
var cord:MeshInstance3D
var chassis:MeshInstance3D
var cable:MeshInstance3D
var runner:MeshInstance3D
var block_shadow:MeshInstance3D
var charge_shadow:MeshInstance3D
var links:MultiMeshInstance3D
var shutter:MeshInstance3D
var burn:MeshInstance3D
var ignition:Dictionary={}
const Spells=preload("res://src/spells.gd")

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
	# Shackle, hoist cleats and doubled yellow drag beam.
	for side:float in [-1.,1.]:
		var eye:=X*.891+Y*.193+Z*.046*side
		b.pipe(eye-X*.074,eye,.028,CHIP)
		b.pipe(eye,eye-Z*.046*side,.025,IRON)
		b.beam(Vector3(.355,.449,.151*side),Vector3(.695,.449,.151*side),.071,.019,MARK)
		var pin:=X*.73*side+Y*.54+Z*.315
		b.pipe(pin,pin+Y*.096,.027,BLACK)
		b.pipe(pin+Y*.064,pin+Y*.136,.036,Color("cd5925"))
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

# The free end feeds into a fixed winch. Shorten by recovering links,
# never by stretching the rings into a rubber line.
static func _links()->MultiMeshInstance3D:
	var link:=Shop.new()
	var last:=X*.074
	for i in range(1,11):
		var a:=TAU*i/10.
		var tip:=X*.074*cos(a)+Y*.044*sin(a)
		link.pipe(last,tip,.015,CHIP if i<5 else IRON,5)
		last=tip
	var model:=link.finish("Shackle")
	var row:=MultiMeshInstance3D.new()
	row.multimesh=MultiMesh.new()
	row.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	row.multimesh.mesh=model.mesh
	row.material_override=model.material_override
	model.free()
	row.multimesh.instance_count=24
	return row

func _recover():
	var axis:=cable.transform.basis
	var count:=clampi(roundi(axis.x.length()/.112),1,24)
	links.multimesh.visible_instance_count=count
	var bearing:=axis.orthonormalized()
	for i in count:
		var pose:=bearing*Basis(X,.34+PI*.5*(i%2))
		var at:=cable.position+axis.x*((i+.5)/count)
		links.multimesh.set_instance_transform(i,Transform3D(pose,at))

static func _shutter()->MeshInstance3D:
	var b:=Shop.new()
	b.block(Vector3(-.177,0.,0.),Vector3(.353,.264,.03),.014,MARK)
	for sign_:float in [-1.,1.]:
		var rim:=Vector3(-.177,.128*sign_,0.)
		b.beam(rim-X*.18,rim+X*.18,.043,.021,CHIP)
	b.pipe(Y*.173,-Y*.173,.026,IRON)
	return b.finish("BreakawayPanel")

# Ground geometry keeps the soot beneath any traffic or moving load.
# A unit disc in the road plane, scaled to the same metres as the damage
# test. Wind-blown radials darken its broken lip without drawing an aim ring.
static func _scorch()->MeshInstance3D:
	var b:=Shop.new()
	var soot:=Color("211912")
	var edge:=b.ring(0.,0.,0.,1.,1.,96)
	var lip:=edge.duplicate()
	for i in lip.size():
		lip[i]*=.79+.069*sin(i*14.22)+.09*cos(i*2.63)
	for i in edge.size():
		var j:=(i+1)%edge.size()
		var a:=.43+.13*sin(i*2.1)
		var c:=.43+.13*sin(j*2.1)
		b.triangle(Vector3.ZERO,lip[i],lip[j],Color(soot,.91))
		b.colors[-2]=Color(soot,a)
		b.colors[-1]=Color(soot,c)
		b.triangle(lip[i],edge[i],edge[j],Color(soot,0.))
		b.colors[-3]=Color(soot,a)
		b.triangle(lip[i],edge[j],lip[j],Color(soot,0.))
		b.colors[-3]=Color(soot,a)
		b.colors[-1]=Color(soot,c)
	var stain:=b.finish("PowderBurn")
	stain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stain.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	stain.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return stain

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
	return _arc(a,maxf(0.,a.duration-a.time))

static func _arc(a:Dictionary,age:float)->Transform3D:
	var t:=minf(age/THROW,1.)
	var angle:float=a.get("angle",0.)
	var verge:=Vector3(-sin(angle),0.,cos(angle))
	# A release over the nearest shoulder with a short down-road lead.
	var toss:=(verge*1.56-Vector3(cos(angle),0.,sin(angle))*.86+Y*.88)*(1.-t)+Y*(6.11*t*(1.-t))
	var bounce:=clampf((age-THROW)/.135,0.,1.)
	toss.y+=.29*bounce*(1.-bounce)
	var turn:=Basis(Y,.21+2.16*(1.-t))*Basis(Z,-.84*(1.-t))
	return Transform3D(turn.scaled_local(Vector3.ONE*1.23),_seat(a)+toss)

static func fuse(a:Dictionary)->Vector3:
	var left:=clampf(a.time/(a.duration-THROW),0.,1.)
	return Vector3(.298,.302,.014)*left+Y*.046

static func haul(a:Dictionary)->Transform3D:
	var age:=maxf(0.,a.duration-a.time)
	var t:=smoothstep(0.,DRAG,age)
	var r:=Basis(Y,-a.angle-PI*.5)
	var damaged:=1.-clampf(a.strength/float(a.maximum),0.,1.)
	var batter:=pow(maxf(0.,cos(age*13.)),5.)
	var recoil:=batter*.059*damaged
	var roll:=Basis(Y,-.27*(1.-t)-.088*damaged+recoil)
	var pos:=Vector3(-1.59*(1.-t),.043*absf(sin(t*PI*2.)),-.118*damaged-recoil)
	var crush:=Vector3(1.152,1.28-.27*damaged-recoil,.75)
	return Transform3D(r*roll.scaled_local(crush),_seat(a)+r*pos)

static func _tie(mesh:MeshInstance3D,start:Vector3,end:Vector3):
	var direction:=start.direction_to(end)
	var up:=Z.cross(direction).normalized() if absf(direction.z)<.94 else Y.cross(direction).normalized()
	mesh.transform=Transform3D(Basis(end-start,up,direction.cross(up)),start)

var flood:=preload("res://src/flood_fx.gd").new()

func sync(rigs,g):
	flood.sync(rigs,g)
	var a:Dictionary=g.charge
	if a:
		if not bundle:
			bundle=_bundle()
			cord=_rope(.016,BLACK)
			charge_shadow=_shadow(Vector2(.396,.242))
			_mount(rigs,bundle)
			_mount(rigs,cord)
			rigs.world.add_child(charge_shadow)
		ignition=a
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
	if burn:burn.visible=false
	if ignition and not a:
		var age:float=Spells.COOLDOWNS[1]-g.spell_cooldown("charge")-ignition.duration
		if age>SCORCH_LIFE:
			ignition={}
		else:
			if not burn:
				burn=_scorch()
				rigs.world.add_child(burn)
			burn.position=_seat(ignition)+Y*.022
			burn.rotation.y=-ignition.get("angle",0.)
			var radius:float=ignition.radius
			burn.scale=Vector3(radius,1.,radius)
			burn.visible=true
			burn.material_override.albedo_color=Color(1.,1.,1.,1.-smoothstep(SCORCH_LIFE-1.5,SCORCH_LIFE,age))
	var block:Dictionary=g.blockade
	if block:
		if not chassis:
			chassis=_chassis()
			runner=_anchor()
			cable=_rope(.009,BLACK)
			links=_links()
			rigs.world.add_child(links)
			shutter=_shutter()
			_mount(rigs,shutter)
			block_shadow=_shadow(Vector2(1.09,.478))
			_mount(rigs,chassis)
			_mount(rigs,runner)
			_mount(rigs,cable)
			rigs.world.add_child(block_shadow)
		var pose:=haul(block)
		chassis.transform=pose
		block_shadow.transform=Transform3D(pose.basis,pose.origin+Y*.01)
		var bearing:=Basis(Y,-block.angle-PI*.5)
		runner.transform=Transform3D(bearing,_seat(block)+bearing*X*1.271)
		_tie(cable,pose*Vector3(.895,.193,0.),runner.position+Y*.182)
		_recover()
		var broken:=smoothstep(.62,.06,block.strength/float(block.maximum))
		var kick:=sin((block.duration-block.time)*16.)*.23
		shutter.transform=pose*Transform3D(Basis(Y,-broken*(.83+kick)),Vector3(.23,.36,-.243))
	if chassis:
		chassis.visible=not block.is_empty()
		links.visible=chassis.visible
		shutter.visible=chassis.visible
		runner.visible=chassis.visible
		cable.visible=chassis.visible
		block_shadow.visible=chassis.visible

static func _screen(q:Vector3)->Vector2:
	return Map.screen(Vector2(q.x,q.z))-Map.lift(q.y)

# A marked reach on the road doubles as a fuse clock. The painted
# dashes stay on the blast radius and the warm edge burns down to zero.
static func _fuse_ring(f,a:Dictionary):
	var left:=clampf(a.time/a.duration,0.,1.)
	var centre:=_screen(_seat(a))
	var radius:float=a.radius*Map.pixels().x
	var ember:=Color("d8813e").lerp(Color("f0c573"),smoothstep(.12,.67,left))
	f.draw_set_transform(centre,0.,Map.plane())
	for i in 36:
		var angle:=TAU*(i/36.-.25)
		var end:=angle+TAU*.021
		f.draw_arc(Vector2.ZERO,radius,angle,end,4,Color(BLACK,.73),2.67,true)
		var active:=clampf(36.*left-i,0.,1.)
		if active>.02:
			f.draw_arc(Vector2.ZERO,radius,angle,lerpf(angle,end,active),4,Color(ember,.93),1.54,true)
	var tip:=Vector2.from_angle(TAU*(left-.25))
	f.draw_line(tip*(radius-4.),tip*(radius+3.),Color("fff0c7"),2.,true)
	f.draw_set_transform(Vector2.ZERO)

# Keep the fuse trail attached to the arcing packet in slow motion,
# after a pan, and if the player freezes mid throw.
static func _trail(f,a:Dictionary,age:float,unit:float):
	if age>THROW+.19:return
	for i in 9:
		var delay:=.017*(i+1)
		var before:=age-delay
		if before<0. or before>THROW:continue
		var tip:=_screen(_arc(a,before)*(CORD+fuse(a)))
		var fade:=1.-delay/.19
		tip+=Vector2(sin(before*54.)*2.,-delay*22.)*unit
		f._puff(tip,(2.1+delay*21.)*unit,Color(Color("cab19a"),.55*fade))
		f._streak(tip,tip+Vector2(1.,2.)*unit,1.1,Color(SPARK,fade))

static func _durability(f,block:Dictionary,pose:Transform3D):
	var fraction:=clampf(block.strength/float(block.maximum),0.,1.)
	var life:=clampf(block.time/block.duration,0.,1.)
	var roof:=_screen(pose*(Y*.71))
	var y:=minf(roof.y,minf(_screen(pose*(X*.8+Y*.54)).y,_screen(pose*(-X*.8+Y*.54)).y))
	var corner:=Vector2(roof.x-21.,y-14.).round()
	var rim:=Rect2(corner-Vector2(2.,2.),Vector2(46.,9.))
	f.occupied.append(rim.grow(1.))
	f.draw_rect(rim,Color(BLACK,.96))
	var tint:=Color("e7c87b").lerp(Color("e07141"),1.-smoothstep(.17,.64,fraction))
	for i in 6:
		var mark:=Rect2(corner+Vector2(7*i,0),Vector2(6,3))
		f.draw_rect(mark,Color("594e43"))
		mark.size.x=ceilf(6.*clampf(6.*fraction-i,0.,1.))
		if mark.size.x>0.:f.draw_rect(mark,tint)
	# A hairline under the six steel segments counts down deployment time.
	f.draw_rect(Rect2(corner+Vector2(0.,5.),Vector2(ceilf(41.*life),1.)),Color("c3bba5"))

static func paint(f,g):
	var a:Dictionary=g.charge
	if a:
		var pose:=flight(a)
		var at:=_screen(pose*(CORD+fuse(a)))
		var age:float=a.duration-a.time
		var unit:=clampf(Map.pixels().x/35.,.7,1.86)
		_fuse_ring(f,a)
		_trail(f,a,age,unit)
		var urgency:=1.-smoothstep(0.,.46,a.time)
		f._puff(at,(4.1+urgency+sin(age*58.)*.63)*unit,Color("ed6626"))
		f._puff(at,unit*2.1,Color("fff4c1"))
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
		var unit:=clampf(Map.pixels().x/35.,.7,1.86)
		if age<DRAG+.39:
			for i in 8:
				var lift:=i*.062
				var t:=(age-lift)/.47
				if t<0. or t>=1.:continue
				var past:=block.duplicate()
				past.time=block.duration-lift
				var at:=_screen(haul(past)*Vector3(-.59,.01,.218 if i%2 else -.218))
				var curl:=Vector2(-3.*t,-9.*t)*unit
				f._puff(at+curl,(4.+9.*t)*unit,Color(f._road_dust,.86*(1.-t)))
				if i%2==0:f._contact(at,t,unit)
			if age>.32 and age<.59:
				var hook:=_screen(pose*Vector3(.89,.193,0.))
				f._sparks(hook,Vector2.UP,(age-.32)/.27,SPARK,4,14.)
		var damage:float=1.-block.strength/float(block.maximum)
		if damage>0.:
			var pulse:=fposmod(age,.48)
			var face:=_screen(pose*Vector3(.488*cos(age*5.),.436,.364))
			if pulse<.17:
				f._sparks(face,Vector2.UP,pulse/.17,SPARK,5,27.*unit)
				f._contact(face,pulse/.17,.78*unit)
			if damage>.34:
				var engine:=_screen(pose*Vector3(.54,.444,0.))
				for i in 4:
					var t:=fposmod(age*1.78+.25*i,1.)
					var q:=engine+Vector2(-8.*t+sin(7.*t),-23.*t)*unit
					f._puff(q,(4.+5.*t)*unit,Color(BLACK,damage*.85*(1.-t)))
		_durability(f,block,pose)

# Front and fragments use fractions of the live charge radius. Clamp at
# the damage boundary while the front still has enough contrast to read.
static func front(seconds:float)->float:
	return 1.-pow(1.-clampf(seconds/.24,0.,1.),2.)

static func landing(i:int)->float:
	return 1. if i%4==0 else .72+.235*cos(i*7.51)

static func _ejecta(f,at:Vector2,seconds:float,r:float,seed:float):
	for i:int in 20+f._count(14):
		var t:=seconds/(.49+.085*(i%6))
		if t>=1.:continue
		var ray:=Vector2.from_angle(i*2.4+seed)*Map.plane()
		var p:=at+ray*r*landing(i)*(1.-pow(1.-t,1.45))
		var chip:=p-Map.lift((.55+.34*(i%5))*4.*t*(1.-t))
		var spin:=Vector2.from_angle(i+seconds*(7.+i%7))*r*(.016+.006*(i%3))
		var side:=spin.orthogonal()
		var fade:=1.-smoothstep(.81,1.,t)
		f._puff(p,r*.026,Color(BLACK,.6*fade))
		f.draw_colored_polygon(PackedVector2Array([chip-spin,chip+side*.44,chip+spin*1.46,chip-side*.76]),Color(BLACK,fade))
		f._streak(chip-spin,chip+side*.44,1.,Color(IRON,fade))
		if t<.41:
			f._streak(chip-ray*r*.067+Vector2.DOWN*r*.033,chip,r*.011,Color(SPARK,(1.-t/.41)*.95))

static func _blast(f,event:Dictionary,at:Vector2,seed:float):
	var seconds:float=event.age
	if seconds>=2.:return
	var r:float=event.radius*Map.pixels().x
	var extent:=front(seconds)
	# Lift the pulverised road as a low collar, then let the finer dust
	# rise through it. Slightly staggered crests break up the leading lip.
	if seconds<.94:
		var fade:=1.-smoothstep(.22,.94,seconds)
		for i:int in 18+f._count(10):
			var ray:=Vector2.from_angle(i*2.4+seed)*Map.plane()
			var p:=at+ray*r*extent*(.76+.1*sin(i*9.12))
			var q:=p-Map.lift(seconds*(.23+.17*(i%4)))
			var grit:=Color("a36a40") if i%3 else Color("6b4939")
			f._puff(q,r*(.175+.09*seconds),Color(grit,.87*fade))
			f._puff(p,r*.11,Color(Color("e3b475"),.64*fade))
	if seconds<.58:
		var heat:=1.-smoothstep(.12,.58,seconds)
		f.draw_set_transform(at,0.,Map.plane())
		f._puff(Vector2.ZERO,r*(.32+.66*extent),Color(Color("ff9b3c"),heat))
		f.draw_set_transform(Vector2.ZERO)
		for i in 13:
			var ray:=Vector2.from_angle(i*2.4+seed)*Map.plane()
			var p:=at+ray*r*extent*(.48+.19*cos(i*4.17))-Map.lift(seconds*(1.4+.43*(i%5)))
			f._puff(p,r*.265,Color(Color("ff6223"),heat))
			f._puff(p,r*.157,Color(Color("ffd26c"),heat))
		f._puff(at-Map.lift(.11+seconds*1.72),r*.43,Color(Color("fff3bd"),heat))
		var power:=1.-smoothstep(.26,.58,seconds)
		var edge:=maxf(.01,extent*r)
		f.draw_set_transform(at,0.,Map.plane())
		f.draw_arc(Vector2.ZERO,edge,0.,TAU,96,Color(Color("e8c39a"),power*.43),r*.059,true)
		f.draw_arc(Vector2.ZERO,edge,0.,TAU,96,Color(SPARK,power*.96),maxf(1.3,r*.017),true)
		f.draw_set_transform(Vector2.ZERO)
	for i:int in 8+f._count(6):
		var t:=(seconds-.041*i-.13)/1.34
		if t<=0. or t>=1.:continue
		var q:=at+Vector2.RIGHT*r*(sin(i*4.39+t*3.)*(.08+.14*t)+.23*t)
		q-=Map.lift((1.96+i%4*.53)*sqrt(t))
		var tint:=Color("453932").lerp(Color("b68d61"),float(i%4)/3.)
		f._puff(q,r*(.15+.25*sqrt(t)),Color(tint,.91*smoothstep(0.,.11,t)*(1.-t)))
	if seconds<.92:_ejecta(f,at,seconds,r,seed)

static func end_effect(f,event:Dictionary,at:Vector2):
	var seed:=Chips.seed_for(event.x,event.z)
	var t:=clampf(event.age/Chips.LIFE,0.,1.)
	if event.kind=="detonate":
		_blast(f,event,at,seed)
	else:
		# Separate the two axles instead of another fireball.
		var width:=Vector2.from_angle(event.get("angle",0.)+PI*.5)*Map.pixels()*.56
		for s:float in [-1.,1.]:
			var q:=at+width*s
			f._contact(q,t,1.28)
			f._sparks(q-Map.lift(.27),Vector2.UP,minf(1.,2.67*t),SPARK,5,28.)
			for i:int in 2+f._count(2):f._fragment(q,t,seed+s,i,.39,true)
