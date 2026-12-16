extends RefCounted
## Low axle maintenance fleet and the Union's frost collectors.
## Models face the road's positive local X. Vehicle wheels share the
## rolling plane, while each chassis rides independently on its springs.
const B=preload("res://src/fieldworks.gd")
const S=preload("res://src/yard_steel.gd")
const Rigs=preload("res://src/rigs.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const BLACK=Color("202226")
const STEEL=Color("565454")
const DARK=Color("393636")
const EDGE=Color("998f81")
const SILVER=Color("ccc1aa")
const DUST=Color("b1b8b9")
const LINEN=Color("e1d6be")
const OXIDE=Color("7e3829")
const RED=Color("b04229")
const OCHRE=Color("c89b48")
const COPPER=Color("ac6742")
const GREEN=Color("396d65")
const BLUE=Color("486780")
const GLASS=Color("35444d")

static func mount(host:Node3D,b:B,label:String,point:Vector3)->MeshInstance3D:
	var joint:=b.finish(label)
	joint.position=point
	host.add_child(joint)
	return joint

static func shade(body:Node3D,foot:Vector2):
	var plate:=Rigs._shadow_mesh()
	body.add_child(plate)
	plate.scale=Vector3(foot.x,1.,foot.y)
	plate.position=Y*.062
	plate.name="Contact"

static func _chain(body:Node3D,p:Vector3,r:float,w:float,tone:Color):
	var b:=B.new()
	var sign_:float=signf(p.z)
	var front:=sign_*Z
	var tread:=w*.5
	var side:=front*tread
	S._turn(b,Vector3.ZERO,front,[[-tread+.004,.01],[-tread+.004,r*.86],[-tread*.72,r*.968],[0.,r*.98],
		[tread*.72,r*.96],[tread,r*.84],[tread+.003,r*.53],[tread,r*.42],[tread+.01,0.]],
		[BLACK,DARK,BLACK,BLACK,BLACK,DARK,tone,tone],20)
	b.pipe(side,side+front*.024,r*.258,STEEL,10)
	for i in 16:
		var ray:=X.rotated(Z,i*TAU/16.)
		var end:=ray*r*.945
		var chain:=i%4==0
		b.beam(end-side*.77,end+side*.77,.025,.02,EDGE if chain else BLACK.darkened(.24))
		if i%2==0:
			var bolt:=side+ray*r*.34
			b.pipe(bolt,bolt+front*.016,.011,EDGE,6)
		if chain:
			b.pipe(end+side*.74,side*1.08+end*.62,.01,EDGE,6)
		if i%2==0:
			var link:=side*1.08+end*.62
			b.pipe(link,link.rotated(Z,TAU/8.),.008,SILVER,5)
	var wheel:=mount(body,b,"Chain",p)
	wheel.set_meta("radius",r)

static func _cab(b:B,base:Vector3,w:float,paint:Color):
	# A split screen, welded corner posts, a blackout visor and tied
	# radiator cover distinguish this van from the mill's repair truck.
	b.block(base+Y*.114,Vector3(.577,.246,2.*w),.062,paint)
	b.block(base+Y*.354-X*.015,Vector3(.492,.248,1.82*w),.047,GLASS)
	b.block(base+Y*.501-X*.037,Vector3(.574,.066,2.025*w),.052,DARK)
	b.block(base+Y*.542-X*.046,Vector3(.47,.027,1.83*w),.08,paint)
	# The winter watch keeps a canvas defroster and a line of roof
	# markers on the cab. The intake is offset to keep the view clear.
	var cap:=base-X*.121+Y*.571
	b.pipe(cap-Z*w*.631,cap+Z*w*.681,.047,EDGE,13)
	for side:float in [-1.,1.]:
		b.pipe(cap+Z*w*.425*side,cap+Z*w*.528*side,.052,DARK)
		b.beam(cap+Z*w*.451*side-Y*.081,cap+Z*w*.451*side,.022,.021,DARK)
		for j in 2:
			var lamp:=cap+X*.319+Z*w*side*(.318+.321*j)-Y*.04
			b.block(lamp,Vector3(.069,.048,.047),.011,STEEL)
			b.block(lamp+X*.029,Vector3(.037,.042,.034),.011,OCHRE)
	b.block(cap-X*.024+Z*w*.704,Vector3(.213,.055,.139),.014,STEEL)
	b.beam(base+X*.244+Y*.23,base+X*.243+Y*.48,.019,.017,EDGE)
	b.block(base+Y*.208+X*.284,Vector3(.034,.042,w*1.72),.002,DARK)
	b.block(base+Y*.078+X*.31,Vector3(.084,.209,w*1.055),.016,BLACK)
	for j in 5:
		b.pipe(base+X*.354+Y*(.013+.031*j)-Z*w*.43,base+X*.354+Y*(.013+.031*j)+Z*w*.43,.009,COPPER,5)
	for side:float in [-1.,1.]:
		var sill:=base+Z*w*side
		for i:float in [-.24,.104,.225]:
			b.beam(sill+X*i+Y*.189,sill+X*i+Y*.495-Z*.022*side,.027,.039,paint)
		var lower:=sill-X*.14+Y*.219
		b.beam(lower,lower+X*.092,.034,.023,SILVER)
		b.beam(lower-X*.027-Y*.192,lower-X*.027,.012,.017,STEEL)
		var mirror:=sill+X*.14+Y*.35
		b.pipe(mirror-Z*.05*side,mirror+Z*.095*side,.008,DARK)
		b.block(mirror+Z*.089*side,Vector3(.025,.107,.04),.008,STEEL)
		var lamp:=base+X*.28+Y*.092+Z*w*.739*side
		b.pipe(lamp,lamp+X*.056,.056,DARK,11)
		b.pipe(lamp+X*.057,lamp+X*.06,.042,Color("f7c883"),11)
		for j in 3:
			var tally:=sill-X*(.024-.052*j)+Y*.061+Z*.005*side
			b.beam(tally,tally+Y*.119+X*.027,.018,.02,LINEN)
		for j in 2:
			var brush:=base+X*.24+Y*(.256+j*.111)+Z*.051*side
			b.beam(brush,brush+Z*w*.66*side+Y*.041,.016,.009,BLACK)
	b.block(base+X*.318-Y*.039,Vector3(.105,.077,2.09*w),.015,STEEL)

static func _coil(b:B,base:Vector3,axis:Vector3,r:float,tube:float,color:Color,n:=19):
	var ray:Vector3=(X if absf(axis.x)<.87 else Y)*r
	var last:=base+ray
	for j in range(1,n+1):
		var next:=base+ray.rotated(axis,TAU*j/n)
		b.pipe(last,next,tube,color,6)
		last=next

# A single instanced tread follows a capsule round the driver and idler.
# Its top run travels towards the cab. The contact run cancels road speed.
class Crawler extends MultiMeshInstance3D:
	const R=.17
	const SPAN=.551
	const LOOP=2.*SPAN+TAU*R
	const COUNT=26
	static var cleat:Mesh
	static var finish:Material
	func _init():
		if not cleat:
			var b:=B.new()
			b.block(Vector3.ZERO,Vector3(.085,.034,.198),.009,BLACK)
			b.block(Y*.018,Vector3(.025,.017,.192),.005,STEEL)
			var plate:=b.finish("Tread")
			cleat=plate.mesh
			finish=plate.material_override
			plate.free()
		multimesh=MultiMesh.new()
		multimesh.transform_format=MultiMesh.TRANSFORM_3D
		multimesh.mesh=cleat
		material_override=finish
		multimesh.instance_count=COUNT
		roll(0.)
	func roll(distance:float):
		for i in COUNT:
			multimesh.set_instance_transform(i,link(i,distance))
	static func link(i:int,distance:float)->Transform3D:
		var along:=fposmod(distance+i*LOOP/COUNT,LOOP)
		var reverse:=along>=LOOP*.5
		if reverse:along-=LOOP*.5
		var angle:=-maxf(0.,along-SPAN)/R
		var point:=(minf(along,SPAN)-SPAN*.5)*X+(Y*R).rotated(Z,angle)
		if reverse:
			point=-point
			angle-=PI
		return Transform3D(Basis(Z,angle),point)

static func _track(root:Node3D,side:float):
	var wheelhouse:=Vector3(-.389,.208,side*.339)
	for i in 3:
		var hub:=B.new()
		var r:=.151 if i!=1 else .109
		hub.pipe(-Z*.078,Z*.078,r,BLACK,18)
		var flange:=Z*side*.078
		hub.pipe(flange,flange*1.12,r*.775,OXIDE,14)
		for j in 5:hub.pipe(flange*1.12,flange*1.12+X.rotated(Z,j*TAU/5)*r*.71,.012,EDGE,6)
		hub.pipe(flange,flange*1.31,.045,OCHRE,9)
		var centre:=wheelhouse+X*(i-1)*Crawler.SPAN*.5-Y*(.151-r)
		mount(root,hub,"Bogie",centre).set_meta("radius",r)

static func _van(body:Node3D,b:B,id:int):
	# A forward sloping ice screen and a split salt blade. Keep the
	# service hose exposed so its rotation reads from either approach.
	var frost:=LINEN if id%2 else Color("aab8b5")
	b.block(Vector3(.424,.565,0),Vector3(.571,.255,.698),.044,GREEN)
	b.block(Vector3(.228,.78,0),Vector3(.163,.601,.626),.028,frost)
	b.block(Vector3(.308,1.125,0),Vector3(.408,.068,.702),.027,GREEN)
	b.pipe(Vector3(.317,1.144,0),Vector3(.317,1.206,0),.064,BLACK)
	b.pipe(Vector3(.317,1.206,0),Vector3(.317,1.289,0),.053,OCHRE,10,.044)
	for side:float in [-1.,1.]:
		var low:=Vector3(.82,.588,.332*side)
		var high:=Vector3(.487,1.103,.313*side)
		b.quad(Vector3(.233,.591,.335*side),low,high,Vector3(.231,1.099,.313*side),GLASS)
		b.quad(low,high,high*Vector3(1,1,0),low*Vector3(1,1,0),GLASS)
		b.beam(low,high,.043,.047,frost)
		b.beam(high,high-X*.298,.041,.049,frost)
		b.beam(low,low-X*.669,.064,.053,STEEL)
		b.beam(low-X*.36,high-X*.137,.023,.022,frost)
		b.pipe(low-X*.051-Y*.051,low+X*.018-Y*.044,.058,OCHRE)
		var a:=Vector3(1.066,.074,0)
		var v:=Vector3(.816,.074,side*.449)
		for j in 4:
			var drop:=Y*(.09*j)-X*(.087*sin(PI*j/4.))
			var next:=Y*(.09*(j+1))-X*(.087*sin(PI*(j+1)/4.))
			b.quad(a+drop,v+drop,v+next,a+next,STEEL if j else SILVER)
			b.beam(v+drop,v+next,.034,.031,OXIDE)
		b.beam(a+Y*.36,v+Y*.36,.043,.048,RED)
		b.beam(Vector3(.464,.31,side*.152),a.lerp(v,.38)+Y*.228-X*.072,.052,.048,OXIDE)
		b.beam(Vector3(.244,.453,side*.23),Vector3(.187,1.08,side*.234),.048,.041,STEEL)
	b.beam(Vector3(.821,.587,0),Vector3(.488,1.106,0),.028,.03,frost)
	b.block(Vector3(.69,.564,0),Vector3(.25,.098,.676),.02,DARK)
	b.block(Vector3(-.348,.497,0),Vector3(1.026,.111,.805),.034,DARK)
	# Opposed hose reels on a common shaft sit under a hinged bar cage.
	var centre:=Vector3(-.365,.797,0)
	b.pipe(centre-Z*.394,centre+Z*.394,.091,DARK)
	for side:float in [-1.,1.]:
		var side_at:=centre+Z*.31*side
		b.block(Vector3(-.365,.488,side*.405),Vector3(1.04,.087,.033),.009,OCHRE)
		for x:float in [-.807,.126]:
			var foot:=Vector3(x,.534,side*.332)
			b.beam(foot,foot+Y*.567,.039,.037,DARK)
			b.beam(foot,side_at,.027,.036,STEEL)
			b.pipe(side_at,foot+Y*.479,.012,BLACK,6)
		b.beam(Vector3(-.808,1.095,side*.332),Vector3(.126,1.095,side*.332),.037,.044,OCHRE)
		var spool:=B.new()
		spool.pipe(-Z*.141,Z*.141,.207,BLACK,18)
		for j in 7:_coil(spool,-Z*.113+Z*.036*j,Z,.201,.018,DARK if j%2 else OXIDE)
		var face:=Z*side*.14
		spool.pipe(-face,-face*.896,.244,STEEL,18)
		_coil(spool,face,Z,.227,.023,RED)
		for j in 6:
			spool.pipe(face,face+X.rotated(Z,TAU*j/6)*.217,.018,OCHRE,6)
		spool.pipe(face-Z*.031*side,face+Z*.023*side,.048,SILVER,8)
		mount(body,spool,"Hose",centre+Z*.201*side).set_meta("drum",side)
		for j in 2:
			var cab:=Vector3(-.731,.55+.133*j,side*.246)
			b.pipe(cab,cab+X*.116,.065,GREEN,9)
			b.pipe(cab+X*.019,cab+X*.047,.069,EDGE,9)
	b.block(Vector3(-.829,.713,0),Vector3(.074,.312,.652),.014,STEEL)
	for x:float in [-.803,.12]:
		b.pipe(Vector3(x,1.095,-.339),Vector3(x,1.095,.34),.026,STEEL)
	# Short hose from the pressure pump to the back of the cab.
	b.pipe(Vector3(.008,.483,-.201),Vector3(.056,.73,-.201),.038,OXIDE)
	b.pipe(Vector3(.056,.73,-.201),Vector3(.19,.754,-.201),.037,OXIDE)

const DULL=Color("484a4b")
static func _boiler(body:Node3D,b:B):
	# Riveted heating vessel slung in cast saddles. Boiler stays clear
	# of the springs, with a wraparound firebox and an insulated fire line.
	_cab(b,Vector3(.795,.591,0),.455,OXIDE)
	var drum:=Vector3(-.407,.985,0)
	b.block(Vector3(-.381,.562,0),Vector3(1.565,.107,1.043),.041,OXIDE)
	S._turn(b,drum,X,[[-.756,.066],[-.743,.207],[-.657,.353],[-.582,.402],[.59,.402],[.677,.354],[.736,.241],[.749,.01]],
		[OXIDE,RED,OXIDE,Color("833629"),RED,OXIDE,STEEL],26)
	for d:float in [-.481,-.342,.038,.541]:
		var p:=drum+X*d
		_coil(b,p,X,.403,.029,SILVER if d<-.4 else COPPER,25)
		for j in 18:
			var at:=p+Y.rotated(X,j*TAU/18.)*.415
			b.pipe(at,p+(at-p)*1.054,.015,EDGE,6)
		if d==.038:continue
		b.beam(p-Z*.307-Y*.31,p+Z*.307-Y*.31,.107,.236,DARK)
	b.pipe(drum-X*.801,drum-X*.702,.217,STEEL,20)
	_coil(b,drum-X*.799,X,.176,.025,STEEL)
	# Bell-shaped stack regulator lifts with the thaw warning.
	var stack:=drum-X*.303
	S._turn(b,stack,Y,[[.346,.203],[.469,.203],[.501,.142],[.806,.117],[.875,.153]],
		[BLACK,BRASS,DARK,EDGE],18)
	b.pipe(stack+Y*.874,stack+Y*.879,.133,BLACK,18)
	var cap:=B.new()
	cap.pipe(Vector3.ZERO,Y*.046,.167,OXIDE,19,.13)
	cap.pipe(Y*.046,Y*.099,.13,DARK,19,.023)
	cap.pipe(-Y*.145,Y*.023,.016,STEEL)
	mount(body,cap,"Damper",stack+Y*.877)
	b.pipe(drum+X*.282,drum+X*.282+Y*.535,.117,BRASS,16)
	b.pipe(drum+X*.282+Y*.534,drum+X*.282+Y*.607,.108,COPPER,16,.059)
	b.pipe(drum+X*.282+Y*.592,drum+X*.282+Y*.706,.034,DARK,10)
	for side:float in [-1.,1.]:
		var rail:=drum+Z*.49*side
		for h:float in [.054,.261]:
			b.pipe(rail-X*.672+Y*h,rail+X*.669+Y*h,.019,BRASS)
		for x:float in [-.651,.132,.634]:
			b.pipe(rail+X*x-Y*.432,rail+X*x+Y*.288,.022,DARK,7)
		var trace:=drum+Z*.421*side+Y*.139
		b.pipe(trace-X*.577,trace+X*.717,.049,BLACK)
		b.pipe(trace-X*.579,trace-X*.579-Z*.328*side,.041,DARK)
		b.pipe(trace+X*.716,trace+X*.716-Y*.572,.043,OXIDE)
		for i in 5:
			b.pipe(trace+X*(.116+i*.068),trace+X*(.149+i*.068),.053,EDGE)
		var skirt:=Vector3(-.318,.554,.544*side)
		b.beam(skirt-X*.845,skirt+X*.816,.068,.084,RED)
		for j in 3:
			var at:=skirt-X*(.72-.11*j)
			b.beam(at+Z*.036*side-Y*.039,at+Z*.036*side+X*.044+Y*.04,.022,.021,LINEN)
		# A hinged salt blade leads the front wheel by a hand's breadth.
		var heel:=Vector3(1.205,.108,0)
		var tip:=heel-X*.082+Z*.558*side
		b.quad(heel,heel+Y*.323,tip+Y*.318,tip,DARK)
		b.pipe(heel,tip,.028,STEEL)
		b.pipe(heel+Y*.32,tip+Y*.32,.019,RED)
		b.beam(tip+Y*.15-Z*.22*side,tip+Y*.221-X*.352-Z*.244*side,.065,.066,OXIDE)
const BRASS=Color("cd8c46")

# Two frost liveries and one boiler. Bake only the rigid mesh hierarchy.
# Each live rig owns its articulation, tread buffers and exhaust material.
static var patterns:Dictionary[int,PackedScene]={}

static func prepare_fleet():
	for k in 3:
		if not patterns.has(k):
			vehicle(k==2,k).free()

static func vehicle(boiler:bool,id:int)->Node3D:
	var key:=2 if boiler else id & 1
	if not patterns.has(key):
		var donor:=_fabricate(boiler,key)
		for part in donor.find_children("*","",true,false):part.owner=donor
		var pattern:=PackedScene.new()
		var result:=pattern.pack(donor)
		donor.free()
		assert(result==OK)
		patterns[key]=pattern
	var root:=patterns[key].instantiate() as Node3D
	if not boiler:
		for side:float in [-1.,1.]:
			var track:=Crawler.new()
			track.position=Vector3(-.389,.208,side*.339)
			root.add_child(track)
	preload("res://src/haul_trim.gd").fit(root.get_node("Bed"),"boiler" if boiler else "flush")
	return root

static func _fabricate(boiler:bool,id:int)->Node3D:
	var root:=Node3D.new()
	var body:=Node3D.new()
	body.name="Bed"
	root.add_child(body)
	var b:=B.new()
	var length:=2.252 if boiler else 1.65
	var width:=.436 if boiler else .324
	var radius:=.242 if boiler else .191
	var axles:=[-.85,-.296,.292,.806] if boiler else [.508]
	b.block(Y*radius*1.59,Vector3(length,radius*.758,width*1.8),.04,BLACK)
	for x:float in axles:
		b.pipe(Vector3(x,radius,-width),Vector3(x,radius,width),.051,DARK)
		for side:float in [-1.,1.]:
			_chain(root,Vector3(x,radius+.025,side*width),radius,.203 if boiler else .154,OXIDE if boiler else OCHRE)
			var p:=Vector3(x,radius*2+.069,side*width)
			b.block(p,Vector3(radius*2.19,.051,radius*.94),.038,RED if boiler else STEEL)
			b.beam(p-Y*.168-Z*width*side,p,.024,.044,STEEL)
	if boiler:_boiler(body,b)
	else:
		for side:float in [-1.,1.]:_track(root,side)
		_van(body,b,id)
	mount(body,b,"Truck",Vector3.ZERO)
	shade(root,Vector2(length*.557,width*1.54))
	return root

# Moisture runs down from the fan guard bolts and collects in the skids.
const IRON_BLUE:=Color("384847")
const SCALE_RUST:=Color("814626")

static func _filter(b:B,p:Vector3,w:float):
	b.block(p,Vector3(w,.475,.189),.026,BLACK)
	for j in 17:
		var tip:=p+X*w*(j-8.)/18.+Z*.11
		b.beam(tip-Y*.215,tip+Y*.212,.051,.02,SILVER if j%5 else EDGE)
	for s:float in [-1.,1.]:
		b.pipe(p+X*w*.512*s-Y*.23,p+X*w*.512*s+Y*.256,.054,COPPER,10)
		b.beam(p-X*w*.5+Y*.224*s,p+X*w*.5+Y*.224*s,.264,.063,IRON_BLUE)
	for i in 3:
		var t:=p+Y*(i*.122-.122)+Z*.153
		b.pipe(t-X*w*.493,t+X*w*.493,.018,DARK)

static func condenser(level:int,branch:int)->Node3D:
	var root:=Node3D.new()
	var b:=B.new()
	# Timber frost foot on a gravel drain. Small slipway to the valve.
	b.block(Y*.012,Vector3(1.532,.142,1.235),.098,STEEL)
	for j in 9:
		var sill:=Vector3(-.669+j*.166,.106,0)
		b.block(sill,Vector3(.158,.069,1.277),.014,Color("795440").lightened(.064*(j%3)))
	for s:float in [-1.,1.]:
		for z:float in [-.498,.435]:
			var foot:=Vector3(.601*s,.124,z)
			b.block(foot+Y*.051,Vector3(.186,.122,.179),.032,BLACK)
			b.beam(foot,foot+Y*1.632,.108,.108,IRON_BLUE)
			b.block(foot+Y*.194,Vector3(.148,.236,.142),.014,SCALE_RUST)
			b.block(foot+Y*.301,Vector3(.156,.041,.15),.01,STEEL)
			b.pipe(foot+Y*.194+Z*.07,foot+Y*.194+Z*.092,.027,DARK,6)
			if z>0.:
				var leak:=foot+Y*1.565+Z*.055
				var run:=leak-Y*(.61 if s<0. else .34)
				b.quad(leak-X*.051,run-X*.014,run+X*.009,leak+X*.029,SCALE_RUST)
				b.quad(leak-X*.024,run-X*.004+Z*.002,run+X*.005+Z*.002,leak+X*.001,Color("a36137"))
				b.pipe(leak-Z*.018,leak+Z*.036,.037,STEEL,6)
			b.beam(foot+Y*.109,foot+Y*.822-Z*z*1.79,.054,.041,STEEL)
		b.beam(Vector3(.608*s,1.71,-.567),Vector3(.608*s,1.71,.56),.083,.112,OXIDE)
	_filter(b,Vector3(0,1.361,.411),1.014)
	var valve:=Vector3(.123,.573,.442)
	b.pipe(Vector3(.382,1.303,.351),Vector3(.382,.565,.351),.076,COPPER,12)
	b.pipe(Vector3(.412,.573,.351),valve-Z*.079,.077,OXIDE,12)
	b.pipe(valve-Y*.576,valve,.081,DARK,12)
	b.pipe(valve-Z*.097,valve+Z*.141,.048,STEEL,8)
	var crank:=B.new()
	_coil(crank,Vector3.ZERO,Z,.168,.029,RED,17)
	for j in 3:crank.pipe(Vector3.ZERO,X.rotated(Z,j*TAU/3.)*.159,.018,OXIDE,7)
	mount(root,crank,"Wheel",valve+Z*.123)
	b.block(Vector3(-.364,.504,.321),Vector3(.333,.717,.265),.02,GREEN)
	b.pipe(Vector3(-.362,.692,.454),Vector3(-.362,.692,.474),.107,BLACK,14)
	b.pipe(Vector3(-.362,.692,.474),Vector3(-.362,.692,.48),.087,SILVER,14)
	b.beam(Vector3(-.362,.692,.484),Vector3(-.386,.761,.484),.014,.011,DARK)
	b.block(Vector3(-.193,.973,.489),Vector3(.565,.192,.044),.015,BLUE)
	S._stamp(b,Vector3(-.193,.978,.516),X*.232,Y*.063,"C 04")
	# Pull-through fan and its belt cage. Rotor is recessed below two
	# steel guards, always legible at the fit-plan projection.
	b.block(Y*1.741,Vector3(1.384,.133,1.146),.061,DARK)
	b.block(Y*1.788,Vector3(1.348,.048,1.109),.042,IRON_BLUE)
	for s:float in [-1.,1.]:
		for t:float in [-1.,1.]:
			var lug:=Vector3(s*.571,1.812,t*.432)
			b.pipe(lug,lug+Y*.006,.091,SCALE_RUST,8,.075)
			b.pipe(lug+Y*.006,lug+Y*.05,.047,STEEL,6)
			b.pipe(lug+Y*.05,lug+Y*.067,.025,EDGE,6)
		b.beam(Vector3(s*.649,1.794,-.492),Vector3(s*.649,1.794,.5),.042,.071,STEEL)
	b.pipe(Y*1.807,Y*1.91,.488,STEEL,24)
	b.pipe(Y*1.911,Y*1.92,.441,DARK,24)
	var fan:=B.new()
	for i in 7:
		var arm:=X.rotated(Y,TAU*i/7.)
		var axis:=arm.cross(Y)
		fan.quad(arm*.067,arm*.403+axis*.061,arm*.376+axis*.197+Y*.022,arm*.072+axis*.055,EDGE if i%3 else Color("75654e"))
	fan.pipe(-Y*.028,Y*.044,.126,OXIDE,12)
	mount(root,fan,"Impeller",Y*1.941)
	_coil(b,Y*1.991,Y,.495,.031,IRON_BLUE)
	for s:float in [-1.,1.]:
		var start:=Y*1.911+X*.477*s
		b.pipe(start,start+Y*.097,.022,EDGE,6)
	b.pipe(Y*2.013+X*.482,Y*2.013-X*.482,.019,BLACK)
	b.pipe(Y*2.013+Z*.482,Y*2.013-Z*.482,.019,BLACK)
	if branch==0:
		# Return barrel, sight glass and automatic spill gate.
		var at:=Vector3(.835,.145,-.171)
		b.block(at-Y*.062,Vector3(.603,.137,.656),.034,DARK)
		b.pipe(at,at+Y*1.176,.282,GREEN,18)
		for y:float in [.058,.712,1.112]:b.pipe(at+Y*y,at+Y*(y+.038),.304,STEEL,17)
		b.pipe(at+Y*1.182,at+Y*1.258,.306,DULL,18,.166)
		b.pipe(at+Y*1.255,at+Y*1.469,.067,COPPER,8)
		b.pipe(at+Y*1.465,at+Y*1.465-X*.42+Z*.587,.051,COPPER,8)
		b.block(at+Z*.291+Y*.541,Vector3(.165,.995,.043),.021,BLACK)
		var bar:=B.new()
		bar.block(Y*.429,Vector3(.084,.851,.028),.012,Color("8cd5c9"))
		mount(root,bar,"Level",at+Z*.322+Y*.107)
		if level==3:
			b.pipe(at+Y*.58+X*.27,at+Y*1.948+X*.27,.043,OXIDE)
			b.block(at+Y*1.964+X*.27,Vector3(.081,.158,.369),.011,RED)
			b.pipe(at+Y*1.964+X*.27+Z*.174,at+Y*1.964+X*.27+Z*.244,.064,OCHRE)
			_filter(b,Vector3(-.25,.737,-.317),.583)
	if branch==1:
		_filter(b,Vector3(0,.69,-.481),1.013)
		for j in 5:
			var blade:=Vector3(.53,.604+j*.136,.118)
			b.pipe(blade-Z*.526,blade+Z*.242,.034,COPPER,10)
		b.block(Vector3(-.624,.83,-.122),Vector3(.187,1.39,.623),.026,IRON_BLUE)
		if level==3:
			b.block(Vector3(0,.203,.686),Vector3(1.394,.087,.464),.034,STEEL)
			for k in 13:b.block(Vector3(.098*(k-6),.278,.685),Vector3(.063,.093,.436),.011,COPPER)
			b.beam(Vector3(-.705,.335,.874),Vector3(.706,.335,.874),.084,.151,OXIDE)
			for sx:float in [-1.,1.]:
				var foot:=X*.656*sx+Z*.844
				b.beam(foot,foot+Y*.318,.088,.085,STEEL)
				b.beam(foot+Y*.34,foot+Y*.34-Z*.392,.091,.102,OXIDE)
	mount(root,b,"Frame",Vector3.ZERO)
	shade(root,Vector2(1.02,.92))
	return root
