extends RefCounted
const Ticket = preload("res://src/dispatch.gd")
## Block 01. The Union numbers the stops. The Haul Board issues the trucks.
const P = preload("res://src/props.gd")
const Shop = preload("res://src/buggy.gd")
const DULL := Color("847767")
const IVORY := Color("d2bb96")
const RUST := Color("77412b")
const Steel = preload("res://src/fittings.gd")
const INK := Color("1f2122")
const TIRE := Color("302f2c")
const IRON := Color("4e4a43")
const CHROME := Color("ab9b81")
const WHITE := Color("fff0ca")
const GOLD := Color("de9d44")
const COPPER := Color("a86438")
const FIRE := Color("ac4230")
const OXIDE := Color("773729")
const TEAL := Color("386d68")
const PETROL := Color("263b3c")
const WATERLINE := Color("779e91")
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
			_repair(p)
			Works.form(p,Works.BOSS_SIZE)
		else:
			_marker(p)
		for i in p.colors.size():
			p.colors[i] = p.colors[i].srgb_to_linear()
		var batch := p.mesh(true)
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

# Screened paint directly on the enamel sign. A stencil bridge splits
# the two colours. Two torn edges leave the undercoat showing through.
static func _station_mark(p:P):
	var c:=Vector3(-.305,2.235,.213)
	var u:=X*.192
	var v:=Y*.192
	p.triangle(c+v,c+u*.71,c-u*.71,IVORY)
	p.quad(c-u*.668-v*.156,c+u*.668-v*.156,c+u*.396-v*.766,c-u*.396-v*.766,WATERLINE)
	Shop.wear(p,c+u*.53+v*.112+Z*.002,-u*.49,v*.182,TEAL)
	Shop.wear(p,c-u*.593-v*.281+Z*.002,u*.431,-v*.112,PETROL)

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
	p.box(Vector3(0,2.245,.166),Vector3(1.49,.892,.026),IVORY)
	p.box(Vector3(0,2.245,.193),Vector3(1.424,.816,.034),TEAL)
	_station_mark(p)
	# Slab-footed 1 and square zero echo the stencilled yard entrance.
	for block in [[.098,.0,.068,.482],[.291,.0,.068,.482],[.194,.208,.176,.066],
			[.194,-.208,.176,.066],[.51,.0,.073,.482],[.454,.204,.142,.074],[.51,-.208,.246,.066]]:
		p.box(Vector3(block[0],2.244+block[1],.218),Vector3(block[2],block[3],.019),IVORY)
	for side in [-1.,1.]:
		for row in [-1.,1.]:
			var stud := Vector3(.687*side,2.245+row*.388,.214)
			Shop.disk(p,stud+.013*Z,Z,.029,IRON,6)
	Shop.wear(p,Vector3(.63,2.661,.212),-X*.286,-Y*.159,COPPER)
	Shop.wear(p,Vector3(-.69,2.015,.212),X*.211,Y*.047,RUST)
	Shop.wear(p,Vector3(.592,2.661,.213),-X*.096,-Y*.218,IRON)
	Shop.wear(p,Vector3(-.68,2.655,.212),X*.144,-Y*.113,DULL)
	# A faded red distance strip sits below the sign.
	p.box(Vector3(0,1.864,.228),Vector3(1.276,.087,.023),FIRE)
	for i in 3:
		var a := Vector3(.367+.087*i,1.832,.242)
		Steel._brace(p,a,a+.053*X+.06*Y,.034,IVORY)
	# A bent channel beneath the face, two steel ears and a displaced
	# bracket on the downhill corner. The sockets share the board's tilt.
	for x in [-.603,.471]:
		var tab:=Vector3(x,1.767,.092)
		p.box(tab,Vector3(.077,.269,.184),OXIDE)
		Shop.disk(p,tab+Z*.096,Z,.034,CHROME,6)
	Steel._brace(p,Vector3(-.72,1.748,.102),Vector3(.571,1.744,.104),.069,IRON)
	Steel._brace(p,Vector3(.567,1.744,.104),Vector3(.768,1.695,.108),.059,COPPER)
	for i in range(upper,p.verts.size()):
		p.verts[i].y -= (p.verts[i].x+.427)*.041
		p.verts[i].y += .864

const Works = preload("res://src/coachwork.gd")

static func _chassis(p:P):
	p.box(Vector3(-.031,.418,0),Vector3(2.406,.272,.997),TIRE)
	p.box(Vector3(-.036,.576,0),Vector3(2.406,.152,1.093),OXIDE)
	for side in [-1.,1.]:
		var z:Vector3 = Z*side
		for x in [-.911,-.264,.806]:
			var hub := Vector3(x,.298,0)
			# The axle keeps round sidewalls after the cabinet is fitted.
			var start:=p.verts.size()
			Works.wheel(p,hub,side,.291,.394,.681,DULL,17)
			Shop.disk(p,hub+z*.699,z,.087,OXIDE,10)
			Shop.disk(p,hub+z*.713,z,.054,CHROME,8)
			for bolt in 6:
				var pin:=hub+z*.702+Y.rotated(z,TAU*bolt/6.)*.067
				Shop.disk(p,pin,z,.009,DULL,4)
			for lug in 16:
				var n:=Y.rotated(z,lug*TAU/16)
				var tread:=z.cross(n)
				var ridge:=hub+n*.292+z*.541
				for arm:float in [-1.,1.]:
					var outer:=ridge+z*.136*arm-tread*.039
					var width:=tread*.019
					p.quad(ridge-width,outer-width,outer+width,ridge+width,Color("45413d"))
			Works.arch(p,hub+z*.695,.329,side,OXIDE)
			Works.turning_radius(p,start,hub,Works.BOSS_SIZE.y)
		p.box(Vector3(-.568,.638,.549*side),Vector3(1.369,.085,.317),IRON)
		p.box(Vector3(.781,.632,.581*side),Vector3(.853,.094,.231),FIRE)
		# Perforated steps between the axles.
		p.box(Vector3(.252,.408,.565*side),Vector3(.376,.36,.173),IRON)
		for j in 2:
			p.box(Vector3(.252,.265+.176*j,.648*side),Vector3(.354,.037,.142),CHROME)
		p.box(Vector3(-1.218,.492,.469*side),Vector3(.071,.109,.182),FIRE)

static func _cab(p:P):
	# Tall cab-over with a split screen, forward visor and faded depot stripe.
	Works.press(p,Vector3(.684,.802,0),Vector3(.804,.324,1.081),FIRE,.034)
	Works.screen(p,Vector3(.697,1.095,0),Vector3(.755,.304,1.045),.103,OXIDE)
	Works.press(p,Vector3(.657,1.279,0),Vector3(.849,.111,1.128),FIRE,.032)
	Ticket.ticket(p,Vector3(.655,1.344,.259),X*.25,Z*.164,0)
	for i in 2:
		for side:float in [-1.,1.]:
			var pin:=Vector3(-.73+.478*i,1.423,.449*side)
			Steel._shaft(p,pin-X*.182,pin+X*.182,.038,IRON,-1,5)
			Shop.wear(p,pin+Y*.04-X*.103,X*.086,Z*.037,RUST)
	p.box(Vector3(1.099,1.255,0),Vector3(.124,.069,1.151),OXIDE)
	Steel._brace(p,Vector3(1.073,.967,0),Vector3(.989,1.22,0),.032,IRON)
	# A stamped air intake occupies the offside half of the cab roof.
	Works.press(p,Vector3(.524,1.367,-.107),Vector3(.286,.078,.289),OXIDE,.018)
	for i in 6:
		p.box(Vector3(.426+.039*i,1.405,-.107),Vector3(.022,.017,.204),RUST)
	for i in 5:
		p.box(Vector3(1.017,1.356,.223*i-.446),Vector3(.041,.035,.063),GOLD)
	for side in [-1.,1.]:
		var z:Vector3 = Z*side
		for x in [.352,.518]:
			p.box(Vector3(x,1.109,.501*side),Vector3(.048,.287,.037),OXIDE)
		p.box(Vector3(.686,.91,.542*side),Vector3(.731,.049,.018),IVORY)
		p.box(Vector3(.436,.85,.553*side),Vector3(.117,.034,.024),INK)
		Steel._brace(p,Vector3(1.034,.951,.507*side),Vector3(.945,1.224,.49*side),.043,OXIDE)
		# Wipers follow the slope of the screen.
		var hinge := Vector3(1.078,.966,.24*side+.084)
		Steel._brace(p,hinge,hinge-.185*Z+Y*.047-X*.016,.013,IRON)
		Steel._brace(p,hinge-.287*Z+Y*.053-X*.018,hinge-.087*Z+Y*.039-X*.013,.016,INK)
		var mirror := Vector3(1.009,1.133,.658*side)
		Steel._shaft(p,mirror-.164*z,mirror,.021,IRON)
		p.box(mirror,Vector3(.066,.141,.081),IRON)
		p.box(mirror+.035*X,Vector3(.023,.112,.061),CHROME)
		# Amber roof lamps sit on their own steel saddles.
		var roof := Vector3(.694,1.343,.419*side)
		Steel._drum(p,roof,.034,.091,IRON)
		Steel._drum(p,roof+.034*Y,.071,.066,GOLD,.055)
	# The heavy crash bar is also the point at which the main couples up.
	Works.press(p,Vector3(1.194,.419,0),Vector3(.194,.33,1.413),IRON,.026)
	p.box(Vector3(1.191,.287,0),Vector3(.226,.078,1.372),TIRE)
	p.box(Vector3(1.299,.331,-.522),Vector3(.016,.021,.149),CHROME)
	p.box(Vector3(1.261,.524,0),Vector3(.108,.088,1.391),CHROME)
	p.box(Vector3(1.129,.766,0),Vector3(.11,.431,.746),TIRE)
	for i in 8:
		p.box(Vector3(1.194,.771,.089*i-.312),Vector3(.04,.387,.032),CHROME if i!=6 else DULL)
	# Clip the inspector's ticket over the centre pair of grille bars.
	p.box(Vector3(1.223,.775,0),Vector3(.02,.182,.327),OXIDE)
	Ticket.ticket(p,Vector3(1.235,.775,0),Z*.146,Y*.078,0)
	for z in [-.154,.154]:Shop.disk(p,Vector3(1.236,.775,z),X,.009,IRON,6)
	for side in [-1.,1.]:
		var headlamp := Vector3(1.106,.781,.465*side)
		p.box(headlamp,Vector3(.193,.236,.214),TIRE)
		p.box(headlamp+X*.101,Vector3(.039,.163,.187),IVORY)
		p.box(headlamp+X*.125,Vector3(.016,.019,.192),IRON)
		p.box(headlamp-.156*Y,Vector3(.175,.05,.186),GOLD)
		var port := Vector3(1.284,.411,.416*side)
		Steel._shaft(p,port,port+.048*X,.106,OXIDE)
		Steel._shaft(p,port+.05*X,port+.082*X,.071,COPPER)
		Steel._shaft(p,port+.081*X,port+.087*X,.049,INK)
		Steel._shaft(p,port+.082*X,port+.102*X,.03,CHROME,-1,6)
		for h in [.365,.47]:
			var bolt := Vector3(1.293,h,.603*side)
			Shop.disk(p,bolt+.024*X,X,.019,CHROME,6)
		for j in 3:
			var a := Vector3(1.297,.323,side*(.047+j*.092))
			Steel._brace(p,a,a+Vector3(0,.13,.067*side),.041,GOLD)

# Fleet serial 01-47, stamped through a cut steel plate. The same
# stencil goes on the front coupling rail and the two cab doors.
static func _serial(p:P,at:Vector3,normal:Vector3,height:float,paint:Color):
	var u := Y.cross(normal)*height
	var v := Y*height
	for cell in [
		[-1.45,0.,.15,1.],[-1.,0.,.15,1.],[-1.225,.427,.39,.146],[-1.225,-.427,.39,.146],
		[-.568,0.,.154,1.],[-.679,.424,.14,.152],[-.57,-.425,.412,.15],[-.02,.018,.343,.159],
		[.626,0.,.154,1.],[.426,.011,.312,.159],[.241,.25,.143,.5],
		[1.191,.424,.562,.152],[1.405,-.028,.155,.937],[1.291,.025,.119,.152]]:
		var a:Vector3 = at+u*cell[0]+v*cell[1]
		var x:Vector3 = u*cell[2]*.5
		var y:Vector3 = v*cell[3]*.5
		p.quad(a+x-y,a-x-y,a-x+y,a+x+y,paint)

static func _repair(p:P):
	# Stainless patch across the cracked visor. Four rivets and an
	# irregular lower lip are just visible in the roadside close-up.
	p.box(Vector3(1.164,1.262,.32),Vector3(.017,.062,.248),IRON)
	p.box(Vector3(1.172,1.264,.315),Vector3(.014,.049,.233),DULL)
	for z in [.222,.408]:
		for y in [1.25,1.277]:
			Shop.disk(p,Vector3(1.181,y,z),X,.008,INK,5)
	p.box(Vector3(1.104,1.252,-.345),Vector3(.117,.018,.25),RUST)
	Shop.wear(p,Vector3(1.164,1.288,.089),-Z*.167,-Y*.059,IRON)
	Shop.wear(p,Vector3(1.165,1.289,-.388),-Z*.179,-Y*.057,DULL)
	Shop.wear(p,Vector3(1.166,1.226,.542),Z*.05,Y*.047,COPPER)
	Shop.wear(p,Vector3(1.083,1.337,.479),-X*.25,-Z*.077,RUST)
	for side:float in [-1.,1.]:
		var door := Vector3(.695,.767,.555*side)
		_serial(p,door,Z*side,.114,IVORY)
		Shop.wear(p,Vector3(.786,.935,.552*side),X*.219*side,-Y*.051,COPPER)
		Shop.wear(p,Vector3(.649,.935,.553*side),X*.163*side,-Y*.045,RUST)
		# The leading seam and latches of the removable door skins.
		p.box(Vector3(.416,.771,.544*side),Vector3(.022,.194,.016),OXIDE)
		for y in [.699,.816]:
			p.box(Vector3(.926,y,.552*side),Vector3(.058,.033,.029),DULL)
		var board := Vector3(.952,.621,.701*side)
		Shop.wear(p,board,X*.194*side,-Y*.035,IRON)
		Shop.wear(p,board-X*.489,X*.166*side,-Y*.023,COPPER)
		# The near corner of the mudguard has been pieced back together.
		p.box(Vector3(1.177,.639,.575*side),Vector3(.072,.096,.259),RUST)
		var fender := Vector3(1.215,.632,.571*side)
		for off in [-.074,.072]:
			Shop.disk(p,fender+Z*off,X,.012,DULL,6)
		Shop.wear(p,fender+Y*.047+Z*.118,-Z*.131,-Y*.07,IRON)
		# Wash marks beneath the light brackets and a row of grille pins.
		Shop.wear(p,Vector3(1.318,.567,.563*side),-Z*.147,-Y*.074,RUST)
		Shop.wear(p,Vector3(1.319,.483,.214*side),Z*.158,Y*.043,OXIDE)
		Shop.wear(p,Vector3(1.294,.301,.329*side),Z*.226,Y*.034,RUST)
		for j in 5:
			var h := Vector3(1.319,.513,.337*side)+Z*.025*j*side
			p.quad(h,h+Z*.017,h+Y*.009+Z*.024,h+Y*.011+Z*.006,IVORY)
	# A darker replacement headlamp and a riveted strap round the lens.
	var left := Vector3(1.229,.739,-.466)
	p.quad(left-Y*.038-Z*.091,left-Y*.038+Z*.091,left+Y*.031+Z*.091,left+Y*.031-Z*.091,GOLD)
	p.box(Vector3(1.226,.779,-.494),Vector3(.032,.215,.018),DULL)
	for z in [-.487,.488]:
		Shop.wear(p,Vector3(1.23,.861,z),-Z*.051,-Y*.05,COPPER)
	# Deep slots run the length of the grille. Silt builds up irregularly
	# between the bars and on the exposed bottom of the radiator.
	for j in 8:
		var z := .089*j-.312
		Shop.wear(p,Vector3(1.216,.578,z-.015),Z*(.018 if j%3 else .029),Y*(.057+.031*(j%4)),RUST)
		Shop.disk(p,Vector3(1.217,.949,z),X,.009,OXIDE,5)
	# A cast ID plate centred above the two couplers. Leave dark margins
	# so that the numeral stencil survives the reduced portrait scale.
	p.box(Vector3(1.322,.534,0),Vector3(.017,.105,.35),INK)
	p.box(Vector3(1.333,.536,0),Vector3(.012,.088,.327),IVORY)
	_serial(p,Vector3(1.342,.536,0),X,.073,INK)
	for z in [-.141,.141]:
		Shop.disk(p,Vector3(1.343,.536,z),X,.01,RUST,5)
	# Oil tracks below both sockets. One carries a short retaining cable.
	for s:float in [-1.,1.]:
		Shop.wear(p,Vector3(1.306,.308,.474*s),Z*.089,Y*.038,INK)
		Shop.wear(p,Vector3(1.302,.293,.391*s),-Z*.056,-Y*.044,OXIDE)
	Steel._brace(p,Vector3(1.36,.408,.434),Vector3(1.367,.308,.478),.015,INK)
	Steel._brace(p,Vector3(1.367,.308,.478),Vector3(1.338,.284,.544),.017,INK)
	Steel._brace(p,Vector3(1.338,.284,.544),Vector3(1.317,.355,.595),.017,INK)

static func _pump(p:P):
	# A recycled depot barrel, bound by two steel straps. Keep the outer
	# shoulders clear for the four active salvage plates on the live truck.
	var tank := Vector3(-.502,1.089,0)
	# A full-width pressure vessel. Smooth the cylinder independently of its
	# rolled ends and steel straps so it catches a single continuous highlight.
	var ring:=Steel._loop(tank-.621*X,X,.477,24)
	for station in [[-.301,TEAL],[.285,Color("377872")],[.616,TEAL]]:
		var next:=Steel._loop(tank+X*station[0],X,.477,24)
		var start:=p.verts.size()
		p.band(ring,next,station[1])
		for i in range(start,p.verts.size()):
			var radial:=p.verts[i]-tank
			p.normals[i]=Vector3(0,radial.y,radial.z).normalized()
		ring=next
	for side:float in [-1.,1.]:
		var shoulder:=tank+X*.617*side
		var tip:=shoulder+X*.106*side
		var cap:=Steel._loop(tip,X*side,.315,24)
		p.band(Steel._loop(shoulder,X*side,.477,24),cap,TEAL)
		p.cap(cap,PETROL)
	for x in [-.528,.513]:
		var band:Vector3 = tank+x*X
		p.band(Steel._loop(band-.049*X,X,.486,24),Steel._loop(band+.049*X,X,.486,24),IVORY)
		p.band(Steel._loop(band-.023*X,X,.491,24),Steel._loop(band+.023*X,X,.491,24),IRON)
	for side:float in [-1.,1.]:
		var edge := tank+.456*Y+.142*Z*side
		Shop.wear(p,edge+X*.47,-X*.317,Vector3(0,-.101,.175*side),COPPER)
		Shop.wear(p,edge-X*.275,-X*.159,Vector3(0,-.122,.211*side),IRON)
		# A driver's sight scale follows the facets of the barrel.
		for i in range(-3,4):
			var a:=i*PI/24.
			var normal:=Z*side*cos(a)+Y*sin(a)
			var tangent:=Y*cos(a)-Z*side*sin(a)
			var end:=tank+normal*.479+X*.13
			var length:=.248 if not i else .134 if i%2==0 else .079
			var tick:=tangent*(.016 if not i else .009)
			p.quad(end-tick,end-X*length-tick,end-X*length+tick,end+tick,IVORY if i!=-1 else DULL)
	# Cast ladder set inside the end cap.
	for z in [-.152,.152]:
		Steel._brace(p,Vector3(-1.266,.469,z),Vector3(-1.266,1.449,z),.028,IRON)
	for i in 7:
		Steel._brace(p,Vector3(-1.266,.498+.15*i,-.152),Vector3(-1.266,.498+.15*i,.152),.021,CHROME)
	var lid := tank+.449*Y
	Works.collar(p,lid,.067,.222,IRON,16)
	Works.collar(p,lid+.067*Y,.073,.178,FIRE,16)
	Works.collar(p,lid+.14*Y,.027,.112,OXIDE,12)
	p.box(lid+.182*Y,Vector3(.154,.035,.024),CHROME)
	Steel._shaft(p,tank+.724*X,tank+.737*X,.214,PETROL,-1,12)
	Steel._shaft(p,tank+.738*X,tank+.751*X,.155,COPPER,-1,10)
	# A rigid manifold reaches over the saddle. Two elbows bring it down
	# along the outside of the tank to the shutoff wheel.
	var high := Vector3(-.073,1.729,0)
	Works.tube(p,high-.273*Y,high,.061,IRON)
	Works.tube(p,high-.073*Y,high+.047*Y,.088,COPPER)
	Works.tube(p,high,high+.334*X,.063,COPPER)
	Works.tube(p,high+.216*X,high+.281*X,.091,IRON)
	var bend := high+.334*X
	var elbow := bend-.448*Z
	Works.tube(p,bend,elbow,.059,COPPER)
	Works.tube(p,bend+.049*Z,bend-.086*Z,.081,CHROME)
	Works.tube(p,bend-.166*Z,bend-.217*Z,.079,IRON)
	Works.tube(p,elbow,elbow-.307*Y,.059,COPPER)
	Works.tube(p,elbow+.049*Y,elbow-.069*Y,.078,OXIDE)
	for side in [-1.,1.]:
		var z:Vector3 = Z*side
		var origin := tank+.541*z-.206*Y
		Works.tube(p,origin-.668*X,origin+.644*X,.062,COPPER)
		for x in [-.536,.515]:
			var collar:Vector3 = origin+x*X
			Works.tube(p,collar-.057*X,collar+.057*X,.091,CHROME)
		# Side valve, the same red handwheel as the Spillway.
		var valve := origin-.237*X
		Works.tube(p,valve-.043*z,valve+.158*z,.055,OXIDE)
		valve += .151*z
		Works.rim(p,valve,z,.151,.033,FIRE)
		for j in 3:
			Steel._brace(p,valve,valve+.151*Y.rotated(z,TAU*j/3),.028,FIRE)
		# Twin vertical risers bend back into the tank.
		var start := Vector3(.197,.697,.513*side)
		var top := start+.793*Y
		Works.tube(p,start,top,.077,IRON)
		Works.tube(p,start+.429*Y,start+.716*Y,.098,CHROME)
		Works.tube(p,top-.032*Y,top-.155*X-.152*z,.079,COPPER)
		Works.tube(p,top-.155*X-.152*z,top-.438*X-.152*z,.079,COPPER)
		Works.tube(p,top-.438*X-.152*z,top-.438*X-.152*z-.236*Y,.079,COPPER)
