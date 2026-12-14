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
const RED := Color("c55831")
const CANVAS := Color("b2a27b")
const PAINT := Color("ede1bd")
const AMBER := Color("edb347")
const LAMP := Color("fff4ce")
const TEAL := Color("398682")
const GLASS := Color("273536")
var cache := {}
var p:Batch

class Drive extends Node3D:
	var front:MeshInstance3D
	var rear:MeshInstance3D
	var radius:float

	func part(data:Dictionary,label:String,x:=0.0,y:=0.0) -> MeshInstance3D:
		var mesh := MeshInstance3D.new()
		mesh.name = label
		mesh.mesh = data.mesh
		mesh.material_override = data.paint
		mesh.position = Vector3(x,y,0)
		add_child(mesh)
		return mesh

	func advance(metres:float,_time:float):
		var angle := -metres/radius
		front.rotation.z = angle
		rear.rotation.z = angle

func owns(key:String) -> bool:
	return key in ["bike","hauler"]

func make(key:String) -> Drive:
	if not cache.has(key):
		p = Batch.new()
		var bike := key=="bike"
		if bike: _runner()
		else: _bowser()
		var r := .178 if bike else .208
		cache[key] = {
			"shell":Shop._batch(p), "tyres":_tyres(r,bike),
			"front":.39 if bike else .664, "back":-.367 if bike else -.644,
			"radius":r}
		p = null
	var d:Dictionary = cache[key]
	var vehicle := Drive.new()
	vehicle.name = key.capitalize()
	vehicle.radius = d.radius
	vehicle.part(d.shell,"Paint")
	vehicle.front = vehicle.part(d.tyres,"Front",d.front,d.radius)
	vehicle.rear = vehicle.part(d.tyres,"Rear",d.back,d.radius)
	return vehicle

static func _tyres(r:float,bike:bool) -> Dictionary:
	var t := Batch.new()
	if bike:
		Shop._tube(t,Vector3(0,0,-.066),Vector3(0,0,.066),r,TAR,12)
	for side in [-1.0,1.0]:
		var out:Vector3 = Vector3.BACK*side
		var edge := out*(.066 if bike else .44)
		if not bike: Shop._tube(t,edge-out*.182,edge,r,TAR,12)
		Shop._tube(t,edge,edge+out*.008,r*.687,TYRE,10)
		Shop._tube(t,edge,edge+out*.013,r*.466,STEEL,8)
		Shop._tube(t,edge,edge+out*.021,r*.237,IRON,6)
		t.box(Vector3(.05,.04,0)+edge+out*.019,Vector3(.032,.034,.014),PAINT)
	return Shop._batch(t)

func _box(x:float,y:float,z:float,l:float,h:float,w:float,c:Color,yaw:=0.):
	p.box(Vector3(x,y,z),Vector3(l,h,w),c,yaw)

func _bar(a:Vector3,b:Vector3,r:float,c:Color,n:=5):
	Shop._tube(p,a,b,r,c,n)

func _runner():
	# Single-cylinder courier with a pair of canvas panniers and a
	# replacement fork. Lean arms keep the silhouette open at the tank.
	_box(-.12,.329,0,.55,.111,.175,IRON)
	_box(.026,.222,0,.234,.21,.215,TYRE)
	_box(-.155,.41,0,.32,.084,.227,TAR)
	_bar(Vector3(.089,.378,0),Vector3(.168,.456,0),.138,RED,7)
	_bar(Vector3(.25,.531,-.21),Vector3(.25,.531,.21),.023,IRON)
	_bar(Vector3(.266,.471,0),Vector3(.388,.471,0),.098,STEEL,8)
	_bar(Vector3(.384,.471,0),Vector3(.402,.471,0),.074,LAMP,8)
	_box(.42,.364,0,.251,.038,.148,AMBER)
	_box(-.434,.375,0,.048,.076,.115,RED)
	for side:float in [-1.,1.]:
		_bar(Vector3(-.369,.177,.085*side),Vector3(.02,.245,.083*side),.026,STEEL)
		_bar(Vector3(.391,.18,.083*side),Vector3(.233,.531,.093*side),.024,STEEL)
		_box(-.286,.332,.149*side,.218,.194,.122,CANVAS if side>0 else IRON)
		_box(-.327,.336,.15*side,.039,.209,.128,TYRE)
		_bar(Vector3(-.113,.464,.081*side),Vector3(.085,.344,.148*side),.063,IRON)
		_bar(Vector3(.078,.35,.144*side),Vector3(-.052,.193,.147*side),.052,TAR)
		_bar(Vector3(.058,.657,.108*side),Vector3(.126,.523,.207*side),.054,RUST)
		_bar(Vector3(.126,.523,.207*side),Vector3(.252,.531,.19*side),.048,AMBER)
		_box(.25,.533,.192*side,.069,.068,.077,TAR)
	_bar(Vector3(-.418,.202,.169),Vector3(.037,.13,.153),.044,STEEL)
	_bar(Vector3(-.118,.432,0),Vector3(.071,.66,0),.14,AMBER,7)
	_bar(Vector3(-.064,.494,0),Vector3(-.023,.543,0),.146,PAINT,7)
	_box(-.121,.609,0,.088,.192,.174,IRON)
	_bar(Vector3(.131,.657,0),Vector3(.131,.859,0),.121,PAINT,8)
	_box(.219,.754,0,.096,.086,.215,GLASS)
	_box(.183,.847,0,.199,.03,.212,PAINT)
	_box(.133,.862,0,.167,.016,.045,RED)

func _bowser():
	# Off-white tank with an enamel water band, split hoops, a walkway
	# and fill hatch. The hose runs down only the service side.
	_box(0,.291,0,1.873,.193,.598,TAR)
	_box(-.27,.424,0,1.351,.091,.81,IRON)
	_bar(Vector3(-.908,.762,0),Vector3(.28,.762,0),.361,PAINT,12)
	_bar(Vector3(-.49,.762,0),Vector3(-.161,.762,0),.37,TEAL,12)
	for x:float in [-.792,.126]:
		_bar(Vector3(x,.762,0),Vector3(x+.066,.762,0),.376,IRON,12)
		_box(x,1.137,0,.094,.035,.136,STEEL)
	for s:float in [-1.,1.]:
		_box(-.321,.53,s*.354,1.193,.062,.103,STEEL)
		_box(-.013,.319,s*.362,.471,.209,.111,IRON)
		for x:float in [-.777,.118]:
			_box(x,.543,s*.413,.071,.052,.021,AMBER)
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
	_box(.875,.829,0,.059,.242,.042,IRON)
	_box(.936,.548,0,.037,.226,.442,TAR)
	for i in 3:
		_box(.958,.489+.061*i,0,.018,.018,.425,STEEL)
	_box(.932,.338,0,.127,.113,.883,STEEL)
	for s:float in [-1.,1.]:
		_box(.421,.791,.382*s,.125,.318,.06,RUST)
		_box(.822,.821,.382*s,.044,.23,.045,RED)
		_box(.632,.559,.421*s,.39,.134,.039,RUST if s>0 else STEEL)
		_box(.568,.599,.445*s,.203,.039,.019,PAINT)
		_box(.917,.53,.319*s,.085,.103,.12,LAMP)
		_box(.772,1.05,.322*s,.072,.079,.07,AMBER)
	_bar(Vector3(.306,.558,.37),Vector3(.306,1.191,.37),.051,IRON)
	_bar(Vector3(.306,1.174,.37),Vector3(.306,1.205,.37),.038,TAR)
