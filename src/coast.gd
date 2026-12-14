extends Node3D
## Low Tide Works. Each storm channel follows the same road samples and
## outward normal as its Tender. The ordinary running lane stays dry.
const MapDef:=preload("res://src/map.gd")
const Batch:=preload("res://src/quarry_mesh.gd")
const Signs:=preload("res://src/soft_ground.gd")
const Works:=preload("res://src/coast_works.gd")
const Sea:=preload("res://src/coast_water.gdshader")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const INK:=Color("132836")
const BLACK:=Color("172026")
const STEEL:=Color("456266")
const MOSS:=Color("536447")
const TURQUOISE:=Color("389687")
const COPPER:=Color("b14727")
const OXIDE:=Color("6b3831")
const RUST:=Color("883324")
const TIE:=Color("514240")
const HARD:=Color("b3c7a8")
const CHALK:=Color("eee4c7")
const SAFE:=Color("d9e957")
const AMBER:=Color("ffa534")
const BULB:=Color("ffe896")
const LENS:=Color("69fbd5")
const SEA_LEVEL:=-.734
const DECK:=-.085
const INSIDE:=.932
const OUTSIDE:=2.54
const LOW:=-.069
const HIGH:=.049
var map: MapDef
var b:=Batch.new()
var glow:=Batch.new()
var rng:=RandomNumberGenerator.new()
var water: Array[ShaderMaterial]=[]
var pools: Array[MeshInstance3D]=[]
var zones: Array
var sides: Array
var machine:={}
var current_pump:=-1
var works:Works
var _time:=0.

func _init(layout:MapDef):
	map=layout
	zones=map.equipment.pockets
	sides=map.equipment.sides

func light(sun:DirectionalLight3D,camera:Camera3D):
	sun.position=Vector3(-8.3,11.,-6.4)
	sun.look_at(Vector3.ZERO)
	sun.light_color=Color("f1f8d3")
	sun.light_energy=1.06
	camera.environment.ambient_light_color=Color("b1e3ee")
	camera.environment.ambient_light_energy=.69

var fixed_surface:MeshInstance3D

func _ready():
	rng.seed=986
	for entry in map.SCENERY:
		machine[entry[0]]=_at(entry[1])
	_shore()
	_asphalt()
	for i in zones.size():
		_channel(i)
		_pump(i)
	_station()
	fixed_surface=b.finish("SeaWall")
	add_child(fixed_surface)
	add_child(glow.finish("WorkLights",true))
	add_child(Signs.new(map))
	b=null
	glow=null
	_squall()
	tide([0.,0.,0.],-1)
	set_quality(2)
	advance(0.)

static func _at(p:Vector2,h:=0.) -> Vector3:
	return Vector3(p.x,h,p.y)

func _water(sheet:Batch,channel:bool) -> MeshInstance3D:
	var body:=sheet.mesh()
	var mat:=ShaderMaterial.new()
	mat.shader=Sea
	mat.set_shader_parameter("channel",channel)
	body.name="Pocket%d"%(pools.size()+1) if channel else "Sea"
	body.material_override=mat
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.append(mat)
	add_child(body)
	return body

# Concrete runs on two bedding directions. A second patch of damp
# aggregate sits below the dry line where salt spray collects.
func _shore():
	var ocean:=Batch.new()
	ocean.quad(Vector3(-23,SEA_LEVEL,-18),Vector3(23,SEA_LEVEL,-18),
		Vector3(23,SEA_LEVEL,19),Vector3(-23,SEA_LEVEL,19),Color.WHITE)
	_water(ocean,false)
	var field:=FastNoiseLite.new()
	field.seed=9238
	field.frequency=.224
	field.fractal_octaves=3
	var ink:=Color("273c42")
	var cast:=Color("657c72")
	var ballast:=Color("837d5e")
	var bank:=b.rim(Y*DECK,18.91,8.858,.71,0.)
	b.band(b.rim(Y*-.86,18.91,8.858,.71,0.),bank,INK)
	b.cap(bank,ink)
	for j in 11:
		for i in 19:
			var p:=Vector3((i-9.)*1.984,DECK+.004,(j-5.)*1.59)
			var cement:=ink.lerp(cast,clampf(.482+.327*field.get_noise_2dv(Vector2(p.x,p.z)),.1,.93))
			cement=cement.lerp(ballast,clampf(.34+field.get_noise_2d(p.x*.61,p.z*.67+7.),0.,.89))
			for k in 20:
				var q:=p+X*(k%5-2)*.395+Z*(k/5-1.5)*.394
				var w:=field.get_noise_2d(q.x*1.49,q.z*1.55)
				var a:=X*.198
				var c:=Z*.198
				var tint:=cement.lightened(.137*w) if w>0 else cement.lerp(INK,-.236*w)
				b.quad(q-a-c,q+a-c,q+a+c,q-a+c,tint)
				for corner in 6:
					var at:=b.verts[-1-corner]
					var wet:=field.get_noise_2d(at.x*1.49,at.z*1.55)
					b.colors[-1-corner]=tint.lerp(HARD if wet>0 else INK,.466*absf(wet))
			if (j*13+i*7)%17<3:
				var edge:=p-X*.643+Z*.541+Y*.004
				b.line(edge-X*.292,edge+X*.292,.367,BLACK)
				for k in 6:
					var blade:=edge-X*(k-2.5)*.092+Y*.003
					b.line(blade-Z*.142,blade+Z*.142,.043,STEEL)
			for j2 in 4:
				var tip:=p+X*rng.randf_range(-.78,.78)+Z*rng.randf_range(-.63,.63)+Y*(.008+.001*j2)
				var angle:=rng.randf_range(-.19,.24)
				var d:=X.rotated(Y,angle)
				var r:=rng.randf_range(.079,.337)
				b.triangle(tip-d*r*.42,tip+d*r,tip+Z*r*.293,cement.lerp(HARD,.246))
			if rng.randf()<.32:
				_puddle(p+Y*.014,rng.randf_range(.362,1.087))
			if rng.randf()<.22:
				var a:=p-Z*.748+X*.918+Y*.008
				var tip:=a-X*rng.randf_range(.29,.67)+Z*rng.randf_range(.23,.78)
				b.triangle(a,a-X*.088,tip,INK)
				b.line(tip,tip-X*.43-Z*.076,.037,INK)
	for entry in map.SCENERY:
		var p:=_at(entry[1],-.056)
		var r:Vector2=entry[2]
		b.cap(b.rim(p-X*.069+Z*.17,r.x+.154,r.y+.131,.322,.016),BLACK)
		for s in [-1.,1.]:
			var foot:Vector3=p+X*(r.x+.22)*s
			for j in 4:
				var a:=foot+Z*(.549*j-.94)
				b.line(a,a+Z*.292,.065,Color("a97d50"))
	# Salvage berths, worn nearly through to the concrete.
	for pick in [Vector2(-16.122,7.224),Vector2(-10.82,-1.217),Vector2(17.11,2.78),
				 Vector2(-4.471,1.07),Vector2(12.36,1.92),Vector2(5.271,-7.658)]:
		var p:=_at(pick,-.057)
		for i in 8:
			var a:=p+X*(i-3.5)*.289
			b.line(a+Z*.345,a-Z*.344+X*.307,.069,Color("857a57"))
		for s in [-1.,1.]:
			var at:Vector3=p+Z*.487*s
			b.line(at-X*1.217,at+X*1.409,.057,Color("908968"))
	_coffers()

func _asphalt():
	var prev:Array[Vector3]=[]
	var old:=Vector3.ZERO
	var colors:=[INK,STEEL,BLACK,HARD,Color("393e40"),Color("262b30"),Color("37373b")]
	for i in map.road.size():
		var p:=_at(map.road[i])
		var n:=Signs.edge(i,map.road)
		var row:Array[Vector3]=[]
		for f in [-1.164,-1.127,-1.038,-.948,-.899,-.711,-.471,.0,.471,.711,.899,.948,1.038,1.127,1.164]:
			var h:=.024
			if absf(f)>1. and _inlet(i,f): h=DECK+.001
			elif absf(f)>1.15: h=DECK
			elif absf(f)>1.: h=.01
			row.append(p+n*f+Y*h)
		if i:
			for k in 14:
				var index:=mini(k,13-k)
				var tint:Color=colors[index]
				if index==2 and i%6<3: tint=Color("ac8e53")
				if index==3 and i%14==3: tint=STEEL
				b.quad(prev[k],row[k],row[k+1],prev[k+1],tint)
			var q:=p+Y*.035
			var a:=old+Y*.035
			if fmod(map.distances[i],1.49)<.76:
				b.line(a,q,.082,Color("e7bb60"))
			for side in [-1.,1.]:
				var chip:Vector3=q+n*side*rng.randf_range(.4,.77)
				b.line(chip,chip+Y.cross(n)*rng.randf_range(.081,.20),.04,STEEL if i%3 else INK)
				if i%6==0 and not _inlet(i,side):
					var lamp:Vector3=p+n*1.039*side
					b.box(lamp+Y*.044,Vector3(.159,.054,.109),INK)
					glow.box(lamp+Y*.075,Vector3(.116,.021,.083),Color(BULB,.62))
		prev=row
		old=p
	for i in [9,11,13]:
		var q:=_at(map.road[i],.05)
		var n:=Signs.edge(i,map.road)
		for side in [-1,1]:
			b.line(q,q-Y.cross(n)*.39+n*side*.53,.113,SAFE)
	var at:=_at(map.road[-1],.049)
	var end:=Signs.edge(map.road.size()-1,map.road)
	for j in 2:
		for i in 10:
			var a:=at+end*(i-5)*.206-Y.cross(end)*(1.24+.21*j)
			b.line(a,a+end*.207,.21,CHALK if (i+j)%2 else BLACK)

# Godot's Vector2.orthogonal() is (y,-x). This is the same sign convention
# as the simulation. Adjacent sections share a mitred edge at the join.
func _seaward(k:int,i:int)->Vector3:
	return -Signs.edge(i,map.road)*sides[k]

func _inlet(i:int,side:float)->bool:
	for k in zones.size():
		if i>=zones[k].x and i<=zones[k].y and side*sides[k]<0: return true
	return false

func _channel(k:int):
	var first:int=zones[k].x
	var last:int=zones[k].y
	var sheet:=Batch.new()
	var prev:Array[Vector3]=[]
	for i in range(first,last+1):
		var p:=_at(map.road[i])
		var n:=_seaward(k,i)
		var row:Array[Vector3]=[]
		for offset in [[INSIDE,.036],[1.06,.029],[1.46,.009],[2.35,-.044],[OUTSIDE,-.059],
				[2.55,.137],[2.67,.175],[2.756,.133],[2.78,-.064]]:
			row.append(p+n*offset[0]+Y*offset[1])
		if i>first:
			var colors:=[STEEL,Color("707163"),Color("71634d"),TIE,INK,HARD,STEEL,INK]
			for j in 8:
				var tint:Color=colors[j]
				if j==5 and (i-first)%6<3: tint=BLACK
				if j==0 and (i-first)%9<4: tint=SAFE
				if k==0: b.quad(prev[j+1],row[j+1],row[j],prev[j],tint)
				else: b.quad(prev[j],row[j],row[j+1],prev[j+1],tint)
			var q:=_at(map.road[i-1])
			var m:=_seaward(k,i-1)
			sheet.quad(q+m*INSIDE,p+n*INSIDE,p+n*OUTSIDE,q+m*OUTSIDE,Color.WHITE)
			sheet.colors[-6]=Color.BLACK
			sheet.colors[-5]=Color.BLACK
			sheet.colors[-1]=Color.BLACK
			if (i-first)%4==1:
				for j in [1,2,3]:
					var a:=row[j]+Y*.006
					var z:=row[j+1]+Y*.006
					b.line(a,z,.068,Color("52443e"))
			if (i-first)%9==2:
				var peg:=row[6]
				b.pipe(peg-Y*.183,peg+Y*.095,.124,INK,6)
				b.pipe(peg+Y*.087,peg+Y*.142,.101,SAFE,6)
		if i in [first,last]:
			for j in 4:
				var a:=row[j]+Y*.017
				var z:=row[j+1]+Y*.017
				b.beam(a,z,.176,.058,INK)
				b.beam(a+Y*.036,z+Y*.036,.068,.031,SAFE)
			_staff(row[6])
		prev=row
	pools.append(_water(sheet,true))

func _staff(p:Vector3):
	b.pipe(p-Y*.164,p+Y*.78,.132,BLACK)
	for j in 3:
		var q:=p+Y*(.125+.217*j)
		b.pipe(q,q+Y*.098,.141,CHALK)
	b.pipe(p+Y*.748,p+Y*.832,.183,INK)
	glow.pipe(p+Y*.83,p+Y*.941,.118,BULB)
	glow.pool(p+Y*.984,Vector2(.464,.45),Color(BULB,.29))

var _last_levels:Array[float]=[]

func tide(levels:Array,pump:int):
	var changed:=pump!=current_pump
	if changed:
		current_pump=pump
		_spin()
	for i in pools.size():
		var f:=clampf(levels[i],0.,1.)
		if _last_levels.size()<=i:_last_levels.append(-1.)
		if not changed and _last_levels[i]==f:continue
		_last_levels[i]=f
		signals[i].visible=pump==i
		pools[i].visible=f>.0
		pools[i].position.y=lerpf(LOW,HIGH,f)
		water[i+1].set_shader_parameter("level",f)
		water[i+1].set_shader_parameter("pumping",pump==i)

func _spin():
	for i in pumps.size():
		var spin:=_time*7.6 if i==current_pump else .27
		pumps[i].basis=Basis(X,Signs.RISE,Signs.FACE)*Basis(Z,spin)

func advance(time:float):
	_time=time
	works.advance(time)
	_weather(time)
	_spin()
	for mat in water: mat.set_shader_parameter("clock",time)

func _station():
	works=Works.new()
	add_child(works)
	works.build(b,glow,machine)

func _puddle(p:Vector3,r:float):
	var edge:=b.ring(p.x,p.y,p.z,r,.388*r,12)
	for i in edge.size():
		edge[i]=p+(edge[i]-p)*rng.randf_range(.614,1.093)
	b.cap(edge,Color("334f52"))
	var shimmer:=Color("6f8c87")
	for i in 3:
		var a:=p+X*(r*rng.randf_range(-.534,.139))+Z*(r*.138*(i-1))+Y*(.003+i*.001)
		b.line(a,a+X*rng.randf_range(.044,r*.527),.041,shimmer)

func _rock(p:Vector3,width:float,height:float):
	var angle:=rng.randf_range(-.76,.64)
	var r:=b.rim(p,width,width*.71,.272,angle)
	var high:=b.rim(p+Y*height,width*.717,width*.568,.162,angle)
	for i in high.size():
		high[i].y+=.351*(high[i].x-p.x)
	var body:=STEEL.lerp(INK,rng.randf_range(.147,.789))
	b.band(r,high,INK)
	b.cap(high,body)
	b.triangle(high[0],high[1],high[0].lerp(high[4],.43)+Y*.019,HARD.lerp(body,.722))

func _rail(a:Vector3,z:Vector3):
	var count:=ceili(a.distance_to(z)/.801)
	for i in range(count+1):
		var p:=a.lerp(z,float(i)/count)
		b.pipe(p,p+Y*.486,.038,OXIDE,5)
		b.pipe(p+Y*.451,p+Y*.561,.043,AMBER,5)
	b.beam(a+Y*.506,z+Y*.506,.061,.053,COPPER)
	b.beam(a+Y*.25,z+Y*.25,.044,.031,INK)

func _span(a:Vector3,z:Vector3):
	var n:=a.direction_to(z).cross(Y)
	var steps:=ceili(a.distance_to(z)/.358)
	b.beam(a,z,.827,.233,BLACK)
	for j in steps:
		var p:=a.lerp(z,j/float(steps))
		b.beam(p+n*.389+Y*.135,p-n*.389+Y*.135,.276,.055,STEEL)
		if j%8==4:
			b.pipe(p-Y*1.217,p,.21,INK)
			b.pipe(p-Y*.317,p-Y*.212,.235,OXIDE)
	for side in [-1.,1.]:
		var left:Vector3=a+n*.448*side
		var right:Vector3=z+n*.448*side
		b.beam(left,right,.112,.29,OXIDE)
		_rail(left+Y*.119,right+Y*.119)

func _landing(p:Vector3,w:float,d:float):
	b.block(p-Y*.316,Vector3(w,.754,d),.253,INK)
	b.block(p+Y*.047,Vector3(w+.166,.161,d+.146),.146,STEEL)
	for side in [-1.,1.]:
		var post:Vector3=p+X*(w*.5-.216)*side
		for j in [-1.,1.]:
			var toe:Vector3=post+Z*(d*.5-.25)*j
			b.pipe(toe-Y*.758,toe+Y*.307,.159,BLACK)
			b.pipe(toe+Y*.299,toe+Y*.387,.184,HARD)
			b.pipe(toe+Y*.383,toe+Y*.482,.136,INK)
		_rail(post-Z*(d*.5-.456)+Y*.118,post+Z*(d*.5-.456)+Y*.118)

func _coffers():
	# Small piles of basalt break the waves around projecting pontoons.
	for data in [[-17.86,-9.82,2.734,2.617],[-6.33,-9.98,2.48,3.05],[3.75,-9.802,3.11,2.28],
		[12.627,-10.06,3.461,3.012],[-11.13,9.64,3.07,2.229],[1.94,10.27,3.51,3.28],
		[15.06,10.256,2.67,3.017]]:
		_landing(Vector3(data[0],-.129,data[1]),data[2],data[3])
	for row in [[-14.37,-9.031,3.76],[-2.54,-9.333,3.496],[7.88,-9.091,2.67],
			[17.91,-8.942,3.099],[-16.385,9.12,3.523],[-7.833,9.748,2.046],
			[6.202,9.687,3.24],[11.21,9.04,1.619],[18.87,9.036,2.48]]:
		for j in int(row[2]*8):
			var p:=Vector3(row[0]+rng.randf_range(-row[2],row[2]),-.868,row[1]+rng.randf_range(-.622,.592))
			_rock(p,rng.randf_range(.259,.827),rng.randf_range(.352,.982))
	for side in [-1.,1.]:
		for i in 39:
			if (side<0 and i in range(25,33)) or (side>0 and i in range(6,14)): continue
			var p:=Vector3(side*rng.randf_range(18.9,19.68),-.839,-8.847+i*.448)
			_rock(p,rng.randf_range(.38,.734),rng.randf_range(.453,.872))
	# Access between the two offshore cranes.
	_span(Vector3(-5.306,.121,-10.47),Vector3(2.354,.121,-10.47))
	_span(Vector3(5.058,.121,-10.488),Vector3(11.027,.121,-10.488))
	_span(Vector3(-9.783,.138,10.284),Vector3(.394,.138,10.284))
	_span(Vector3(3.391,.138,10.284),Vector3(13.928,.138,10.284))
	for q in [Vector3(-11.93,0,9.412),Vector3(-5.588,0,-10.031),Vector3(3.341,0,-9.661),
			Vector3(1.163,0,10.031),Vector3(15.681,0,9.815)]:
		var end:Vector3=q+Z*signf(q.z)*2.485
		var high:Vector3=q+Y*.538
		b.pipe(q-Y*.52,high,.285,OXIDE)
		b.pipe(high,end+Y*.538,.258,COPPER)
		b.pipe(end-Y*1.204,end+Y*.651,.258,OXIDE)
		for j in 3:
			var p:=high.lerp(end+Y*.538,.128+.368*j)
			b.pipe(p-Z*.082,p+Z*.082,.31,INK)
			b.pipe(p-Z*.053,p+Z*.021,.326,HARD)
		b.pipe(end+Y*.569,end+Y*.756,.311,STEEL)
		b.pipe(end+Y*.724,end+Y*.86,.191,INK)
	# Mooring buffers, old concrete breakwaters and flush navigation lights.
	for side in [-1.,1.]:
		var sign_z:=float(side)
		for i in 44:
			var p:=Vector3(-18.448+i*.856,-.37,sign_z*8.862)
			b.box(p,Vector3(.819,.662,.296),INK if i%5 else STEEL)
			b.box(p+Y*.334,Vector3(.828,.112,.337),STEEL)
			if i%7==0:
				b.pipe(p+Y*.464,p+Y*.644,.128,INK)
				glow.pipe(p+Y*.634,p+Y*.744,.094,AMBER)
				glow.pool(p+Y*.752,Vector2(.856,.721),Color(AMBER,.227))

var pumps:Array[Node3D]=[]
var signals:Array[Node3D]=[]
var shower:=ShaderMaterial.new()
var mist:MultiMeshInstance3D

func _pump(k:int):
	var i:int=map.SPILL_SITES[k]
	var bank:=_seaward(k,i)
	var outlet:=_at(map.road[i])+bank*2.689
	var axis:=Signs.FACE
	var up:=Signs.RISE
	var center:=outlet+Y*.467
	b.pipe(outlet-Y*.091,center,.284,BLACK)
	b.pipe(center-axis*.103,center+axis*.099,.474,INK,10)
	b.pipe(center+axis*.087,center+axis*.122,.413,OXIDE,10)
	b.pipe(center+axis*.127,center+axis*.133,.342,BLACK,10)
	b.pipe(outlet+Y*.149,outlet+Y*.149-bank*.543,.136,STEEL)
	b.pipe(outlet+Y*.149-bank*.436,outlet+Y*.149-bank*.534,.156,AMBER)
	var spinner:=Batch.new()
	for j in 4:
		var d:=X.rotated(Z,PI*.5*j)
		var n:=d.cross(Z)
		spinner.quad(n*.043,d*.281+n*.088,d*.267-n*.055,d*.111-n*.119,CHALK)
	spinner.pipe(Vector3.ZERO,Z*.061,.104,AMBER)
	var fan:=spinner.finish("Sump%d"%(k+1))
	add_child(fan)
	fan.position=center+axis*.165
	fan.basis=Basis(X,up,axis)
	pumps.append(fan)
	var signal_glow:=Batch.new()
	for j in 16:
		var ang:=TAU*j/16.
		var next:=TAU*(j+1)/16.
		var u:=X*cos(ang)+up*sin(ang)
		var v:=X*cos(next)+up*sin(next)
		signal_glow.quad(u*.338,v*.338,v*.43,u*.43,LENS)
	signal_glow.pool(-Y*.423,Vector2(1.381,.971),Color(LENS,.53))
	var lamp:=signal_glow.finish("PumpRunning%d"%(k+1),true)
	add_child(lamp)
	lamp.position=center+axis*.156
	signals.append(lamp)

# One fixed rain batch, and a shared set of expanding impact rings.
func _squall():
	var drops:=Batch.new()
	for i in 441:
		var head:=Vector3(rng.randf_range(-21.,23.),4.37,rng.randf_range(-14.,18.))
		var tail:=head+Vector3(-.181,-.325,.021)*rng.randf_range(.41,1.36)
		var color:=Color(rng.randf(),rng.randf(),0.)
		var w:=X*rng.randf_range(.019,.037)
		drops.quad(head,head+w,tail+w,tail,color)
	var body:=drops.mesh()
	shower.shader=preload("res://src/coast_rain.gdshader")
	body.name="CrossRain"
	body.material_override=shower
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.extra_cull_margin=5.
	add_child(body)
	var rings:=Batch.new()
	for j in 8:
		var a:=X.rotated(Y,j*PI*.25)
		var z:=X.rotated(Y,j*PI*.25+.73)
		rings.line(a,z,.166,Color.WHITE)
	var template:=rings.finish("Spatter",true)
	mist=MultiMeshInstance3D.new()
	mist.multimesh=MultiMesh.new()
	mist.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	mist.multimesh.mesh=template.mesh
	mist.multimesh.use_colors=true
	mist.multimesh.instance_count=62
	mist.material_override=template.material_override
	mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mist)
	template.free()

func set_quality(tier:int):
	mist.multimesh.visible_instance_count=[16,36,62][tier]

func _weather(time:float):
	shower.set_shader_parameter("clock",time)
	for j in mist.multimesh.visible_instance_count:
		var cycle:=time*(.768+.102*(j%4))+j*.616
		var f:=fmod(cycle,1.)
		var key:=floorf(cycle)+j*3.41
		var p:=Vector3(sin(key*1.82)*17.886,.052,cos(key*2.611)*8.137)
		var r:=.062+.157*f
		mist.multimesh.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3(r,1.,r)),p))
		mist.multimesh.set_instance_color(j,Color(Color("b5dede"),.223*(1.-f)))
