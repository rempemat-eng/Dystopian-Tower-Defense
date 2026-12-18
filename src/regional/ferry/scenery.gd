extends "res://src/regional/site.gd"
## An interrupted coast. Decks leave a gap for the ferry chain and winches.
## The berth is one linked pair of tanks, supplied by two independent hoses.
const B=preload("res://src/fieldworks.gd")
const Local=preload("res://src/regional/regions/site_kit.gd")
const Steel=preload("res://src/yard_steel.gd")
const Line=preload("res://src/regional/return/fleet/lineboat.gd")
const King=preload("res://src/regional/return/fleet/ballast.gd")
const Board=preload("res://src/map.gd")
const Slip=preload("res://src/regional/ferry/slips.gd")
const Stores=preload("res://src/regional/workyards.gd")
const Rigs=preload("res://src/rigs.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const YARD=Color("837e72")
const STONE=Color("696663")
const WHITE=Color("cebfa4")
const TIDE=Color("406665")
const STEEL=Color("484744")
const ZINC=Color("838983")
const HULL=Color("364451")
const OX=Color("944b36")
const GOLD=Color("c29545")
const TAR=Color("272a29")
const TIMBER=Color("69513c")
const GAUGE=Vector3(18.60,0.,.11)
var fleet:={}
const Dredger=preload("res://src/regional/ferry/dredger.gd")
var dredger:Dredger
var reels:Array[MeshInstance3D]=[]
var road:Board
var sea:ShaderMaterial
var marker:MeshInstance3D
var fuel:MeshInstance3D
var glow:MeshInstance3D
var old_fuel:=20
var alarm:=-10.
var rng:=RandomNumberGenerator.new()

func light(sun,camera):
	preload("res://src/regional/return/fleet/field_light.gd").light(12,camera,sun)

func stock_pin()->Vector3:return GAUGE+Y*1.39

func _fd_pave(b,path:Array,layer:float):
	var first:int=b.verts.size()
	super._fd_pave(b,path,layer)
	for i in range(first,b.verts.size()):
		var v:Vector3=b.verts[i]
		if v.y<.021:b.colors[i]=b.colors[i].lerp(Color("79766e"),.77 if v.y<.012 else .061)

static func _v(p:Vector2,h:=0.)->Vector3:return Vector3(p.x,h,p.y)

func _paving(b:B):
	# Clip the concrete pours to the real quay polygon. Patch joints only
	# between pours. Wet wall and cut coping follow the same boundary.
	var shape:=PackedVector2Array(Slip.SHORE)
	for x in range(-11,13):
		for z in range(-8,8):
			var p:=Vector2(x*2.01,z*1.77)
			var u:=Vector2(2.01,0.)
			var v:=Vector2(0.,1.77)
			var colour:=YARD.lerp(ZINC,rng.randf_range(.1,.57)).darkened(rng.randf_range(.05,.14))
			for patch in Geometry2D.intersect_polygons(shape,PackedVector2Array([p,p+u,p+u+v,p+v])):
				var tri:=Geometry2D.triangulate_polygon(patch)
				for i in range(0,tri.size(),3):
					b.triangle(_v(patch[tri[i]],-.022),_v(patch[tri[i+1]],-.022),_v(patch[tri[i+2]],-.022),colour)
				for j in patch.size():
					b.line(_v(patch[j-1],-.021),_v(patch[j],-.021),.014,STONE.darkened(.24))
				if patch.size()==4 and rng.randf()<.37:
					var a:=_v(patch[0].lerp(patch[1],.65),-.019)
					var c:=_v(patch[3].lerp(patch[2],.38),-.019)
					for j in 4:
						var end:=a.lerp(c,rng.randf_range(.077,.364))+X*rng.randf_range(-.072,.072)
						b.line(a,end,.021,STEEL)
						a=end
	for i in shape.size():
		var a:=_v(shape[i-1])
		var c:=_v(shape[i])
		var count:=ceili(a.distance_to(c)/1.32)
		for j in count:
			var v:=a.lerp(c,float(j)/count)
			var e:=a.lerp(c,(j+.995)/count)
			var axis:=v.direction_to(e).cross(Y)
			b.beam(v-Y*.697,e-Y*.697,.134,1.323,STONE.darkened(.31))
			b.beam(v-Y*.68,e-Y*.68,.154,.24,TIDE.darkened(.25))
			var gate:=i in [13,0] and absf(v.z-(8.3 if i==13 else -7.42))<2.46
			b.beam(v-Y*(.122 if gate else .033),e-Y*(.122 if gate else .033),.293,.169,YARD)
			if gate:continue
			b.beam(v+Y*.054,v.lerp(e,.48)+Y*.054,.07,.009,WHITE.darkened(.18))
			var at:=v.lerp(e,.35)-axis*.12
			b.beam(at+Y*.062,at-Y*1.048,.163,.247,TIMBER)
			b.pipe(at+Y*.063,at+Y*.075,.045,TAR,6)
	var water:=B.new()
	var corner:=Vector3(-45.,-.678,-31.)
	water.quad(corner,corner+X*90.,corner+X*90.+Z*62.,corner+Z*62.,TIDE)
	sea=ShaderMaterial.new()
	sea.shader=preload("res://src/regional/ferry/harbour.gdshader")
	var channel:=water.finish("TidalReach")
	channel.material_override=sea
	channel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(channel)

func _ferry(b:B,p:Vector3):
	# The entering side of the car deck extends beyond the visible rim.
	var aft:=p-X*16.23
	b.beam(aft-Y*.424,p-Y*.424,4.46,.703,HULL)
	for i in 64:
		var at:=p-X*(.134+i*.253)
		# Neighbouring slats weather together. A fully random tone per slat
		# read as a chequerboard at the Play camera.
		var grain:=rng.randf_range(.11,.34)
		b.beam(at-Z*2.18-Y*.064,at+Z*2.18-Y*.064,.253,.117,YARD.darkened(.225+.04*sin(.29*i)+.3*(grain-.225)))
		# Blackened tyre run on the grating. Lateral repairs interrupt it.
		for side:float in [-1.,1.]:
			var scar:=at+Z*(.526*side+.031*sin(.412*i)) -Y*.003
			if i%13!=0:
				var soot:=rng.randf_range(.11,.33)
				b.beam(scar-Z*.227,scar+Z*.196,.256,.006,STONE.darkened(.24+.03*sin(.53*i+side)+.2*(soot-.22)))
			if i%5!=0:b.beam(at+Z*(1.067*side)-Y*.003,at+Z*(1.123*side)-Y*.003,.216,.005,WHITE.darkened(.222))
	for side:float in [-1.,1.]:
		var lip:=Z*side*2.194
		b.beam(aft+lip,p+lip,.19,.224,OX)
		for i in 9:
			var rod:=p+lip-X*(.15+i*1.918)
			b.pipe(rod,rod+Y*.422,.027,STEEL)
			if i:b.pipe(rod+Y*.414,rod+X*1.918+Y*.414,.025,WHITE)
		var base:=p-X*1.07+Z*(1.786*side)
		b.block(base+Y*.083,Vector3(1.34,.221,.59),.08,STEEL)
		# A geared riding winch takes up the slow movement of the ship.
		var drum:=B.new()
		drum.pipe(-Z*.262,Z*.262,.248,HULL,15)
		for n in 14:
			var a:=Z*(n*.025-.178)
			drum.pipe(a,a+Z*.022,.27,GOLD.darkened(.09*(n%3)),15)
		for s:float in [-1.,1.]:
			var foot:=base+Z*.234*s
			b.beam(foot,foot+Y*.481,.212,.082,OX)
			var boss:=Z*.296*s
			drum.pipe(Z*.263*s,boss,.29,STEEL,16)
			drum.pipe(boss,boss+Z*.021*s,.118,OX,11)
			drum.beam(boss+Y*.112,boss+Y*.247,.019,.038,WHITE)
		var wheel:=drum.finish("ChainDrum")
		wheel.position=base+Y*.427
		add_child(wheel)
		reels.append(wheel)
		var land:=p+X*1.78+Z*(1.71*side)
		b.block(land,Vector3(.371,.194,.42),.04,ZINC)
		b.pipe(land,land+Y*.399,.104,OX,12)
		b.pipe(land+Y*.35,land+Y*.435,.165,HULL,12)
		b.lead(base+Y*.686,land+Y*.319,.117,.02)
		b.beam(p+X*.22+Z*side*1.31,p-X*.39+Z*side*1.31,.18,.045,STEEL)
		# Laddered cable guide and deck light, outside the tyre tracks.
		var stanchion:=p-X*2.812+lip
		b.pipe(stanchion,stanchion+Y*.996,.038,STEEL)
		b.beam(stanchion+Y*.894,stanchion+Y*.961-X*.219,.066,.036,OX)
		b.block(stanchion+Y*.865-X*.21,Vector3(.225,.19,.161),.021,TAR)
		b.block(stanchion+Y*.861-X*.21-Z*side*.086,Vector3(.179,.122,.03),.012,Color("dbac66"))
		var cable:=stanchion-Z*side*.349
		b.block(cable+Y*.152,Vector3(.43,.305,.392),.021,HULL)
		for i in 6:b.beam(cable+Y*(.036+i*.041)-X*.184-Z*side*.201,cable+Y*(.036+i*.041)+X*.148-Z*side*.201,.022,.019,STEEL)
		b.lead(cable+Y*.203+X*.2,base+Y*.122-X*.62,.056,.024)
	for i in 3:
		var c:=p+Z*(i-1)*.84
		b.beam(c-X*.51,c+X*.42,.814,.024,ZINC.darkened(.28))
		for j in 7:
			var u:=c-X*(.44-j*.124)+Y*.016
			b.beam(u-Z*.344,u+Z*.344,.027,.018,STEEL)

# The delivery hoses face a pair of armoured filling bays. Their concrete
# lip begins where the road finishes. No barrier, hose, light or kerb lies
# inside the loaded plough's stopping envelope.
func _bay(b:B,gate:Vector2):
	var p:=_v(gate)
	var n:=1. if p.z<0 else -1.
	b.block(p+X*.955-Y*.044,Vector3(1.917,.117,2.292),.099,STONE.darkened(.132))
	for side:float in [-1.,1.]:
		var strip:=p+Z*(1.129*side)
		b.beam(strip+X*.024,strip+X*1.893,.094,.084,ZINC)
		for i in 5:
			var t:=strip+X*(.396*i)
			b.line(t+Y*.043+X*.042,t+Y*.043+X*.22,.067,WHITE.darkened(.21))
		var stop:=strip+X*1.719
		b.pipe(stop,stop+Y*.365,.063,HULL)
		b.pipe(stop+Y*.317,stop+Y*.385,.066,GOLD)
		var tyre:=p+X*.05+Z*side*.531+Y*.018
		for i in 4:
			var a:=tyre+X*.237*i
			b.line(a,a+X*.22,.15,TAR.lightened(.11))
	Steel._stamp(b,p+X*.667+Y*.021,X*.468,-Z*.111,"DIESEL")
	var pier:=p+Z*n*1.469
	var cabinet:=pier+X*1.34
	b.block(cabinet+Y*.309,Vector3(.501,.701,.431),.069,HULL)
	b.block(cabinet+Y*.697,Vector3(.591,.105,.504),.033,OX)
	b.block(cabinet+Y*.506-Z*n*.219,Vector3(.334,.184,.027),.01,TAR)
	b.pipe(cabinet+Y*.503-Z*n*.224,cabinet+Y*.503-Z*n*.269,.078,ZINC,13)
	b.pipe(cabinet+Y*.503-Z*n*.271,cabinet+Y*.503-Z*n*.274,.061,WHITE,13)
	b.lead(cabinet+X*.195+Y*.534,pier+X*2.17+Y*.433,.237,.024)
	# Hose rack sits in front of the feed, never across the road.
	var axle:=pier+Y*.471+X*.616
	for s:float in [-1.,1.]:
		var post:=axle+X*s*.199
		b.beam(post-Y*.49,post,.079,.117,STEEL)
		b.pipe(post-X*.027,post+X*.027,.312,OX,16)
	for i in 9:
		var at:=axle+X*(i*.037-.169)
		b.pipe(at,at+X*.036,.219,TAR if i%2 else STEEL,17)
	b.lead(axle+Y*.218+X*.119,cabinet-X*.227+Y*.51,.12,.036)
	b.pipe(axle-X*.275,axle+X*.276,.073,ZINC)
	# A saddle around the manifold seats the flexible outlet.
	var terminal:=Vector3(GAUGE.x,.437,(-3.71 if n>0 else 3.79)+1.469*n)
	b.pipe(terminal-Z*n*.108,terminal+Z*n*.095,.127,STEEL)
	b.pipe(terminal-Y*.14,terminal-Y*.51,.057,TIMBER)

func _service(b:B):
	# Stops are held off the edge coping. Fenders are lashed to the wet
	# face between adjacent piles rather than hung through the timbers.
	for i in [0,2,5,10,12,14,15,18,19,20,21,22]:
		var a:=_v(Slip.SHORE[i-1])
		var e:=_v(Slip.SHORE[i])
		var span:=ceili(a.distance_to(e)/1.32)
		var out:Vector3=-a.direction_to(e).cross(Y)
		var along:=a.direction_to(e)
		for j in range(0,span,3):
			var p:=a.lerp(e,(j+.772)/span)
			if i==0 and absf(p.z+7.42)<2.51:continue
			var rope:=p+out*.171-Y*.338
			for k in 13:
				var x:=Y.rotated(out,TAU*k/13.)
				var d:=Y.rotated(out,TAU*(k+1)/13.)
				b.pipe(rope+x*.211,rope+d*.211,.055,TAR,7)
			b.pipe(p+Y*.03,p+Y*.169,.054,STEEL)
			b.pipe(p+Y*.137,p+Y*.184,.073,OX,9)
			for side:float in [-1.,1.]:
				b.pipe(rope+along*.09*side+Y*.193,p+Y*.12+along*side*.041,.015,TIMBER)
	# A pair of quay ladders, both hung on the wet face.
	for i in [14,21]:
		var a:=_v(Slip.SHORE[i-1])
		var e:=_v(Slip.SHORE[i])
		var span:=ceili(a.distance_to(e)/1.32)
		var d:=a.direction_to(e)
		var out:Vector3=-d.cross(Y)
		var p:=a.lerp(e,1.779/span)
		for s:float in [-1.,1.]:
			var rail:=p+d*s*.147
			b.pipe(rail,rail+Y*.131,.024,OX)
			b.pipe(rail+Y*.131,rail+Y*.131+out*.22,.024,ZINC)
			b.pipe(rail+out*.22+Y*.131,rail+out*.22-Y*.868,.024,STEEL)
		for k in 7:
			var rung:=p+out*.22-Y*(.053+k*.113)
			b.pipe(rung-d*.154,rung+d*.154,.017,OX)

func _cable_lot(b:B,p:Vector3):
	Stores.skid(b,p,1.553,.861)
	for k in 2:
		var c:=p+X*(k*.732-.37)+Y*.458
		for s:float in [-1.,1.]:
			var ear:=c+Z*.229*s
			b.pipe(ear-Z*.026,ear+Z*.026,.288,OX if k else TIDE,15)
			b.pipe(ear,ear+Z*s*.053,.096,STEEL)
			b.pipe(ear+Z*s*.042,ear+Z*s*.057,.054,TAR)
			b.beam(ear+Z*s*.032+X*.082,ear+Z*s*.032+X*.251,.017,.03,ZINC)
		for i in 10:
			var c1:=c+Z*(.041*i-.206)
			b.pipe(c1,c1+Z*.042,.226,TAR if i%2 else STEEL,15)
		for s:float in [-1.,1.]:
			var chock:=c+X*.216*s-Y*.238
			b.beam(chock-Z*.312,chock+Z*.312,.092,.095,TIMBER)

func _tank(b:B,o:Vector3,tint:Color,code:String):
	var h:=2.56
	var r:=1.588
	Steel._turn(b,o,Y,[[-.053,1.811],[.117,1.811],[.151,r],[.29,r],[h-.303,r],[h,r],[h+.254,.335],[h+.305,.335]],
		[STONE,ZINC,OX,tint,tint.darkened(.23),tint.lightened(.13),STEEL],42)
	for i in 30:
		var radial:=X.rotated(Y,i*TAU/30.)
		var rim:=o+radial*r
		b.beam(rim+Y*.14,rim+Y*h,.032,.034,tint.darkened(.19))
		b.beam(rim+Y*h,o+radial*.33+Y*(h+.254),.031,.04,ZINC)
		if i%2:
			var drip:=rim+Y*(h-.276)+radial*.026
			b.triangle(drip,drip+Y*.048+radial.cross(Y)*.076,drip-Y*rng.randf_range(.084,.77),OX.darkened(.17))
	for y:float in [.37,1.16,2.29]:
		var j:=o+Y*y
		b.pipe(j,j+Y*.046,r+.014,STEEL,42)
	Local.tank_access(b,o,r,h,.942,.117,STEEL)
	b.pipe(o+Y*2.85,o+Y*3.14,.121,STEEL,14)
	b.pipe(o+Y*3.08,o+Y*3.19,.184,tint,14)
	Local.plate(b,o+Z*(r+.027)+Y*1.71,code,.905,.249,HULL,.119)
	var tap:=Vector3(GAUGE.x,.437,o.z)
	b.supply(tap,o+Y*.437-X*1.52,.144,-.034,TIDE)
	b.pipe(tap-Y*.45,tap+Y*.594,.166,STEEL,12)
	b.pipe(tap+Y*.43,tap+Y*.54,.187,GOLD,16)
	b.pipe(tap+Y*.33,tap+Y*.33-X*.34,.081,ZINC,12)
	b.lead(tap+Y*.31-X*.31,tap+Z*.449-Y*.209,.151,.042)
	b.pipe(tap+Z*.45-Y*.418,tap+Z*.45-Y*.15,.053,STEEL)
	b.supply(tap,Vector3(GAUGE.x,.437,GAUGE.z-.209),.092,-.03,HULL)

# Lifebuoys are hung from studs on the rope house and the chain shed.
# The dark return line loops around the ring and ends on a brass hook.
func _buoy(b:B,p:Vector3):
	var rim:=.316
	for i in 20:
		var a:=X*cos(TAU*i/20.)+Y*sin(TAU*i/20.)
		var c:=X*cos(TAU*(i+1)/20.)+Y*sin(TAU*(i+1)/20.)
		b.pipe(p+a*rim,p+c*rim,.064,WHITE if i%5==2 else OX,7)
		b.pipe(p+a*.428,p+c*.428,.011,TIMBER,5)
		if i%5==2:b.pipe(p+a*.351,p+a*.429,.014,GOLD,6)
	for s:float in [-1.,1.]:
		var peg:=p+X*.186*s+Y*.207
		b.pipe(peg-Z*.124,peg+Z*.069,.017,STEEL)
		b.pipe(peg+Z*.069,peg+Z*.069+Y*.079,.018,GOLD)

# Faded dock paint around bays, with short salt streaks at drain grilles.
# Low-profile work marks cannot obstruct a crew or be mistaken for a pad.
func _service_bays(b:B):
	for spec in [[7.83,-8.31,3.71],[23.37,-.147,3.52],[3.37,-8.704,3.183],[12.377,.985,2.82]]:
		var mid:=Vector3(spec[0],-.013,spec[1])
		for side:float in [-1.,1.]:
			var start:Vector3=mid-X*spec[2]*.5+Z*.684*side
			for n in 7:
				var a:Vector3=start+X*(n*spec[2]/7.)
				b.line(a,a+X*spec[2]*(.098+.021*sin(n*2.7)),.055,WHITE.darkened(.235+.126*cos(n*1.6)))
	for spec in [[10.15,-5.205],[4.07,-9.815],[13.22,5.42],[13.92,-6.65]]:
		var p:=Vector3(spec[0],-.014,spec[1])
		b.line(p-X*.613,p+X*.613,.179,STEEL)
		for n in 14:
			var at:=p+X*(n*.084-.546)+Y*.003
			b.line(at-Z*.078,at+Z*.078,.039,ZINC)
			if n%3==1:
				b.triangle(at-Z*.082,at-X*.046-Z*.335,at+X*.064-Z*(.17+.088*cos(n)),YARD.darkened(.22))

func _shed(b:B,p:Vector3,r:Vector2,h:float,colour:Color):
	b.block(p+Y*h*.49,Vector3(r.x*2.,h+.053,r.y*2.),.037,colour)
	for i in roundi(2.*r.x/.125):
		var batten:=p-X*(r.x-.0625-i*.125)+Z*r.y
		b.pipe(batten,batten+Y*h,.018,colour.darkened(.21),5)
	for s:float in [-1.,1.]:
		var ridge:=p+Y*(h+.314)
		b.roof(ridge,Z*r.y*1.075*s-Y*.274,2.*r.x+.18,[colour,colour.darkened(.16),OX,colour],s==1.)
		b.triangle(ridge+X*s*r.x,p+Y*h+Z*r.y+X*s*r.x,p+Y*h-Z*r.y+X*s*r.x,OX)
		b.beam(p+X*s*r.x-Z*r.y,p+X*s*r.x-Z*r.y+Y*h,.101,.106,STEEL)
		b.beam(p+X*s*r.x+Z*r.y,p+X*s*r.x+Z*r.y+Y*h,.101,.106,STEEL)
		b.beam(p+Z*s*r.y+Y*h-X*r.x,p+Z*s*r.y+Y*h+X*r.x,.106,.124,STEEL)
	var door:=p+Z*(r.y+.041)
	b.block(door+Y*.474,Vector3(1.04,.96,.063),.018,TAR)
	for j in 8:b.beam(door+Z*.046-X*.501+Y*(.053+.112*j),door+Z*.046+X*.501+Y*(.053+.112*j),.062,.102,ZINC)
	if p.z<0.:_buoy(b,door-X*1.18+Y*.621+Z*.098)
	var code:=("DRUMS" if p.z>0 else "ROPE") if h<1.5 else ("ENGINE" if p.z>0 else "CHAIN")
	Local.plate(b,door+Z*.009+Y*1.106,code,.792,.195,HULL,.096)
	if h>=1.5:Stores.vent(b,p+Y*(h+.418)+X*.36,1.322)
	if p.z>0 and h>=1.5:
		var flue:=p+X*1.62+Y*h
		b.pipe(flue,flue+Y*.95,.128,TAR,13)
		b.pipe(flue+Y*.83,flue+Y*.967,.168,OX,13)
		b.pipe(flue+Y*.965,flue+Y*1.03,.224,ZINC,16,.126)

func build_site(map):
	road=map
	dredger=Dredger.new()
	add_child(dredger)
	rng.seed=12881
	var b:=B.new()
	b.fixed_upright=true
	_paving(b)
	for i in map.SCENERY.size():
		var row:Array=map.SCENERY[i]
		var p:=_v(row[1])
		match row[0]:
			"tank":_tank(b,p,HULL if i==0 else TIDE,"DIESEL" if i==0 else "BERTH")
			"shed":_shed(b,p,row[2],1.66,HULL if p.z<0 else ZINC)
			"box":_shed(b,p,row[2],1.19,OX if p.z<0 else TIDE)
	for a in [map.road[0],map.lower[0]]:_ferry(b,_v(a))
	_service(b)
	_service_bays(b)
	for a in [map.road.back(),map.lower.back()]:_bay(b,a)
	_yard_stock(b,_stores)
	Local.sight(b,GAUGE,HULL)
	for ht:float in [.275,1.167]:
		var at:=GAUGE+Y*ht-Z*.115
		b.pipe(at,at-Z*.094,.036,ZINC)
	b.pipe(GAUGE+Y*.248-Z*.21,GAUGE+Y*1.168-Z*.21,.039,STEEL)
	Local.cage(b,GAUGE+Y*1.32)
	fixed_surface.add_child(b.finish("FerryWharf"))
	fuel=Local.level(GOLD).finish("Fuel")
	marker=Local.rider(.085,.016).finish("Float")
	glow=Local.light().finish("Alarm",true)
	add_child(fuel)
	add_child(marker)
	add_child(glow)
	glow.position=GAUGE+Y*1.32
	fuel.position=GAUGE+Y*Local.GLASS_Y+Z*.087

func advance(time:float):
	sea.set_shader_parameter("clock",time)
	dredger.work(time)
	for i in reels.size():
		var phase:=time*.927+(i/2)*1.85
		reels[i].rotation.z=sin(phase)*.291+cos(phase*.47)*.139

func _rollers(boat:Line):
	# Slip dollies fold down on departure. On land the launch rides on
	# a two-axle chassis, with a smaller drawbar pair under the floats.
	for hull in [boat.tug,boat.float_cart]:
		hull.scale.x=.891
		var b:=B.new()
		var cargo:bool=hull==boat.float_cart
		for axle:float in ([-.339,.32] if cargo else [-.79,.52]):
			boat.wheel(b,axle,.171,.416 if cargo else .439,GOLD if cargo else OX,hull)
			for s:float in [-1.,1.]:
				var foot:=X*axle+Z*.246*s+Y*.241
				b.beam(foot-Y*.107,foot+Y*.114,.084,.07,STEEL)
		# Rebase tyre contact after the original waterline is lifted.
		var hub:=Node3D.new()
		hub.name="RollingGear"
		hull.add_child(hub)
		hub.scale.x=1./hull.scale.x
		for wh in boat.wheels:
			if wh.get_parent()!=hull:continue
			wh.reparent(hub,false)
			wh.position.x*=hull.scale.x
			wh.position.y-=.241
		for i in b.verts.size():b.verts[i].y-=.241
		boat.assemble(b,"SlipDolly",Vector3.ZERO,hull)
	for patch in boat.froth:patch.hide()

# Sample the route where the tug and each free-rolling dolly actually sit.
# End spans continue straight onto the apron rather than pinching the tow.
func _land(hull:Node3D,e:Dictionary,reach:float):
	var route:=road.route(e.grade)
	var arc:=road.lengths(e.grade)
	var at:float=e.distance+reach
	var i:=clampi(arc.bsearch(at),1,route.size()-1)
	var p:=route[i-1].lerp(route[i],inverse_lerp(arc[i-1],arc[i],at))
	var offset:Vector2=(p-Vector2(e.x,e.z)).rotated(-e.angle)
	var heading:=route[maxi(i-2,0)].angle_to_point(route[mini(i+1,route.size()-1)])
	hull.position=Vector3(offset.x,.241,offset.y)
	hull.rotation=Vector3(0.,e.angle-heading,0.)

func _launch(rig:Line,e:Dictionary):
	rig.roll(e.age,e.distance)
	_land(rig.tug,e,.565 if e.carts else 0.)
	rig.float_cart.visible=e.carts>0
	rig.bridle.visible=rig.float_cart.visible
	if not rig.float_cart.visible:return
	_land(rig.float_cart,e,-1.305)
	var pin:=rig.tug.transform*Line.HOOK
	var d:=rig.float_cart.transform*Line.BOW-pin
	rig.bridle.transform=Transform3D(Basis(d,Y,d.normalized().cross(Y)),pin)

func _ballast(rig:King,e:Dictionary):
	rig.roll(e.distance,e.age)
	rig.radar.rotation.y=2.51*e.age
	rig.body.visible=e.type=="boss"
	rig.sprung.rotation.z=.006*sin(e.distance*3.12)
	rig.body.position=-X*1.057
	# Ballast carts leave different ramps, as independent vehicles. Lift
	# each lock pin once off the ferry, then drop it back into the yoke.
	for i in 2:
		rig.carts[i].visible=e.type=="ferry_cart" and e.grade==i
		rig.carts[i].position=Vector3.ZERO
		rig.lockbars[i].position.y=.313+.098*(1.-smoothstep(.26,.58,e.age))

func sync_local(g,time:float):
	_clear_stock(g.towers)
	var level:=clampf(float(g.water)/g.starting_water(),0.,1.)
	marker.position=fuel.position+Y*Local.GLASS_H*level
	fuel.scale.y=maxf(.001,level)
	if g.water<old_fuel:alarm=time
	old_fuel=g.water
	glow.visible=time-alarm<1.25 and sin(15.*(time-alarm))>0.
	var seen:={}
	for e in g.enemies:
		if e.type not in ["chain","ferry_cart","boss"]:continue
		seen[e.id]=true
		var rig=fleet.get(e.id)
		if rig and rig.get_meta("unit")!=e.type:
			rig.queue_free()
			rig=null
		if not rig:
			rig=Line.new() if e.type=="chain" else King.new()
			if e.type=="chain":_rollers(rig)
			var shadow:=Rigs._shadow_mesh()
			shadow.name="Wheelbase"
			shadow.position.y=.047
			rig.add_child(shadow)
			rig.set_meta("unit",e.type)
			add_child(rig)
			fleet[e.id]=rig
		var patch:=rig.get_node("Wheelbase") as MeshInstance3D
		patch.scale=Vector3(e.length*.544,1.,.39 if e.type=="ferry_cart" else .567)
		var at:=Board.anchor(e)
		rig.position=Vector3(at.x,.025+e.height,at.y)
		rig.rotation.y=-e.angle
		if e.type=="chain":_launch(rig,e)
		else:_ballast(rig,e)
	for id in fleet.keys():
		if not seen.has(id):
			fleet[id].queue_free()
			fleet.erase(id)

# Travel scars follow the supply aprons. A mobile skid can move clear
# when a crew hires that piece of quay. Static fuel pipework cannot.
func _apron(b:B,a:Vector3,end:Vector3):
	var n:=ceili(a.distance_to(end)/.37)
	var cross:=a.direction_to(end).cross(Y)
	for s:float in [-1.,1.]:
		var prev:=a+cross*(.317*s)
		for j in n:
			var p:=a.lerp(end,(j+1.)/n)+cross*(s*.317+.059*sin(a.x+.59*j))
			if rng.randf()>.24:b.line(prev-Y*.015,p-Y*.015,rng.randf_range(.064,.119),STONE.darkened(rng.randf_range(.01,.25)))
			prev=p

func _capstan(b:B,p:Vector3):
	Stores.skid(b,p,1.67,1.18)
	for s:float in [-1.,1.]:
		var c:=p+X*.531*s
		b.block(c+Y*.393,Vector3(.176,.438,.722),.039,ZINC)
		b.pipe(c+Y*.585-X*.178,c+Y*.585+X*.178,.099,STEEL,12)
		b.pipe(c-X*.113*s+Y*.594,c-X*.151*s+Y*.594,.39,OX,21)
		b.pipe(c-X*.16*s+Y*.594,c-X*.181*s+Y*.594,.196,TIDE,18)
	var full:=p.z<0. and p.x<15.
	var wire:=HULL if p.z>0. else TIMBER
	b.pipe(p-X*.353+Y*.594,p+X*.353+Y*.594,.271 if full else .18,TAR,18)
	for k in 12:
		var at:=p+X*(k*.057-.35)+Y*.594
		b.pipe(at,at+X*.053,.306 if full else .218,wire if k%3 else STONE,18)
	b.lead(p+Z*(.255 if full else .164)+Y*.718,p+Z*.499+Y*.186,.029,.024)
	# Stop pawl and rusted ratchet wheel on the accessible side.
	var hub:=p+X*.708+Y*.585
	b.pipe(hub-X*.086,hub,.154,OX if full else TIDE,12)
	b.pipe(hub,hub+X*.035,.061,STEEL)
	b.beam(hub-X*.034+Y*.111,hub-X*.135-Z*.216-Y*.126,.062,.043,STEEL)

func _racks(b:B,p:Vector3):
	Stores.skid(b,p,1.765,1.05)
	for row in 2:
		for j in 4:
			var a:=p+X*(j*.408-.628)+Z*(row*.434-.217)+Y*.175
			if p.x<0 and j>=2:continue
			var paint:=OX if (j+row)%3 else TIDE
			if p.x>8.:paint=HULL if (j+row)%4 else OX
			if p.z>0.:paint=GOLD.darkened(.18) if j%2 else TIDE
			b.pipe(a,a+Y*.61,.19,paint,20)
			for u:float in [.027,.323,.572]:
				b.pipe(a+Y*u,a+Y*(u+.025),.197,STEEL,20)
			b.pipe(a+Y*.609,a+Y*.618,.136,ZINC,15)
			b.pipe(a+Y*.618+X*.11,a+Y*.634+X*.11,.031,TAR,7)
	for s:float in [-1.,1.]:
		if p.x<0. and s>0.:continue
		var top:=p+X*(s*.402)+Y*.803
		b.beam(top-Z*.463,top+Z*.463,.055,.026,TIMBER)
		for v:float in [-1.,1.]:
			var q:=top+Z*.463*v
			b.beam(q,q-Y*.684,.054,.025,TIMBER)

func _stores(b:B,add:Callable):
	_apron(b,Vector3(14.87,0,-7.65),Vector3(14.2,0,-5.))
	_apron(b,Vector3(-7.43,0,-9.72),Vector3(-6.6,0,-8.14))
	_apron(b,Vector3(5.82,0,10.39),Vector3(5.84,0,6.65))
	_apron(b,Vector3(17.5,0,10.42),Vector3(17.8,0,5.84))
	_apron(b,Vector3(17.33,0,-5.38),Vector3(18.94,0,-8.251))
	_apron(b,Vector3(25.126,0,-7.16),Vector3(24.996,0,6.2))
	_apron(b,Vector3(4.6,0,-2.382),Vector3(8.677,0,.45))
	_apron(b,Vector3(8.677,0,.45),Vector3(12.738,0,-2.48))
	_apron(b,Vector3(10.67,0,-8.64),Vector3(4.64,0,-5.52))
	_apron(b,Vector3(-.56,0,9.63),Vector3(-2.46,0,7.58))
	var oil:=Color("575855")
	for p:Vector3 in [Vector3(17.3,-.011,-2.),Vector3(15.64,-.011,5.46),Vector3(-2.63,-.011,-8.4),Vector3(8.3,-.011,8.37),Vector3(-11.93,-.011,5.28)]:
		Stores.spill(b,p,oil)
	_racks(add.call(),Vector3(-.323,0.,-9.68))
	_capstan(add.call(),Vector3(2.83,0.,-8.6))
	_racks(add.call(),Vector3(10.79,0.,-9.35))
	_capstan(add.call(),Vector3(15.28,0.,-.85))
	Stores.cloth_skip(add.call(),Vector3(12.1,0.,1.15),TIMBER)
	_cable_lot(add.call(),Vector3(8.09,0.,10.07))
	_cable_lot(add.call(),Vector3(5.029,0.,.921))
	_cable_lot(add.call(),Vector3(20.1,0.,-8.63))
	_racks(add.call(),Vector3(22.36,0.,-8.681))
	_capstan(add.call(),Vector3(21.49,0.,8.196))
	_racks(add.call(),Vector3(23.722,0.,8.158))
	_capstan(add.call(),Vector3(-.542,0.,3.986))
	_racks(add.call(),Vector3(-7.49,0.,4.32))
	_capstan(add.call(),Vector3(-10.69,0.,5.09))
	Stores.cloth_skip(add.call(),Vector3(-9.92,0.,-9.72),HULL)
	var van:B=add.call()
	van.park(Vector3(7.99,-.009,-8.26),.064,1,HULL)
	var service:B=add.call()
	service.park(Vector3(23.351,-.008,-.102),-.144,0,TIDE)
