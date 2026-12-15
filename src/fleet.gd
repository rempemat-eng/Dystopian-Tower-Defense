extends RefCounted
const Ticket = preload("res://src/dispatch.gd")
## Road crews. Geometry is built once per livery, shared between the atlas
## portraits and moving traffic. Local +X points down the road.
const Batch = preload("res://src/props.gd")
const Shop = preload("res://src/buggy.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const TAR := Color("211f1c")
const TYRE := Color("363433")
const IRON := Color("554c42")
const STEEL := Color("948775")
const RUST := Color("924127")
const RED := Color("b75435")
const CANVAS := Color("b2a27b")
const PAINT := Color("dfd1ab")
const AMBER := Color("edb347")
const LAMP := Color("fff4ce")
const TEAL := Color("398682")
const GLASS := Color("344452")
# Keep both wheels, frame and rider in proportion. A 0.80 m silhouette
# fits the Runner's 1.20 m lane allowance even at the widest wheel pose.
const RUNNER_UNIT := Shop.UNIT*1.32
const RIM := Color("bfaf92")
static var _cache := {}
var p:Batch

# Bake the rolling hubs into eight shared poses. A road kit removes
# the steering pair from the bake and uses one articulated front axle.
# Gliders, drill heads and all rear bogies share the original eight poses.
const STEPS := 8
class Drive extends Node3D:
	var paint:MeshInstance3D
	var kind:String
	var steering:Dictionary
	var frames:Array[Mesh]
	var radius:float
	var pose := 0

	func advance(metres:float,time:float):
		var angle := time*12.9 if radius==0. else metres/radius
		var next := posmod(roundi(angle*STEPS/TAU),STEPS)
		if pose!=next:
			pose = next
			paint.mesh = frames[pose]

func owns(key:String) -> bool:
	return key in ["bike","hauler","kite","crawler","scrapper"]

func make(key:String) -> Drive:
	if not _cache.has(key):
		p = Batch.new()
		if key=="bike":
			_runner()
			_cache[key] = _rolling(.35,[.738,-.738],true)
		elif key=="scrapper":
			_picker()
			_cache[key] = _rolling(.465,[1.198,-1.582])
		elif key=="kite":
			_cache[key] = _glider()
		elif key=="crawler":
			_cache[key] = _auger()
		else:
			_bowser()
			_cache[key] = _rolling(.501,[2.219,-1.174,-2.351])
		p = null
	var d:Dictionary = _cache[key]
	var vehicle := Drive.new()
	vehicle.name = key.capitalize()
	vehicle.kind = key
	vehicle.steering = d.get("steering",{})
	vehicle.radius = d.radius
	vehicle.frames = d.frames
	vehicle.paint = MeshInstance3D.new()
	vehicle.paint.name = "Paint"
	vehicle.paint.mesh = vehicle.frames[0]
	vehicle.paint.material_override = d.paint
	vehicle.add_child(vehicle.paint)
	return vehicle

func _rolling(radius:float,axles:Array,bike:=false) -> Dictionary:
	var wheels:=Batch.new()
	if bike:
		# Open spoked rims. Keep the daylight on either side of the hub.
		var inner:=PackedVector3Array()
		var outer:=PackedVector3Array()
		var far_edge:=PackedVector3Array()
		var vertices:=16
		for i in vertices:
			var d:=Y.rotated(Z,-TAU*i/vertices)
			outer.append(d*radius+Z*.061)
			far_edge.append(d*radius-Z*.061)
			inner.append(d*.251+Z*.039)
			var tip:=d*.268
			var across:=Z.cross(tip)*.06
			wheels.triangle(tip-across,tip+across,Vector3.ZERO,STEEL)
		wheels.band(far_edge,outer,TAR)
		for i in 8:
			var tread:=Y.rotated(Z,i*TAU/8)
			Shop.plate(wheels,tread*(radius+.002),Z*.057+tread.cross(Z)*.023,tread.cross(Z)*.022,TYRE)
		for s:float in [-1.,1.]:
			for i in vertices:
				var j:=(i+1)%vertices
				var edge:=outer if s>0 else far_edge
				var a:=inner[i]*Vector3(1,1,s)
				var b:=inner[j]*Vector3(1,1,s)
				wheels.quad(edge[i],edge[j],b,a,TYRE)
				wheels.quad(a,b,b*.83,a*.83,RIM)
			Shop.disk(wheels,Z*.067*s,Z*s,.081,RIM,8)
			Shop.disk(wheels,Z*.077*s,Z*s,.032,IRON,6)
	else:
		Shop.axle(wheels,radius,1.152,.323,STEEL,12)
	var centres:=[]
	for x:float in axles:centres.append(Vector3(x,radius,0))
	# Bake the same unit into the rolling radius and mesh so the tyres
	# keep their road speed in every frame.
	var units:=RUNNER_UNIT if bike else Shop.UNIT
	var vehicle:=_cycle(wheels,centres,Z,radius,units)
	# Store the original index range, before appending a dispatch kit.
	# The road models take just this axle out of the eight-stance bake.
	wheels.verts=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*units),Vector3.ZERO)*wheels.verts
	var front:=wheels.mesh(true)
	# Rear axles remain in the shared poses. Keep their centre of support
	# so the sprung cab can pitch around the bogie without lifting it.
	vehicle.steering={"at":centres[0]*units,"rear":centres[1].lerp(centres.back(),.5)*units,
		"first":p.verts.size(),"count":wheels.verts.size(),"mesh":front.mesh}
	front.free()
	return vehicle

# Hubs, the pusher prop and the boring head all turn about local shafts.
# Radius zero denotes a motor that runs independently of road position.
func _cycle(tool:Batch,centres:Array,axis:Vector3,radius:float,units:=1.) -> Dictionary:
	var frames:Array[Mesh] = []
	var paint:Material
	for batch:Batch in [p,tool]:
		for i in batch.colors.size():
			batch.colors[i] = batch.colors[i].srgb_to_linear()
	for step in STEPS:
		var basis := Basis(axis,-TAU*step/STEPS)
		var shape := Batch.new()
		shape.verts.append_array(p.verts)
		shape.normals.append_array(p.normals)
		shape.colors.append_array(p.colors)
		for center in centres:
			var pivot := Transform3D(basis,center)
			shape.verts.append_array(pivot*tool.verts)
			shape.normals.append_array(Transform3D(basis,Vector3.ZERO)*tool.normals)
			shape.colors.append_array(tool.colors)
		shape.verts=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*units),Vector3.ZERO)*shape.verts
		var baked := shape.mesh(true)
		frames.append(baked.mesh)
		paint = baked.material_override
		baked.free()
	return {"radius":radius*units,"frames":frames,"paint":paint}

func _box(x:float,y:float,z:float,l:float,h:float,w:float,c:Color,yaw:=0.):
	p.box(Vector3(x,y,z),Vector3(l,h,w),c,yaw)

func _bar(a:Vector3,b:Vector3,r:float,c:Color,n:=4):
	Shop._tube(p,a,b,r,c,n)

# Connect elliptical sections through the jacket, helmet and gas tank.
func _form(rows:Array,dyes:Array,n:=8):
	var last:=PackedVector3Array()
	for i in rows.size():
		var v:Vector4=rows[i]
		var row:=p.ring(v.x,v.y,0,v.z,v.w,n)
		if i>0:p.band(last,row,dyes[i-1])
		last=row
	p.cap(last,dyes.back())

func _runner():
	# Forty-five centimetres across the platform, a 1.48 m wheelbase.
	# A bent silver fork carries the raised mudguard and lamp.
	_box(-.102,.501,0,.365,.205,.221,IRON)
	_box(.116,.622,0,.185,.218,.219,STEEL)
	_box(-.407,.821,0,.617,.115,.214,Color("624639"))
	_box(-.829,.858,0,.337,.058,.178,RED)
	_box(-.954,.819,0,.098,.063,.077,AMBER)
	# Waxed dispatch pouch tied across the carrier.
	_box(-.771,1.001,0,.314,.245,.531,RED)
	Shop.plate(p,Vector3(-.931,1.046,0),Y*.064,Z*.243,RUST)
	Shop.plate(p,Vector3(-.936,1.032,0),Y*.027,Z*.046,STEEL)
	Ticket.ticket(p,Vector3(-.771,1.128,0),X*.143,Z*.096,1)
	for s:float in [-1.,1.]:
		_bar(Vector3(-.738,.346,.089*s),Vector3(-.162,.473,.092*s),.034,STEEL)
		_bar(Vector3(-.804,.843,.089*s),Vector3(.189,.438,.086*s),.024,RED)
		_bar(Vector3(-.434,.436,.091*s),Vector3(-.325,.819,.091*s),.029,IRON)
		_bar(Vector3(.738,.348,.09*s),Vector3(.453,1.096,.09*s),.032,STEEL)
		_bar(Vector3(.583,.753,.093*s),Vector3(.442,1.085,.093*s),.044,RUST)
		_bar(Vector3(.487,1.078,0),Vector3(.408,1.121,.401*s),.023,IRON)
		Shop.plate(p,Vector3(-.771,1.129,.171*s),X*.157,Z*.022,IRON)
		_bar(Vector3(.028,.484,.136*s),Vector3(-.848,.792,.127*s),.045,STEEL)
	# Raised front mudguard doubles as the headlight's splash screen.
	var prev:=Vector3(.337,.729,0)
	for pos:Vector3 in [Vector3(.618,.855,0),Vector3(.921,.85,0),Vector3(1.092,.816,0)]:
		var edge:=Z*.103
		p.quad(prev-edge,pos-edge,pos+edge,prev+edge,PAINT if pos.x<1 else RED)
		prev=pos
	_box(.508,.989,0,.131,.204,.263,RED)
	Shop.disk(p,Vector3(.58,.992,0),X,.089,LAMP)
	_form([Vector4(.137,.731,.209,.115),Vector4(.164,.892,.212,.142),Vector4(.211,.996,.128,.094)],[RUST,RED])
	# Courier in a pale work jacket, sleeves turned up above the gloves.
	for s:float in [-1.,1.]:
		var knee:=Vector3(.086,.719,.2*s)
		var foot:=Vector3(-.104,.351,.174*s)
		_bar(Vector3(-.192,.926,.111*s),knee,.109,Color("605d50"),6)
		_bar(knee,foot,.089,IRON,6)
		_bar(foot-X*.051,foot+X*.125,.078,Color("52382a"),5)
		var shoulder:=Vector3(.028,1.353,.173*s)
		var elbow:=Vector3(.128,1.119,.324*s)
		var grip:=Vector3(.406,1.116,.341*s)
		_bar(shoulder,elbow,.091,PAINT,6)
		_bar(elbow,grip,.077,RED,5)
		_bar(grip-X*.04,grip+X*.056,.062,TYRE,5)
	_form([Vector4(-.215,.869,.144,.183),Vector4(-.157,1.031,.142,.166),
		Vector4(-.071,1.133,.154,.194),Vector4(-.02,1.237,.164,.206),
		Vector4(.028,1.391,.171,.239),Vector4(.081,1.477,.107,.117)],
		[IRON,PAINT,RED,PAINT,PAINT])
	_form([Vector4(.182,1.491,.11,.083),Vector4(.176,1.575,.153,.132),
		Vector4(.184,1.684,.157,.139),Vector4(.164,1.754,.126,.113),
		Vector4(.161,1.791,.072,.066)],[PAINT,GLASS,PAINT,PAINT],10)
	Shop.plate(p,Vector3(.291,1.714,0),X*.085,Z*.113,RED)
	Shop.plate(p,Vector3(.161,1.796,0),X*.073,Z*.021,RED)
	for s:float in [-1.,1.]:
		Shop.disk(p,Vector3(.172,1.641,.144*s),Z*s,.039,IRON,6)
		Shop.disk(p,Vector3(.172,1.641,.149*s),Z*s,.022,STEEL,5)

# Cab-over stampings are shared by the pump truck and the shorter
# recovery chassis. Dimensions here follow the same 1:3.61 road scale.
func _cab(shift:float,enamel:Color):
	var start:=p.verts.size()
	var pillar:=Shop.deck(1.403,3.402,1.923,1.147,.146)
	var crown:=Shop.deck(1.476,3.205,2.767,1.063,.152)
	p.band(Shop.deck(1.403,3.402,1.092,1.147,.146),pillar,enamel)
	p.band(pillar,crown,enamel)
	var roof:=Shop.deck(1.522,3.163,2.879,1.013,.197)
	p.band(Shop.deck(1.411,3.303,2.718,1.132,.138),roof,enamel)
	p.cap(roof,enamel)
	var top:=Vector3(3.249,2.677,0)
	var base:=Vector3(3.402,1.977,0)
	p.quad(base-Z*.989,top-Z*.932,top+Z*.932,base+Z*.989,GLASS)
	p.triangle(top-Z*.892+X*.015,top+Z*.897+X*.015,top+Z*.911+Vector3(.041,-.109,0),Color("849ea1"))
	_bar(top+X*.016,base+X*.016,.034,IRON)
	_box(3.283,2.744,0,.254,.074,2.178,enamel)
	for s:float in [-1.,1.]:
		var blade:=base+Vector3(-.004,.131,s*.432)
		Shop.plate(p,blade,Z*.339,Y*.019,IRON)
		p.triangle(blade-Z*.193,base+X*.022+Z*s*.52,blade-Z*.123,IRON)
	_box(3.294,.882,0,.224,.521,2.204,enamel)
	Shop.plate(p,Vector3(3.422,1.269,0),Y*.47,Z*.708,TAR)
	for i in 6:Shop.plate(p,Vector3(3.444,.933+.139*i,0),Y*.019,Z*.636,STEEL)
	_box(3.373,.594,0,.262,.283,2.397,STEEL)
	Shop.plate(p,Vector3(3.513,.607,0),Y*.069,Z*.246,PAINT)
	for s:float in [-1.,1.]:
		Shop.plate(p,Vector3(3.424,1.046,.918*s),Y*.181,Z*.165,LAMP)
		Shop.plate(p,Vector3(3.432,1.24,.918*s),Y*.049,Z*.165,AMBER)
		Shop.plate(p,Vector3(2.517,1.503,1.158*s),X*.686,Y*.368,TAR)
		Shop.plate(p,Vector3(2.517,1.503,1.165*s),X*.664,Y*.341,enamel)
		Shop.plate(p,Vector3(2.517,1.761,1.173*s),X*.663,Y*.024,PAINT)
		Shop.plate(p,Vector3(2.123,1.635,1.173*s),X*.113,Y*.024,TAR)
		Shop.seal(p,Vector3(2.741,1.481,1.177*s),Z*s,Y,.228)
		var a:=Vector3(1.867,1.941,1.158*s)
		var b:=Vector3(3.215,1.941,1.158*s)
		var c:=Vector3(3.056,2.682,1.081*s)
		var d:=Vector3(1.957,2.682,1.081*s)
		p.quad(a,b,c,d,GLASS)
		p.triangle(c+Z*.014*s,d+Z*.014*s,c+Vector3(-.024,-.125,.029*s),Color("728285"))
		_bar(b-X*.392,c-X*.312,.033,STEEL)
		_bar(b,b+Vector3(0,.237,.194*s),.029,IRON)
		_box(3.218,2.319,1.339*s,.127,.372,.213,IRON)
		Shop.plate(p,Vector3(3.144,2.319,1.339*s),Y*.162,Z*.089,GLASS)
		for i in 4:
			Shop.plate(p,Vector3(1.684,1.323+.112*i,1.166*s),X*.104,Y*.023,IRON)
		_box(2.329,1.103,1.113*s,1.729,.099,.196,STEEL)
		_box(3.035,.716,.904*s,.431,.634,.103,IRON)
		for j in 3:
			Shop.plate(p,Vector3(3.031,.428+j*.238,1.035*s),X*.207,Z*.173,STEEL)
			Shop.plate(p,Vector3(3.031,.407+j*.238,1.207*s),X*.207,Y*.024,STEEL)
		Shop.arch(p,2.219,.494,s,1.201,.557,IRON)
		Shop.wear(p,Vector3(1.992,1.176,1.17*s),X*.534,Y*.163,RUST)
	_box(2.039,2.934,.287,.629,.113,.683,RUST)
	for i in 4:Shop.plate(p,Vector3(1.891+i*.101,2.999,.289),X*.028,Z*.26,IRON)
	Ticket.ticket(p,Vector3(2.221,2.891,-.439),X*.466,Z*.311,3 if shift==0. else 4)
	Shop.wear(p,Vector3(3.053,2.902,-.257),-X*.374,-Z*.114,RUST)
	for z:float in [-.809,-.298,0.,.298,.809]:
		_box(3.06,2.912,z,.119,.079,.086,AMBER)
	for i in range(start,p.verts.size()):p.verts[i].x+=shift

func _bowser():
	_box(0,.772,0,6.734,.434,1.516,TAR)
	_box(-1.038,1.09,0,4.806,.139,2.373,STEEL)
	_box(-3.32,.561,0,.229,.231,2.281,IRON)
	for s:float in [-1.,1.]:
		_box(.042,.682,.852*s,1.067,.529,.512,STEEL)
		for x:float in [-2.821,.038]:
			_box(x,1.177,.687*s,.178,.213,.687,RUST)
		for x:float in [-3.187,-2.02,-1.176,-.323,.863]:
			Shop.plate(p,Vector3(x,1.09,1.197*s),X*.077,Y*.026,AMBER)
	_cab(0,Color("ac4932"))
	# Rolled elliptical shell. Bands and chalk piping are part of the
	# same surface, with radial normals shared across the welds.
	var rings:=[[-3.367,.695],[-3.278,.914],[-3.139,1.],[-2.887,1.],[-2.786,1.],
			[-2.128,1.],[-2.062,1.],[-.718,1.],[-.652,1.],[.003,1.],[.103,1.],
			[.407,1.],[.561,.914],[.637,.695]]
	var dyes:=[PAINT,PAINT,PAINT,IRON,PAINT,Color("f7eed2"),TEAL,Color("f7eed2"),PAINT,IRON,PAINT,PAINT,PAINT]
	var previous:=PackedVector3Array()
	for i in rings.size():
		var row:=PackedVector3Array()
		for j in 16:
			var a:float=-j*TAU/16.
			row.append(Vector3(rings[i][0],1.976+.846*cos(a)*rings[i][1],1.08*sin(a)*rings[i][1]))
		if i==0:p.cap(row,PAINT)
		else:
			var at:=p.verts.size()
			p.band(previous,row,dyes[i-1])
			for j in range(at,p.verts.size()):
				var v:=p.verts[j]
				p.normals[j]=Vector3(signf(v.x)*maxf(0.,absf(v.x+1.363)-1.776)*4.,(v.y-1.976)/.716,v.z/1.166).normalized()
		previous=row
	p.cap(previous,PAINT)
	for s:float in [-1.,1.]:
		Shop.seal(p,Vector3(-1.392,2.204,1.079*s),Vector3(0,.349,.937*s),Vector3(0,.937,-.349*s),.423)
		for x:float in [-2.824,.057]:
			_bar(Vector3(x,1.131,1.082*s),Vector3(x,2.051,1.082*s),.041,STEEL)
	_bar(Vector3(-1.395,2.749,0),Vector3(-1.395,2.904,0),.372,IRON,12)
	_bar(Vector3(-1.395,2.901,0),Vector3(-1.395,2.979,0),.312,RED,12)
	_box(-1.395,2.996,0,.053,.063,.311,IRON)
	_bar(Vector3(-.432,2.76,0),Vector3(-.432,2.916,0),.122,STEEL,7)
	# Perforated walk, hose reel and isolation wheel.
	_box(-1.54,2.719,-.611,3.508,.079,.316,STEEL)
	for j in 19:Shop.plate(p,Vector3(-3.19+.182*j,2.768,-.611),X*.044,Z*.119,IRON)
	for x:float in [-3.253,-2.37,-1.249,.174]:
		_bar(Vector3(x,2.521,-.732),Vector3(x,3.115,-.732),.019,IRON)
	_bar(Vector3(-3.279,3.108,-.732),Vector3(.188,3.108,-.732),.024,STEEL)
	_bar(Vector3(-3.298,1.378,1.062),Vector3(.276,1.378,1.062),.087,TEAL,6)
	for x:float in [-3.264,.234]:
		_bar(Vector3(x,1.363,1.065),Vector3(x,1.894,.901),.084,TEAL,6)
	for x:float in [-2.741,-1.657,-1.085,-.493]:
		Shop.plate(p,Vector3(x,1.463,1.061),X*.043,Z*.066,STEEL)
	var spindle:=Vector3(-2.202,1.582,1.241)
	var meter:=Vector3(-.892,1.447,1.209)
	Shop.disk(p,meter,Z,.174,AMBER,9)
	Shop.disk(p,meter+.011*Z,Z,.122,PAINT,9)
	Shop.plate(p,meter+.026*Z,X*.019,Y*.081,IRON)
	Shop.plate(p,spindle+Y*.225+Z*.007,Y*.041,X*.092,STEEL)
	for i in 10:
		var a:=Y.rotated(Z,i*TAU/10.)
		var b:=Y.rotated(Z,(i+1)*TAU/10.)
		p.quad(spindle+a*.206,spindle+b*.206,spindle+b*.243,spindle+a*.243,RED)
		if i%2==0:p.triangle(spindle,spindle+a*.225,spindle+a*.225+X*.034,RED)
	_bar(spindle,spindle+Vector3(0,-.161,-.237),.039,IRON)
	# Folded service crane. A telescopic ram holds a two-piece arm
	# stowed across the chassis between the tank and the cab.
	_box(1.042,1.296,0,.586,.331,2.166,RUST)
	var hinge:=Vector3(1.021,2.421,-.828)
	var tip:=Vector3(1.021,2.666,.831)
	_bar(Vector3(1.021,1.343,-.634),hinge,.261,RUST)
	_bar(hinge,tip,.211,Color("ce902c"))
	_bar(tip,Vector3(1.011,2.036,-.406),.141,RED)
	_bar(Vector3(.864,1.747,-.613),Vector3(.864,2.592,.603),.066,STEEL)
	for v:Vector3 in [hinge,tip]:
		_bar(v-X*.213,v+X*.213,.179,IRON,6)
	for s:float in [-1.,1.]:
		_box(1.071,.838,1.076*s,.233,.896,.233,IRON)
		Shop.plate(p,Vector3(1.071,.891,1.202*s),X*.091,Y*.307,Color("cc9336"))
		for i in 3:
			Shop.plate(p,Vector3(1.071,.713+.174*i,1.211*s),X*.089+Y*.035,Y*.029,IRON)

func _picker():
	# A four-wheel recovery truck, two metres shorter than the tanker.
	# The hydraulic ram spans the bed diagonally under the articulated
	# boom. Paired cheeks at the tip support a dangling snatch block.
	var ochre:=Color("cc9236")
	_box(-.044,.701,0,4.725,.423,1.424,IRON)
	_box(-1.001,1.031,0,2.738,.117,2.263,STEEL)
	_cab(-1.021,ochre)
	for s:float in [-1.,1.]:
		_box(-.357,.688,.83*s,.941,.419,.548,Color("6f6958"))
		_box(-1.012,1.183,1.053*s,2.704,.196,.108,RED)
		_box(-2.279,.762,.869*s,.151,.148,.318,AMBER)
		Shop.arch(p,-1.582,.462,s,1.18,.513,IRON)
		Shop.plate(p,Vector3(-1.011,1.289,1.046*s),X*1.316,Z*.029,STEEL)
		Shop.plate(p,Vector3(-.347,.735,1.116*s),X*.107,Y*.032,TAR)
		for i in 4:Shop.plate(p,Vector3(-2.03+i*.344,1.102,.466*s),X*.046,Z*.372,IRON)
		_bar(Vector3(-1.096,1.139,.608*s),Vector3(-.785,1.737,.542*s),.109,RUST)
		_bar(Vector3(-.441,1.146,.615*s),Vector3(-.766,1.736,.534*s),.134,IRON)
		var joint:=Vector3(-1.711,2.994,.225*s)
		_bar(Vector3(-.794,1.692,.539*s),joint,.162,ochre)
		_bar(Vector3(-2.143,1.187,.674*s),Vector3(-1.981,1.781,.474*s),.116,RUST)
		_bar(Vector3(-1.98,1.759,.481*s),joint,.069,STEEL)
		_bar(joint,Vector3(-2.209,2.813,.194*s),.114,RED)
		Shop.wear(p,Vector3(-1.917,1.303,1.078*s),X*.314,Z*.031,RUST)
	_box(-1.711,2.987,0,.225,.247,.784,IRON)
	_bar(Vector3(-2.205,2.813,-.279),Vector3(-2.205,2.813,.279),.139,STEEL,8)
	_bar(Vector3(-.777,1.558,-.486),Vector3(-.777,1.558,.486),.295,TAR,8)
	_bar(Vector3(-.766,1.771,0),Vector3(-1.738,3.142,0),.041,IRON)
	_bar(Vector3(-1.738,3.142,0),Vector3(-2.345,2.873,0),.041,IRON)
	_bar(Vector3(-2.345,2.873,0),Vector3(-2.345,2.162,0),.035,IRON)
	_box(-2.345,2.123,0,.224,.269,.225,ochre)
	_bar(Vector3(-2.437,2.058,0),Vector3(-2.286,1.842,0),.053,STEEL)
	_bar(Vector3(-2.286,1.842,0),Vector3(-2.089,1.946,0),.049,STEEL)
	_bar(Vector3(-2.229,2.088,0),Vector3(-2.089,1.946,0),.026,AMBER,4)
	for s:float in [-1.,1.]:
		Shop.disk(p,Vector3(-2.205,2.813,.299*s),Z*s,.042,RIM,6)
		_bar(Vector3(-.769,1.591,.421*s),Vector3(-.769,1.591,.578*s),.319,RUST,6)
		Shop.disk(p,Vector3(-.77,1.59,.598*s),Z*s,.195,IRON,6)
		Shop.disk(p,Vector3(-1.711,2.984,.398*s),Z*s,.093,STEEL,8)
		var arm:=Vector3(-.794,1.692,.539*s)
		var hinge:=Vector3(-1.711,2.994,.225*s)
		_bar(arm.lerp(hinge,.51),arm.lerp(hinge,.61),.171,IRON)
		Shop.disk(p,Vector3(-2.205,2.813,.291*s),Z*s,.093,IRON,7)
		var at:=Vector3(1.821,2.902,0)
		var d:=Vector3(-.332,0,.797*s)
		p.quad(at,at+d,at+d+X*.176,at+X*.176,IRON)

func _glider() -> Dictionary:
	# Cut a fabric delta from unequal replacement gores. Both halves
	# share the same leading spar, but the port sail is heavily patched.
	var nose := Vector3(.65,.798,0)
	_bar(Vector3(-.112,.148,.123),Vector3(.291,.162,.123),.037,CANVAS,4)
	var tail := Vector3(-.114,.738,0)
	for side:float in [-1.,1.]:
		var previous := nose
		var last := tail
		var widths := [.128,.286,.567,.798,.924,1.]
		var dyes := [PAINT,RED,CANVAS if side>0 else IRON,Color("527b77"),RED,IRON]
		for i in widths.size():
			var f:float = widths[i]
			var front := nose.lerp(Vector3(-.341,.672,1.39*side),f)
			var back := tail.lerp(Vector3(-.658,.553,1.39*side),f)
			var sag := Vector3.DOWN*(.026 if i%2==1 else .008)
			front += sag
			back += sag*1.91
			var leading := previous.lerp(last,.153)
			var seam := front.lerp(back,.153)
			var a := previous if side>0 else front
			var b := front if side>0 else previous
			var c := seam if side>0 else leading
			var d := leading if side>0 else seam
			p.quad(a,b,c,d,RED if i<4 else RUST)
			# Stitched scalloped trailing edge. Each gore bends over its own
			# batten, so the underside is also visible at the tips.
			var e:=back if side>0 else last
			var f0:=last if side>0 else back
			var crease:=c.lerp(e,.45)+Y*.028
			var fold:=d.lerp(f0,.45)+Y*.028
			p.quad(d,c,crease,fold,dyes[i])
			p.quad(fold,crease,e,f0,dyes[i].darkened(.066))
			var lip:=Vector3(.014,.004,0)
			p.quad(e+Y*.004,f0+Y*.004,f0+lip,e+lip,IRON)
			if i==3:
				var centre:Vector3=crease.lerp(fold,.53)+Y*.024
				if side>0:
					Ticket.ticket(p,centre,X*.114,Z*.085,5)
				else:
					for j in 5:
						var stitch:=crease.lerp(fold,j*.194)+Y*.009
						Shop.plate(p,stitch,X*.013,Z*.004,PAINT)
			if i==2:
				var u := (c-d)*.254
				var v := (last-leading if side<0 else back-seam)*.49
				var at := d.lerp(c,.16)+Vector3.UP*.026+v*.27
				p.quad(at,at+u,at+u+v*.8,at+v*.8,STEEL if side<0 else IRON)
				p.quad(at+u*.04,at+u*.092,at+u*.092+v*.8,at+u*.04+v*.8,PAINT)
			# Terminate both struts at the fabric seam, including the
			# sag of this gore, so the rear stay never crosses the sail.
			if i==2:
				_bar(front,Vector3(.147,.164,.119*side),.014,IRON,3)
				_bar(Vector3(-.231,.331,.099*side),back,.013,STEEL,3)
			previous = front
			last = back
		_bar(nose,previous,.023,IRON,3)
		_bar(Vector3(.13,.15,.143*side),Vector3(.335,.083,.042*side),.027,IRON)
		_bar(Vector3(-.06,.446,.064*side),Vector3(.21,.274,.116*side),.036,CANVAS)
		_bar(Vector3(-.132,.212,.056*side),Vector3(.184,.129,.117*side),.041,IRON)
		_bar(Vector3(-.236,.156,.126*side),Vector3(-.236,.156,.216*side),.084,TAR,7)
	_bar(Vector3(-.326,.701,0),nose,.034,IRON)
	_bar(Vector3(-.262,.128,0),Vector3(.081,.754,0),.031,STEEL)
	_bar(Vector3(-.327,.139,0),Vector3(.371,.087,0),.038,TEAL)
	_box(-.111,.21,0,.263,.128,.236,GLASS)
	_bar(Vector3(-.132,.241,0),Vector3(-.041,.442,0),.098,RUST,6)
	_bar(Vector3(.007,.446,0),Vector3(.007,.587,0),.079,PAINT,7)
	Shop.plate(p,Vector3(.011,.59,0),X*.062,Z*.018,RED)
	_box(.077,.511,0,.05,.057,.147,GLASS)
	_box(-.336,.376,0,.224,.198,.222,IRON)
	_box(-.36,.481,0,.133,.061,.199,STEEL)
	for i in 4:
		Shop.plate(p,Vector3(-.411+.035*i,.516,0),X*.011,Z*.083,IRON)
	_bar(Vector3(.272,.092,0),Vector3(.337,.056,0),.029,STEEL,3)
	_bar(Vector3(.334,.058,-.037),Vector3(.334,.058,.037),.057,TAR,5)
	_bar(Vector3(-.465,.378,0),Vector3(-.546,.378,0),.068,RED,6)
	# Wooden pusher prop with painted tips. All angles clear the keel.
	var prop := Batch.new()
	for sign_y:float in [-1.,1.]:
		prop.box(Vector3(0,.166*sign_y,0),Vector3(.028,.291,.053),CANVAS)
		prop.box(Vector3(0,.316*sign_y,0),Vector3(.033,.056,.064),RED)
	return _cycle(prop,[Vector3(-.501,.378,0)],Vector3.RIGHT,0.)

func _auger() -> Dictionary:
	# Low tracked tunnelling carriage, a driver's slit to one side and a
	# corrugated motor cover to the other. Keep the roof low enough
	# that only the crown brushes the road at full burrow depth.
	var oxide := Color("aa5132")
	var ochre := Color("d5a048")
	# Continuous tracks with chamfered leading shoes and exposed rollers.
	_box(-.268,.245,0,1.299,.246,.582,IRON)
	for s:float in [-1.,1.]:
		var track:=PackedVector3Array([
			Vector3(-.818,.012,.496*s),Vector3(.139,.012,.496*s),Vector3(.302,.066,.496*s),
			Vector3(.361,.228,.496*s),Vector3(.291,.349,.496*s),Vector3(-.833,.349,.496*s),
			Vector3(-.962,.247,.496*s),Vector3(-.962,.116,.496*s)])
		var inside:=PackedVector3Array()
		for q in track:inside.append(q-Z*.22*s)
		p.band(track,inside,TAR)
		for i in 12:
			var shoe:=Vector3(-.81+.09*i,.041,.501*s)
			Shop.plate(p,shoe,X*.025,Y*.016,IRON)
			Shop.plate(p,shoe+Y*.264,X*.025,Y*.014,IRON)
		p.cap(track,TAR)
		for j in 8:
			var a:=(j+1)%8
			if j not in [0,4]:
				p.quad(track[j].lerp(track[a],.45)+Z*.006*s,track[a]+Z*.006*s,
					inside[a]+Y*.005,inside[j].lerp(inside[a],.45)+Y*.005,IRON)
		for i in 5:
			var a:=Vector3(-.799+.245*i,.148,.501*s)
			Shop.disk(p,a,Z*s,.111,STEEL,10)
			Shop.disk(p,a+Z*.007*s,Z*s,.083,IRON,8)
			Shop.disk(p,a+Z*.011*s,Z*s,.037,ochre,6)
			for k in 4:
				Shop.disk(p,a+Z*.012*s+Y.rotated(Z,k*PI*.5)*.061,Z*s,.013,TAR,5)
		var sprocket:=Vector3(.26,.236,.501*s)
		Shop.disk(p,sprocket,Z*s,.083,STEEL,8)
		Shop.disk(p,sprocket+Z*.009*s,Z*s,.039,IRON,6)
		_box(-.277,.364,.376*s,1.215,.051,.279,ochre)
		_box(-.437,.4,.403*s,.312,.041,.169,oxide)
		for i in 5:Shop.plate(p,Vector3(-.158+i*.091,.396,.402*s),X*.016,Z*.073,IRON)
		_box(.291,.368,.407*s,.084,.066,.152,LAMP)
		Shop.wear(p,Vector3(-.838,.397,.429*s),X*.163,-Z*.116*s,RUST)
		_bar(Vector3(-.838,.401,.419*s),Vector3(-.665,.401,.419*s),.034,STEEL,6)
	# Offset driver's cupola and paired cooling shutters.
	var walls:=Shop.deck(-.452,.061,.341,.172,.046)
	var lid:=Shop.deck(-.428,-.029,.574,.161,.047)
	for i in 8:
		walls[i]+=Z*.162
		lid[i]+=Z*.162
	for i in 8:
		var j:=(i+1)%8
		var a:=walls[i]
		var b:=walls[j]
		var c:=lid[j]
		var d:=lid[i]
		p.quad(a,b,c,d,GLASS if i%2==0 else ochre)
		if i%2==0:
			var n:=(b-a).cross(Y).normalized()*.004
			p.quad(a.lerp(d,.86)-n,b.lerp(c,.653)-n,c-n,d-n,Color("586b70"))
	var roof:=Shop.deck(-.447,.015,.606,.189,.041)
	for i in roof.size():roof[i]+=Z*.164
	var glass_top:=Shop.deck(-.474,.043,.557,.207,.052)
	for i in glass_top.size():glass_top[i]+=Z*.164
	p.band(glass_top,roof,ochre)
	p.cap(roof,ochre)
	Shop.plate(p,Vector3(-.358,.473,.343),X*.084,Y*.075,oxide)
	Shop.seal(p,Vector3(-.357,.479,.35),Z,Y,.074)
	_bar(Vector3(-.128,.405,.343),Vector3(-.157,.567,.335),.011,IRON)
	_bar(Vector3(-.4,.412,-.288),Vector3(-.432,.583,-.288),.019,STEEL,6)
	_bar(Vector3(-.452,.581,-.288),Vector3(-.419,.581,-.288),.021,TAR,6)
	Ticket.ticket(p,Vector3(-.226,.616,.134),X*.158,Z*.094,6)
	for s:float in [-1.,1.]:
		Shop.disk(p,Vector3(.031,.582,.164+s*.122),X,.035,AMBER,6)
	Shop.plate(p,Vector3(-.226,.616,.242),X*.186,Z*.009,PAINT)
	Shop.wear(p,Vector3(-.434,.62,.311),X*.224,-Z*.079,RUST)
	var cover:=Shop.deck(-.954,-.468,.418,.302,.043)
	var grille:=Shop.deck(-.903,-.502,.561,.257,.053)
	p.band(Shop.deck(-.954,-.468,.24,.302,.044),cover,oxide)
	p.band(cover,grille,oxide)
	p.cap(grille,IRON)
	for i in 7:Shop.plate(p,Vector3(-.873+.057*i,.567,0),X*.016,Z*.215,STEEL)
	for x:float in [-.786,-.602]:
		Shop.plate(p,Vector3(x,.574,0),X*.029,Vector3(.068,0,.207),RUST)
	_box(-.962,.331,.015,.038,.171,.481,TAR)
	_box(-.981,.357,.019,.031,.039,.233,RED)
	_box(-.192,.424,-.163,.471,.196,.297,oxide)
	_bar(Vector3(-.342,.523,-.161),Vector3(-.342,.567,-.161),.093,STEEL,12)
	Shop.disk(p,Vector3(-.342,.571,-.161),Y,.076,IRON,12)
	for i in 4:Shop.plate(p,Vector3(-.364+i*.016,.576,-.161),X*.005,Z*.056,STEEL)
	for i in 3:
		_bar(Vector3(-.211,.514,-.059-.063*i),Vector3(-.052,.514,-.059-.063*i),.026,IRON)
	_bar(Vector3(.039,.327,0),Vector3(.424,.327,0),.269,IRON,14)
	_bar(Vector3(.317,.327,0),Vector3(.417,.327,0),.301,ochre,14)
	for i in 12:
		var a:=Y.rotated(X,i*TAU/12)
		Shop.disk(p,Vector3(.371,.327,0)+a*.307,a,.023,IRON,5)
	# A steel cone with two segmented screw flights and breaker blocks.
	# Their outer edges fall toward the centre as they approach the nose.
	for s:float in [-1.,1.]:
		var a:=Vector3(.041,.417,.294*s)
		var b:=Vector3(.293,.454,.174*s)
		_bar(a,b,.039,STEEL)
		_bar(a,a.lerp(b,.528),.046,RUST)
	var bit := Batch.new()
	var foot := PackedVector3Array()
	var tip := PackedVector3Array()
	for i in 12:
		var normal := Vector3.UP.rotated(Vector3.RIGHT,-TAU*i/12.)
		foot.append(normal*.243)
		tip.append(Vector3.RIGHT*.521+normal*.068)
	bit.band(foot,tip,STEEL)
	Shop._tube(bit,Vector3.RIGHT*.483,Vector3.RIGHT*.554,.079,IRON,7)
	for j in 2:
		var low := Vector3.ZERO
		var high := Vector3.ZERO
		for i in 15:
			var f := i/14.
			var x := Vector3.RIGHT*.489*f
			var axis := Vector3.UP.rotated(Vector3.RIGHT,PI*j+TAU*f)
			var inner := x+axis*lerpf(.237,.055,f)
			var outer := x+axis*lerpf(.324,.122,f)
			if i:
				bit.quad(low,inner,outer,high,IRON if i%3 else oxide)
				bit.quad(high,outer,outer+Vector3.RIGHT*.045,high+Vector3.RIGHT*.045,PAINT)
				bit.quad(high+Vector3.RIGHT*.045,outer+Vector3.RIGHT*.045,inner+Vector3.RIGHT*.045,low+Vector3.RIGHT*.045,STEEL)
			low = inner
			high = outer
	return _cycle(bit,[Vector3(.42,.327,0)],Vector3.RIGHT,.154)
