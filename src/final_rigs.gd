extends RefCounted
## Machinery is fitted to a vehicle at spawn, independent of map selection.
## Only the small articulated parts move. The atlas shares all baked meshes.
const P = preload("res://src/props.gd")
const Iron = preload("res://src/fittings.gd")
const Workshop = preload("res://src/exchange_rigs.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const INK := Color("201b2b")
const OIL := Color("423540")
const STEEL := Color("82727a")
const ALLOY := Color("c6b5a5")
const IVORY := Color("fff0c4")
const SOOT := Color("722727")
const BRICK := Color("dc3820")
const HOT := Color("ff7720")
const GOLD := Color("ffc234")
const DEEP := Color("243371")
const BLUE := Color("4072cd")
const GLASS := Color("6de4f8")
const BOSSES := ["rake","jack"]
const PORTRAITS := BOSSES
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
			Iron._shaft(p,at-Z*.22,at+Z*.22,.194,OIL)
			Iron._shaft(p,at-Z*.235,at+Z*.235,.101,BRICK)
		p.box(Vector3(-.18,.659,z),Vector3(2.08,.176,.475),BRICK)
		for i in 3:
			p.box(Vector3(-.94+i*.224,.762,z),Vector3(.117,.039,.419),IVORY,.32*side)
		# Flared ceramic flues, refractory bands, and orange throats.
		var base:=Vector3(-.84,.77,.36*side)
		Iron._drum(p,base,.68,.32,SOOT,.274)
		Iron._drum(p,base+Y*.444,.126,.32,BRICK)
		Iron._drum(p,base+Y*.57,.362,.259,INK,.207)
		Iron._drum(p,base+Y*.72,.074,.253,IVORY)
		Iron._drum(p,base+Y*.92,.146,.239,BRICK,.331)
		Iron._drum(p,base+Y*1.066,.032,.265,INK)
		Iron._drum(p,base+Y*1.101,.024,.196,HOT)
		Iron._drum(p,base+Y*1.127,.012,.111,IVORY)
		# Manifold feeding the blower from the undercarriage.
		var bend:=Vector3(-.46,.964,z)
		Iron._shaft(p,bend,bend+X*.754,.108,HOT)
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
	for i in 7:
		var at:=Vector3(.622,-.024,(i-3)*.244)
		Iron._brace(p,at,at+Vector3(.176,-.279,0),.137,ALLOY if i%3==0 else STEEL)
		p.box(at+Vector3(.192,-.25,0),Vector3(.138,.078,.179),IVORY)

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
			Iron._shaft(p,at-Z*.167,at+Z*.167,.217,STEEL)
			Iron._shaft(p,at-Z*.181,at+Z*.181,.141,GOLD)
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
	Iron._drum(p,-Y*.752,.092,.466,GOLD,.415,12)
	Iron._drum(p,-Y*.844,.081,.458,INK,-1,12)
	Iron._drum(p,-Y*.589,.082,.166,BLUE)
	for i in 6:
		var at:=X.rotated(Y,i*TAU/6)
		Iron._brace(p,at*.407-Y*.781,at*.262-Y*.606,.079,INK)

static func _induction(p:P):
	Iron._drum(p,Vector3.ZERO,.099,.475,GLASS,.423,12)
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
