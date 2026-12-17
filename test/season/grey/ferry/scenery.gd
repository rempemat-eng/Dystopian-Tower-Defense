extends "res://src/regional/site.gd"
## An interrupted coast. Decks leave a gap for the ferry chain and winches.
## The berth is one linked pair of tanks, supplied by two independent hoses.
const B=preload("res://src/fieldworks.gd")
const Local=preload("res://src/regional/regions/site_kit.gd")
const Steel=preload("res://src/yard_steel.gd")
const Line=preload("res://test/concepts/lineboat.gd")
const King=preload("res://test/concepts/ballast.gd")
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
const GAUGE=Vector3(17.91,0.,.11)
var fleet:={}
var hardware:={}
var sea:ShaderMaterial
var marker:MeshInstance3D
var fuel:MeshInstance3D
var glow:MeshInstance3D
var old_fuel:=20
var alarm:=-10.
var rng:=RandomNumberGenerator.new()

func light(sun,camera):
	sun.position=Vector3(-10.5,14.4,7.05)
	sun.light_color=Color("ffeccd")
	sun.light_energy=1.19
	camera.environment.ambient_light_color=Color("c6d7e5")
	camera.environment.ambient_light_energy=.46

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
		var at:=p-X*(.125+i*.251)
		b.beam(at-Z*2.18-Y*.064,at+Z*2.18-Y*.064,.245,.117,YARD.darkened(rng.randf_range(.11,.34)))
	for side:float in [-1.,1.]:
		var lip:=Z*side*2.194
		b.beam(aft+lip,p+lip,.19,.224,OX)
		for i in 9:
			var rod:=p+lip-X*(.15+i*1.918)
			b.pipe(rod,rod+Y*.422,.027,STEEL)
			if i:b.pipe(rod+Y*.414,rod+X*1.918+Y*.414,.025,WHITE)
		var base:=p-X*1.07+Z*(1.786*side)
		b.block(base+Y*.083,Vector3(1.34,.221,.59),.08,STEEL)
		b.pipe(base-Z*.262+Y*.427,base+Z*.262+Y*.427,.26,HULL,15)
		for n in 14:
			var a:=base+Z*(n*.025-.178)+Y*.427
			b.pipe(a,a+Z*.022,.27,GOLD.darkened(.09*(n%3)),15)
		for s:float in [-1.,1.]:
			var foot:=base+Z*.234*s
			b.beam(foot,foot+Y*.481,.212,.082,OX)
		var land:=p+X*1.78+Z*(1.71*side)
		b.block(land,Vector3(.371,.194,.42),.04,ZINC)
		b.pipe(land,land+Y*.399,.104,OX,12)
		b.pipe(land+Y*.35,land+Y*.435,.165,HULL,12)
		b.lead(base+Y*.62,land+Y*.319,.181,.02)
		b.beam(p+X*.22+Z*side*1.31,p-X*.39+Z*side*1.31,.18,.045,STEEL)
	for i in 3:
		var c:=p+Z*(i-1)*.84
		b.beam(c-X*.51,c+X*.42,.814,.024,ZINC.darkened(.28))
		for j in 7:
			var u:=c-X*(.44-j*.124)+Y*.016
			b.beam(u-Z*.344,u+Z*.344,.027,.018,STEEL)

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
	var code:=("DRUMS" if p.z>0 else "ROPE") if h<1.5 else ("ENGINE" if p.z>0 else "CHAIN")
	Local.plate(b,door+Z*.009+Y*1.106,code,.792,.195,HULL,.096)
	if h>=1.5:Stores.vent(b,p+Y*(h+.418)+X*.36,1.322)
	if p.z>0 and h>=1.5:
		var flue:=p+X*1.62+Y*h
		b.pipe(flue,flue+Y*.95,.128,TAR,13)
		b.pipe(flue+Y*.83,flue+Y*.967,.168,OX,13)
		b.pipe(flue+Y*.965,flue+Y*1.03,.224,ZINC,16,.126)

func build_site(map):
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

func _rollers(boat:Line):
	# Slip dollies fold down on departure. On land the launch rides on
	# a two-axle chassis, with a smaller drawbar pair under the floats.
	for hull in [boat.tug,boat.float_cart]:
		var b:=B.new()
		var cargo:bool=hull==boat.float_cart
		for axle:float in ([-.339,.32] if cargo else [-.79,.52]):
			boat.wheel(b,axle,.171,.416 if cargo else .439,GOLD if cargo else OX,hull)
			for s:float in [-1.,1.]:
				var foot:=X*axle+Z*.246*s+Y*.241
				b.beam(foot-Y*.107,foot+Y*.114,.084,.07,STEEL)
		# Rebase tyre contact after the original waterline is lifted.
		for wh in boat.wheels:
			if wh.get_parent()==hull:wh.position.y-=.241
		for i in b.verts.size():b.verts[i].y-=.241
		boat.assemble(b,"SlipDolly",Vector3.ZERO,hull)
	for patch in boat.froth:patch.hide()

func _launch(rig:Line,e:Dictionary):
	rig.roll(e.age,e.distance)
	rig.tug.position=Vector3(.58*e.carts,.241+.005*sin(e.distance*5.),0.)
	rig.float_cart.visible=e.carts>0
	rig.bridle.visible=rig.float_cart.visible
	if not rig.float_cart.visible:return
	rig.float_cart.position=Vector3(-1.464,.241+.004*cos(e.distance*6.),0.)
	rig.tug.rotation=Vector3.ZERO
	rig.float_cart.rotation=Vector3.ZERO
	var pin:=rig.tug.transform*Line.HOOK
	var d:=rig.float_cart.transform*Line.BOW-pin
	rig.bridle.transform=Transform3D(Basis(d,Y,d.normalized().cross(Y)),pin)

func _ballast(rig:King,e:Dictionary):
	rig.roll(e.distance,e.age)
	rig.radar.rotation.y=2.51*e.age
	rig.body.visible=e.type=="boss"
	rig.carts[0].visible=e.type!="boss" and e.grade==0
	rig.carts[1].visible=e.type!="boss" and e.grade==1
	rig.body.position=-X*1.057
	for i in 2:rig.carts[i].position=Vector3.ZERO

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
			if e.type=="chain":rig.scale.x=.891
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
	b.pipe(p-X*.353+Y*.594,p+X*.353+Y*.594,.271,TAR,18)
	for k in 12:
		var at:=p+X*(k*.057-.35)+Y*.594
		b.pipe(at,at+X*.053,.306,TIMBER if k%3 else GOLD,18)
	b.lead(p+Z*.269+Y*.718,p+Z*.499+Y*.186,.029,.024)

func _racks(b:B,p:Vector3):
	Stores.skid(b,p,1.765,1.05)
	for row in 2:
		for j in 4:
			var a:=p+X*(j*.408-.628)+Z*(row*.434-.217)+Y*.175
			var paint:=OX if (j+row)%3 else TIDE
			b.pipe(a,a+Y*.61,.19,paint,20)
			for u:float in [.027,.323,.572]:
				b.pipe(a+Y*u,a+Y*(u+.025),.197,STEEL,20)
			b.pipe(a+Y*.609,a+Y*.618,.136,ZINC,15)
			b.pipe(a+Y*.618+X*.11,a+Y*.634+X*.11,.031,TAR,7)
	for s:float in [-1.,1.]:
		var top:=p+X*(s*.402)+Y*.818
		b.beam(top-Z*.463,top+Z*.463,.055,.026,TIMBER)
		for v:float in [-1.,1.]:
			var q:=top+Z*.463*v
			b.beam(q,q-Y*.684,.054,.025,TIMBER)

func _stores(b:B,add:Callable):
	_apron(b,Vector3(14.87,0,-7.65),Vector3(14.2,0,-5.))
	_apron(b,Vector3(-7.43,0,-9.72),Vector3(-6.6,0,-8.14))
	_apron(b,Vector3(5.82,0,10.39),Vector3(5.84,0,6.65))
	_apron(b,Vector3(17.5,0,10.42),Vector3(17.8,0,5.84))
	_apron(b,Vector3(10.67,0,-8.64),Vector3(4.64,0,-5.52))
	_apron(b,Vector3(-.56,0,9.63),Vector3(-2.46,0,7.58))
	var oil:=Color("575855")
	for p:Vector3 in [Vector3(17.3,-.011,-2.),Vector3(15.64,-.011,5.46),Vector3(-2.63,-.011,-8.4),Vector3(8.3,-.011,8.37),Vector3(-11.93,-.011,5.28)]:
		Stores.spill(b,p,oil)
	_racks(add.call(),Vector3(-.323,0.,-9.68))
	_capstan(add.call(),Vector3(2.83,0.,-8.6))
	_racks(add.call(),Vector3(10.79,0.,-9.35))
	_capstan(add.call(),Vector3(15.28,0.,-.85))
	Stores.cloth_skip(add.call(),Vector3(12.1,0.,1.16),TIMBER)
	_racks(add.call(),Vector3(8.09,0.,10.07))
	_capstan(add.call(),Vector3(-.542,0.,3.986))
	_racks(add.call(),Vector3(-7.49,0.,4.32))
	_capstan(add.call(),Vector3(-10.69,0.,5.09))
	Stores.cloth_skip(add.call(),Vector3(-9.92,0.,-9.72),HULL)
	var van:B=add.call()
	van.park(Vector3(7.99,-.009,-8.26),.064,1,HULL)
	var service:B=add.call()
	service.park(Vector3(21.851,-.008,-.102),-.144,0,TIDE)
