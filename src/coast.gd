extends Node3D
## Low Tide Works. Each storm channel follows the same road samples and
## outward normal as its Tender. The ordinary running lane stays dry.
const Wear := preload("res://src/asphalt.gd")
const MapDef:=preload("res://src/map.gd")
const Batch:=preload("res://src/fieldworks.gd")
const Signs:=preload("res://src/soft_ground.gd")
const Yard:=preload("res://src/yard_steel.gd")
const Works:=preload("res://src/coast_works.gd")
const Sea:=preload("res://src/coast_water.gdshader")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const INK:=Color("1c2c32")
const BLACK:=Color("1d2224")
const STEEL:=Color("4d6363")
const MOSS:=Color("535d47")
const TURQUOISE:=Color("407667")
const COPPER:=Color("985136")
const OXIDE:=Color("683c32")
const RUST:=Color("82442f")
const TIE:=Color("514240")
const HARD:=Color("a9b69d")
const CHALK:=Color("d2ceb1")
const SAFE:=Color("d7d473")
const AMBER:=Color("e4a73d")
const BULB:=Color("e8d092")
const LENS:=Color("7ed1b3")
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
	sun.position=Vector3(-10.8,9.2,-8.1)
	sun.look_at(Vector3.ZERO)
	sun.light_color=Color("e6edce")
	sun.light_energy=.99
	camera.environment.ambient_light_color=Color("b2d2d5")
	camera.environment.ambient_light_energy=.51

var fixed_surface:MeshInstance3D

func _ready():
	rng.seed=986
	for entry in map.SCENERY:
		machine[entry[0]]=_at(entry[1])
	_shore()
	_asphalt()
	_viaduct()
	for i in zones.size():
		_channel(i)
		_pump(i)
	_station()
	_process_plant()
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
	# Match the linear vertex paint on the shore in Compatibility as well as
	# the other renderers. Bake the ocean and flood-bank tints once per pool.
	var ink:Color=map.palette.estuary.srgb_to_linear()
	var deep:=ink*Color(.94,1.22,1.04) if channel else ink*Color(.51,.41,.52)
	var crest:=ink*Color(4.3,3.84,3.15) if channel else ink*Color(2.07,2.07,2.07)
	mat.set_shader_parameter("deep",deep)
	mat.set_shader_parameter("crest",crest)
	mat.set_shader_parameter("foam_colour",map.palette.foam.srgb_to_linear())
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
	ocean.quad(Vector3(-35,SEA_LEVEL,-27),Vector3(35,SEA_LEVEL,-27),
		Vector3(35,SEA_LEVEL,28),Vector3(-35,SEA_LEVEL,28),Color.WHITE)
	_water(ocean,false)
	var field:=FastNoiseLite.new()
	field.seed=9238
	field.frequency=.224
	field.fractal_octaves=3
	var ink:Color=map.palette.iron.darkened(.17)
	var cast:=Color("68786c")
	var ballast:=Color("786b50")
	var bank:=b.rim(Y*DECK,26.782,12.736,.71,0.)
	b.band(b.rim(Y*-.86,26.782,12.736,.71,0.),bank,INK)
	b.cap(bank,ink)
	for j in 16:
		for i in 27:
			var p:=Vector3((i-13.)*1.984,DECK+.004,(j-7.5)*1.59)
			var cement:=ink.lerp(cast,clampf(.482+.327*field.get_noise_2dv(Vector2(p.x,p.z)),.1,.93))
			cement=cement.lerp(ballast,clampf(.34+field.get_noise_2d(p.x*.61,p.z*.67+7.),0.,.89))
			for k in 20:
				var q:=p+X*(k%5-2)*.395+Z*(k/5-1.5)*.394
				var w:=field.get_noise_2d(q.x*1.49,q.z*1.55)
				var a:=X*.198
				var c:=Z*.198
				var cast_mix:=ink.lerp(cast,.452+.29*field.get_noise_2d(q.x,q.z))
				var tint:=cast_mix.lerp(cement,.193).lerp(ballast,clampf(.28+field.get_noise_2d(q.x*.53,q.z*.67+7.),.0,.65))
				tint=tint.lightened(.081*w) if w>0 else tint.lerp(INK,-.147*w)
				b.quad(q-a-c,q+a-c,q+a+c,q-a+c,tint)
				for corner in 6:
					var at:=b.verts[-1-corner]
					var wet:=field.get_noise_2d(at.x*1.49,at.z*1.55)
					b.colors[-1-corner]=tint.lerp(HARD if wet>0 else INK,.558*absf(wet))
			# Old bitumen seams in the breakwater and corner repairs on cracked slabs.
			if rng.randf()<.087:
				var patch:=p-X*.61+Z*.493+Y*.008
				b.line(patch-X*.31,patch+X*.316,.343,BLACK)
				b.line(patch-X*.286+Y*.003,patch+X*.286+Y*.003,.291,STEEL)
				var rim:=patch-Z*.096+Y*.005
				b.triangle(rim-X*.27,rim+X*.065,rim-X*.2+Z*.188,OXIDE)
			if rng.randf()<.078:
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
				_puddle(p+Y*.014+X*rng.randf_range(-.57,.73)+Z*rng.randf_range(-.46,.513),rng.randf_range(.362,1.087))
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
	for pick in [Vector2(-14.2,-4),Vector2(-13.3,3.25),Vector2(20.74,-3.7),
				 Vector2(-1.861,5.15),Vector2(13.8,4.178),Vector2(7.137,6.139)]:
		var p:=_at(pick,-.057)
		for i in 8:
			var a:=p+X*(i-3.5)*.289
			b.line(a+Z*.345,a-Z*.344+X*.307,.069,Color("857a57"))
		for s in [-1.,1.]:
			var at:Vector3=p+Z*.487*s
			b.line(at-X*1.217,at+X*1.409,.057,Color("908968"))
	# Rails and rocks cut across the live sea. Keep both in the same
	# multisample buffer so a shoreline pixel can contain both surfaces.
	var inland:=b
	b=Batch.new()
	b.wear=inland.wear
	_coffers()
	add_child(b.finish("PierEdges"))
	b=inland

func _asphalt():
	var prev:Array[Vector3]=[]
	var old:=Vector3.ZERO
	var colors:=[INK,STEEL,BLACK,Color("8a9384"),Color("353d3d"),Color("2b3435"),Color("32383a")]
	for i in map.road.size():
		var p:=_at(map.road[i],map.rules.elevation(map,map.distances[i]))
		var n:=Signs.edge(i,map.road)
		var row:Array[Vector3]=[]
		for f in [-1.164,-1.127,-1.038,-.948,-.899,-.711,-.471,.0,.471,.711,.899,.948,1.038,1.127,1.164]:
			var h:=.024
			if absf(f)>1. and _inlet(i,f): h=DECK+.001
			elif absf(f)>1.15: h=DECK
			elif absf(f)>1.: h=.01
			var jitter:=rng.randf_range(-.014,.014) if absf(f)>.82 else .0
			row.append(p+n*(f+jitter)+Y*h)
		if i:
			for k in 14:
				var index:=mini(k,13-k)
				var tint:Color=colors[index]
				if index==2 and i%6<3: tint=Color("a08656")
				if index==3 and i%14==3: tint=STEEL
				if index>=4: tint=tint.darkened(.081*sin(i*.28+k*1.19))
				Wear.panel(b,prev[k],row[k],row[k+1],prev[k+1],tint)
			var q:=p+Y*.035
			var a:=old+Y*.035
			if fmod(map.distances[i],1.49)<.76:
				Wear.stripe(b,a,q,.082,Color("cfaf69"))
			for side in [-1.,1.]:
				var chip:Vector3=q+n*side*rng.randf_range(.4,.77)
				b.line(chip,chip+Y.cross(n)*rng.randf_range(.081,.20),.04,STEEL if i%3 else INK)
				if i%6==0 and not _inlet(i,side):
					var lamp:Vector3=p+n*1.039*side
					b.box(lamp+Y*.044,Vector3(.159,.054,.109),INK)
					glow.line(lamp+Y*.081-X*.058,lamp+Y*.081+X*.058,.083,Color(BULB,.62))
		prev=row
		old=p
	# Keep debris on the lower deck and out of the air above the ramps.
	# The silt lies below peak water, so the shoulder washes clean at high tide.
	preload("res://src/asphalt.gd").new(true).lay(b,map.road.slice(0,287),.037,
		Color("675c4d"),Color("877b61"),849,[22,88,118,142,187,212,234,272])
	for i in [9,11,13]:
		var q:=_at(map.road[i],.05)
		var n:=Signs.edge(i,map.road)
		for side in [-1,1]:
			Wear.stripe(b,q,q-Y.cross(n)*.39+n*side*.53,.113,SAFE)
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
				if sides[k]>0.: b.quad(prev[j+1],row[j+1],row[j],prev[j],tint)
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
	var bank:=X.rotated(Y,rng.randf_range(-.82,.591))*r
	var side:=bank.cross(Y)*rng.randf_range(.178,.612)
	var shift:=rng.randf_range(.0,TAU)
	var edge:=PackedVector3Array()
	for i in 19:
		var theta:=TAU*i/19.+rng.randf_range(-.103,.103)
		var extent:=.839+.198*cos(theta*3.+shift)+rng.randf_range(-.154,.142)
		edge.append(p+(bank*cos(theta)+side*sin(theta))*extent)
	for i in edge.size():
		var left:=edge[i]
		var right:=edge[(i+1)%edge.size()]
		var water:=Color("334442")
		b.triangle(p,left,right,water)
		b.colors[-2]=water.lerp(INK,.41)
		b.colors[-1]=b.colors[-2]
		if i%4==1:
			b.triangle(left,left.lerp(right,.918),left.lerp(p,.193),Color("5f776f"))
	for i in rng.randi_range(1,4):
		var a:=p+bank*rng.randf_range(-.29,.12)+side*rng.randf_range(-.31,.31)+Y*(.003+i*.001)
		b.line(a,a+X*r*rng.randf_range(.08,.264),.028,Color("70837c"))

var basalt:=preload("res://src/geology.gd").new(31887)

func _rock(p:Vector3,width:float,height:float):
	# Basalt riprap, with green weed just above the tide line and
	# lighter salt bleaching on the corners exposed to spray.
	var angle:=rng.randf_range(-1.53,1.41)
	var tone:=STEEL.lerp(Color("706b60"),rng.randf_range(.06,.548))
	var depth:=width*rng.randf_range(.439,.918)
	var cap:=tone.lerp(HARD,rng.randf_range(.104,.491))
	basalt.stone(b,p,width,depth,height,angle,BLACK,tone,cap,false,SEA_LEVEL)
	if width>.47 and rng.randf()<.62:
		var axis:=X.rotated(Y,angle)
		for i in rng.randi_range(1,3):
			var tip:=p+axis*width*rng.randf_range(.62,.989)+Z*rng.randf_range(-.321,.281)
			var r:=width*rng.randf_range(.154,.397)
			basalt.stone(b,tip,r,r*.783,height*rng.randf_range(.39,.707),angle+.476,INK,tone,STEEL,false,SEA_LEVEL)

func _rail(a:Vector3,z:Vector3):
	var count:=ceili(a.distance_to(z)/.801)
	for i in range(count+1):
		var t:=(i+rng.randf_range(-.127,.162))/count if i>0 and i<count else float(i)/count
		var p:=a.lerp(z,t)
		# Square-section stanchions. Unpainted caps mark failed repairs.
		b.box(p+Y*.28,Vector3(.073,.56,.073),OXIDE)
		var cap:=p+Y*.563+Z*.039
		var paint:=AMBER if i%11!=6 else STEEL
		b.quad(cap-X*.037,cap+X*.037,cap+X*.037-Y*.105,cap-X*.037-Y*.105,paint)
		b.line(cap-Z*.079,cap,.074,paint)
	b.beam(a+Y*.506,z+Y*.506,.061,.053,COPPER)
	b.beam(a+Y*.25,z+Y*.25,.044,.031,INK)

func _span(a:Vector3,z:Vector3):
	var n:=a.direction_to(z).cross(Y)
	var steps:=ceili(a.distance_to(z)/.358)
	b.beam(a,z,.827,.233,BLACK)
	for j in steps:
		var p:=a.lerp(z,j/float(steps))
		var top:=p+Y*(.163+rng.randf_range(-.014,.008))
		var tread:=STEEL.lerp(TIE,rng.randf_range(.0,.43)) if rng.randf()>.13 else COPPER
		b.line(top+n*.389,top-n*.389,rng.randf_range(.258,.312),tread)
		var rim:=top+a.direction_to(z)*.138
		b.quad(rim+n*.389,rim-n*.389,rim-n*.389-Y*.05,rim+n*.389-Y*.05,INK)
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
		_landing(Vector3(data[0]*1.41,-.129,data[1]*1.44),data[2]*1.41,data[3]*1.44)
	for row in [[-14.37,-9.031,3.76],[-2.54,-9.333,3.496],[7.88,-9.091,2.67],
			[17.91,-8.942,3.099],[-16.385,9.12,3.523],[-7.833,9.748,2.046],
			[6.202,9.687,3.24],[11.21,9.04,1.619],[18.87,9.036,2.48]]:
		for j in int(row[2]*8):
			var p:=Vector3((row[0]+rng.randf_range(-row[2],row[2]))*1.41,-.868,row[1]*1.44+rng.randf_range(-.622,.592))
			_rock(p,rng.randf_range(.259,.827),rng.randf_range(.352,.982))
	for side in [-1.,1.]:
		for i in 57:
			if (side<0 and i in range(8,18)) or (side>0 and i in range(22,33)): continue
			var p:=Vector3(side*rng.randf_range(26.618,27.692),-.839,-12.642+i*.448+rng.randf_range(-.332,.379))
			_rock(p,rng.randf_range(.38,.734),rng.randf_range(.453,.872))
	# Access between the two offshore cranes.
	_span(Vector3(-7.48,.121,-15.08),Vector3(3.32,.121,-15.08))
	_span(Vector3(7.13,.121,-15.1),Vector3(15.55,.121,-15.1))
	_span(Vector3(-13.79,.138,14.81),Vector3(.56,.138,14.81))
	_span(Vector3(4.78,.138,14.81),Vector3(19.64,.138,14.81))
	for q in [Vector3(-11.93,0,9.412),Vector3(-5.588,0,-10.031),Vector3(3.341,0,-9.661),
			Vector3(1.163,0,10.031),Vector3(15.681,0,9.815)]:
		q*=Vector3(1.41,1.,1.44)
		var end:Vector3=q+Z*signf(q.z)*3.16
		var high:Vector3=q+Y*.538
		Yard._turn(b,q,Y,[[-.52,.296],[.092,.297],[.16,.241],[.644,.244],[.757,.194]],
			[INK,HARD,OXIDE,STEEL,COPPER])
		Works.main(b,high,end+Y*.538,.245,COPPER)
		Yard._turn(b,end,Y,[[-1.204,.258],[.588,.261],[.626,.319],[.678,.318],[.737,.212],[.80,.211]],
			[OXIDE,INK,HARD,INK,STEEL,INK])
		for j in 3:
			var p:=high.lerp(end+Y*.538,.128+.368*j+rng.randf_range(-.077,.082))
			Yard._strut(b,p+X*.218+Y*.145,p+X*.369+Y*.145,.046,HARD)
		var cable:=high+X*.347+Y*.129
		Yard._wire(b,[cable-Y*.556,cable,cable+end-q,cable+end-q-Y*.787],.064,INK)
		var toe:Vector3=q.lerp(end,.496)
		for side in [-1.,1.]:
			var leg:Vector3=toe+X*.323*side
			b.beam(leg-Y*.884,leg+Y*.566,.101,.127,STEEL)
		b.beam(toe-X*.389+Y*.258,toe+X*.389+Y*.258,.166,.163,OXIDE)
	# The near piers are still worked. Rubber fenders hang at unequal
	# heights on short straps below salvaged cable reels and a pump skid.
	for post in [Vector3(-14.198,.0,15.61),Vector3(.622,.0,15.927),
			Vector3(4.789,.0,15.124),Vector3(19.337,.0,15.642)]:
		var tire:Vector3=post-Y*.266
		for i in 14:
			var a:=X.rotated(Z,TAU*i/14.)
			var next:=X.rotated(Z,TAU*(i+1)/14.)
			b.pipe(tire+a*.271,tire+next*.271,.097,BLACK,6)
		b.beam(post+Y*.129-Z*.314,tire+Y*.212,.054,.05,TIE)
	for row in [[-15.643,14.326,.414],[-15.456,15.207,.333],[3.654,15.864,.316],[20.521,14.877,.38]]:
		var spindle:=Vector3(row[0],.054,row[1])
		var radius:float=row[2]
		b.pipe(spindle,spindle+Y*.511,radius*.814,INK,12)
		for h in [.0,.48]:
			b.pipe(spindle+Y*h,spindle+Y*(h+.057),radius,TIE if h==.0 else COPPER,12)
		b.pipe(spindle+Y*.531,spindle+Y*.576,.123,INK,8)
		b.pipe(spindle+Y*.573,spindle+Y*.588,.056,STEEL,8)
	b.pump_motor(Vector3(2.886,.01,13.614))
	b.lead(Vector3(3.154,.318,13.88),Vector3(3.651,.366,15.874),.238,.039)
	b.fence(Vector3(19.994,.014,13.017),Vector3(22.521,.016,13.14),2)
	# Mooring buffers, old concrete breakwaters and flush navigation lights.
	for side in [-1.,1.]:
		var sign_z:=float(side)
		for i in 62:
			var p:=Vector3(-26.108+i*.856,-.37+rng.randf_range(-.024,.018),sign_z*12.72+rng.randf_range(-.082,.047))
			b.box(p,Vector3(.819,.662,.296),INK if i%5 else STEEL)
			var cap:=p+Y*.39
			b.line(cap-X*.414,cap+X*.414,.337,STEEL)
			cap+=Z*.169
			b.quad(cap-X*.414,cap+X*.414,cap+X*.414-Y*.112,cap-X*.414-Y*.112,STEEL)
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
	b.block(outlet+Y*.063,Vector3(.851,.192,.613),.109,BLACK)
	for side in [-1.,1.]:
		var toe:Vector3=outlet+X*.333*side
		b.beam(toe+Y*.128,center+X*.336*side,.118,.253,STEEL)
		Yard._strut(b,toe+Y*.119+Z*.266,center+X*.333*side,.069,OXIDE)
	Yard._turn(b,center,axis,[[-.294,.321],[-.207,.417],[.031,.446],[.039,.496],
		[.106,.486],[.137,.449],[.138,.342],[.062,.326]],
		[INK,TURQUOISE,BLACK,OXIDE,HARD,OXIDE,STEEL,BLACK],16)
	for j in 10:
		var dir:=X.rotated(axis,j*TAU/10.)
		Yard._disk(b,center+axis*.134+dir*.463,axis,.021,INK,5)
	Works.main(b,outlet+Y*.149,outlet+Y*.149-bank*.543,.136,STEEL)
	var spinner:=Batch.new()
	for j in 4:
		var d:=X.rotated(Z,PI*.5*j)
		var n:=d.cross(Z)
		spinner.quad(n*.043,d*.281+n*.088,d*.267-n*.055,d*.111-n*.119,CHALK)
	Yard._turn(spinner,Vector3.ZERO,Z,[[-.073,.117],[.037,.112],[.063,.083],[.079,.047]],
		[INK,COPPER,AMBER,HARD],8)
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
		var head:=Vector3(rng.randf_range(-29.,32.),4.37,rng.randf_range(-20.,25.))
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
		var p:=Vector3(sin(key*1.82)*25.892,.052,cos(key*2.611)*11.986)
		var r:=.062+.157*f
		mist.multimesh.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3(r,1.,r)),p))
		mist.multimesh.set_instance_color(j,Color(Color("a4beba"),.174*(1.-f)))

# Concrete abutments sit outside both lanes, including the flooded
# shoulder. The return deck is an independent span, never a junction.
func _viaduct():
	var prev:=_at(map.road[288])
	var normal:=Signs.edge(288,map.road)
	for i in range(289,343):
		var p:=_at(map.road[i],map.rules.elevation(map,map.distances[i]))
		var n:=Signs.edge(i,map.road)
		var rib:=Y*.17
		b.beam(prev-rib,p-rib,2.31,.281,INK)
		# Wheels polish the incline. Rain runs down both ramps to the joints.
		if i%13!=1:
			for side in [-1.,1.]:
				var shift:float=side*(.371+.058*sin(i*.45))
				b.line(prev+normal*shift+Y*.04,p+n*shift+Y*.04,.112,BLACK)
		if i in [292,306,324,337]:
			var joint:=p+Y*.043
			b.line(joint-n*.907,joint+n*.907,.118,BLACK)
			b.line(joint-n*.889+Y*.004,joint+n*.889+Y*.004,.053,STEEL)
		for side in [-1.,1.]:
			var a:Vector3=prev+normal*1.13*side
			var z:Vector3=p+n*1.13*side
			b.beam(a-rib,z-rib,.144,.347,OXIDE)
			b.beam(a-Y*.047,z-Y*.047,.169,.119,COPPER)
			b.beam(a+Y*.19,z+Y*.19,.071,.064,SAFE if i%8<4 else BLACK)
			if i%2==0:
				b.beam(z-Y*.341,z+Y*.227,.099,.085,STEEL)
		if i in [307,329]:
			var base:=Vector3(p.x,0.,p.z)
			b.block(base,Vector3(.66,.24,2.66),.101,INK,.2)
			for side in [-1.,1.]:
				var toe:Vector3=base+n*.94*side
				var top:=toe+Y*(p.y-.285)
				b.beam(toe,top,.395,.393,STEEL)
				b.beam(toe+Y*.64,top-n*.56*side,.178,.189,HARD)
				b.pipe(toe+Y*.168,toe+Y*.452,.287,AMBER)
				glow.box(top+Y*.56,Vector3(.131,.139,.09),BULB)
		if i in [293,296,299,314,317,320]:
			var heading:=prev.direction_to(p)
			var head:=p+Y*.064
			for side in [-1.,1.]:
				b.line(head,head-heading*.267+n*.435*side,.091,CHALK)
		prev=p
		normal=n

# The four treatment basins use one batch with the ocean shader. Raised
# rims and trash racks distinguish them from the three ridable flood banks.
func _process_plant():
	var tanks:=Batch.new()
	for id in ["basin","screens","outfall","penstock"]:
		var p:Vector3=machine[id]
		var size:Vector2
		for entry in map.SCENERY:
			if entry[0]==id:size=entry[2]
		var a:=X*size.x
		var z:=Z*size.y
		tanks.quad(p-a-z,p+a-z,p+a+z,p-a+z,Color.WHITE)
		for dir in [-1.,1.]:
			var post:Vector3=p+a*dir
			var edge:Vector3=p+z*dir
			b.beam(post-z,post+z,.18,.328,STEEL)
			b.beam(edge-a,edge+a,.18,.328,STEEL)
			b.beam(post-z+Y*.164,post+z+Y*.164,.092,.037,HARD)
			if dir<0 or id=="penstock":_rail(post-z+Y*.135,post+z+Y*.135)
			for j in range(-1,2):
				var square:=edge+a*j
				b.box(square+Y*.175,Vector3(.308,.16,.295),OXIDE)
	_water(tanks,false).name="HeaderTanks"
	# Round flocculator. The lintel carries a geared motor and flights.
	var c:Vector3=machine.basin
	var rim:=b.ring(c.x,.09,c.z,2.293,2.293,24)
	for j in rim.size():
		var d:=rim[(j+1)%rim.size()]
		b.beam(rim[j],d,.218,.29,INK)
		b.beam(rim[j]+Y*.142,d+Y*.142,.189,.063,AMBER if j%6<2 else HARD)
		if j%2==0:b.beam(c.lerp(rim[j],.641),rim[j],.071,.112,STEEL)
	# Radial scraper beams and their hanging blades follow the circular track.
	for j in 4:
		var arm:=X.rotated(Y,.671+j*TAU*.25)
		var edge:=c+arm*2.184+Y*.17
		b.beam(c+Y*.163,edge,.083,.114,OXIDE)
		for i in 4:
			var rake:=edge-arm*(.3+i*.404)
			Yard._strut(b,rake,rake-arm.cross(Y)*.532-Y*.12,.056,STEEL)
		Yard._strut(b,edge,c+Y*.678,.038,HARD)
	Yard._turn(b,c,Y,[[.0,.416],[.63,.416],[.678,.502],[.746,.5],[.777,.376],[.824,.368]],
		[OXIDE,BLACK,STEEL,INK,TURQUOISE,HARD],14)
	_span(c-X*2.52+Y*.332,c+X*2.51+Y*.332)
	var drive:=c+Y*1.003
	Yard._turn(b,drive,X,[[-.489,.181],[-.377,.241],[-.287,.242],[-.264,.202],[.224,.203],
		[.248,.241],[.314,.241],[.364,.114],[.468,.11]],[OXIDE,HARD,INK,TURQUOISE,INK,STEEL,COPPER,INK,HARD],12)
	for j in 8:
		var rib:=drive+Y.rotated(X,TAU*j/8.)*.207
		Yard._strut(b,rib-X*.253,rib+X*.212,.034,STEEL)
	b.block(drive+X*.526-Y*.133,Vector3(.299,.477,.411),.058,TURQUOISE)
	Yard._rib(b,drive+X*.526-Y*.133+Z*.209,X*.111,Y*.172,STEEL,4)
	b.lead(drive+X*.574,c+X*2.228+Y*.783,.333,.021)
	# Screen hall. Filter cassettes get finer toward the distribution end.
	var rack:Vector3=machine.screens
	for i in 4:
		var a:=rack+X*(i-1.5)*1.296
		for j in 5+i*2:
			var foot:=a+X*(j-(2+i))*(1.05/(4+2*i))
			b.beam(foot-Z*1.526,foot+Z*1.448+Y*.42,.059,.121,STEEL)
		b.beam(a-X*.561+Y*.436+Z*1.36,a+X*.561+Y*.436+Z*1.36,.142,.198,COPPER)
		# Return chains run on two sprockets, behind removable service covers.
		var casing:=a-Z*1.521+Y*.337
		b.block(casing,Vector3(.864,.591,.635),.082,INK)
		Yard._panel(b,casing+Y*.326,X*.423,-Z*.271,.071,STEEL)
		Yard._rib(b,casing+Y*.331,X*.309,-Z*.196,TURQUOISE if i!=2 else OXIDE,6)
		for side in [-1.,1.]:
			var bearing:Vector3=casing+X*.512*side
			Yard._turn(b,bearing,X*side,[[-.188,.236],[-.069,.232],[-.052,.192],[.079,.193],[.104,.121]],
				[OXIDE,HARD,INK,STEEL,BLACK],10)
			var toe:=bearing+Z*2.864+Y*.078
			Yard._wire(b,[bearing+Y*.17,toe+Y*.059,toe-Y*.176,bearing-Y*.167],.052,OXIDE)
			Yard._strut(b,bearing+Y*.197,toe+Y*.086,.021,HARD)
		for j in 5:
			var comb:=a-Z*.971+Z*j*.498+Y*(.161+.07*j)
			Yard._strut(b,comb-X*.503,comb+X*.506,.039,STEEL)
		glow.box(a-Z*1.193+Y*.375,Vector3(.341,.058,.043),LENS)
	Works.main(b,rack-X*2.532-Z*1.992+Y*.367,rack+X*2.532-Z*1.992+Y*.367,.121,COPPER)
	_rail(rack-X*2.536+Z*2.198+Y*.138,rack+X*2.536+Z*2.198+Y*.138)
