extends RefCounted
## Road crews. Geometry is built once per livery, shared between the atlas
## portraits and moving traffic. Local +X points down the road.
const Batch = preload("res://src/props.gd")
const Shop = preload("res://src/buggy.gd")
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
const GLASS := Color("273536")
static var _cache := {}
var p:Batch

# Bake the rolling hubs into eight shared poses. MeshInstance keeps one
# surface for paint, tread, shadows and hit flashes on every preset. No
# geometry builds, material copies or wheel nodes on a moving convoy.
const STEPS := 8
class Drive extends Node3D:
	var paint:MeshInstance3D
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
			_cache[key] = _rolling(.178,.39,-.367,true)
		elif key=="scrapper":
			_picker()
			_cache[key] = _rolling(.172,.448,-.456)
		elif key=="kite":
			_cache[key] = _glider()
		elif key=="crawler":
			_cache[key] = _auger()
		else:
			_bowser()
			_cache[key] = _rolling(.208,.664,-.644)
		p = null
	var d:Dictionary = _cache[key]
	var vehicle := Drive.new()
	vehicle.name = key.capitalize()
	vehicle.radius = d.radius
	vehicle.frames = d.frames
	vehicle.paint = MeshInstance3D.new()
	vehicle.paint.name = "Paint"
	vehicle.paint.mesh = vehicle.frames[0]
	vehicle.paint.material_override = d.paint
	vehicle.add_child(vehicle.paint)
	return vehicle

func _rolling(radius:float,front:float,rear:float,bike:=false) -> Dictionary:
	return _cycle(_tyres(radius,bike),[Vector3(front,radius,0),Vector3(rear,radius,0)],Vector3.BACK,radius)

# Hubs, the pusher prop and the boring head all turn about local shafts.
# Radius zero denotes a motor that runs independently of road position.
func _cycle(tool:Batch,centres:Array,axis:Vector3,radius:float) -> Dictionary:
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
		var baked := shape.mesh(true)
		frames.append(baked.mesh)
		paint = baked.material_override
		baked.free()
	return {"radius":radius,"frames":frames,"paint":paint}

# A flat-faced stamped rim is sufficient at the closest playable zoom.
# Only the tread wraps around, the dark sidewall hides the hub backs.
static func _tyres(r:float,bike:bool) -> Batch:
	var t := Batch.new()
	if bike:
		Shop._tube(t,Vector3(0,0,-.066),Vector3(0,0,.066),r,TAR,12)
	for side:float in [-1.0,1.0]:
		var out := Vector3.BACK*side
		var edge := out*(.066 if bike else .44)
		if not bike: Shop._tube(t,edge-out*.182,edge,r,TAR,12)
		for face in [[.647,TYRE,9],[.466,STEEL,8],[.237,IRON,6]]:
			edge += out*.006
			Shop.disk(t,edge,out,r*face[0],face[1],face[2])
		var plug := edge+Vector3(.061,.027,0)
		var u := Vector3.UP*.021
		var v := Vector3.RIGHT*.021*side
		t.quad(plug-u-v,plug+u-v,plug+u+v,plug-u+v,PAINT)
	return t

func _box(x:float,y:float,z:float,l:float,h:float,w:float,c:Color,yaw:=0.):
	p.box(Vector3(x,y,z),Vector3(l,h,w),c,yaw)

func _bar(a:Vector3,b:Vector3,r:float,c:Color,n:=4):
	Shop._tube(p,a,b,r,c,n)

func _runner():
	# Single-cylinder courier with a pair of canvas panniers and a
	# replacement fork. Lean arms keep the silhouette open at the tank.
	_box(-.12,.329,0,.55,.111,.175,IRON)
	_box(.026,.222,0,.234,.21,.215,TYRE)
	_box(-.155,.41,0,.32,.084,.227,TAR)
	_bar(Vector3(.089,.378,0),Vector3(.168,.456,0),.138,RED,7)
	_bar(Vector3(.25,.531,-.21),Vector3(.25,.531,.21),.023,IRON)
	_bar(Vector3(.266,.471,0),Vector3(.388,.471,0),.098,STEEL,6)
	_bar(Vector3(.384,.471,0),Vector3(.402,.471,0),.074,LAMP,6)
	_box(.42,.364,0,.251,.038,.148,AMBER)
	_box(-.434,.375,0,.048,.076,.115,RED)
	for side:float in [-1.,1.]:
		_bar(Vector3(-.369,.177,.085*side),Vector3(.02,.245,.083*side),.026,STEEL)
		_bar(Vector3(.391,.18,.083*side),Vector3(.233,.531,.093*side),.024,STEEL)
		_box(-.254,.363,.149*side,.177,.132,.122,CANVAS if side>0 else IRON)
		_box(-.299,.367,.15*side,.039,.144,.128,TYRE)
		_bar(Vector3(-.113,.464,.081*side),Vector3(.085,.344,.148*side),.063,IRON)
		_bar(Vector3(.078,.35,.144*side),Vector3(-.052,.193,.147*side),.052,TAR)
		_bar(Vector3(.058,.657,.108*side),Vector3(.126,.523,.207*side),.054,RUST)
		_bar(Vector3(.126,.523,.207*side),Vector3(.252,.531,.19*side),.048,AMBER)
		_box(.25,.533,.192*side,.069,.068,.077,TAR)
	_bar(Vector3(-.418,.202,.169),Vector3(.037,.13,.153),.044,STEEL)
	_bar(Vector3(-.118,.432,0),Vector3(.071,.66,0),.14,AMBER,6)
	_bar(Vector3(-.064,.494,0),Vector3(-.023,.543,0),.146,PAINT,6)
	_box(-.121,.609,0,.088,.192,.174,IRON)
	_bar(Vector3(.131,.657,0),Vector3(.131,.859,0),.121,PAINT,8)
	_box(.219,.754,0,.096,.086,.215,GLASS)
	_box(.218,.824,0,.124,.025,.201,PAINT)
	_box(.133,.862,0,.167,.016,.045,RED)

func _bowser():
	# Off-white tank with an enamel water band, split hoops, a walkway
	# and fill hatch. The hose runs down only the service side.
	_box(0,.291,0,1.873,.193,.598,TAR)
	_box(-.27,.424,0,1.351,.091,.81,IRON)
	_bar(Vector3(-.908,.762,0),Vector3(.28,.762,0),.361,Color("c3b397"),12)
	_bar(Vector3(-.49,.762,0),Vector3(-.161,.762,0),.37,TEAL,12)
	for x:float in [-.792,.126]:
		_bar(Vector3(x,.762,0),Vector3(x+.066,.762,0),.376,IRON,12)
		_box(x,1.137,0,.094,.035,.136,STEEL)
	for s:float in [-1.,1.]:
		_box(-.321,.53,s*.354,1.193,.062,.103,STEEL)
		_box(-.013,.319,s*.362,.471,.209,.111,IRON)
		for x:float in [-.777,.118]:
			_box(x,.543,s*.413,.071,.052,.021,AMBER)
		# The upper and lower facets follow a twelve-sided tank.
		var down := Vector3(0,-.268,.07181*s)
		var roll := Vector3(0,-.045,.1679*s)
		Shop.wear(p,Vector3(-.715,.936,.316*s),Vector3(.112*s,0,0),down*.622,RUST)
		Shop.wear(p,Vector3(.127,.927,.318*s),Vector3(-.207*s,0,0),down,Color("916244"))
		Shop.wear(p,Vector3(-.69,1.123,0),Vector3(.144*s,0,0),roll,STEEL)
		Shop.wear(p,Vector3(-.153,1.123,0),Vector3(.078*s,0,0),roll,IRON)
		Shop.seal(p,Vector3(-.325,.764,.373*s),Vector3.BACK*s,Vector3.UP,.131)
	_box(-.311,1.04,-.244,1.155,.048,.129,STEEL)
	_bar(Vector3(-.331,1.107,0),Vector3(-.331,1.184,0),.154,IRON,10)
	_bar(Vector3(-.331,1.178,0),Vector3(-.331,1.218,0),.122,RED,8)
	Shop.seal(p,Vector3(-.331,1.221,0),Vector3.UP,Vector3.RIGHT,.115)
	for z:float in [-.265,-.092]:
		_box(-.934,.729,z,.028,.715,.032,IRON)
	for i in 5:
		_box(-.936,.47+i*.131,-.178,.035,.026,.191,STEEL)
	_bar(Vector3(-.79,.62,.348),Vector3(.244,.62,.348),.054,RUST)
	_box(.042,1.102,.109,.141,.021,.093,CANVAS,.062)
	# Cab-over diesel with a battered vermilion visor and two-tone doors.
	_box(.638,.556,0,.589,.35,.815,RED)
	_box(.605,.816,0,.507,.262,.768,GLASS)
	_box(.589,.978,0,.587,.087,.839,RED)
	_box(.613,1.025,-.171,.513,.016,.152,PAINT)
	_box(.431,1.025,.182,.192,.023,.279,RUST,.032)
	Shop.wear(p,Vector3(.875,1.023,.413),Vector3(-.281,0,0),Vector3(0,0,-.149),IRON)
	Shop.wear(p,Vector3(.849,1.034,-.098),Vector3(-.159,0,0),Vector3(0,0,-.099),STEEL)
	_box(.875,.829,0,.059,.242,.042,IRON)
	_box(.936,.548,0,.037,.226,.442,TAR)
	for i in 3:
		_box(.958,.489+.061*i,0,.018,.018,.425,STEEL)
	_box(.932,.338,0,.127,.113,.883,STEEL)
	for s:float in [-1.,1.]:
		var top := Vector3(.861,.937,.371*s)
		p.triangle(top,top-Vector3.BACK*.314*s,top-Vector3.UP*.084,Color("5d675e"))
		Shop.wear(p,Vector3(.796,.605,.442*s),Vector3(-.093*s,0,0),Vector3(0,-.082,0),IRON)
		_box(.421,.791,.382*s,.125,.318,.06,RUST)
		_box(.822,.821,.382*s,.044,.23,.045,RED)
		_box(.632,.559,.421*s,.39,.134,.039,RUST if s>0 else STEEL)
		_box(.568,.599,.445*s,.203,.039,.019,PAINT)
		_box(.917,.53,.319*s,.085,.103,.12,LAMP)
		_box(.772,1.05,.322*s,.072,.079,.07,AMBER)
	_bar(Vector3(.306,.558,.37),Vector3(.306,1.191,.37),.051,IRON)
	_bar(Vector3(.306,1.174,.37),Vector3(.306,1.205,.37),.038,TAR)

func _picker():
	# A narrow donkey winch on a cut-down service chassis. The big A
	# frame sits above an open bed so the cable reads from overhead.
	var ochre := Color("cc9236")
	_box(-.018,.201,0,1.23,.168,.488,TAR)
	_box(-.29,.353,0,.756,.089,.773,IRON)
	_box(.327,.415,0,.598,.223,.712,ochre)
	_box(.281,.612,0,.455,.191,.638,GLASS)
	_box(.264,.723,0,.526,.076,.713,ochre)
	_box(.361,.767,.026,.256,.023,.299,IRON,.031)
	_box(.351,.782,.043,.177,.021,.251,CANVAS,.031)
	_box(.119,.788,0,.102,.097,.514,TAR)
	_box(.119,.841,0,.078,.032,.219,PAINT)
	_box(.634,.392,0,.043,.153,.417,TAR)
	_box(.609,.244,0,.151,.093,.844,STEEL)
	for i in 5: _box(.658,.391,(i-2)*.069,.017,.119,.02,STEEL)
	_box(.526,.61,.012,.054,.19,.034,IRON)
	for side:float in [-1.,1.]:
		_box(.108,.604,.318*side,.101,.22,.056,ochre)
		_box(.487,.619,.318*side,.057,.192,.042,RUST)
		_box(.292,.413,.361*side,.296,.159,.045,ochre if side<0 else RUST)
		Shop.seal(p,Vector3(.289,.427,.385*side),Vector3.BACK*side,Vector3.UP,.074)
		_box(.356,.357,.403*side,.548,.061,.117,IRON)
		_box(.628,.412,.272*side,.043,.093,.096,LAMP)
		_box(.119,.814,.201*side,.104,.096,.11,RED)
		_box(-.014,.237,.32*side,.412,.139,.144,STEEL)
		_box(-.319,.405,.351*side,.632,.069,.071,RED)
		_box(-.659,.341,.305*side,.052,.085,.093,AMBER)
		var lower := Vector3(-.139,.401,.281*side)
		var high := Vector3(-.521,1.019,.079*side)
		_bar(lower,high,.069,ochre,5)
		_bar(lower.lerp(high,.576),lower.lerp(high,.728),.073,TAR,5)
		_bar(Vector3(-.599,.404,.266*side),high,.035,IRON)
		_bar(Vector3(-.344,.543,.214*side),Vector3(-.03,.455,.294*side),.042,STEEL)
		_box(-.352,.503,.209*side,.181,.227,.061,RUST)
	_bar(Vector3(-.346,.522,-.181),Vector3(-.346,.522,.181),.116,TAR,8)
	for i in 4:
		var z := .076*i-.131
		_bar(Vector3(-.346,.522,z),Vector3(-.346,.522,z+.032),.121,STEEL,6)
	_bar(Vector3(-.52,1.013,-.148),Vector3(-.52,1.013,.148),.094,RED,7)
	_bar(Vector3(-.246,.543,0),Vector3(-.435,1.029,0),.019,TAR)
	_bar(Vector3(-.61,1.02,0),Vector3(-.61,.766,0),.019,TAR)
	_box(-.608,.764,0,.068,.097,.113,AMBER)
	_bar(Vector3(-.624,.739,0),Vector3(-.571,.638,0),.028,STEEL)
	_bar(Vector3(-.571,.638,0),Vector3(-.489,.697,0),.029,STEEL)
	Shop.wear(p,Vector3(.491,.764,-.341),Vector3(0,0,.173),Vector3(-.098,0,0),RUST)
	Shop.wear(p,Vector3(.544,.391,.456),Vector3(-.212,0,0),Vector3(0,0,-.068),RUST)

func _glider() -> Dictionary:
	# Cut a fabric delta from unequal replacement gores. Both halves
	# share the same leading spar, but the port sail is heavily patched.
	var nose := Vector3(.65,.89,0)
	var tail := Vector3(-.12,.833,0)
	for side:float in [-1.,1.]:
		var previous := nose
		var last := tail
		var widths := [.128,.286,.567,.798,.924,1.]
		var dyes := [PAINT,RED,CANVAS if side>0 else IRON,PAINT,RED,IRON]
		for i in widths.size():
			var f:float = widths[i]
			var front := nose.lerp(Vector3(-.341,.731,1.175*side),f)
			var back := tail.lerp(Vector3(-.658,.652,1.175*side),f)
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
			p.quad(d,c,back if side>0 else last,last if side>0 else back,dyes[i])
			if i in [2,3]:
				var u := (c-d)*.254
				var v := (last-leading if side<0 else back-seam)*.49
				var at := d.lerp(c,.16)+Vector3.UP*.006+v*.27
				if i==2:
					p.quad(at,at+u,at+u+v*.8,at+v*.8,STEEL if side<0 else IRON)
					p.quad(at+u*.04,at+u*.092,at+u*.092+v*.8,at+u*.04+v*.8,PAINT)
				else: Shop.wear(p,at,u,v,STEEL)
			# Terminate both struts at the fabric seam, including the
			# sag of this gore, so the rear stay never crosses the sail.
			if i==2:
				_bar(front,Vector3(.147,.164,.119*side),.014,IRON)
				_bar(Vector3(-.231,.331,.099*side),back,.013,STEEL)
			previous = front
			last = back
		_bar(nose,previous,.023,IRON)
		_bar(Vector3(.13,.15,.143*side),Vector3(.335,.083,.042*side),.027,IRON)
		_bar(Vector3(-.06,.446,.064*side),Vector3(.21,.274,.116*side),.036,CANVAS)
		_bar(Vector3(-.132,.212,.056*side),Vector3(.184,.129,.117*side),.041,IRON)
		_bar(Vector3(-.236,.156,.126*side),Vector3(-.236,.156,.216*side),.084,TAR,7)
	_bar(Vector3(-.326,.824,0),nose,.034,IRON)
	_bar(Vector3(-.262,.128,0),Vector3(.081,.867,0),.031,STEEL)
	_bar(Vector3(-.327,.139,0),Vector3(.371,.087,0),.038,TEAL)
	_box(-.111,.21,0,.263,.128,.236,GLASS)
	_bar(Vector3(-.132,.241,0),Vector3(-.041,.442,0),.098,RUST,6)
	_bar(Vector3(.007,.446,0),Vector3(.007,.587,0),.079,AMBER,7)
	_box(.077,.511,0,.05,.057,.147,GLASS)
	_box(-.336,.376,0,.224,.198,.222,IRON)
	_box(-.36,.481,0,.133,.061,.199,STEEL)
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
	_box(-.277,.269,0,1.324,.284,.652,IRON)
	for side:float in [-1.,1.]:
		_box(-.251,.178,.394*side,.98,.316,.217,TAR)
		for i in 4:
			var x := -.762+.332*i
			var a := Vector3(x,.179,.392*side)
			var z := Vector3.BACK*side
			if i in [0,3]: _bar(a-.111*z,a+.107*z,.18,TAR,10)
			_bar(a+.107*z,a+.128*z,.117,STEEL,8)
			_bar(a+.128*z,a+.133*z,.059,IRON,5)
		_box(-.28,.377,.401*side,1.223,.093,.266,ochre)
		_box(-.351,.425,.405*side,.345,.017,.173,oxide)
		for i in 4:
			_box(-.102+i*.093,.426,.407*side,.041,.021,.186,IRON,.34)
		_box(.294,.394,.402*side,.081,.058,.144,LAMP)
		Shop.wear(p,Vector3(-.838,.425,.426*side),Vector3(.161*side,0,0),Vector3(0,0,-.107*side),RUST)
	_box(-.694,.424,0,.463,.284,.619,oxide)
	_box(-.676,.562,-.024,.367,.045,.479,IRON)
	for i in 4: _box(-.818+.089*i,.591,-.023,.044,.022,.419,STEEL)
	_box(-.942,.315,.088,.056,.184,.385,TAR)
	_box(-.976,.359,.093,.039,.042,.208,RED)
	_box(-.201,.471,.181,.479,.192,.349,GLASS)
	_box(-.219,.568,.184,.549,.085,.412,ochre)
	_box(-.376,.497,.346,.158,.112,.031,oxide)
	_box(-.172,.615,.16,.358,.021,.109,PAINT)
	_box(-.131,.475,-.177,.493,.194,.281,oxide)
	_bar(Vector3(.041,.327,0),Vector3(.424,.327,0),.288,IRON,10)
	_bar(Vector3(.328,.327,0),Vector3(.418,.327,0),.306,ochre,10)
	Shop.wear(p,Vector3(.044,.612,.374),Vector3(-.163,0,0),Vector3(0,0,-.15),RUST)
	# A steel cone with two segmented screw flights and breaker blocks.
	# Their outer edges fall toward the centre as they approach the nose.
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
