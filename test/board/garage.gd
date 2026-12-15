extends RefCounted
## Staging tools. A variant is a dressing of one issued chassis. Never touch
## a shared mesh, its wheel poses, or the donor's animated pivots.
const P=preload("res://src/props.gd")
const Shop=preload("res://src/buggy.gd")
const Works=preload("res://src/coachwork.gd")
const Steel=preload("res://src/fittings.gd")
const Ticket=preload("res://src/dispatch.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const SCRAP:=Color("734332")
const SAND:=Color("bbab89")
const BONE:=Color("d9caab")
const SHELL:=Color("1e282b")
const WELD:=Color("958674")
const TAR:=Color("292624")
const PINE:=Color("406563")
const WAX:=Color("c7893b")
const RED:=Color("ad4b2f")
const WINCH:=Color("43545e")
const ENTRIES:={
	"boss":["Toll collector","boss",["Inspector’s seal","Barrier salvage","Long haul"]],
	"rake":["Kiln rake","rake",["Firebrick","Ash return","Slag screen"]],
	"jack":["Rail jack","jack",["Coil tender","Fishplate","Live rail"]],
	"tug":["Gate tug","tug",["Pilot house","Tyre fenders","Flood patrol"]]
}
const ORDER:=[
	"bike","buggy","hauler","scrapper","crawler","kite","tipper","flatbed","tender",
	"trike","sedan","van","bus","train","boss","rake","jack","tug"
]

# Stamped crossbars are thin plates, solid only where the silhouette
# breaks. A second smaller swatch is the bare edge of the enamel.
static func _screen(p:P,c:Vector3,u:Vector3,v:Vector3):
	var n:=u.cross(v).normalized()
	for j in range(-4,5):
		var at:=c+u*j/4.
		Shop.plate(p,at,u*.022,v,TAR)
	for j in range(-2,3):
		var at:=c+v*j*.5+n*.003
		Shop.plate(p,at,u,v*.049,WELD if abs(j)==2 else TAR)

static func _plate(p:P,c:Vector3,u:Vector3,v:Vector3,paint:Color):
	var n:=u.cross(v).normalized()
	Shop.plate(p,c,u,v,paint)
	Shop.wear(p,c-u+v+n*.003,u*.65,-v*.22,SCRAP)
	for sign_x:float in [-1.,1.]:
		var screw:=c+u*sign_x*.82+n*.005
		Shop.disk(p,screw,n,.018,WELD,5)

static func _wheel(p:P,c:Vector3,r:float,paint:Color):
	var start:=p.verts.size()
	Works.wheel(p,c,1.,r,-.066,.066,paint,14)
	for j in 10:
		var tread:=Y.rotated(Z,j*TAU/10.)
		Shop.plate(p,c+tread*(r+.002),tread.cross(Z)*.019,Z*.054,Color("44413e"))
	Works.turning_radius(p,start,c,Works.BOSS_SIZE.y)

static func _drum(p:P,c:Vector3,r:float,h:float,paint:Color):
	var start:=p.verts.size()
	Works.collar(p,c,h,r,paint,10)
	for at in [.11,.79,.986]:
		Works.collar(p,c+Y*at*h,.017,r*1.05,WELD if at==.986 else TAR,10)
	Shop.disk(p,c+Y*(h+.018)+Z*r*.61,Y,r*.19,TAR,6)
	Works.turning_radius(p,start,c,Works.BOSS_SIZE.z)

static func _chain(p:P,a:Vector3,b:Vector3,sag:float):
	var prev:=a
	for j in range(1,14):
		var t:=j/13.
		var to:=a.lerp(b,t)-Y*sag*4.*t*(1.-t)
		var wide:=(to-prev).normalized().cross(Z)
		Shop.plate(p,(prev+to)*.5,(to-prev)*.562,wide*(.031 if j%2 else .016),WELD if j%2 else TAR)
		prev=to

static func _rack(p:P,base:Vector3,w:float,d:float):
	for side:float in [-1.,1.]:
		var rail:=base+Z*d*side
		for j:float in [-.84,.84]:
			var post:=rail+X*w*j
			Steel._brace(p,post-Y*.084,post+Y*.119,.024,TAR)
		Steel._brace(p,rail+Y*.12-X*w,rail+Y*.12+X*w,.034,WELD)
		Steel._brace(p,rail-X*w,rail+X*w,.059,SHELL)
	for i in 5:
		var batten:=base+X*w*(i-2)*.44
		Shop.plate(p,batten,Z*d,X*w*.17,SCRAP if i%2 else WELD)

static func _collector(p:P,k:int)->Dictionary:
	# Do not occupy the tank shoulders. Both side doors fold out there.
	match k:
		0:
			# A stamped supervisor's visor and a gauge over the manifold.
			Works.press(p,Vector3(1.077,1.293,0),Vector3(.192,.054,1.213),PINE,.015)
			var dial:=Vector3(.31,1.629,.237)
			Steel._shaft(p,dial-Y*.37,dial,.033,WELD)
			Steel._shaft(p,dial-Z*.11,dial,.154,TAR,-1,12)
			Shop.disk(p,dial+Z*.008,Z,.123,BONE,12)
			Shop.disk(p,dial+Z*.013,Z,.027,SHELL,6)
			Shop.plate(p,dial+Y*.043+X*.021+Z*.015,Vector3(.011,-.005,0),Vector3(.023,.051,0),RED)
			for side:float in [-1.,1.]:
				_plate(p,Vector3(.587,.777,.551*side),X*.244,Y*.093,PINE)
				Shop.plate(p,Vector3(.58,.778,.562*side),X*.025,Y*.095,BONE)
				Steel._shaft(p,Vector3(.332,1.345,.422*side),Vector3(.288,1.831,.439*side),.012,SHELL,-1,4)
			return {"ac4230":"c5b394","773729":"465958"}
		1:
			# A salvaged toll gate split into two offset rails. Keep the
			# central seal and the four hinged tank flaps legible.
			for j in 2:
				var start:=Vector3(1.324,.532+j*.252,-.604)
				var end:=start+Vector3(.014,.038 if j else -.028,1.223)
				Steel._brace(p,start,end,.079,WINCH if j else WELD)
				Steel._brace(p,start+Y*.058,end+Y*.058,.031,TAR)
				for side:float in [-1.,1.]:
					var tie:=start+Z*(.61+side*.4)
					Steel._brace(p,tie,tie-X*.218-Y*.093,.049,SCRAP)
			_screen(p,Vector3(1.05,1.094,0),Z*.491,Y*.137-X*.04)
			_screen(p,Vector3(.697,1.109,.532),X*.332,Y*.134)
			_plate(p,Vector3(.728,.806,.564),X*.277,Y*.104,WAX)
			_chain(p,Vector3(1.343,.56,-.455),Vector3(1.34,.552,.475),.192)
			return {"386d68":"785648","377872":"a0724e","773729":"343c41"}
		_:
			_rack(p,Vector3(.64,1.483,0),.353,.517)
			_wheel(p,Vector3(.522,1.677,.454),.247,WAX)
			for j in 2:
				var c:=Vector3(.486+j*.282,1.491,-.246)
				_drum(p,c,.156,.367,PINE if j else SCRAP)
			Steel._brace(p,Vector3(.31,1.508,-.12),Vector3(.892,1.846,-.245),.027,SAND)
			_plate(p,Vector3(.783,.793,.565),X*.233,Y*.118,RED)
			return {"ac4230":"456171","386d68":"b9ad91","377872":"766149"}

static func _rake(p:P,k:int)->Dictionary:
	match k:
		0:
			# Staggered tiles with repaired pointing, cut to clear the
			# blower line and the access rail behind it.
			for i in 4:
				for j in 2:
					var at:=Vector3(-.377+.255*i+.025*j,.838+.188*j,.799)
					_plate(p,at,X*.122,Y*.089,[SCRAP,RED,SAND,WAX][(i+j*2)%4])
			Steel._brace(p,Vector3(-.493,1.134,.809),Vector3(.57,1.134,.809),.045,TAR)
			_screen(p,Vector3(.758,1.18,.011),Z*.367,Y*.146-X*.041)
			_plate(p,Vector3(.462,1.21,.418),X*.176,Y*.119,SCRAP)
			return {"a14a31":"ac805b","663b2e":"715040"}
		1:
			# A cyclone can salvaged from the quarry washer. The low pipe
			# routes around the cab, outside the open flue pair.
			var sump:=Vector3(-.218,1.382,0)
			_drum(p,sump,.244,.524,WINCH)
			Works.collar(p,sump+Y*.545,.106,.164,TAR,9,.104)
			var port:=sump+Y*.43
			Works.tube(p,port,port+Z*.613,.068,SCRAP)
			Works.tube(p,port+Z*.613,port+Z*.613-Y*.852,.071,SAND)
			_screen(p,Vector3(.495,1.171,.423),X*.266,Y*.147)
			PlateHose.line(p,Vector3(.022,1.135,.658),Vector3(.379,.747,.775),.037)
			return {"a14a31":"49716f","663b2e":"393f41","2f444b":"775343"}
		_:
			# The yard re-used a torn cooling screen as the cab canopy.
			for side:float in [-1.,1.]:
				for u:float in [.234,.733]:
					var pin:=Vector3(u,1.21,.39*side)
					Steel._brace(p,pin,pin+Y*.462,.031,SHELL)
			Works.press(p,Vector3(.477,1.664,0),Vector3(.834,.07,1.165),SAND,.017)
			for j in 7:
				Shop.plate(p,Vector3(.137+.113*j,1.706,0),X*.016,Z*.531,WELD)
			_screen(p,Vector3(.485,1.235,.452),X*.26,Y*.162)
			_plate(p,Vector3(-.183,1.081,.644),X*.214,Y*.214,RED)
			_chain(p,Vector3(-.312,1.245,.713),Vector3(.232,.891,.771),.176)
			return {"a14a31":"43494a","663b2e":"81563d"}

class PlateHose:
	static func line(p:P,a:Vector3,b:Vector3,width:float):
		var prev:=a
		for j in range(1,7):
			var t:=j/6.
			var at:=a.lerp(b,t)+Z*.134*sin(t*PI)-Y*.113*sin(t*PI)
			Works.tube(p,prev,at,width,TAR,5)
			prev=at

static func _jack(p:P,k:int)->Dictionary:
	# Leave the lift's central sweep and the end plate below it clear.
	match k:
		0:
			# Paired cable spools. Steel at the flanges, twisted copper
			# in between. The nearest turn pays out behind the pivot.
			for side:float in [-1.,1.]:
				var spool:=Vector3(-.676,1.689,.573*side)
				Steel._shaft(p,spool-Z*.115,spool+Z*.115,.171,SCRAP,-1,12)
				for j in range(-2,3):
					var coil:=spool+Z*j*.038
					Works.tube(p,coil,coil+Z*.017,.177,WAX,12)
				for j:float in [-1.,1.]:
					var plate:=spool+Z*.121*j
					Steel._shaft(p,plate,plate+Z*.028*j,.204,WINCH,-1,12)
					Shop.disk(p,plate+Z*.031*j,Z,.067,SAND,8)
			_chain(p,Vector3(-.617,1.66,.739),Vector3(-1.164,.863,.747),.194)
			_plate(p,Vector3(-.541,.941,.692),X*.321,Y*.112,WAX)
			return {"55707b":"465253"}
		1:
			# The repair shop lashed short lengths of old rail to the
			# roof saddles. The forward-most clamps are welded by hand.
			for side:float in [-1.,1.]:
				for j in 3:
					var ramp:=Vector3(-.437,1.546+.077*(j%2),side*(.398+.103*j))
					p.box(ramp,Vector3(1.359,.072,.091),SCRAP)
					p.box(ramp+Y*.045,Vector3(1.366,.021,.122),WELD)
				for u:float in [-.87,-.193]:
					var cleat:=Vector3(u,1.695,.509*side)
					Steel._brace(p,cleat-Z*.169,cleat+Z*.169,.046,SHELL)
					Steel._brace(p,cleat+Z*.172*side,cleat+Z*.172*side-Y*.279,.034,SHELL)
			_screen(p,Vector3(-.415,1.219,.635),X*.476,Y*.128)
			_plate(p,Vector3(-.393,.939,.682),X*.559,Y*.147,SCRAP)
			_plate(p,Vector3(-.704,.963,.699),X*.185,Y*.123,WELD)
			return {"55707b":"90553a","2f444b":"473b39"}
		_:
			# A surplus signal hut doubles as the electrician’s cabinet.
			Works.press(p,Vector3(-.218,1.687,.526),Vector3(.616,.37,.314),PINE,.034)
			Works.press(p,Vector3(-.22,1.889,.52),Vector3(.69,.067,.379),BONE,.022)
			_screen(p,Vector3(-.223,1.689,.688),X*.248,Y*.122)
			_drum(p,Vector3(-.879,1.513,.526),.143,.247,WAX)
			PlateHose.line(p,Vector3(.05,1.702,.659),Vector3(.041,.738,.791),.034)
			_wheel(p,Vector3(-.727,.986,.721),.239,WAX)
			return {"55707b":"41756a","2f444b":"254c53"}

static func _tug(p:P,k:int)->Dictionary:
	match k:
		0:
			# The pilot has a radio operator and spare whips in place
			# of deck stores. This is the last boat with factory paint.
			for side:float in [-1.,1.]:
				Steel._brace(p,Vector3(-.65,1.484,.512*side),Vector3(-.799,2.349,.51*side),.022,SHELL)
				_plate(p,Vector3(-.129,1.052,.691*side),X*.301,Y*.101,BONE)
			Steel._brace(p,Vector3(-.782,2.164,-.535),Vector3(-.782,2.164,.535),.036,WELD)
			_drum(p,Vector3(-.778,2.17,.04),.102,.127,WAX)
			return {"396866":"384e62","b7582f":"a07b4b"}
		1:
			# Salvaged tyre fenders keep the deck out of the concrete
			# when an operator reaches over the edge to shackle a gate.
			for side:float in [-1.,1.]:
				for i in 3:
					var center:=Vector3(-.716+.54*i,.755+.055*cos(i*3.1),.837*side)
					var start:=p.verts.size()
					Works.rim(p,center,Z*side,.179,.106,TAR)
					Works.rim(p,center+Z*.013*side,Z*side,.156,.022,WINCH)
					Works.turning_radius(p,start,center,Works.BOSS_SIZE.y)
					Steel._brace(p,center+Y*.145,center+Y*.309-Z*.166*side,.033,WELD)
			_chain(p,Vector3(-.698,1.079,.842),Vector3(.394,1.063,.835),.171)
			_screen(p,Vector3(-.241,1.287,.604),X*.41,Y*.122)
			return {"396866":"5e665a","b7582f":"84432f","d9ceb1":"b1906a"}
		_:
			# Quick-release ladder, two oilskin lockers and a white-banded
			# cork float. The forward socket stays clear of the winch.
			for side:float in [-1.,1.]:
				var rail:=Vector3(-.654,1.087+.174*side,.789)
				Steel._brace(p,rail,rail+X*.772,.037,SAND)
				_drum(p,Vector3(-.497,1.638,.318*side),.155,.292,RED)
			for j in 5:
				var rung:=Vector3(-.602+.152*j,1.086,.79)
				Steel._brace(p,rung-Y*.174,rung+Y*.174,.024,WELD)
			var ring:=Vector3(-.297,1.119,.845)
			Works.rim(p,ring,Z,.205,.102,RED)
			for j in 4:
				var u:=Y.rotated(Z,PI*.5*j)
				Shop.plate(p,ring+u*.205+Z*.007,u*.056,Z.cross(u)*.038,BONE)
			return {"396866":"924135","b7582f":"d8bf91"}

static func _weld(body:MeshInstance3D,p:P,paints:Dictionary):
	# Build one replacement surface. Assembly stays on its existing draw
	# and the donor's cached indexed arrays are left untouched.
	var data:=body.mesh.surface_get_arrays(0)
	var colors:PackedColorArray=data[Mesh.ARRAY_COLOR]
	for k in paints:
		var from:=Color(k).srgb_to_linear()
		var to:=Color(paints[k]).srgb_to_linear()
		for i in colors.size():
			var c:=colors[i]
			if absf(c.r-from.r)<.005 and absf(c.g-from.g)<.005 and absf(c.b-from.b)<.005:colors[i]=to
	var base:=colors.size()
	for ink in p.colors:colors.append(ink.srgb_to_linear())
	data[Mesh.ARRAY_COLOR]=colors
	data[Mesh.ARRAY_TANGENT]=null
	data[Mesh.ARRAY_VERTEX].append_array(p.verts)
	data[Mesh.ARRAY_NORMAL].append_array(p.normals)
	for i in p.verts.size():data[Mesh.ARRAY_INDEX].append(base+i)
	var result:=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	body.mesh=result

static func fit(key:String,variant:int,model:Node3D):
	var p:=P.new()
	var replace:Dictionary
	match key:
		"boss":
			replace=_collector(p,variant)
			Works.form(p,Works.BOSS_SIZE)
		"rake":replace=_rake(p,variant)
		"jack":replace=_jack(p,variant)
		"tug":replace=_tug(p,variant)
	_weld(model.get_node("Paint"),p,replace)

static func source(key:String):
	if key in ENTRIES:return load("res://test/board/garage.gd")
	if key in ["trike","sedan","van","bus","train"]:return load("res://test/board/arrivals.gd")
	return load("res://test/board/regulars.gd")
