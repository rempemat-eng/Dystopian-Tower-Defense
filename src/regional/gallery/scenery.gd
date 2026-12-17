extends "res://src/regional/site.gd"
## Fourteen. The gallery is a working avalanche shed with daylight on
## the valley side. Long bays keep a clear view of the traffic inside.
const B=preload("res://src/fieldworks.gd")
const Stock=preload("res://src/regional/thaw/stock.gd")
const Yard=preload("res://src/regional/workyards.gd")
const Local=preload("res://src/regional/regions/site_kit.gd")
const Light=preload("res://src/regional/return/fleet/field_light.gd")
const Coat=preload("res://src/traffic_paint.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const BLUE:=Color("435765")
const IRON:=Color("353d42")
const CONCRETE:=Color("7b8182")
const RUST:=Color("864933")
const SAND:=Color("c29153")
const ICE:=Color("a4b5c0")
const SNOW:=Color("d3d8d5")
const SHADOW:=Color("718693")
const TOP:=Vector3(21.73,0,-9.08)
const WORKS:=Vector3(20.26,0,4.68)
const TANK:=Vector3(21.44,0,8.94)
const SILL:=2.76
const VEIN:=[Color("414d53"),Color("646f76"),Color("87919a"),Color("d2d9dc")]
var cliff:=preload("res://src/geology.gd").new(39582)
var dice:=RandomNumberGenerator.new()
var fans:=[]
var stacks:=[]
var banks:={}
var lamps:={}
var gauge:MeshInstance3D
var alarm:MeshInstance3D
var tier:=1
var previous:=-1
var warning:=0.
var last:=-1.
var fleet:={"flush":[],"boiler":[]}
var duty:={}

func stock_pin()->Vector3:return TANK+Y*1.57-X*1.13+Z*.95
func light(sun,camera):Light.light(14,camera,sun)
func set_quality(quality:int):tier=quality
func _r(a:float,b:float)->float:return dice.randf_range(a,b)

# The flat snowfield, wheel marks and road receive directional shadows
# but have no protruding parts. Keep them together in the road draw. All
# actual relief, snow banks, rock, foliage and plant remain casters.
func _fd_finish(b,path:Array,layer:float):
	super._fd_finish(b,path,layer)
	dice.seed=15431
	# Long drifts follow the west wind. Interpolate the snow rather
	# than repeating noisy flecks or individual colour blocks.
	var weather:=FastNoiseLite.new()
	weather.seed=243617
	weather.frequency=.22
	var prev:=[]
	for j in 78:
		var row:=[]
		for i in 129:
			var p:=Vector3((i-64)*.489+_r(-.09,.09),-.001,(j-39)*.422+_r(-.072,.072))
			var shade:=weather.get_noise_2d(p.x*.83,p.z*1.9)
			var grain:=weather.get_noise_2d(p.x*.47,(p.z+.126*p.x)*5.8+2.3*shade)
			var sun:=weather.get_noise_2d(p.x*.38,p.z*.61)
			var soil:=SHADOW.lerp(SNOW,clampf(.39+.55*shade+.24*grain+.41*sun,0.,1.))
			soil=soil.lerp(Color("716963"),smoothstep(.17,.92,grain-.71*shade)*.49)
			row.append([p,soil])
			if i and j:
				var cells:=[prev[i-1],prev[i],row[i],row[i-1]]
				b.quad(cells[0][0],cells[1][0],p,cells[3][0],soil)
				var c:int=b.colors.size()-6
				for k in [0,1,2,2,3,0]:
					b.colors[c]=cells[k][1]
					c+=1
		prev=row

func _field(b:B,map):
	b.block(Vector3(0,-.117,0),Vector3(82,.22,55),.034,ICE)
	cliff.escarpment(b,Vector3(31,-.08,-12.67),Vector3(-31,-.08,-12.9),1.86,VEIN)
	cliff.escarpment(b,Vector3(-32,-.04,13.34),Vector3(32,-.04,13.41),.83,VEIN)
	for side:float in [-1.,1.]:
		var near:=-5.98 if side<0. else -12.62
		cliff.escarpment(b,Vector3(side*26.52,-.073,near if side<0 else 12.38),Vector3(side*26.61,-.073,12.35 if side<0 else near),1.27,VEIN)
	for row:Array in map.SCENERY:
		if row[0]!="ice":continue
		var aim:=X.rotated(Y,row[3])
		var side:=aim.cross(Y)
		var centre:=Vector3(row[1].x,-.072,row[1].y)
		var half:float=row[2].x
		var next:=-half+.53
		while next<half-.42:
			var rib:=centre+aim*next+side*_r(-.089,.121)
			var width:=minf(_r(.52,.94),minf(half+next,half-next)*.77)
			var clear:=_r(.78,1.40)
			cliff.stone(b,rib,width,_r(.44,.635),clear,row[3],IRON,VEIN[1],ICE)
			cliff.stone(b,rib+Y*(clear*.65),width*.773,.392,clear*.41,row[3],VEIN[1],ICE,SNOW)
			for s:float in [-1.,1.]:
				cliff.stone(b,rib+side*(.661*s),width*.73,.244,_r(.32,.53),row[3],VEIN[1],SHADOW,ICE)
			next+=width*.8+_r(.23,.55)
	_verges(b,map)

# The outside of each turnout has a compacted-grit haunch for the cutter.
# Its outermost teeth sweep 1.424 m from centre on the sharper eastern turn.
static func extra_width(p:Vector2,side:float)->float:
	if p.x>0. and p.y<0. and side>0.:return smoothstep(12.,14.75,p.x)*.421
	if p.x<0. and p.y>0. and side<0.:return smoothstep(14.,16.24,-p.x)*.39
	return 0.

func _verges(b:B,map):
	for side:float in [-1.,1.]:
		var prev:=[]
		for i in range(1,map.road.size()-1):
			var p:Vector2=map.road[i]
			var axis:Vector2=map.road[i-1].direction_to(map.road[i+1]).orthogonal()*side
			var t:float=map.distances[i]
			var inside:=absf(p.x+2.)<8.45 and absf(p.y+.47+.165*p.x)<1.
			var extra:=extra_width(p,side)
			var toe:=1.103+extra+.073*cos(t*2.16)+.061*sin(t*6.15)
			var depth:=.059+.031*cos(t*1.912+side)+.021*sin(6.91*t)
			var spread:=.114+.078*sin(t*2.13)+.041*sin(t*1.13)
			var row:=[]
			for corner:Array in [[.99,.003],[1.294+extra,.004],[toe,-.003],[minf(toe+.079,1.284+extra),depth*.72],[1.29+extra,depth],[1.32+spread+extra,-.002]]:
				var v:=p+axis*float(corner[0])
				row.append(Vector3(v.x,-.011 if inside else float(corner[1]),v.y))
			if prev:
				for k in [0,2,3,4]:
					var tint:Color=[Color("6d665f"),B.TAR,CONCRETE,SHADOW,ICE][k]
					var a:Array=[prev[k],row[k],row[k+1],prev[k+1]]
					if side>0:a.reverse()
					b.quad(a[0],a[1],a[2],a[3],tint.lerp(SHADOW,_r(.03,.36)+.25*absf(sin(3.18*t))))
			prev=row
	for upper:bool in [true,false]:
		var key:="Upper" if upper else "Lower"
		var t:float=map.distances[18*(6 if upper else 17)]
		var pile:=B.new()
		for i in range(1,map.road.size()-1):
			var diff:float=map.distances[i]-t
			if diff< -3.11 or diff>1.62:continue
			var p:Vector2=map.road[i]
			var axis:Vector2=map.road[i-1].direction_to(map.road[i+1]).orthogonal()
			# Pile the heavy snow on the outside of the shoulder so a
			# rider already overtaking has room to complete the pass.
			var toe:=p+axis*_r(1.514,1.566)
			var wind:=smoothstep(-3.11,-2.3,diff)*(1.-smoothstep(.8,1.62,diff))
			cliff.stone(pile,Vector3(toe.x,-.043,toe.y),.314,.129,_r(.29,.48)*wind,-axis.angle()-PI*.5,SHADOW,ICE,SNOW)
		var rise:=pile.finish(key+" plough discharge")
		rise.visible=false
		add_child(rise)
		banks[key]=rise

# The gable bearing follows the surveyed mouth-to-mouth slope. Shield the
# uphill half with concrete slats and rock-catching steel over the valley.
# Clear headroom and wide bays keep the rear mass of the convoy visible.
func _gallery(b:B,row:Array):
	var yaw:float=row[3]
	var axis:=X.rotated(Y,yaw)
	var normal:=axis.cross(Y)
	var mid:=Vector3(row[1].x,0,row[1].y)
	var half:float=row[2].x-.151
	const COUNT:=6
	var span:=half*2./COUNT
	for i in COUNT+1:
		var centre:=mid+axis*(-half+i*span)
		var bridge:=centre+Y*SILL
		b.beam(bridge-normal*1.65,bridge+normal*1.656,.219,.211,IRON)
		b.beam(bridge-normal*1.65+Y*.093,bridge+normal*1.656+Y*.093,.28,.041,CONCRETE)
		for s:float in [-1.,1.]:
			var root:=centre+normal*(1.527*s)
			var head:=root+Y*SILL
			b.block(root+Y*.153,Vector3(.414,.368,.296),.041,CONCRETE,yaw)
			b.block(root+Y*1.416,Vector3(.201,2.446,.185),.019,BLUE,yaw)
			for d:float in [-1.,1.]:
				b.box(root+normal*.09*d+Y*1.407,Vector3(.244,2.409,.035),IRON,yaw)
			for h:float in [.422,.611,2.326]:
				b.box(root+Y*h,Vector3(.261,.073,.241),SAND if h==.611 else RUST,yaw)
			b.beam(head-Y*.472,head-normal*.44*s,.104,.103,BLUE)
			if i==COUNT:continue
			b.beam(head+Y*.116,head+axis*span+Y*.116,.177,.234,CONCRETE)
			b.beam(head+Y*.242,head+axis*span+Y*.242,.147,.042,IRON)
			if s>0.:
				if i%2==1:
					var lamp:=head+axis*span*.51+normal*.097
					b.block(lamp,Vector3(.42,.124,.18),.026,IRON,yaw)
					b.box(lamp+normal*.086-Y*.011,Vector3(.334,.062,.034),Color("d4a965"),yaw)
				continue
			for j in 5:
				var h:=.253+j*.515
				b.block(root+axis*span*.5+Y*h,Vector3(span-.201,.499,.139),.012,
					CONCRETE.lerp(BLUE,_r(.21,.63)),yaw)
				for x:float in [.218,span-.218]:
					var pin:=root+axis*x+Y*h
					b.pipe(pin+normal*.054,pin+normal*.097,.026,IRON,6)
			# The lintel crosses each joint. Slumped snow and broken tips
			# follow the back wall rather than extending into the road.
			var drift:=root+axis*(span*.5)+Y*2.961+normal*.596
			b.block(drift-Y*.041,Vector3(span-.015,.193,1.277),.02,CONCRETE,yaw)
			for k in 8:
				var spot:=drift+axis*((k-3.5)*.317)+Y*.021
				var depth:=.13+.045*sin(i*2.9+.71*k)+.045*sin(k*.534)
				cliff.stone(b,spot,.437,_r(.333,.58),depth,yaw,SHADOW,SHADOW,ICE)
			for k in 3:
				var cleat:=drift-axis*.933+axis*k*.211-normal*.593
				b.beam(cleat,cleat+normal*1.249,.07,.228,IRON)
			for j in range(1,8):
				var across:=bridge+axis*(span*j/8.)+Y*.159
				b.beam(across-normal*.39,across+normal*1.524,.09,.097,BLUE)
				if j%3:continue
				var icicle:=across+normal*1.581
				b.pipe(icicle,icicle-Y*_r(.137,.412),.033,ICE,7,.006)
			for d:float in [.024,.592,.934]:
				var strip:=bridge+normal*d+Y*.208
				b.beam(strip,strip+axis*span,.03,.032,B.ZINC)
			for d:float in [-1.,1.]:
				var brace:=bridge+axis*span*.5+Y*.211+normal*.405
				b.beam(brace-axis*span*.481-normal*.93*d,brace+axis*span*.481+normal*.93*d,.04,.039,RUST)
		if i==0 or i==COUNT:
			var bearing:=axis*(-1. if i==0 else 1.)
			for s:float in [-1.,1.]:
				var ear:=bridge+normal*1.454*s+bearing*.113
				b.pipe(ear,ear+bearing*.059,.087,IRON,10)
				b.pipe(ear+bearing*.059,ear+bearing*.063,.064,SAND,10)
	_plant_access(b,mid-axis*half,axis,normal,half,yaw)
	# Lamps hung at the mouth nearest each turnout switch as the train
	# raises its thrower. There is no pole planted in a passing lane.
	for key:String in ["Lower","Upper"]:
		var edge:=mid+axis*half*(-1. if key=="Lower" else 1.)+normal*1.527
		b.block(edge+Y*1.614+normal*.132,Vector3(.156,.321,.123),.018,IRON,yaw)
		var lens:=B.new()
		lens.pipe(edge+Y*1.679+normal*.172,edge+Y*1.679+normal*.218,.061,Color("ffc263"),12)
		lamps[key]=lens.finish(key+" discharge light")
		lamps[key].visible=false
		add_child(lamps[key])

func _stack(b:B,foot:Vector3,h:float):
	b.block(foot+Y*1.561,Vector3(.43,.331,.477),.023,IRON)
	b.pipe(foot+Y*1.68,foot+Y*h,.137,RUST,14)
	for lift:float in [1.79,h-.321,h-.097]:
		b.pipe(foot+Y*lift,foot+Y*(lift+.063),.156,IRON,14)
	b.pipe(foot+Y*h,foot+Y*(h+.023),.12,B.TAR,14)
	# Steam from the actual outlets, driven by the simulation clock.
	var vapour:=MeshInstance3D.new()
	var steam:=QuadMesh.new()
	steam.size=Vector2(1.22,1.69)
	vapour.mesh=steam
	vapour.position=foot+Vector3(-.066,h+.816,-.189)
	vapour.rotation=Vector3(-.22,0.,PI)
	vapour.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://src/regional/thaw/steam.gdshader")
	mat.set_shader_parameter("fleck",Coat.STOCK)
	mat.set_shader_parameter("curl",_r(1.,10.15))
	mat.set_shader_parameter("gain",.71)
	vapour.material_override=mat
	stacks.append(vapour)
	add_child(vapour)

func _fan(b:B,p:Vector3):
	b.pipe(p-Z*.32,p,.326,IRON,20)
	b.pipe(p,p+Z*.018,.295,B.TAR,20)
	var air:=B.new()
	for i in 6:
		var axis:=X.rotated(Z,i*PI/3.)
		var side:=axis.cross(Z)
		air.quad(axis*.039-side*.021,axis*.249-side*.096,axis*.266+side*.027,axis*.052+side*.038,CONCRETE)
		air.quad(axis*.052+side*.038,axis*.266+side*.027,axis*.249-side*.096,axis*.039-side*.021,CONCRETE)
	air.pipe(Vector3.ZERO,Z*.063,.066,SAND,12)
	var rotor:=air.finish("Purge impeller")
	add_child(rotor)
	rotor.position=p+Z*.031
	fans.append(rotor)
	for d:float in [-1.,1.]:
		var end:=p+Y*.215*d+Z*.125
		b.beam(end-X*.216,end+X*.216,.024,.017,BLUE)
		for s:float in [-1.,1.]:b.pipe(end+X*.216*s,end+X*.216*s-Z*.147,.018,IRON,6)
	for j in range(-3,4):
		var end:=p+Z*.127+X*j*.063
		b.pipe(end-Y*.218,end+Y*.219,.007,B.CAST,5)

func _house(b:B,p:Vector3,tag:String):
	b.bay(p,[BLUE,RUST,B.ZINC,IRON,RUST,BLUE])
	for x:float in ([-1.64,-1.21,-.342,.002,.913,1.569] if p==TOP else [-1.26,-.913,1.354]):
		var along:=p-Z*.71+X*x+Y*1.644
		cliff.stone(b,along,.383,.303,_r(.091,.145),.21,SHADOW,ICE,SNOW)
	var lintel:=p-X*.907+Z*1.19+Y*1.214
	for s:float in [-1.,1.]:
		var bracket:=lintel+X*.346*s
		b.beam(bracket-Z*.364,bracket,.051,.062,IRON)
	Local.plate(b,lintel,tag,1.233,.226,BLUE,.119)
	_stack(b,p-X*1.237+Z*.29,_r(2.47,3.19))
	Yard.vent(b,p+Y*1.675+X*.376,1.2 if p==TOP else 1.74)
	_fan(b,p+X*.923+Z*.991+Y*.842)

func _heating(b:B):
	_house(b,WORKS,"BOILER 14")
	_house(b,TOP,"PLOUGH")
	# The boiler house takes a shorter second flue over the oil feed.
	_stack(b,WORKS+X*1.604-Z*.437,2.579)
	b.block(TANK-X*2.364,Vector3(2.11,.051,2.23),.077,CONCRETE)
	b.block(TANK-X*2.56+Y*.028,Vector3(.903,.032,1.47),.037,BLUE)
	b.pipe(TANK-Y*.047,TANK+Y*.16,1.576,IRON,30)
	b.pipe(TANK+Y*.16,TANK+Y*2.18,1.336,BLUE,32)
	for h:float in [.178,.817,1.484,2.107]:
		b.pipe(TANK+Y*h,TANK+Y*(h+.059),1.369,IRON,32)
	b.pipe(TANK+Y*1.326,TANK+Y*1.443,1.34,SAND,32)
	b.pipe(TANK+Y*2.18,TANK+Y*2.394,1.305,CONCRETE,32,.621)
	b.pipe(TANK+Y*2.369,TANK+Y*2.456,.484,IRON,17)
	cliff.stone(b,TANK+Y*2.43,.386,.414,.119,.14,ICE,SNOW,SNOW)
	Local.tank_access(b,TANK,1.336,2.18,.54,.16,IRON)
	var origin:=WORKS+X*.732+Z*.883+Y*.38
	b.pipe(origin,origin-Z*.32+Y*.194,.156,RUST,9)
	var knee:=TANK-Z*1.397-X*.446+Y*.38
	b.supply(origin,knee,.149,0.,BLUE)
	b.pipe(knee,knee+Z*.255,.152,IRON,12)
	var gauge_foot:=TANK+Z*1.411
	Local.sight(b,gauge_foot,B.RUST)
	gauge=Local.level(SAND).finish("Fuel oil")
	gauge.position=gauge_foot+Y*Local.GLASS_Y+Z*.096
	add_child(gauge)
	var seat:=TANK+Y*2.488
	Local.cage(b,seat)
	var red:=B.new()
	red.pipe(Vector3.ZERO,Y*.124,.065,Color("ffae54"),10)
	alarm=red.finish("Line surge")
	add_child(alarm)
	alarm.position=seat+Y*.037
	alarm.visible=false

func _low_shed(b:B):
	# Overhaul bench for removed plough knives. Skids face the loading apron.
	var c:=Vector3(-22.92,0,8.15)
	b.block(c,Vector3(3.22,.178,2.342),.054,CONCRETE)
	for z:float in [-.946,.983]:
		var foot:=c+Z*z
		var lintel:=foot+Y*(1.56-.24*z)
		b.beam(lintel-X*1.519,lintel+X*1.519,.094,.125,B.TIMBER)
		for s:float in [-1.,1.]:
			b.beam(foot+X*1.424*s,lintel+X*1.424*s,.114,.123,B.PINE)
			b.beam(lintel+X*1.424*s-Y*.382,lintel+X*.928*s,.064,.079,B.TIMBER)
	b.roof(c-Z*1.111+Y*1.864,Z*2.26-Y*.532,3.164,[BLUE,B.ZINC,RUST,B.ZINC,BLUE])
	for j in 17:
		b.box(c+X*(.166*j-1.328)-Z*.947+Y*.906,Vector3(.159,1.641,.069),B.PINE.darkened(_r(.03,.33)))
	for side:float in [-.727,.727]:
		var bench:=c+X*side+Y*.119
		b.block(bench+Y*.214,Vector3(1.16,.363,1.632),.066,IRON)
		b.pipe(bench+Y*.461-Z*.541,bench+Y*.46+Z*.726,.24,BLUE,12)
		for h:float in [-.392,.225,.615]:
			b.pipe(bench+Y*.461+Z*h,bench+Y*.461+Z*(h+.066),.256,RUST,12)
		for j in 5:
			var plate:=bench+Y*.12+X*(j*.216-.458)+Z*.832
			b.beam(plate,plate+Y*.514-Z*.126,.069,.027,SAND)
	Local.plate(b,c+Y*1.347+Z*1.054,"LOW SHOP",1.164,.219,BLUE,.106)
	for j in 4:
		cliff.stone(b,c-X*(.653+j*.162)-Z*.731+Y*1.737,.229,.215,_r(.138,.267),.07,SHADOW,ICE,SNOW)

func _sled(b:B,p:Vector3,n:int):
	Yard.skid(b,p,1.435,.93)
	for side:float in [-.58,.58]:
		for rise:float in [-.326,.326]:
			var toe:=p+X*side+Z*rise
			b.beam(toe+Y*.109,toe+Y*.776,.047,.049,IRON)
	for j in n:
		var blade:=p+Y*(.225+.131*j)
		b.block(blade,Vector3(1.238,.115,.583),.028,RUST if j==n-1 else B.ZINC)
		b.beam(blade-X*.617+Z*.277,blade+X*.619+Z*.277,.049,.061,SAND)
		for i in 7:
			var pin:=blade-X*(.169*i-.51)+Z*.28
			b.pipe(pin,pin+Z*.043,.018,BLUE,6)

func _stores(fixed:B,store:Callable):
	_sled(store.call(),Vector3(-22.34,0,.17),3)
	_sled(store.call(),Vector3(21.24,0,-3.78),4)
	_oil_load(store.call(),Vector3(-20.57,0,-.03),2)
	_oil_load(store.call(),Vector3(23.04,0,-3.63),3)
	_winch(store.call(),Vector3(8.85,0,5.15))
	_winch(store.call(),Vector3(-1.38,0,-5.93))
	# Worn twin runners stop at the racks. Skids can move when a crew
	# claims the ground, the marks and chips remain pressed into the snow.
	for row in [[-22.34,.17,1.53],[-20.57,-.03,1.49],[21.24,-3.78,-2.986]]:
		for lane:float in [-.405,.405]:
			var end:=Vector3(row[0]+lane,.0011,row[1])
			for j in 7:
				var prev:=end
				end+=Z*(float(row[2])/7.)+X*_r(-.035,.062)
				if j!=5:fixed.line(prev,end,_r(.057,.108),SHADOW.lerp(ICE,.31))

func _reserve(name_:String)->Node3D:
	var boiler:=name_=="boiler"
	var vehicle:=Stock.vehicle(boiler,fleet[name_].size())
	Light.finish(vehicle,14,name_)
	vehicle.name="Heat cart "+name_
	vehicle.visible=false
	fleet[name_].append(vehicle)
	add_child(vehicle)
	return vehicle

func build_site(map):
	fixed_surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b:=B.new()
	b.fixed_upright=true
	_field(b,map)
	_gallery(b,map.SCENERY[0])
	_heating(b)
	_low_shed(b)
	_stands(b)
	_yard_stock(b,_stores)
	fixed_surface.add_child(b.finish("Snow gallery plant"))
	Stock.prepare_fleet()
	_reserve("boiler")
	for i in 2:_reserve("flush")

func _move(g,time:float,dt:float):
	var live:={}
	for e in g.enemies:
		if fleet.has(e.type):live[e.id]=e
	for id:int in duty.keys():
		if not live.has(id) or live[id].type!=duty[id].job:
			duty[id].body.visible=false
			duty.erase(id)
	for e:Dictionary in live.values():
		if not duty.has(e.id):
			var reserve:Node3D
			for model:Node3D in fleet[e.type]:
				if not model.visible:
					reserve=model
					break
			if not reserve:reserve=_reserve(e.type)
			duty[e.id]={"body":reserve,"job":e.type}
			reserve.visible=true
		var rig:Node3D=duty[e.id].body
		preload("res://src/haul_trim.gd").ride(rig,e,time,g.map.id)
		rig.rotation.y=-e.angle
		rig.position=Vector3(e.x,.022,e.z)
		var bed:=rig.get_node("Bed")
		bed.position.y=.0061*sin(e.distance*6.912+e.id*.679)
		bed.rotation.z=.0063*cos(e.distance*3.409+e.id*.332)-(.019 if e.jammed else 0.)
		for wheel in rig.get_children():
			if wheel is Stock.Crawler:wheel.roll(e.distance)
			elif wheel.has_meta("radius"):wheel.rotation.z=-e.distance/wheel.get_meta("radius")
		var active:bool=e.get("used",false) and g.rules.burn_time>0.
		if e.type=="flush":
			if active:
				for reel in bed.get_children():
					if reel.has_meta("drum"):reel.rotation.z-=4.361*dt
		else:
			var damper:=bed.get_node("Damper")
			damper.position.y=1.862+(.103+.032*cos(time*24.) if active else .0)

func sync_local(g,time:float):
	var dt:=clampf(time-last,0.,.116) if last>=0. else 0.
	last=time
	_clear_stock(g.towers)
	for key:String in banks:
		var snow:MeshInstance3D=banks[key]
		var t:float=g.rules.bank_time if key==g.rules.closure else 0.
		var rise:=smoothstep(0.,.73,t)*smoothstep(0.,.65,g.rules.BANK_SECONDS-t)
		snow.visible=rise>.001
		if snow.visible:snow.scale.y=maxf(.001,rise)
		lamps[key].visible=rise>.01 or (g.rules.throwing==key and fmod(time,.35)<.164)
	gauge.scale.y=maxf(.001,float(g.water)/g.starting_water())
	if raided(g,previous):warning=.832
	previous=g.water
	warning=maxf(0.,warning-dt)
	alarm.visible=g.water==0 or warning>0. and fmod(warning,.35)<.195
	for rotor in fans:rotor.rotation.z-=dt*(5.79 if g.wave>0 else 2.15)
	for jet in stacks:
		jet.visible=tier>0
		if jet.visible:jet.material_override.set_shader_parameter("wind",time)
	_move(g,time,dt)

# Fans of short wind-cut needles, with snow on the crowns and the lee side.
func _pine(b:B,at:Vector3,h:float):
	var tip:=at+Vector3(_r(-.246,.00),h,_r(-.098,.131))
	b.pipe(at-Y*.058,tip,.056*h,B.TIMBER,9,.011)
	for i in 58:
		if dice.randf()<.167:continue
		var t:=.179+i*.014
		var axis:=X.rotated(Y,2.395*i+at.z)
		var start:=at.lerp(tip,t)
		var width:=h*(1.-t)*_r(.225,.437)
		var end:=start+axis*width-Y*width*.432
		var centre:=start.lerp(end,.61)
		var high:=centre+Y*width*.246
		var left:=axis.cross(Y)*width
		var green:=Color("304447").lightened(_r(.0,.063))
		var colour:=green.lerp(ICE,_r(.377,.913)) if dice.randf()<.56 else green
		# The inner twig is buried inside the needle fan. Keep its dark
		# seam and side profile on two crossed strips, no enclosed caps.
		var slash:=axis.cross(Y)*.011
		b.quad(start-slash,start+slash,centre+slash,centre-slash,B.TIMBER)
		b.quad(start-Y*.012,start+Y*.012,centre+Y*.011,centre-Y*.011,B.TIMBER)
		for k:float in [-1.,1.]:
			var point:=centre+left*.338*k-Y*width*.113
			b.triangle(start,point,end,green)
			b.triangle(start,high,point,colour.darkened(.128))
			b.triangle(end,high,point,colour)
			b.triangle(start,end+left*k*.19,point,green)

func _stands(b:B):
	# The sparse tree line shares the rock footprints. Keep the verge,
	# skids and free-placement ground clear.
	for tree in [[-24.09,-3.19,1.78],[-23.37,-3.4,2.33],[-22.82,-3.07,1.53],
		[-19.82,-3.18,1.89],[-15.92,-3.02,1.37],[-13.71,-3.29,2.56],
		[-12.92,-3.239,1.524],[5.38,2.85,1.46],[6.139,3.089,2.28],
		[7.039,3.232,1.49],[10.321,3.116,1.96],[14.42,3.052,1.73],[15.231,3.081,2.314],
		[20.271,.874,1.62],[21.219,.697,2.34],[23.37,.812,1.91]]:
		_pine(b,Vector3(tree[0],0,tree[1]),tree[2])
	for group in [[-21.,-12.23,5],[-9.2,-12.09,8],[9.361,-12.01,4],[18.91,-12.114,6],
		[-22.8,12.912,7],[-7.134,13.228,4],[2.117,12.985,5],[16.112,13.189,7]]:
		for i in group[2]:
			_pine(b,Vector3(group[0]+.763*i,0,group[1]+_r(-.429,.422)),_r(.916,2.524))
	# The service crews service both portal mouths from the open yards.
	for route in [[[16.694,-6.391],[18.201,-6.169],[19.522,-6.638],[21.23,-7.81]],
		[[16.7,-5.48],[19.11,-5.24],[21.45,-4.87],[22.94,-4.27]],
		[[-18.85,5.28],[-20.06,4.38],[-21.845,3.88],[-21.49,.126]],
		[[-19.02,4.026],[-21.12,5.28],[-22.559,6.93]],
		[[-18.64,7.561],[-19.87,9.254],[-21.24,9.741],[-22.912,9.42]],
		[[9.51,7.27],[10.86,6.334],[10.136,5.606],[9.06,5.574]],
		[[15.304,7.75],[16.002,6.348],[17.018,5.608],[19.406,5.818]],
		[[1.341,-8.967],[.69,-7.182],[-.401,-6.284],[-1.018,-5.965]],
		[[-7.994,9.1],[-8.23,7.08],[-9.122,5.869],[-9.782,3.088]]]:
		var pts:=[]
		for point in route:pts.append(Vector2(point[0],point[1]))
		_FDWear.new(true).tracks(b,pts,.0024,SHADOW,BLUE.lerp(SHADOW,.51),dice.randi_range(0,9999))

# A low-voltage line under the lintel feeds both warning lamps. Isolate
# the pair from the snow sheds via the box on the western portal. Its
# door opens onto a drained, slatted platform at the end of the sled ruts.
func _plant_access(b:B,at:Vector3,axis:Vector3,normal:Vector3,depth:float,yaw:float):
	var sill:=at+normal*1.527
	var door:=sill+axis*.474
	b.block(door+Y*.071,Vector3(.758,.156,.249),.029,CONCRETE,yaw)
	b.block(door+Y*.609,Vector3(.601,.928,.178),.034,BLUE,yaw)
	b.block(door+Y*.614+normal*.098,Vector3(.538,.807,.034),.012,CONCRETE,yaw)
	for side:float in [-1.,1.]:
		var hinge:=door+axis*.241+Y*(.616+side*.267)+normal*.119
		b.pipe(hinge-Y*.055,hinge+Y*.055,.023,B.RUST,7)
	for i in 4:
		var fin:=door+Y*(.414+i*.056)+normal*.119
		b.beam(fin-axis*.161,fin+axis*.162,.023,.022,IRON)
	var knob:=door+Y*.849+normal*.111
	b.pipe(knob,knob+normal*.029,.081,IRON,10)
	b.pipe(knob+normal*.031,knob+normal*.034,.068,B.LINEN,10)
	b.beam(knob+normal*.036,knob+normal*.036+Y*.054-axis*.037,.008,.01,B.RUST)
	for j in 5:
		var cap:=door+axis*(.171*j-.34)+normal*.238
		b.beam(cap-normal*.171,cap+normal*.176,.149,.034,IRON)
	var feed:=sill+axis*.108+Y*(SILL-.075)+normal*.102
	b.pipe(door-axis*.242+Y*.997,feed,.027,B.ZINC,7)
	b.pipe(feed,feed+axis*(2.*depth-.218),.024,IRON,7)
	for shift in [0.,2.*depth-.218]:
		var line:Vector3=feed+axis*float(shift)
		b.pipe(line,line-Y*.981,.026,IRON,8)
		b.pipe(line-Y*.981,line-Y*.981+axis*(-.088 if shift==0 else .088),.026,B.ZINC,8)
	# Maintenance ladder stands one jamb over, served by the same apron.
	var foot:=sill+axis*(depth/3.)+normal*.157
	for side:float in [-1.,1.]:
		var stile:=foot+axis*.176*side
		b.pipe(stile-Y*.022,stile+Y*3.153,.022,RUST,8)
		for h:float in [.307,1.57,2.856]:
			var rise:=stile+Y*h
			b.pipe(rise,sill+axis*(depth/3.)+Y*h,.015,B.ZINC,7)
	for j in 15:
		var rung:=foot+Y*(.151+.195*j)
		b.pipe(rung-axis*.176,rung+axis*.176,.016,SAND if j%4==0 else B.ZINC,7)

func _oil_load(b:B,p:Vector3,n:int):
	Yard.skid(b,p,1.426,.947)
	for i in n:
		var at:=p+X*(-.455+.457*i)+Y*.176
		b.pipe(at,at+Y*.619,.208,BLUE if i else RUST,16)
		for h:float in [.007,.192,.403,.604]:
			b.pipe(at+Y*h,at+Y*(h+.022),.22,IRON,16)
		b.pipe(at+Y*.619,at+Y*.627,.179,B.ZINC,16)
		b.pipe(at+X*.112+Y*.624,at+X*.112+Y*.647,.039,IRON,8)
		var band:=at+Y*.651
		b.beam(band-Z*.19,band+Z*.192,.048,.029,B.PINE)
		for s:float in [-1.,1.]:
			b.beam(band+Z*.185*s,at+Z*.358*s-Y*.054,.046,.027,B.PINE)
	if n==2:
		var kit:=p+X*.43+Y*.333
		b.block(kit,Vector3(.377,.321,.58),.033,B.TIMBER)
		for side in [-1.,1.]:
			var cleat:=kit+Z*.174*float(side)+Y*.165
			b.beam(cleat-X*.192,cleat+X*.191,.055,.041,B.PINE)

func _winch(b:B,p:Vector3):
	# Portable snow-fence wire winch, reeved and locked on its towing skid.
	Yard.skid(b,p,1.54,.987)
	var centre:=p+Y*.538
	for s:float in [-1.,1.]:
		var cheek:=centre+X*.403*s
		b.pipe(cheek-X*.024,cheek+X*.024,.321,RUST,16)
		var bearing:=centre+X*.504*s
		for edge:float in [-1.,1.]:
			b.beam(bearing,p+X*.504*s+Z*.303*edge+Y*.143,.084,.104,BLUE)
		b.pipe(bearing-X*.134,bearing+X*.134,.078,IRON,9)
		b.pipe(bearing+X*.129*s,bearing+X*.153*s,.054,SAND,8)
	for i in 18:
		var eye:=centre-X*(.367-i*.042)
		b.pipe(eye-X*.016,eye+X*.024,.239+sin(i*3.81)*.013,B.ZINC if i%3 else CONCRETE,16)
	b.pipe(centre+Y*.05+Z*.206,p+Z*.388+Y*.169,.018,IRON,8)
	b.block(p+Z*.398+Y*.207,Vector3(.192,.093,.118),.024,B.TIMBER)
