extends RefCounted
const Ticket = preload("res://src/dispatch.gd")
## Machinery is fitted to a vehicle at spawn, independent of map selection.
## Only the small articulated parts move. The atlas shares all baked meshes.
const P = preload("res://src/props.gd")
const Shop = preload("res://src/buggy.gd")
const Iron = preload("res://src/fittings.gd")
const Works = preload("res://src/coachwork.gd")
const Workshop = preload("res://src/exchange_rigs.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const INK := Color("202221")
const OIL := Color("49463f")
const STEEL := Color("837964")
const ALLOY := Color("af9f85")
const IVORY := Color("d9ceb1")
const SOOT := Color("663b2e")
const BRICK := Color("a14a31")
const HOT := Color("d16d33")
const GOLD := Color("d29b3c")
const DEEP := Color("2f444b")
const BLUE := Color("55707b")
const INDIGO := Color("363937")
const PETROL := Color("263b3b")
const SEA := Color("396866")
const TANGERINE := Color("b7582f")
const BOSSES := ["rake","jack","tug"]
const PORTRAITS := BOSSES+["tender"]
var shop:Workshop

func _init(workshop:Workshop):
	shop=workshop

class Machine extends Node3D:
	func advance(_e:Dictionary,_time:float,_dt:float): pass

class Boss extends Machine:
	var discharge_at:=-INF

	func actuating(e:Dictionary,time:float) -> bool:
		return e.rush>0 or time-discharge_at<.68

# The rake shows an open grate before venting. At discharge the bucket
# bites the ground and the two side ducts blow in opposite directions.
class Rake extends Boss:
	var blade:MeshInstance3D
	var grate:MeshInstance3D
	var jets:Array[MeshInstance3D]=[]

	func advance(e:Dictionary,time:float,dt:float):
		var vent:=actuating(e,time)
		var heat:bool = e.warning>0
		var angle := -.18 if vent else (.55 if heat else .067)
		blade.rotation.z = move_toward(blade.rotation.z,angle,dt*(7.2 if vent else 2.1))
		grate.visible=vent or heat
		grate.scale.y = 1. if vent else .65+.31*sin(14*time)
		for i in jets.size():
			var jet := jets[i]
			var t := fposmod(3.2*time+i*.24,1.)
			var r := (.22 if vent else .115)*(.08+.92*sin(PI*t)) if vent or heat else .01
			var sign_z := -1. if i%2==0 else 1.
			jet.visible=vent or heat
			jet.position=Vector3(-.84-.24*t,1.87+.34*t,sign_z*(.39+t*(.77 if vent else .19))) if jet.visible else Vector3(-.84,1.87,.36*sign_z)
			jet.rotation.x = sign_z*t*1.9
			jet.scale=Vector3(r,.86*r,r*1.28)

# The magnet hangs straight down from the boom tip even during the lift.
# Yellow striped shoes slide clear of the rails before the pickup.
class Jack extends Boss:
	var boom:MeshInstance3D
	var hook:Node3D
	var field:MeshInstance3D
	var shoes:Array[MeshInstance3D]=[]
	var set_down:=0.
	const TIP := Vector3(1.43,.99,0)

	func advance(e:Dictionary,time:float,dt:float):
		var hauling:=actuating(e,time)
		var lower:bool = e.warning>0
		var angle := .195 if hauling else (-.088 if lower else .038)
		boom.rotation.z=move_toward(boom.rotation.z,angle,dt*(1.73 if hauling else .68))
		hook.position=boom.transform*TIP
		field.visible=lower or hauling
		field.rotation.y=time*4.2
		set_down=move_toward(set_down,1. if lower else 0.,dt*4.2)
		for i in shoes.size():
			shoes[i].position.z=(-1 if i==0 else 1)*(.63+.303*set_down)
			shoes[i].position.y=.43-.1*set_down

func make(key:String) -> Machine:
	var rig:Machine
	match key:
		"rake": rig=_rake()
		"jack": rig=_jack()
		"tug": rig=_tug()
		"tender": rig=_tender()
	if rig is Boss: rig.scale=Works.BOSS_SIZE
	rig.name=key.capitalize()
	return rig

func _rake() -> Rake:
	var rig:=Rake.new()
	shop._part(rig,"Paint",Vector3.ZERO,_furnace)
	rig.blade=shop._part(rig,"Bucket",Vector3(.444,.462,0),_comb)
	rig.grate=shop._part(rig,"Firebox",Vector3(-.158,1.272,0),_embers,"",true)
	for i in 4:
		rig.jets.append(shop._part(rig,"Ash"+str(i),Vector3.ZERO,_ash))
	rig.advance({"warning":0,"rush":0},0,.5)
	return rig

func _jack() -> Jack:
	var rig:=Jack.new()
	shop._part(rig,"Paint",Vector3.ZERO,_switcher)
	rig.boom=shop._part(rig,"Boom",Vector3(-.73,1.09,0),_truss)
	rig.hook=Node3D.new()
	rig.hook.name="Cable"
	rig.add_child(rig.hook)
	shop._part(rig.hook,"Magnet",Vector3.ZERO,_magnet)
	rig.field=shop._part(rig.hook,"Coil",Vector3(0,-.749,0),_induction,"",true)
	rig.hook.scale.x=Works.BOSS_SIZE.z
	for side in [-1,1]:
		var shoe:=shop._part(rig,"Shoe"+str(side),Vector3.ZERO,_shoe)
		if side<0: shoe.rotation.y=PI
		rig.shoes.append(shoe)
	rig.advance({"warning":0,"rush":0},0,.5)
	return rig

static func _furnace(p:P):
	p.box(Vector3(-.12,.59,0),Vector3(2.06,.61,1.16),SOOT)
	for side in [-1,1]:
		var z:float=side*.57
		p.box(Vector3(-.18,.296,z),Vector3(1.84,.55,.421),INK)
		for i in 5:
			var at:=Vector3(-1.04+i*.431,.304,z)
			if i in [0,4]: Iron._shaft(p,at-Z*.19,at+Z*.19,.305,INK)
			var n:Vector3 = Z*side
			Shop.disk(p,at+n*.217,n,.204,OIL)
			Shop.disk(p,at+n*.223,n,.127,STEEL)
			Shop.disk(p,at+n*.228,n,.064,SOOT,6)
		p.box(Vector3(-.18,.659,z),Vector3(2.08,.176,.475),BRICK)
		for i in 3:
			p.box(Vector3(-.94+i*.224,.762,z),Vector3(.117,.039,.419),IVORY,.32*side)
		# Track links and the removable half of the heat shield.
		for i in 9:
			var link := Vector3(-.917+i*.189,.079,.787*side)
			p.quad(link-X*.069-Y*.034,link-X*.069+Y*.039,link+X*.069+Y*.039,link+X*.069-Y*.034,OIL)
		p.box(Vector3(.374,.658,.82*side),Vector3(.583,.14,.041),SOOT if side>0 else STEEL)
		Shop.wear(p,Vector3(.641,.725,.842*side),-X*.19,-Y*.081,OIL)
		Shop.wear(p,Vector3(.161,.593,.842*side),X*.179,Y*.083,ALLOY)
		for x in [.131,.61]:
			Shop.disk(p,Vector3(x,.675,.846*side),Z*side,.028,ALLOY,6)
		# Flared ceramic flues, refractory bands, and orange throats.
		var base:=Vector3(-.84,.77,.36*side)
		var start:=p.verts.size()
		# Cast bells turn into a narrower return at the lip.
		var lower:=p.ring(base.x,base.y,base.z,.305,.305,10)
		for row in [[.406,.271,SOOT],[.431,.288,STEEL],[.546,.288,BRICK],
				[.592,.234,SOOT],[.917,.184,INK],[1.026,.265,OIL],
				[1.075,.265,STEEL],[1.076,.205,SOOT],[1.013,.199,INK]]:
			var upper:=p.ring(base.x,base.y+row[0],base.z,row[1],row[1],10)
			p.band(lower,upper,row[2])
			lower=upper
		p.cap(lower,BRICK)
		for i in 3:
			var foot := base+Y*1.038+X*(i-1)*.089
			p.box(foot,Vector3(.021,.023,.357),OIL)
		Works.turning_radius(p,start,base,Works.BOSS_SIZE.z)
		# Manifold feeding the blower from the undercarriage.
		var bend:=Vector3(-.46,.964,z)
		Works.tube(p,bend,bend+X*.754,.081,SEA)
		for x in [.137,.669]:
			Iron._shaft(p,bend+X*x,bend+X*(x+.067),.126,ALLOY, -1, 6)
		# The catwalk wraps around the heat exchanger. A short rail
		# leaves the service hatch accessible when the side panels drop.
		var rear:=Vector3(-1.124,.749,.724*side)
		var front:=rear+.431*X
		for post:Vector3 in [rear,front]:
			Works.tube(p,post,post+.338*Y,.017,STEEL,5)
		Works.tube(p,rear+.338*Y,front+.338*Y,.018,ALLOY,5)
		Works.tube(p,rear+.211*Y,front+.211*Y,.014,OIL,5)
		# Faded cabs carry the same stencil as the depot drums.
		p.box(Vector3(.439,.917,.413*side),Vector3(.382,.234,.042),SOOT)
		Shop.seal(p,Vector3(.44,.927,.436*side),Z*side,Y,.113)
		p.box(Vector3(.325,1.18,.398*side),Vector3(.122,.29,.055),BRICK)
		Iron._brace(p,Vector3(.724,1.06,.376*side),Vector3(.636,1.335,.364*side),.047,SOOT)
		Works.tube(p,bend,bend+Vector3(-.226,.171,0),.084,SEA)
	p.box(Vector3(-.18,1.034,0),Vector3(.87,.531,.96),INK)
	p.box(Vector3(-.159,1.33,0),Vector3(.661,.154,.887),SOOT)
	for i in 4:
		p.box(Vector3(-.4+.16*i,1.415,0),Vector3(.074,.038,.667),HOT)
	# A red, forward-raked cabin and its sun visor.
	p.box(Vector3(.491,.912,0),Vector3(.613,.298,.817),BRICK)
	Works.screen(p,Vector3(.472,1.185,0),Vector3(.574,.295,.741),.084,BRICK)
	Works.press(p,Vector3(.433,1.389,0),Vector3(.747,.131,.921),BRICK,.041)
	p.box(Vector3(.679,1.456,0),Vector3(.089,.024,.921),IVORY)
	p.box(Vector3(.29,1.452,0),Vector3(.316,.035,.59),SEA)
	p.box(Vector3(.531,1.461,0),Vector3(.079,.036,.613),SOOT)
	Ticket.ticket(p,Vector3(.32,1.473,0),X*.229,Z*.167,1)
	Shop.wear(p,Vector3(.785,1.457,.437),-X*.14,-Z*.226,SOOT)
	Shop.wear(p,Vector3(.204,1.472,.203),X*.147,-Z*.201,STEEL)
	Shop.wear(p,Vector3(.714,1.471,-.39),-X*.072,Z*.221,OIL)
	for side in [-1,1]:
		p.box(Vector3(.857,.926,.266*side),Vector3(.168,.171,.225),OIL)
		p.box(Vector3(.951,.943,.266*side),Vector3(.03,.104,.176),GOLD)
		p.box(Vector3(-1.185,.795,.362*side),Vector3(.123,.22,.247),INK)
		p.box(Vector3(-1.258,.798,.362*side),Vector3(.034,.143,.154),HOT)
	for i in 4:
		p.box(Vector3(-1.183,.344+i*.088,0),Vector3(.109,.044,.419),STEEL)

static func _comb(p:P):
	for side in [-1,1]:
		var joint:Vector3=Z*.596*side
		Iron._shaft(p,joint-Z*.086,joint+Z*.086,.098,STEEL,-1,6)
		Iron._brace(p,joint,joint+Vector3(.602,-.104,0),.121,OIL)
	p.box(Vector3(.586,.072,0),Vector3(.186,.409,1.69),SOOT)
	Works.press(p,Vector3(.624,.285,0),Vector3(.222,.111,1.74),HOT,.031)
	Shop.wear(p,Vector3(.724,.342,.837),-Z*.483,-X*.153,SOOT)
	Shop.wear(p,Vector3(.736,.331,-.551),Z*.261,-Y*.087,OIL)
	Shop.wear(p,Vector3(.538,.342,-.762),Z*.312,X*.093,STEEL)
	for i in 7:
		var at:=Vector3(.622,-.024,(i-3)*.244)
		Iron._brace(p,at,at+Vector3(.176,-.279,0),.137,ALLOY if i%3==0 else STEEL)
		p.box(at+Vector3(.192,-.25,0),Vector3(.138,.058,.142),STEEL if i==4 else ALLOY)
		Shop.disk(p,at+Vector3(.118,.068,0),X,.026,INK,5)
		Shop.plate(p,at+Vector3(.261,-.243,0),Y*.012,Z*.064,IVORY)

static func _embers(p:P):
	for side in [-1,1]:
		p.box(Z*.49*side,Vector3(.557,.198,.084),HOT)
		p.box(Z*.49*side,Vector3(.456,.101,.108),IVORY)
	for i in 4: p.box(Vector3(-.242+.16*i,.171,0),Vector3(.086,.057,.671),GOLD)

static func _ash(p:P):
	Iron._drum(p,-Y*.79,.93,.56,ALLOY,1.,5)
	Iron._drum(p,Y*.14,.65,1.,IVORY,.474,5)

static func _switcher(p:P):
	p.box(Vector3(0,.31,0),Vector3(2.33,.311,.98),INK)
	for side in [-1,1]:
		for i in 3:
			var at:=Vector3(-.944+.945*i,.29,.514*side)
			var start:=p.verts.size()
			Iron._shaft(p,at-Z*.151,at+Z*.151,.291,INK,-1,12)
			var out:Vector3 = Z*side
			Shop.disk(p,at+out*.157,out,.221,OIL)
			Shop.disk(p,at+out*.163,out,.141,STEEL)
			Shop.disk(p,at+out*.169,out,.076,GOLD,6)
			Works.turning_radius(p,start,at,Works.BOSS_SIZE.y)
		p.box(Vector3(1.15,.687,.541*side),Vector3(.13,.112,.251),IVORY)
	p.box(Vector3(0,.61,0),Vector3(2.512,.226,1.49),DEEP)
	p.box(Vector3(.06,.758,0),Vector3(2.424,.1,1.394),GOLD)
	# The magnet nests over a recessed carriage, ahead of the cab.
	p.box(Vector3(.718,.821,0),Vector3(.963,.046,1.041),OIL)
	# A pair of runner channels and ties recess into the magnet tray.
	for side:float in [-1.,1.]:
		p.box(Vector3(.728,.848,.319*side),Vector3(.879,.021,.042),STEEL)
		var corner:=Vector3(.312,1.003,.648*side)
		Works.tube(p,corner,corner+Y*.144,.016,STEEL)
		Works.tube(p,corner+X*.602,corner+X*.602+Y*.144,.016,STEEL)
		Works.tube(p,corner+Y*.144,corner+X*.602+Y*.144,.018,ALLOY)
	for i in 4:
		p.box(Vector3(.396+i*.212,.847,0),Vector3(.041,.015,.611),INK)
	for z in [-.611,.611]:
		p.box(Vector3(.697,.902,z),Vector3(.991,.21,.19),BLUE)
		p.box(Vector3(.82,1.012,z),Vector3(.146,.029,.17),IVORY)
	p.box(Vector3(-.506,.927,0),Vector3(1.413,.363,1.22),BLUE)
	Works.screen(p,Vector3(-.393,1.194,0),Vector3(1.131,.287,1.173),.137,DEEP)
	Works.press(p,Vector3(-.439,1.396,0),Vector3(1.237,.13,1.32),BLUE,.043)
	# Folded boarding step, inspection door and a reclaimed sheet visor.
	for side:float in [-1.,1.]:
		for x in [-.72,-.232]:
			p.box(Vector3(x,1.208,.586*side),Vector3(.061,.271,.064),DEEP)
		p.box(Vector3(.012,.951,.627*side),Vector3(.273,.238,.059),STEEL if side<0 else DEEP)
		Shop.seal(p,Vector3(.013,.959,.66*side),Z*side,Y,.105)
		p.box(Vector3(.031,.765,.696*side),Vector3(.293,.09,.177),STEEL)
		Shop.wear(p,Vector3(.941,.692,.747*side),-X*.273,-Y*.121,OIL)
		Shop.wear(p,Vector3(-.202,1.461,.662*side),-X*.273,-Y*.085,STEEL)
	p.box(Vector3(-.174,1.471,.163),Vector3(.514,.046,.273),DEEP)
	Ticket.ticket(p,Vector3(-.178,1.5,.162),X*.24,Z*.156,2)
	Shop.wear(p,Vector3(-.914,1.517,.476),X*.419,-Z*.131,BRICK)
	Shop.wear(p,Vector3(-.778,1.517,-.488),X*.213,Z*.093,STEEL)
	for z in [-.444,.444]:
		p.box(Vector3(-.421,1.483,z),Vector3(1.064,.062,.145),IVORY)
		for i in 3:
			p.box(Vector3(-.871+.242*i,.956,signf(z)*.625),Vector3(.104,.186,.055),DEEP)
	p.box(Vector3(-.82,1.48,0),Vector3(.467,.14,.41),DEEP)
	p.box(Vector3(-1.218,.993,0),Vector3(.076,.366,.812),DEEP)
	for i in 4:
		p.box(Vector3(-1.267,.858+i*.082,0),Vector3(.047,.041,.707),STEEL)
	for side in [-1,1]:
		p.box(Vector3(-1.215,.715,.536*side),Vector3(.134,.117,.183),BRICK)
		p.box(Vector3(1.227,.634,.517*side),Vector3(.1,.151,.246),INK)
		p.box(Vector3(1.278,.659,.517*side),Vector3(.023,.068,.154),IVORY)
		# Fairleads on the end beams guide the magnet chains on stow.
		Iron._drum(p,Vector3(1.063,.993,.593*side),.089,.106,INK)
		Iron._drum(p,Vector3(1.063,1.082,.593*side),.065,.068,GOLD)

static func _truss(p:P):
	for z in [-.114,.114]:
		var start:=Vector3(-.184,.223,z)
		var end:Vector3=Jack.TIP+Z*z
		Iron._brace(p,start,end,.061,INK)
		Iron._brace(p,start+Y*.294,end+Y*.143,.071,GOLD)
		for i in 6:
			var a:=start.lerp(end,i/6.)+Y*(.294-.151*i/6.)*(i%2)
			var b:=start.lerp(end,(i+1)/6.)+Y*(.294-.151*(i+1)/6.)*((i+1)%2)
			Works.tube(p,a,b,.032,STEEL,4)
		Iron._shaft(p,end,end+Z*signf(z)*.079,.154,INK)
		Shop.disk(p,end+Z*signf(z)*.091,Z*signf(z),.083,IVORY)
	p.box(Vector3(-.263,.349,0),Vector3(.376,.448,.692),GOLD)
	p.box(Vector3(-.273,.579,0),Vector3(.174,.033,.683),INK)
	# The counterweight is stamped and bolted to a cracked flange.
	for side:float in [-1.,1.]:
		Shop.wear(p,Vector3(-.103,.546,.348*side),-X*.196,-Y*.123,OIL)
		Shop.disk(p,Vector3(-.277,.323,.348*side),Z*side,.103,STEEL)
		Shop.disk(p,Vector3(-.277,.323,.352*side),Z*side,.062,INK,6)
	for i in 4:
		var rung:=Vector3(-.184,.517,0).lerp(Jack.TIP+Y*.143,.23+i*.201)
		Works.tube(p,rung-Z*.14,rung+Z*.14,.034,GOLD,4)
	for z in [-.125,.125]:
		Iron._brace(p,Vector3(.873,.91,z),Vector3(1.201,1.038,z),.127,INK)

static func _magnet(p:P):
	for z in [-.073,.073]:
		Works.tube(p,Z*z,Z*z-Y*.533,.023,INK,4)
		for x in [-.257,.257]:
			Iron._brace(p,Z*z-Y*.39,Vector3(x,-.625,2.*z),.045,STEEL)
	Iron._drum(p,-Y*.809,.225,.447,DEEP,.313,10)
	Iron._drum(p,-Y*.752,.092,.466,TANGERINE,.415,12)
	Iron._drum(p,-Y*.844,.081,.458,INK,-1,12)
	Iron._drum(p,-Y*.589,.082,.166,BLUE)
	Shop.disk(p,Vector3(0,-.778,.459),Z,.041,ALLOY,7)
	Shop.wear(p,Vector3(.087,-.769,.452),-X*.139,-Y*.064,STEEL)
	for i in 6:
		var at:=X.rotated(Y,i*TAU/6)
		Works.tube(p,at*.407-Y*.781,at*.262-Y*.606,.043,INK,4)

static func _induction(p:P):
	Iron._drum(p,Vector3.ZERO,.099,.475,Color("f0b551"),.423,12)
	for i in 4:
		var at:=X.rotated(Y,i*PI*.5)*.366
		Iron._brace(p,at,at+Y*.181,.063,IVORY)

static func _shoe(p:P):
	p.box(Vector3(0,.008,-.206),Vector3(1.229,.129,.433),STEEL)
	p.box(Vector3.ZERO,Vector3(1.701,.172,.242),INK)
	for i in 5:
		var a:=Vector3((i-2)*.265,-.072,.123)
		p.quad(a,a+X*.109,a+X*.203+Y*.145,a+X*.095+Y*.145,GOLD)
	for x in [-.79,.79]:
		Iron._drum(p,Vector3(x,-.213,0),.371,.126,GOLD)
		p.box(Vector3(x,-.229,0),Vector3(.302,.121,.231),INK)
# The deck fairleads stay put. The two striped capstans counter-rotate
# as they take up the slack, then spin through a full gate stroke.
class Tug extends Boss:
	var lantern:MeshInstance3D
	var lens:MeshInstance3D
	var winches:Array[MeshInstance3D]=[]
	var turns:=0.

	func advance(e:Dictionary,time:float,dt:float):
		var drawing:=actuating(e,time)
		var searching:bool=e.warning>0
		var sweep:=1.39*sin(time*6.7) if searching else .56*sin(time*1.4)
		lantern.rotation.y=lerp_angle(lantern.rotation.y,0. if drawing else sweep,1.-exp(-dt*19.))
		lantern.rotation.z=.13 if drawing else -.11
		lens.visible=searching or drawing
		turns=fmod(turns+dt*(13.8 if drawing else (2.3 if searching else 0.)),TAU)
		for i in winches.size(): winches[i].rotation.y=turns*(1 if i==0 else -1)

# On dry road the rubber pontoons sit folded over the wheels. At the
# waterline they unfold and take the weight as the running gear tucks in.
class Tender extends Machine:
	var floats:Array[MeshInstance3D]=[]
	var running:Node3D
	var deployment:=0.

	func advance(e:Dictionary,time:float,dt:float):
		var afloat:bool=e.get("afloat",false)
		deployment=move_toward(deployment,1. if afloat else 0.,dt*3.42)
		var t:=smoothstep(0.,1.,deployment)
		var swell:=sin(3.64*time+e.get("id",0))
		position.y=(-.08+.017*swell)*t
		rotation.z=(.032+.018*swell)*t
		rotation.x=.036*sin(time*3.1)*t
		running.position.y=.174*t
		for i in floats.size():
			var side:=1 if i==0 else -1
			var pontoon:=floats[i]
			pontoon.position=Vector3(0,.397-.213*t,(.307+.3*t)*side)
			pontoon.rotation.x=-.93*(1.-t)
			pontoon.scale=Vector3(1.,.57+.43*t,.694+.306*t)

func _tug() -> Tug:
	var rig:=Tug.new()
	shop._part(rig,"Paint",Vector3.ZERO,_wheelhouse)
	rig.lantern=shop._part(rig,"Searchlight",Vector3(-.034,1.914,0),_searchlight)
	rig.lens=shop._part(rig.lantern,"Lamp",Vector3(.248,0,0),_beam,"",true)
	for side in [-1,1]:
		var winch:=shop._part(rig,"Capstan"+str(side),Vector3(.719,.797,.328*side),_capstan)
		winch.scale.x=Works.BOSS_SIZE.z
		rig.winches.append(winch)
	rig.advance({"warning":0,"rush":0},.4,.5)
	return rig

func _tender() -> Tender:
	var rig:=Tender.new()
	shop._part(rig,"Paint",Vector3.ZERO,_skiff)
	rig.running=shop._part(rig,"Bogie",Vector3.ZERO,_axles)
	for side in [1,-1]:
		var tube:=shop._part(rig,"Skirt"+str(side),Vector3.ZERO,_pontoon)
		if side<0: tube.rotation.y=PI
		rig.floats.append(tube)
	rig.advance({},0,.5)
	return rig

# Faceted marine hull, chamfered at the stern with a raised bow.
static func _chine(at:Vector3,half_length:float,half_beam:float,rise:float) -> PackedVector3Array:
	var x:=X*half_length
	var z:=Z*half_beam
	var bow:=at+x+rise*Y
	return PackedVector3Array([bow-z*.49,bow+z*.49,at+x*.686+z,at-x*.844+z,at-x+z*.73,at-x-z*.73,at-x*.844-z,at+x*.686-z])

static func _wheelhouse(p:P):
	var keel:=_chine(Y*.166,1.142,.453,.149)
	var boot:=_chine(Y*.468,1.22,.627,.101)
	var band:=_chine(Y*.604,1.246,.682,.082)
	var deck:=_chine(Y*.796,1.25,.71,.034)
	p.band(keel,boot,INK)
	p.band(boot,band,TANGERINE)
	p.band(band,deck,SEA)
	p.cap(deck,PETROL)
	for side in [-1,1]:
		# Deep tyre pockets and rubbing strakes around the gunwale.
		for i in 3:
			var at:=Vector3(-.847+i*.825,.298,.517*side)
			var start:=p.verts.size()
			Iron._shaft(p,at-Z*.157,at+Z*.157,.301,INK,-1,12)
			var out:Vector3 = Z*side
			Shop.disk(p,at+out*.164,out,.194,OIL)
			Shop.disk(p,at+out*.17,out,.121,STEEL)
			Shop.disk(p,at+out*.174,out,.062,PETROL,6)
			Works.turning_radius(p,start,at,Works.BOSS_SIZE.y)
		p.box(Vector3(-.091,.691,.687*side),Vector3(1.96,.094,.112),IVORY)
		p.box(Vector3(-.184,.856,.642*side),Vector3(1.69,.126,.117),SEA)
		Shop.wear(p,Vector3(.853,.735,.746*side),-X*.371,-Y*.084,BRICK)
		Shop.wear(p,Vector3(-.311,.732,.746*side),-X*.469,-Y*.091,OIL)
		Shop.wear(p,Vector3(-.337,.913,.703*side),X*.226,-Y*.097,TANGERINE)
		for i in 4:
			p.box(Vector3(.381-.296*i,.856,.703*side),Vector3(.135,.058,.019),PETROL)
		# Each funnel carries the bright orange flood-service band.
		var flue_start:=p.verts.size()
		var foot:=Vector3(-.923,.786,.426*side)
		Works.tube(p,foot,foot+.464*Y,.161,INK,10)
		Works.tube(p,foot+Y*.46,foot+Y*.676,.169,TANGERINE,10)
		Works.tube(p,foot+Y*.666,foot+Y*.759,.17,IVORY,10)
		Works.collar(p,foot+Y*.756,.111,.164,INK,10)
		Shop.disk(p,foot+Y*.87,Y,.138,OIL)
		Works.turning_radius(p,flue_start,foot,Works.BOSS_SIZE.z)
		# Short chafe guards on the gunwales wear through to the iron.
		var guard:=Vector3(.412,.817,.681*side)
		Works.tube(p,guard,guard+X*.434,.045,INK,6)
		Works.tube(p,guard+X*.422,guard+X*.714-Z*.176*side,.045,OIL,6)
		# A half-height guard rail hangs off the deck.
		for x in [-.62,.265]:
			Iron._brace(p,Vector3(x,.825,.655*side),Vector3(x,1.045,.655*side),.036,STEEL)
		Iron._brace(p,Vector3(-.643,1.047,.655*side),Vector3(.29,1.047,.655*side),.036,ALLOY)
		p.box(Vector3(-.139,1.034,.667*side),Vector3(.249,.224,.05),PETROL)
		Shop.seal(p,Vector3(-.141,1.043,.695*side),Z*side,Y,.118)
		var fairlead:=Vector3(1.093,.879,.27*side)
		Iron._drum(p,fairlead-Y*.061,.235,.099,ALLOY)
		Iron._drum(p,fairlead+Y*.164,.052,.126,INK)
		Iron._shaft(p,fairlead+Y*.056,Vector3(.75,.935,.139*side),.042,ALLOY)
		Iron._shaft(p,fairlead+Y*.056,Vector3(1.29,.93,.28*side),.041,ALLOY)
	# High wheelhouse with a wrapped strip of forward-leaning glazing.
	p.box(Vector3(-.257,.945,0),Vector3(.991,.335,1.046),SEA)
	p.box(Vector3(-.213,1.135,0),Vector3(1.013,.143,1.133),IVORY)
	Works.screen(p,Vector3(-.229,1.291,0),Vector3(.904,.251,1.054),-.089,SEA)
	for side in [-1,1]:
		for x in [-.593,-.264,.191]:
			p.box(Vector3(x,1.304,.563*side),Vector3(.068,.254,.056),SEA)
		Iron._brace(p,Vector3(.246,1.198,.223*side),Vector3(.327,1.414,.223*side),.036,IVORY)
	Works.press(p,Vector3(-.173,1.467,0),Vector3(1.108,.129,1.296),IVORY,.039)
	Works.press(p,Vector3(-.195,1.554,0),Vector3(.974,.088,1.157),TANGERINE,.032)
	Ticket.ticket(p,Vector3(-.046,1.61,-.084),X*.203,Z*.131,3)
	var mast:=Vector3(-.441,1.608,.295)
	Works.tube(p,mast,mast+Y*.37,.024,STEEL,4)
	Iron._drum(p,mast+Y*.256,.085,.069,GOLD,-1,6)
	Iron._brace(p,mast+Y*.174-X*.125,mast+Y*.174+X*.125,.022,STEEL)
	p.box(Vector3(-.437,1.605,0),Vector3(.157,.043,1.098),IVORY)
	Shop.wear(p,Vector3(-.481,1.628,.53),X*.101,-Z*.265,OIL)
	Shop.wear(p,Vector3(.245,1.602,.23),-X*.13,Z*.279,BRICK)
	Shop.wear(p,Vector3(.375,1.528,-.596),-X*.322,Z*.101,STEEL)
	p.box(Vector3(-.451,1.605,-.319),Vector3(.256,.062,.236),STEEL,.047)
	Iron._brace(p,Vector3(.321,1.213,.228),Vector3(.321,1.305,.065),.024,INK)
	# Reflectors on the wheelhouse roof and a pair of stern fenders.
	for side in [-1,1]:
		var at:=Vector3(-.06,1.589,.448*side)
		Iron._drum(p,at,.097,.101,PETROL)
		Iron._drum(p,at+Y*.081,.072,.078,GOLD)
		var stern:=Vector3(-1.242,.601,.22*side)
		Works.rim(p,stern,-X,.151,.075,INK)
		Iron._brace(p,stern+Y*.108,stern+Y*.296+X*.077,.049,ALLOY)
	p.box(Vector3(-.203,1.631,0),Vector3(.513,.117,.482),PETROL)
	Iron._drum(p,Vector3(-.034,1.58,0),.287,.117,ALLOY)
	p.box(Vector3(1.222,.556,0),Vector3(.139,.246,.66),INK)
	p.box(Vector3(1.281,.569,0),Vector3(.061,.098,.536),GOLD)

static func _searchlight(p:P):
	Iron._shaft(p,-X*.183,X*.129,.146,SEA,.196,12)
	Works.tube(p,-X*.103,X*.021,.183,STEEL,12)
	Iron._shaft(p,X*.128,X*.231,.199,INK,-1,12)
	Shop.disk(p,X*.237,X,.164,IVORY,12)
	for side in [-1,1]:
		Iron._brace(p,Vector3(0,-.193,0),Vector3(0,0,.192*side),.069,STEEL)
		Iron._shaft(p,Z*.164*side,Z*.251*side,.079,TANGERINE)

static func _beam(p:P):
	Iron._shaft(p,Vector3.ZERO,X*.096,.217,GOLD,.198)
	Iron._shaft(p,X*.091,X*.147,.179,IVORY,.103)

static func _capstan(p:P):
	Iron._drum(p,Vector3.ZERO,.066,.272,INK)
	Iron._drum(p,Y*.054,.196,.201,OIL)
	for i in 3: Works.tube(p,Y*(.076+i*.064),Y*(.114+i*.064),.218,ALLOY,12)
	Iron._drum(p,Y*.242,.092,.278,TANGERINE)
	Works.collar(p,Y*.324,.079,.141,INK,8)
	Iron._drum(p,Y*.386,.042,.091,GOLD,-1,6)
	for side in [-1,1]:
		p.box(Vector3(.196*side,.342,0),Vector3(.126,.038,.123),IVORY)

static func _skiff(p:P):
	var keel:=_chine(Y*.148,.783,.229,.111)
	var boot:=_chine(Y*.281,.854,.303,.091)
	var deck:=_chine(Y*.393,.908,.341,.093)
	p.band(keel,boot,INDIGO)
	p.band(boot,deck,SEA)
	p.cap(deck,IVORY)
	Works.press(p,Vector3(-.367,.419,0),Vector3(.833,.121,.576),TANGERINE,.019)
	p.box(Vector3(-.403,.494,0),Vector3(.651,.036,.483),INDIGO)
	Works.press(p,Vector3(.332,.469,0),Vector3(.587,.17,.538),TANGERINE,.033)
	Works.screen(p,Vector3(.299,.616,0),Vector3(.536,.19,.519),.129,PETROL)
	Works.press(p,Vector3(.229,.717,0),Vector3(.541,.055,.551),IVORY,.022)
	p.box(Vector3(.103,.748,0),Vector3(.126,.009,.494),TANGERINE)
	p.box(Vector3(.328,.755,.12),Vector3(.157,.027,.165),PETROL)
	p.box(Vector3(.327,.769,.119),Vector3(.122,.022,.131),STEEL)
	Shop.wear(p,Vector3(.458,.747,-.219),-X*.124,Z*.148,SOOT)
	Ticket.ticket(p,Vector3(.293,.753,-.094),X*.108,Z*.091,9)
	# Stern drive protected by a cage. The ring stays above the lane
	# in travel position, just below the waterline when afloat.
	var stern:=Vector3(-.932,.196,0)
	Works.tube(p,stern+X*.091,stern,.061,STEEL,5)
	p.band(Iron._loop(stern,-X,.13,12),Iron._loop(stern,-X,.154,12),INK)
	for i in 3:
		var spoke:=Y.rotated(X,i*TAU/3.)
		Iron._brace(p,stern-X*.017,stern-X*.017+spoke*.121,.034,ALLOY)
	for side:float in [-1.,1.]:
		p.box(Vector3(.137,.615,.251*side),Vector3(.031,.182,.025),PETROL)
		p.box(Vector3(.821,.487,.122*side),Vector3(.082,.073,.091),IVORY)
		p.box(Vector3(-.894,.386,.175*side),Vector3(.051,.063,.077),BRICK)
		# Low stainless spray rail on the after deck.
		var a:=Vector3(-.743,.456,.264*side)
		var b:=a+.612*X
		Works.tube(p,a,a+.122*Y,.013,STEEL,4)
		Works.tube(p,b,b+.122*Y,.013,STEEL,4)
		Works.tube(p,a+.122*Y,b+.122*Y,.014,ALLOY,5)
	# Segmented life belt lashed to the service locker.
	var center:=Vector3(-.407,.524,0)
	var low:=p.ring(center.x,center.y,0,.222,.222,16)
	var high:=p.ring(center.x,center.y+.062,0,.214,.214,16)
	var inner:=p.ring(center.x,center.y+.071,0,.133,.133,16)
	for i in 16:
		var paint:=IVORY if i%4==1 else TANGERINE
		p.quad(low[i-1],low[i],high[i],high[i-1],paint)
		p.quad(high[i-1],high[i],inner[i],inner[i-1],paint)
		p.quad(inner[i-1],inner[i],inner[i]-Y*.071,inner[i-1]-Y*.071,paint)

const PILOT_FRONT:=Vector3(.569,.159,0)
const PILOT_REAR:=Vector3(-.551,.159,0)
const PILOT_TIRE:=.161
static func _axles(p:P):
	for at:Vector3 in [PILOT_REAR,PILOT_FRONT]:
		for side:float in [-1.,1.]:
			Works.wheel(p,at,side,PILOT_TIRE,.19,.351,STEEL,10)

static func _pontoon(p:P):
	Works.tube(p,-X*.647,X*.647,.147,INDIGO,10)
	for side:float in [-1.,1.]:
		Iron._shaft(p,X*.643*side,X*.857*side,.148,INK,.073,8)
		Works.tube(p,X*.399*side,X*.476*side,.153,TANGERINE,8)
		p.box(Vector3(.319*side,.072,-.206),Vector3(.059,.046,.35),ALLOY)
	p.box(Vector3(0,.139,0),Vector3(.627,.038,.071),IVORY)
	Shop.wear(p,Vector3(.295,.162,.032),-X*.162,-Z*.057,INDIGO)
	Shop.wear(p,Vector3(.429,.15,.034),-X*.085,-Z*.06,ALLOY)
	p.box(Vector3(-.101,.014,.143),Vector3(.194,.063,.021),OIL)
