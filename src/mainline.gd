extends RefCounted
## Block 04. The route marker and six-wheel pump truck carry the same
## pressure flange and two-tone waterline as the depot's stamped seal.
const P = preload("res://src/props.gd")
const Steel = preload("res://src/fittings.gd")
const INK := Color("1d1b24")
const TIRE := Color("2b2a32")
const IRON := Color("49404a")
const CHROME := Color("baad98")
const WHITE := Color("fff0ca")
const GOLD := Color("ffad29")
const ORANGE := Color("ff8337")
const COPPER := Color("c36335")
const FIRE := Color("e3422b")
const OXIDE := Color("8f2e26")
const TEAL := Color("187978")
const PETROL := Color("123e4a")
const MINT := Color("7de4d8")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
static var _shells := {}
static var _paint:Material

static func spawn(key:String,container:Node) -> Node3D:
	if not _shells.has(key):
		var p := P.new()
		if key=="boss":
			_chassis(p)
			_cab(p)
			_pump(p)
		else:
			_marker(p)
		for i in p.colors.size():
			p.colors[i] = p.colors[i].srgb_to_linear()
		var batch := p.mesh()
		_shells[key] = batch.mesh
		_paint = batch.material_override
		batch.free()
	var rig := Node3D.new()
	rig.name = "PumpTruck" if key=="boss" else "MainMarker"
	var shell := MeshInstance3D.new()
	shell.name = "Paint"
	shell.mesh = _shells[key]
	shell.material_override = _paint
	rig.add_child(shell)
	container.add_child(rig)
	return rig

# Face local +Z on the road sign and +X on the radiator.
static func _seal(p:P,center:Vector3,normal:Vector3,r:float):
	var right := Y.cross(normal)
	Steel._shaft(p,center,center+normal*r*.125,r,ORANGE,-1,8)
	center += normal*r*.136
	Steel._shaft(p,center-normal*.018,center,r*.751,INK,-1,16)
	for i in 6:
		var a := TAU*i/6
		var pin := center+(right*sin(a)+Y*cos(a))*r*.859
		Steel._shaft(p,pin-normal*.015,pin,r*.063,IRON,-1,6)
	var face := center+normal*r*.036
	var u := right*r
	var v := Y*r
	p.triangle(face+v*.62,face+u*.389+v*.095,face-u*.389+v*.095,WHITE)
	p.quad(face-u*.389+v*.095,face+u*.389+v*.095,face+u*.472-v*.071,face-u*.472-v*.071,WHITE)
	p.quad(face-u*.472-v*.158,face+u*.472-v*.158,face+u*.401-v*.35,face-u*.401-v*.35,MINT)
	p.quad(face-u*.401-v*.35,face+u*.401-v*.35,face+u*.21-v*.524,face-u*.21-v*.524,MINT)

static func _marker(p:P):
	# A shored pipe supports the enamel board. A cuff of paint marks the
	# isolation point at the base. Keep the footprint inside the old tires.
	var post := Vector3(-.427,0,0)
	Steel._drum(p,post-.04*Y,.291,.377,IRON,-1,8)
	Steel._drum(p,post+.251*Y,.133,.289,OXIDE,-1,8)
	Steel._drum(p,post+.356*Y,3.301,.086,COPPER,-1,8)
	for h in [.48,.661,1.53,2.397,3.561]:
		Steel._drum(p,post+Y*h,.111,.114,WHITE if h<1 else IRON)
	var upper := p.verts.size()
	Steel._brace(p,post+Y*1.148,Vector3(.31,1.874,0),.093,IRON)
	p.box(Vector3(0,2.245,.092),Vector3(1.566,.976,.146),PETROL)
	p.box(Vector3(0,2.245,.166),Vector3(1.49,.892,.026),WHITE)
	p.box(Vector3(0,2.245,.193),Vector3(1.424,.816,.034),TEAL)
	_seal(p,Vector3(-.316,2.247,.224),Z,.321)
	# Open-topped 4 and square zero echo the stencilled yard entrance.
	for block in [[.098,.0,.068,.482],[.291,.0,.068,.482],[.194,.208,.176,.066],
			[.194,-.208,.176,.066],[.573,.0,.073,.482],[.403,.095,.069,.279],[.509,-.036,.284,.069]]:
		p.box(Vector3(block[0],2.244+block[1],.218),Vector3(block[2],block[3],.019),WHITE)
	for side in [-1.,1.]:
		for row in [-1.,1.]:
			var stud := Vector3(.687*side,2.245+row*.388,.214)
			Steel._shaft(p,stud,stud+.022*Z,.029,IRON,-1,6)
	# A faded red distance strip sits below the sign.
	p.box(Vector3(0,1.864,.228),Vector3(1.276,.087,.023),FIRE)
	for i in 3:
		var a := Vector3(.367+.087*i,1.832,.242)
		Steel._brace(p,a,a+.053*X+.06*Y,.034,WHITE)
	for i in range(upper,p.verts.size()):
		p.verts[i].y += .864

static func _chassis(p:P):
	p.box(Vector3(-.031,.418,0),Vector3(2.406,.272,.997),TIRE)
	p.box(Vector3(-.036,.576,0),Vector3(2.406,.152,1.093),OXIDE)
	for side in [-1.,1.]:
		var z:Vector3 = Z*side
		for x in [-.911,-.264,.806]:
			var hub := Vector3(x,.298,0)
			Steel._shaft(p,hub+z*.398,hub+z*.681,.302,INK,-1,12)
			Steel._shaft(p,hub+z*.675,hub+z*.701,.237,TIRE,-1,12)
			Steel._shaft(p,hub+z*.699,hub+z*.711,.166,CHROME,-1,10)
			Steel._shaft(p,hub+z*.711,hub+z*.729,.118,OXIDE)
			Steel._shaft(p,hub+z*.73,hub+z*.748,.062,WHITE,-1,6)
			for lug in 12:
				var grip := hub+Y.rotated(Z,lug*TAU/12)*.288
				Steel._brace(p,grip+.428*z,grip+.667*z,.042,IRON)
		p.box(Vector3(-.568,.638,.549*side),Vector3(1.369,.085,.317),IRON)
		p.box(Vector3(.781,.632,.581*side),Vector3(.853,.094,.231),FIRE)
		# Perforated steps between the axles.
		p.box(Vector3(.252,.408,.565*side),Vector3(.376,.36,.173),IRON)
		for j in 2:
			p.box(Vector3(.252,.265+.176*j,.648*side),Vector3(.354,.037,.142),CHROME)
		p.box(Vector3(-1.218,.492,.469*side),Vector3(.071,.109,.182),FIRE)

static func _cab(p:P):
	# Tall cab-over with a split screen, forward visor and cream racing stripe.
	p.box(Vector3(.684,.802,0),Vector3(.804,.324,1.081),FIRE)
	p.box(Vector3(.68,1.095,0),Vector3(.768,.304,1.012),PETROL)
	p.box(Vector3(.657,1.279,0),Vector3(.849,.111,1.128),FIRE)
	p.box(Vector3(.709,1.339,0),Vector3(.722,.024,.148),WHITE)
	p.box(Vector3(1.099,1.255,0),Vector3(.124,.069,1.151),OXIDE)
	p.box(Vector3(1.088,1.11,0),Vector3(.057,.306,.053),IRON)
	for side in [-1.,1.]:
		var z:Vector3 = Z*side
		for x in [.33,1.027]:
			p.box(Vector3(x,1.109,.501*side),Vector3(.088,.323,.063),OXIDE)
		p.box(Vector3(.686,.91,.542*side),Vector3(.794,.073,.018),WHITE)
		p.box(Vector3(.436,.85,.553*side),Vector3(.117,.034,.024),INK)
		# Reflected sky across the top of the quarter light.
		var glass := Vector3(1.067,1.199,.24*side)
		p.triangle(glass+.188*Z,glass-.15*Z,glass+.188*Z-.079*Y,Color("39747d"))
		# Wiper and door mirror.
		var hinge := Vector3(1.075,.976,.24*side+.084)
		Steel._brace(p,hinge,hinge-.185*Z+Y*.047,.017,IRON)
		Steel._brace(p,hinge-.287*Z+Y*.053,hinge-.087*Z+Y*.039,.017,INK)
		var mirror := Vector3(1.009,1.133,.658*side)
		Steel._shaft(p,mirror-.164*z,mirror,.021,IRON)
		p.box(mirror,Vector3(.066,.141,.081),IRON)
		p.box(mirror+.035*X,Vector3(.023,.112,.061),CHROME)
		# Amber roof lamps sit on their own steel saddles.
		var roof := Vector3(.694,1.343,.419*side)
		Steel._drum(p,roof,.034,.091,IRON)
		Steel._drum(p,roof+.034*Y,.071,.066,GOLD,.055)
	# The heavy crash bar is also the point at which the main couples up.
	p.box(Vector3(1.194,.419,0),Vector3(.194,.33,1.413),IRON)
	p.box(Vector3(1.191,.287,0),Vector3(.226,.078,1.372),TIRE)
	p.box(Vector3(1.299,.331,-.522),Vector3(.016,.021,.149),CHROME)
	p.box(Vector3(1.261,.524,0),Vector3(.108,.088,1.391),CHROME)
	p.box(Vector3(1.129,.766,0),Vector3(.11,.431,.746),TIRE)
	for i in 8:
		p.box(Vector3(1.194,.771,.089*i-.312),Vector3(.04,.387,.032),CHROME)
	_seal(p,Vector3(1.22,.775,0),X,.148)
	for side in [-1.,1.]:
		var headlamp := Vector3(1.106,.781,.465*side)
		p.box(headlamp,Vector3(.193,.236,.214),TIRE)
		p.box(headlamp+X*.101,Vector3(.039,.163,.187),WHITE)
		p.box(headlamp+X*.125,Vector3(.016,.019,.192),IRON)
		p.box(headlamp-.156*Y,Vector3(.175,.05,.186),GOLD)
		var port := Vector3(1.284,.411,.416*side)
		Steel._shaft(p,port,port+.048*X,.106,OXIDE)
		Steel._shaft(p,port+.05*X,port+.082*X,.071,COPPER)
		Steel._shaft(p,port+.081*X,port+.087*X,.049,INK)
		Steel._shaft(p,port+.082*X,port+.102*X,.03,CHROME,-1,6)
		for h in [.365,.47]:
			var bolt := Vector3(1.293,h,.603*side)
			Steel._shaft(p,bolt,bolt+.024*X,.019,CHROME,-1,6)
		for j in 3:
			var a := Vector3(1.297,.323,side*(.047+j*.092))
			Steel._brace(p,a,a+Vector3(0,.13,.067*side),.041,GOLD)

static func _pump(p:P):
	# A recycled depot barrel, bound by two steel straps. Keep the outer
	# shoulders clear for the four active salvage plates on the live truck.
	var tank := Vector3(-.502,1.089,0)
	Steel._shaft(p,tank-.622*X,tank+.616*X,.477,TEAL,-1,12)
	Steel._shaft(p,tank-.712*X,tank-.621*X,.338,PETROL,.477,12)
	Steel._shaft(p,tank+.616*X,tank+.728*X,.477,CHROME,.276,12)
	for x in [-.528,.513]:
		var band:Vector3 = tank+x*X
		Steel._shaft(p,band-.063*X,band+.063*X,.494,WHITE,-1,12)
		Steel._shaft(p,band-.027*X,band+.027*X,.509,COPPER,-1,12)
	var lid := tank+.449*Y
	Steel._drum(p,lid,.067,.235,IRON,-1,10)
	Steel._drum(p,lid+.067*Y,.073,.19,FIRE,-1,10)
	Steel._drum(p,lid+.14*Y,.028,.117,CHROME,-1,8)
	Steel._shaft(p,tank+.724*X,tank+.737*X,.214,PETROL,-1,12)
	Steel._shaft(p,tank+.738*X,tank+.751*X,.155,COPPER,-1,10)
	# A rigid manifold reaches over the saddle. Two elbows bring it down
	# along the outside of the tank to the shutoff wheel.
	var high := Vector3(-.073,1.729,0)
	Steel._shaft(p,high-.273*Y,high,.061,IRON)
	Steel._shaft(p,high-.073*Y,high+.047*Y,.088,COPPER)
	Steel._shaft(p,high,high+.334*X,.063,COPPER)
	Steel._shaft(p,high+.216*X,high+.281*X,.091,IRON)
	var bend := high+.334*X
	var elbow := bend-.448*Z
	Steel._shaft(p,bend,elbow,.059,COPPER)
	Steel._shaft(p,bend+.049*Z,bend-.086*Z,.081,CHROME)
	Steel._shaft(p,bend-.166*Z,bend-.217*Z,.079,IRON)
	Steel._shaft(p,elbow,elbow-.307*Y,.059,COPPER)
	Steel._shaft(p,elbow+.049*Y,elbow-.069*Y,.078,OXIDE)
	for side in [-1.,1.]:
		var z:Vector3 = Z*side
		var origin := tank+.541*z-.206*Y
		Steel._shaft(p,origin-.668*X,origin+.644*X,.062,COPPER)
		for x in [-.536,.515]:
			var collar:Vector3 = origin+x*X
			Steel._shaft(p,collar-.057*X,collar+.057*X,.091,CHROME)
		# Side valve, the same red handwheel as the Spillway.
		var valve := origin-.237*X
		Steel._shaft(p,valve-.043*z,valve+.158*z,.055,OXIDE)
		valve += .151*z
		Steel._rim(p,valve,z,.151,.033,FIRE)
		for j in 3:
			Steel._brace(p,valve,valve+.151*Y.rotated(z,TAU*j/3),.028,FIRE)
		# Twin vertical risers bend back into the tank.
		var start := Vector3(.197,.697,.513*side)
		var top := start+.793*Y
		Steel._shaft(p,start,top,.077,IRON)
		Steel._shaft(p,start+.429*Y,start+.716*Y,.098,CHROME)
		Steel._shaft(p,top-.032*Y,top-.155*X-.152*z,.079,COPPER)
		Steel._shaft(p,top-.155*X-.152*z,top-.438*X-.152*z,.079,COPPER)
		Steel._shaft(p,top-.438*X-.152*z,top-.438*X-.152*z-.236*Y,.079,COPPER)
