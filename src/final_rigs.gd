extends RefCounted
## Machinery is fitted to a vehicle at spawn, independent of map selection.
## Only the small articulated parts move. The atlas shares all baked meshes.
const P = preload("res://src/props.gd")
const Shop = preload("res://src/buggy.gd")
const Iron = preload("res://src/fittings.gd")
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
const GLASS := Color("435c5b")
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
			p.box(link,Vector3(.139,.061,.057),OIL)
		p.box(Vector3(.374,.658,.82*side),Vector3(.583,.14,.041),SOOT if side>0 else STEEL)
		Shop.wear(p,Vector3(.641,.725,.842*side),-X*.19,-Y*.081,OIL)
		Shop.wear(p,Vector3(.161,.593,.842*side),X*.179,Y*.083,ALLOY)
		for x in [.131,.61]:
			Shop.disk(p,Vector3(x,.675,.846*side),Z*side,.028,ALLOY,6)
		# Flared ceramic flues, refractory bands, and orange throats.
		var base:=Vector3(-.84,.77,.36*side)
		Iron._drum(p,base,.68,.32,SOOT,.274)
		Iron._drum(p,base+Y*.444,.126,.32,BRICK)
		Iron._drum(p,base+Y*.57,.362,.259,INK,.207)
		Iron._drum(p,base+Y*.72,.074,.253,STEEL,-1,6)
		Iron._drum(p,base+Y*.92,.146,.239,OIL,.331)
		Iron._drum(p,base+Y*1.066,.032,.265,SOOT,-1,6)
		Shop.disk(p,base+Y*1.107,Y,.209,INK)
		Shop.disk(p,base+Y*1.111,Y,.144,BRICK)
		for i in 3:
			var foot := base+Y*1.119+X*(i-1)*.091
			p.box(foot,Vector3(.027,.031,.367),OIL)
		# Manifold feeding the blower from the undercarriage.
		var bend:=Vector3(-.46,.964,z)
		Iron._shaft(p,bend,bend+X*.754,.108,TANGERINE)
		for x in [.137,.669]:
			Iron._shaft(p,bend+X*x,bend+X*(x+.067),.126,ALLOY, -1, 6)
		# Faded cabs carry the same stencil as the depot drums.
		p.box(Vector3(.439,.917,.413*side),Vector3(.382,.234,.042),SOOT)
		Shop.seal(p,Vector3(.44,.927,.436*side),Z*side,Y,.113)
		p.box(Vector3(.325,1.18,.398*side),Vector3(.122,.29,.055),BRICK)
		p.box(Vector3(.706,1.18,.398*side),Vector3(.059,.29,.055),SOOT)
		Iron._shaft(p,bend,bend+Vector3(-.226,.171,0),.109,BRICK)
	p.box(Vector3(-.18,1.034,0),Vector3(.87,.531,.96),INK)
	p.box(Vector3(-.159,1.33,0),Vector3(.661,.154,.887),SOOT)
	for i in 4:
		p.box(Vector3(-.4+.16*i,1.415,0),Vector3(.074,.038,.667),HOT)
	# A red, forward-raked cabin and its sun visor.
	p.box(Vector3(.491,.912,0),Vector3(.613,.298,.817),BRICK)
	p.box(Vector3(.46,1.184,0),Vector3(.547,.288,.743),INK)
	p.box(Vector3(.467,1.242,0),Vector3(.559,.093,.773),GLASS)
	p.box(Vector3(.433,1.389,0),Vector3(.747,.131,.921),BRICK)
	p.box(Vector3(.679,1.456,0),Vector3(.089,.024,.921),IVORY)
	p.box(Vector3(.281,1.452,0),Vector3(.195,.035,.45),IVORY)
	p.box(Vector3(.531,1.475,0),Vector3(.129,.052,.733),SOOT)
	p.box(Vector3(.744,1.194,.116),Vector3(.057,.267,.062),BRICK)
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
		Iron._shaft(p,joint-Z*.086,joint+Z*.086,.137,GOLD)
		Iron._brace(p,joint,joint+Vector3(.602,-.104,0),.121,OIL)
	p.box(Vector3(.586,.072,0),Vector3(.186,.409,1.69),SOOT)
	p.box(Vector3(.624,.285,0),Vector3(.222,.111,1.74),HOT)
	Shop.wear(p,Vector3(.724,.342,.837),-Z*.483,-X*.153,SOOT)
	Shop.wear(p,Vector3(.736,.331,-.551),Z*.261,-Y*.087,OIL)
	Shop.wear(p,Vector3(.538,.342,-.762),Z*.312,X*.093,STEEL)
	for i in 7:
		var at:=Vector3(.622,-.024,(i-3)*.244)
		Iron._brace(p,at,at+Vector3(.176,-.279,0),.137,ALLOY if i%3==0 else STEEL)
		p.box(at+Vector3(.192,-.25,0),Vector3(.138,.078,.179),STEEL if i==4 else ALLOY)
		Shop.disk(p,at+Vector3(.118,.068,0),X,.026,INK,5)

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
			Iron._shaft(p,at-Z*.151,at+Z*.151,.304,INK)
			var out:Vector3 = Z*side
			Shop.disk(p,at+out*.157,out,.221,OIL)
			Shop.disk(p,at+out*.163,out,.141,STEEL)
			Shop.disk(p,at+out*.169,out,.076,GOLD,6)
		p.box(Vector3(1.15,.687,.541*side),Vector3(.13,.112,.251),IVORY)
	p.box(Vector3(0,.61,0),Vector3(2.512,.226,1.49),DEEP)
	p.box(Vector3(.06,.758,0),Vector3(2.424,.1,1.394),GOLD)
	# The magnet nests over a recessed carriage, ahead of the cab.
	p.box(Vector3(.718,.821,0),Vector3(.963,.046,1.041),OIL)
	for z in [-.611,.611]:
		p.box(Vector3(.697,.902,z),Vector3(.991,.21,.19),BLUE)
		p.box(Vector3(.82,1.012,z),Vector3(.146,.029,.17),IVORY)
	p.box(Vector3(-.506,.927,0),Vector3(1.413,.363,1.22),BLUE)
	p.box(Vector3(-.416,1.174,0),Vector3(1.117,.322,1.16),INK)
	p.box(Vector3(-.409,1.241,0),Vector3(1.122,.104,1.188),GLASS)
	p.box(Vector3(-.439,1.396,0),Vector3(1.237,.13,1.32),BLUE)
	# Folded boarding step, inspection door and a reclaimed sheet visor.
	for side:float in [-1.,1.]:
		for x in [-.846,-.573,.074]:
			p.box(Vector3(x,1.208,.586*side),Vector3(.061,.271,.064),DEEP)
		p.box(Vector3(.012,.951,.627*side),Vector3(.273,.238,.059),STEEL if side<0 else DEEP)
		Shop.seal(p,Vector3(.013,.959,.66*side),Z*side,Y,.105)
		p.box(Vector3(.031,.765,.696*side),Vector3(.293,.09,.177),STEEL)
		Shop.wear(p,Vector3(.941,.692,.747*side),-X*.273,-Y*.121,OIL)
		Shop.wear(p,Vector3(-.202,1.461,.662*side),-X*.273,-Y*.085,STEEL)
	p.box(Vector3(-.174,1.471,.163),Vector3(.514,.046,.273),DEEP)
	p.box(Vector3(.122,1.219,.224),Vector3(.068,.31,.073),BLUE)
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
		Iron._brace(p,start,end,.086,INK)
		Iron._brace(p,start+Y*.294,end+Y*.143,.119,GOLD)
		for i in 6:
			var a:=start.lerp(end,i/6.)+Y*(.294-.151*i/6.)*(i%2)
			var b:=start.lerp(end,(i+1)/6.)+Y*(.294-.151*(i+1)/6.)*((i+1)%2)
			Iron._brace(p,a,b,.082,GOLD)
		Iron._shaft(p,end,end+Z*signf(z)*.079,.154,INK)
		Iron._shaft(p,end,end+Z*signf(z)*.091,.088,IVORY)
	p.box(Vector3(-.263,.349,0),Vector3(.376,.448,.692),GOLD)
	p.box(Vector3(-.273,.579,0),Vector3(.174,.033,.683),INK)
	# The counterweight is stamped and bolted to a cracked flange.
	for side:float in [-1.,1.]:
		Shop.wear(p,Vector3(-.103,.546,.348*side),-X*.196,-Y*.123,OIL)
		Shop.disk(p,Vector3(-.277,.323,.348*side),Z*side,.103,STEEL)
		Shop.disk(p,Vector3(-.277,.323,.352*side),Z*side,.062,INK,6)
	for i in 4:
		var rung:=Vector3(.326*i+.217,.673+.124*i,0)
		Iron._brace(p,rung-Z*.14,rung+Z*.14,.084,GOLD)
	for z in [-.125,.125]:
		Iron._brace(p,Vector3(.873,.91,z),Vector3(1.201,1.038,z),.127,INK)

static func _magnet(p:P):
	for z in [-.073,.073]:
		Iron._shaft(p,Z*z,Z*z-Y*.533,.029,INK,-1,5)
		for x in [-.257,.257]:
			Iron._brace(p,Z*z-Y*.39,Vector3(x,-.625,2.*z),.045,STEEL)
	Iron._drum(p,-Y*.809,.225,.447,DEEP,.313,12)
	Iron._drum(p,-Y*.752,.092,.466,TANGERINE,.415,12)
	Iron._drum(p,-Y*.844,.081,.458,INK,-1,12)
	Iron._drum(p,-Y*.589,.082,.166,BLUE)
	for i in 6:
		var at:=X.rotated(Y,i*TAU/6)
		Iron._brace(p,at*.407-Y*.781,at*.262-Y*.606,.079,INK)

static func _induction(p:P):
	Iron._drum(p,Vector3.ZERO,.099,.475,Color("f0b551"),.423,12)
	for i in 4:
		var at:=X.rotated(Y,i*PI*.5)*.366
		Iron._brace(p,at,at+Y*.181,.063,IVORY)

static func _shoe(p:P):
	p.box(Vector3(0,.008,-.206),Vector3(1.229,.129,.433),STEEL)
	p.box(Vector3.ZERO,Vector3(1.701,.172,.242),INK)
	for i in 5:
		p.box(Vector3((i-2)*.265,.054,.019),Vector3(.138,.129,.249),GOLD,.388)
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
	var running:MeshInstance3D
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
			pontoon.position=Vector3(0,.541-.283*t,(.39+.222*t)*side)
			pontoon.rotation.x=-.93*(1.-t)
			pontoon.scale=Vector3(1.,.57+.43*t,.694+.306*t)

func _tug() -> Tug:
	var rig:=Tug.new()
	shop._part(rig,"Paint",Vector3.ZERO,_wheelhouse)
	rig.lantern=shop._part(rig,"Searchlight",Vector3(-.034,1.914,0),_searchlight)
	rig.lens=shop._part(rig.lantern,"Lamp",Vector3(.248,0,0),_beam,"",true)
	for side in [-1,1]:
		rig.winches.append(shop._part(rig,"Capstan"+str(side),Vector3(.683,.797,.328*side),_capstan))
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
			Iron._shaft(p,at-Z*.157,at+Z*.157,.308,INK)
			var out:Vector3 = Z*side
			Shop.disk(p,at+out*.164,out,.194,OIL)
			Shop.disk(p,at+out*.17,out,.121,STEEL)
			Shop.disk(p,at+out*.174,out,.062,PETROL,6)
		p.box(Vector3(-.091,.691,.687*side),Vector3(1.96,.094,.112),IVORY)
		p.box(Vector3(-.184,.856,.642*side),Vector3(1.69,.126,.117),SEA)
		Shop.wear(p,Vector3(.853,.735,.746*side),-X*.371,-Y*.084,BRICK)
		Shop.wear(p,Vector3(-.311,.732,.746*side),-X*.469,-Y*.091,OIL)
		Shop.wear(p,Vector3(-.337,.913,.703*side),X*.226,-Y*.097,TANGERINE)
		for i in 4:
			p.box(Vector3(.381-.296*i,.856,.703*side),Vector3(.135,.058,.019),PETROL)
		# Each funnel carries the bright orange flood-service band.
		var foot:=Vector3(-.923,.786,.426*side)
		Iron._drum(p,foot,.464,.181,INK)
		Iron._drum(p,foot+Y*.46,.216,.188,TANGERINE)
		Iron._drum(p,foot+Y*.666,.093,.19,IVORY)
		Iron._drum(p,foot+Y*.756,.111,.184,INK)
		Shop.disk(p,foot+Y*.87,Y,.138,OIL)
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
	p.box(Vector3(-.211,1.299,0),Vector3(1.017,.217,1.1),INK)
	p.box(Vector3(-.209,1.339,0),Vector3(1.036,.104,1.117),GLASS)
	for side in [-1,1]:
		for x in [-.593,-.264,.191]:
			p.box(Vector3(x,1.304,.563*side),Vector3(.068,.254,.056),SEA)
		p.box(Vector3(.304,1.304,.236*side),Vector3(.053,.236,.069),IVORY)
	p.box(Vector3(-.173,1.467,0),Vector3(1.108,.129,1.296),IVORY)
	p.box(Vector3(-.195,1.554,0),Vector3(.974,.088,1.157),TANGERINE)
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
		Iron._rim(p,stern,X,.151,.087,INK)
		Iron._brace(p,stern+Y*.108,stern+Y*.296+X*.077,.049,ALLOY)
	p.box(Vector3(-.203,1.631,0),Vector3(.513,.117,.482),PETROL)
	Iron._drum(p,Vector3(-.034,1.58,0),.287,.117,ALLOY)
	p.box(Vector3(1.222,.556,0),Vector3(.139,.246,.66),INK)
	p.box(Vector3(1.281,.569,0),Vector3(.061,.098,.536),GOLD)

static func _searchlight(p:P):
	Iron._shaft(p,-X*.251,X*.134,.161,SEA,.223)
	Iron._shaft(p,-X*.128,X*.021,.205,GOLD)
	Iron._shaft(p,X*.128,X*.231,.237,INK)
	Iron._shaft(p,X*.219,X*.242,.184,IVORY)
	for side in [-1,1]:
		Iron._brace(p,Vector3(0,-.193,0),Vector3(0,0,.192*side),.069,STEEL)
		Iron._shaft(p,Z*.164*side,Z*.251*side,.079,TANGERINE)

static func _beam(p:P):
	Iron._shaft(p,Vector3.ZERO,X*.096,.217,GOLD,.198)
	Iron._shaft(p,X*.091,X*.147,.179,IVORY,.103)

static func _capstan(p:P):
	Iron._drum(p,Vector3.ZERO,.066,.272,INK)
	Iron._drum(p,Y*.054,.196,.201,OIL)
	for i in 3: Iron._drum(p,Y*(.076+i*.064),.042,.218,ALLOY)
	Iron._drum(p,Y*.242,.092,.278,TANGERINE)
	Iron._drum(p,Y*.324,.079,.141,INK)
	Iron._drum(p,Y*.386,.042,.091,GOLD,-1,6)
	for side in [-1,1]:
		p.box(Vector3(.196*side,.342,0),Vector3(.126,.038,.123),IVORY)

static func _skiff(p:P):
	var keel:=_chine(Y*.182,.753,.311,.099)
	var deck:=_chine(Y*.517,.898,.427,.097)
	p.band(keel,deck,INDIGO)
	p.cap(deck,IVORY)
	p.box(Vector3(-.377,.56,0),Vector3(.83,.165,.761),TANGERINE)
	p.box(Vector3(-.39,.647,0),Vector3(.723,.062,.643),INDIGO)
	p.box(Vector3(.324,.606,0),Vector3(.714,.158,.669),TANGERINE)
	p.box(Vector3(.274,.747,0),Vector3(.586,.219,.656),INK)
	p.box(Vector3(.282,.782,0),Vector3(.603,.068,.665),GLASS)
	p.box(Vector3(.253,.88,0),Vector3(.677,.115,.697),IVORY)
	p.box(Vector3(.098,.958,0),Vector3(.139,.048,.582),TANGERINE)
	p.box(Vector3(.454,.921,.11),Vector3(.218,.048,.29),PETROL)
	p.box(Vector3(.419,.943,.121),Vector3(.174,.038,.212),STEEL)
	p.box(Vector3(.579,.767,-.078),Vector3(.051,.19,.053),PETROL)
	Shop.wear(p,Vector3(.598,.94,-.288),-X*.154,Z*.167,SOOT)
	Shop.wear(p,Vector3(.161,.985,.255),-X*.094,-Z*.128,PETROL)
	for side:float in [-1.,1.]:
		p.box(Vector3(.061,.786,.316*side),Vector3(.077,.164,.051),INDIGO)
		p.box(Vector3(.673,.673,.278*side),Vector3(.068,.207,.085),INK)
	Shop.seal(p,Vector3(.241,.944,-.037),Y,X,.071)
	for side in [-1,1]:
		p.box(Vector3(.844,.666,.131*side),Vector3(.139,.11,.114),IVORY)
		p.box(Vector3(-.884,.516,.203*side),Vector3(.091,.116,.135),BRICK)
		p.box(Vector3(.409,.742,.323*side),Vector3(.066,.227,.065),INDIGO)
	# A four-band flotation ring on the rear equipment locker.
	var center:=Vector3(-.438,.744,0)
	Iron._rim(p,center,Y,.239,.131,TANGERINE)
	for i in 4:
		var axis:=X.rotated(Y,i*PI*.5)
		Iron._brace(p,center+axis*.159,center+axis*.317,.149,IVORY)

static func _axles(p:P):
	for x in [-.523,.549]:
		for side in [-1,1]:
			var at:=Vector3(x,.219,.351*side)
			Iron._shaft(p,at-Z*.123,at+Z*.123,.229,INK)
			var out:Vector3 = Z*side
			Shop.disk(p,at+out*.13,out,.152,OIL)
			Shop.disk(p,at+out*.138,out,.092,STEEL)

static func _pontoon(p:P):
	Iron._shaft(p,-X*.679,X*.679,.223,INDIGO)
	for side in [-1,1]:
		Iron._shaft(p,X*.673*side,X*.888*side,.219,INK,.116)
		Iron._shaft(p,X*.41*side,X*.539*side,.234,TANGERINE)
		p.box(Vector3(.342*side,.143,-.147),Vector3(.116,.105,.283),ALLOY)
	p.box(Vector3(0,.203,0),Vector3(.641,.065,.116),IVORY)
	Shop.wear(p,Vector3(.307,.237,.043),-X*.19,-Z*.096,INDIGO)
	Shop.wear(p,Vector3(-.185,.237,-.051),-X*.117,Z*.079,STEEL)
	p.box(Vector3(-.101,.036,.211),Vector3(.233,.095,.041),OIL,.015)
	p.box(Vector3(0,.119,.184),Vector3(.599,.071,.035),SEA)
