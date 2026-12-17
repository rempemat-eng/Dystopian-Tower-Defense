extends Node3D
## Low Tide Works. Each storm channel follows the same road samples and
## outward normal as its Tender. The ordinary running lane stays dry.
const Span:=preload("res://src/bank_span.gd")
const Wear := preload("res://src/asphalt.gd")
const MapDef:=preload("res://src/map.gd")
const Batch:=preload("res://src/fieldworks.gd")
const Survey:=preload("res://src/road_survey.gd")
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
var _engaged:=0.
var _rest:=Vector3.ONE*.27

func _init(layout:MapDef):
	map=layout
	zones=map.equipment.pockets
	sides=map.equipment.sides

# At a low angle a legal verge behind the elevated return projects
# into the deck. Test the ghost's surveyed toe against the rails.
func masks_site(foot:Vector2)->bool:
	var rise:=Span.height(foot.x)
	if rise<=.35:return false
	var center:=MapDef.projected_foot(Vector3(foot.x,rise-.12,.4))
	return absf(foot.y-center.y)<1.32

func light(sun:DirectionalLight3D,camera:Camera3D):
	# Sun breaks under a squall from the seaward side. Light the visible
	# cab faces, keep a cool fill under the approach and bridge deck.
	sun.position=Vector3(-11.6,10.45,5.9)
	sun.look_at(Vector3.ZERO)
	sun.light_color=Color("fff0d8")
	sun.light_energy=1.11
	camera.environment.ambient_light_color=Color("c8d7e1")
	camera.environment.ambient_light_energy=.56

var fixed_surface:MeshInstance3D

func _ready():
	b.fixed_upright=true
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
	_service()
	fixed_surface=b.finish("SeaWall")
	add_child(fixed_surface)
	add_child(glow.finish("WorkLights",true))
	add_child(Survey.new(map))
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
	# Reserve the green of the incoming tide for the three playable banks.
	# The distant sea and settling tanks pick up the slate sky instead.
	var ink:Color=map.palette.estuary
	var foam:Color=map.palette.foam
	var deep:=ink.lerp(INK,.21) if channel else INK.lerp(ink,.28)
	var crest:=ink.lerp(foam,.28) if channel else STEEL.lerp(ink,.46)
	mat.set_shader_parameter("deep",deep.srgb_to_linear())
	mat.set_shader_parameter("crest",crest.srgb_to_linear())
	mat.set_shader_parameter("foam_colour",foam.lerp(crest,.38 if channel else .54).srgb_to_linear())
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
		Vector3(35,SEA_LEVEL,32),Vector3(-35,SEA_LEVEL,32),Color.WHITE)
	_water(ocean,false)
	var field:=FastNoiseLite.new()
	field.seed=9238
	field.frequency=.224
	field.fractal_octaves=3
	var ink:Color=map.palette.iron.darkened(.17)
	var cast:=Color("68786c")
	var ballast:=Color("786b50")
	var border:=PackedVector2Array(_outline())
	var bank:=PackedVector3Array()
	var subbase:=PackedVector3Array()
	for uv in border:
		bank.append(_at(uv,DECK))
		subbase.append(_at(uv,-.864))
	b.band(subbase,bank,INK)
	var order:=Geometry2D.triangulate_polygon(border)
	for t in range(0,order.size(),3):
		b.triangle(bank[order[t]],bank[order[t+1]],bank[order[t+2]],ink.lerp(cast,.42).lerp(ballast,.16))
	for j in 18:
		for i in 28:
			var p:=Vector3((i-13.5)*1.945,DECK+.004,(j-8.5)*1.554)
			if not map.rules.on_quay(map.equipment.inlet,Vector2(p.x,p.z),1.24):continue
			var cement:=ink.lerp(cast,clampf(.482+.327*field.get_noise_2dv(Vector2(p.x,p.z)),.1,.93))
			cement=cement.lerp(ballast,clampf(.34+field.get_noise_2d(p.x*.61,p.z*.67+7.),0.,.89))
			for k in 20:
				# The old 0.396 m faces overlapped adjacent slabs and flashed
				# when panning. Share every corner, including across pours.
				var u:=i*5+k%5
				var v:=j*4+k/5
				var a:=_slab(u,v)
				var c:=_slab(u+1,v+1)
				var q:=(a+c)*.5
				var w:=field.get_noise_2d(q.x*1.49,q.z*1.55)
				var cast_mix:=ink.lerp(cast,.452+.29*field.get_noise_2d(q.x,q.z))
				var tint:=cast_mix.lerp(cement,.193).lerp(ballast,clampf(.28+field.get_noise_2d(q.x*.53,q.z*.67+7.),.0,.65))
				tint=tint.lightened(.081*w) if w>0 else tint.lerp(INK,-.147*w)
				b.quad(a,_slab(u+1,v),c,_slab(u,v+1),tint)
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
	for pick in [map.sites[0],map.sites[6],map.sites[8],map.sites[9]]:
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
	b.fixed_upright=inland.fixed_upright
	b.wear=inland.wear
	_coffers()
	add_child(b.finish("PierEdges"))
	b=inland

static func _slab(i:int,j:int)->Vector3:
	return Vector3((i-70)*(1.945/5.),DECK+.004,(j-36)*(1.554/4.))

func _asphalt():
	var prev:Array[Vector3]=[]
	var old:=Vector3.ZERO
	# Wet slate shows the dark tyres and contact patch. Keep the centre
	# cool behind the warm cabs and dim the fixed lamps beside the lane.
	var colors:=[INK,STEEL,BLACK,Color("8a9384"),Color("444c51"),Color("3c454c"),Color("414950")]
	for i in map.road.size():
		var p:=_at(map.road[i],map.rules.elevation(map,map.distances[i]))
		var n:=Survey.edge(i,map.road)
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
				if index==2 and i%6<3: tint=Color("89765b")
				if index==3 and i%14==3: tint=STEEL
				if index>=4: tint=tint.darkened(.042*sin(i*.28+k*1.19))
				Wear.panel(b,prev,row,k,tint)
			var q:=p+Y*.035
			var a:=old+Y*.035
			if fmod(map.distances[i],1.69)<.70:
				Wear.stripe(b,a,q,.068,Color("b59664"))
			for side in [-1.,1.]:
				var chip:Vector3=q+n*side*rng.randf_range(.4,.77)
				var tail:=chip+Y.cross(n)*rng.randf_range(.081,.20)
				if i%4==1:b.line(chip,tail,.033,STEEL if i%3 else INK)
				if i>13 and i%12==0 and not _inlet(i,side):
					var lamp:Vector3=p+n*1.039*side
					b.box(lamp+Y*.044,Vector3(.159,.054,.109),INK)
					glow.line(lamp+Y*.081-X*.058,lamp+Y*.081+X*.058,.083,Color(BULB,.42))
		prev=row
		old=p
	# Keep debris on the lower deck and out of the air above the ramps.
	# The silt lies below peak water, so the shoulder washes clean at high tide.
	preload("res://src/asphalt.gd").new(true).lay(b,map.road.slice(0,272),.037,
		Color("675c4d"),Color("877b61"),849,[22,88,118,142,187,212,234,262])
	for i in [9,11,13]:
		var q:=_at(map.road[i],.05)
		var n:=Survey.edge(i,map.road)
		for side in [-1,1]:
			Wear.stripe(b,q,q-Y.cross(n)*.39+n*side*.53,.113,SAFE)
	var at:=_at(map.road[-1],.049)
	var end:=Survey.edge(map.road.size()-1,map.road)
	for j in 2:
		for i in 10:
			var a:=at+end*(i-5)*.206+Y.cross(end)*(.24+.21*j)
			b.line(a,a+end*.207,.21,CHALK if (i+j)%2 else BLACK)

# Godot's Vector2.orthogonal() is (y,-x). This is the same sign convention
# as the simulation. Adjacent sections share a mitred edge at the join.
func _seaward(k:int,i:int)->Vector3:
	return -Survey.edge(i,map.road)*sides[k]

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

func tide(levels:Array,pump:int,dispatched:=false):
	works.receive_order(levels.max(),dispatched)
	var changed:=pump!=current_pump
	if changed:
		if current_pump>=0:_rest[current_pump]=fposmod(_shaft(current_pump),TAU)
		current_pump=pump
		_engaged=_time
		_spin()
	for i in pools.size():
		var f:=clampf(levels[i],0.,1.)
		if _last_levels.size()<=i:_last_levels.append(-1.)
		if not changed and _last_levels[i]==f:continue
		_last_levels[i]=f
		outfall_gates[i].position.y=-.28+.461*f
		signals[i].visible=pump==i
		pools[i].visible=f>.0
		pools[i].position.y=lerpf(LOW,HIGH,f)
		water[i+1].set_shader_parameter("level",f)
		water[i+1].set_shader_parameter("pumping",pump==i)

# Integrate a short run-up from the parked angle. Switching duty keeps
# both shafts in place, even if the player only pauses for one frame.
func _shaft(i:int)->float:
	if i!=current_pump:return _rest[i]
	var age:=_time-_engaged
	return _rest[i]+7.6*(age-.15*(1.-exp(-age/.15)))

func _spin():
	for i in pumps.size():
		pumps[i].basis=Basis(X,Survey.RISE,Survey.FACE)*Basis(Z,_shaft(i))

func advance(time:float):
	if time<_engaged or time<=0.:
		_rest=Vector3.ONE*.27
		_engaged=0.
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
		var water:=Color("404e4e")
		b.triangle(p,left,right,water)
		b.colors[-2]=water.lerp(INK,.21)
		b.colors[-1]=b.colors[-2]
		if i%4==1:
			var lip:=Y*.002
			b.triangle(left+lip,left.lerp(right,.918)+lip,left.lerp(p,.193)+lip,Color("53605c"))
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
		var p:=a.lerp(z,(j+.5)/steps)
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

	# A boot-height step down at both ends, including the quay by the lamp.
	for end:Vector3 in [a,z]:
		var inward:=a.direction_to(z) if end==z else z.direction_to(a)
		b.beam(end-Y*.129,end-Y*.129+inward*.275,.78,.316,STEEL)
		var lip:=end+Y*.035+inward*.23
		b.line(lip+n*.365,lip-n*.365,.052,AMBER)

# Keep the west/east handrail openings on the actual catwalk centre lines.
# The seaward landing also has a north entry to the quay, clear of the lamp.
func _landing(p:Vector3,west:float,east:float):
	const w:=3.56
	const d:=3.23
	b.block(p-Y*.316,Vector3(w,.754,d),.253,INK)
	b.block(p+Y*.047,Vector3(w+.166,.161,d+.146),.146,STEEL)
	for side in [-1.,1.]:
		var post:Vector3=p+X*(w*.5-.216)*side
		for j in [-1.,1.]:
			var toe:Vector3=post+Z*(d*.5-.25)*j
			b.pipe(toe-Y*.758,toe+Y*.307,.159,BLACK)
			b.pipe(toe+Y*.299,toe+Y*.387,.184,HARD)
			b.pipe(toe+Y*.383,toe+Y*.482,.136,INK)
		var opening:=west if side<0. else east
		var start:=post-Z*(d*.5-.456)+Y*.118
		var finish:=post+Z*(d*.5-.456)+Y*.118
		if is_inf(opening):
			_rail(start,finish)
		else:
			var entry:=Vector3(post.x,start.y,opening)
			_rail(start,entry-Z*.493)
			_rail(entry+Z*.493,finish)

func _walkways()->Array:
	return [[Vector2(-6.85,-15.38),Vector2(3.648,-15.38)],
			[Vector2(-14.02,15.17),Vector2(1.51,15.17)]]+map.rules.WALKS

func _quay_light(uv:Vector2)->bool:
	# Two catwalks cross the old sea wall. Low bollards here would
	# emerge through the rail beam or the tread at the north stair.
	# The northern pump landing already has a pile and corner rail here.
	if uv.distance_to(Vector2(-9.964,-14.1))<.32:return false
	for walk in map.rules.WALKS:
		var foot:=Geometry2D.get_closest_point_to_segment(uv,walk[0],walk[1])
		if uv.distance_squared_to(foot)<.69*.69:return false
	return true

func _coffers():
	# Keep the old armoured quays irregular, with a dry west approach
	# continuing past the frame and an open tide inlet below the depot.
	b.block(Vector3(-30,-.421,-7),Vector3(6.5,.717,3.875),.124,STEEL)
	var coast:=_outline()
	var edges:=PackedVector2Array(coast)
	for i in range(edges.size()):
		var a:=edges[i]
		var z:=edges[(i+1)%edges.size()]
		var count:=ceili(a.distance_to(z)/.812)
		var normal:=a.direction_to(z).orthogonal()
		for j in count:
			var uv:=a.lerp(z,(j+.5)/count)
			if uv.x<-26 and absf(uv.y+7.)<2.22:continue
			var p:=_at(uv,-.322+rng.randf_range(-.029,.017))
			var heading:=-a.angle_to_point(z)
			var length:=a.distance_to(z)/count
			b.box(p,Vector3(length,.716,.268),INK if j%5 else STEEL,heading)
			b.box(p+Y*.376,Vector3(length,.056,.286),STEEL,heading)
			if j%9==3 and _quay_light(uv):
				b.pipe(p+Y*.463,p+Y*.638,.104,INK)
				glow.pipe(p+Y*.629,p+Y*.73,.099,AMBER)
			if rng.randf()<.73:
				var toe:=uv+normal*rng.randf_range(.29,.81)
				_rock(_at(toe,-.885),rng.randf_range(.35,.72),rng.randf_range(.425,.773))
	var walks:=_walkways()
	_landing(Vector3(-8.4,-.114,-15.26),INF,walks[0][0].y)
	_landing(Vector3(5.28,-.114,-15.05),walks[0][1].y,INF)
	_landing(Vector3(-15.72,-.114,15.16),INF,walks[1][0].y)
	_landing(Vector3(3.17,-.114,15.28),walks[1][1].y,walks[2][0].y)
	_landing(Vector3(21.04,-.114,12.45),walks[2][1].y,INF)
	for walk in walks:
		_span(_at(walk[0],.138),_at(walk[1],.138))
	for p in [Vector3(-15.32,.014,15.99),Vector3(3.91,.014,16.09),Vector3(-9.18,.014,-14.59)]:
		b.pump_motor(p)
	# Outboard risers. The main passes under removable plates where the
	# crew crosses it, leaving the full width between both rail openings.
	for foot in [Vector3(-7.56,0.,-14.258),Vector3(4.74,0.,-14.258),Vector3(2.85,0.,14.58)]:
		var at:=Vector3(foot.x,0.,signf(foot.z)*16.078)
		var tip:=at+Z*signf(at.z)*.747
		b.sleeve(foot,at,INK,OXIDE,.019)
		Yard._turn(b,at,Y,[[-.81,.29],[.28,.29],[.35,.23],[.611,.22]],[INK,OXIDE,TURQUOISE])
		Works.main(b,at+Y*.48,tip+Y*.48,.158,RUST)
		b.pipe(tip-Y*1.42,tip+Y*.604,.204,STEEL)
		b.pipe(tip+Y*.56,tip+Y*.683,.232,OXIDE)

func _outline()->Array:
	var result:=[Vector2(-27.32,-14.1),Vector2(27.32,-14.1)]
	for i in range(map.equipment.inlet.size()-1,-1,-1):
		result.append(map.equipment.inlet[i])
	result.append(Vector2(-27.32,14.1))
	return result

var pumps:Array[Node3D]=[]
var signals:Array[Node3D]=[]
var shower:=ShaderMaterial.new()
var mist:MultiMeshInstance3D
var splash_sites:=PackedVector3Array()

func _pump(k:int):
	var i:int=map.equipment.bank_stations[k]
	var bank:=_seaward(k,i)
	var outlet:=_at(map.road[i])+bank*2.689
	var axis:=Survey.FACE
	var up:=Survey.RISE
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
	Works.main(b,outlet+Y*.091,outlet+Y*.091-bank*.213,.109,STEEL)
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

# Falling spray lives over open water. A foreground streak across a truss
# or post reads as a white slash through steel, even with depth testing.
func _squall():
	var drops:=Batch.new()
	for i in 160:
		var offshore:=rng.randf_range(18.6,22.3)*(1. if i%2 else -1.)
		var head:=Vector3(rng.randf_range(-28.,28.),.638,offshore)
		var tail:=head+Vector3(-.061,-.119,.013)*rng.randf_range(.52,1.11)
		var color:=Color(rng.randf(),rng.randf(),0.)
		var w:=X*rng.randf_range(.009,.017)
		drops.quad(head,head+w,tail+w,tail,color)
	var body:=drops.mesh()
	shower.shader=preload("res://src/coast_rain.gdshader")
	body.name="CrossRain"
	body.material_override=shower
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.extra_cull_margin=1.6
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
	# On land show the impacts only. Use surveyed lane points with a
	# clear sky above them, away from the viaduct and its approaches.
	var open:=PackedInt32Array()
	for i in range(6,271):
		if absf(map.road[i].y) > 3.2 and is_zero_approx(map.rules.elevation(map,map.distances[i])):
			open.append(i)
	for i in mist.multimesh.instance_count*5:
		var k:=open[rng.randi_range(0,open.size()-1)]
		splash_sites.append(_at(map.road[k],.043)+Survey.edge(k,map.road)*rng.randf_range(-.67,.67))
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
		var p:=splash_sites[(j+floori(cycle)*mist.multimesh.instance_count)%splash_sites.size()]
		var r:=.032+.086*f
		mist.multimesh.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3(r,1.,r)),p))
		mist.multimesh.set_instance_color(j,Color(Color("a4beba"),.174*(1.-f)))

# A continuous embankment on either side, four longitudinal plate girders
# over the open channel. Both pier pairs stand clear of the high water bed.
func _viaduct():
	var h:=Span.RISE
	var left:=Vector3(Span.LEFT,h,.4)
	var right:=Vector3(Span.RIGHT,h,.4)
	var base:=Vector3(Span.CROSS,0,.4)
	b.beam(left-Y*.063,right-Y*.063,2.57,.144,STEEL)
	for width in [-1.134,-.375,.375,1.134]:
		var p:Vector3=left+Z*width-Y*.28
		var q:Vector3=right+Z*width-Y*.28
		b.beam(p,q,.089,.346,OXIDE)
		for dy in [-.154,.154]:
			b.beam(p+Y*dy,q+Y*dy,.212,.067,RUST)
		for j in 17:
			var at:=p.lerp(q,j/16.)
			b.box(at,Vector3(.062,.286,.158),STEEL)
			if width>1. and j%4==1:
				b.triangle(at+Z*.048-X*.051,at+Z*.048+X*.087,at+Z*.048-Y*.148,COPPER)
			if j%4==0 and width<1.:
				b.beam(at-Y*.135,at+Z*.75+Y*.14,.051,.054,STEEL)
	for side:float in [-1.,1.]:
		var pier:=base+X*3.53*side
		b.block(pier+Y*.091,Vector3(.757,.394,2.865),.094,INK)
		b.block(pier+Y*.292,Vector3(.658,.093,2.688),.061,STEEL)
		b.block(pier+Y*1.81,Vector3(.52,.272,2.63),.082,STEEL)
		for edge:float in [-1.,1.]:
			var foot:=pier+Z*.873*edge
			b.block(foot+Y*1.04,Vector3(.422,1.46,.574),.051,Color("6c776f"))
			b.beam(foot+Y*1.132,foot+Y*1.699-Z*.473*edge,.211,.273,STEEL)
			for n in 4:
				b.box(foot+Y*(.48+.124*n),Vector3(.43,.117,.587),AMBER if n%2 else INK)
			glow.box(foot+Y*1.838+Z*.479*edge,Vector3(.104,.087,.033),BULB)
		for width in [-1.134,-.375,.375,1.134]:
			b.box(pier+Z*width+Y*1.977,Vector3(.316,.101,.205),BLACK)
		var start:=Span.EAST if side>0. else Span.WEST
		var end:=Span.RIGHT if side>0. else Span.LEFT
		var stop:=Vector3(end,0,.4)
		b.block(stop+Y*.974+X*.108*side,Vector3(.614,2.137,2.978),.067,STEEL)
		b.box(stop+Y*2.22+X*.307*side,Vector3(.173,.405,2.69),INK)
		b.line(stop+Y*(h+.061)-Z*1.14,stop+Y*(h+.061)+Z*1.14,.127,INK)
		for s:float in [-1.,1.]:
			b.line(stop+X*s*.049+Y*(h+.064)-Z*1.139,stop+X*s*.049+Y*(h+.064)+Z*1.139,.029,HARD)
		# Retaining plates turn back into the earth fill on the dry side.
		# A separate, worn concrete face runs between each pair of ribs.
		for j in 20:
			var ax:=lerpf(start,end,j/20.)
			var bx:=lerpf(start,end,(j+1)/20.)
			var a:=Vector3(ax,Span.height(ax)-.015,.4)
			var z:=Vector3(bx,Span.height(bx)-.015,.4)
			b.quad(a-Z*1.267,z-Z*1.267,z+Z*1.267,a+Z*1.267,STEEL)
			for s:float in [-1.,1.]:
				var u:=a+Z*1.267*s
				var v:=z+Z*1.267*s
				var f:=Vector3(u.x,DECK,u.z+s*(.042+.074*u.y))
				var g:=Vector3(v.x,DECK,v.z+s*(.042+.074*v.y))
				var slab:=Color("68716b").darkened(rng.randf_range(.08,.18))
				b.quad(u,v,g,f,slab)
				b.beam(u,v,.101,.159,INK)
				if j%2 and j>1:
					b.beam(u,f,.119,.086,STEEL)
					b.triangle(u.lerp(v,.16)+Z*.031*s,u.lerp(v,.31)+Z*.031*s,u.lerp(f,.618)+Z*.031*s,TIE)
		for j in 2:
			var at:=stop+X*side*(.56+j*.199)+Z*1.31
			b.beam(at-Y*.059,at+Y*2.43,.112,.145,OXIDE)
			Works.main(b,at+Y*2.325,at+Y*.11,.039,RUST)
	for side:float in [-1.,1.]:
		var prev:=Vector3(Span.WEST,.018,.4+side*1.263)
		for i in range(1,85):
			var x:=lerpf(Span.WEST,Span.EAST,i/84.)
			var cur:=Vector3(x,Span.height(x)+.018,.4+side*1.263)
			b.beam(prev,cur,.127,.12,INK)
			b.beam(prev+Y*.23,cur+Y*.23,.067,.069,HARD if i%11!=4 else RUST)
			b.beam(prev+Y*.121,cur+Y*.121,.052,.049,STEEL)
			if i%2==0:b.beam(cur-Y*.055,cur+Y*.268,.07,.082,STEEL)
			if i%8==0:
				b.box(cur+Y*.292,Vector3(.124,.083,.128),INK)
				glow.box(cur+Y*.341,Vector3(.086,.028,.095),Color(BULB,.57))
			prev=cur
	for i in range(275,357):
		var a:=_at(map.road[i],Span.above(map,map.distances[i])+.046)
		var z:=_at(map.road[i+1],Span.above(map,map.distances[i+1])+.046)
		for s:float in [-1.,1.]:
			var shift:=Z*(s*.45+.036*sin(i*.247))
			if i%13!=1:b.line(a+shift,z+shift,.109,BLACK)
			if i in [278,280,282,311,313,315,349,351]:
				b.line(z,a.lerp(z,.27)+Z*.426*s,.071,Color("b4ad91"))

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
			if id=="penstock":
				# Finish at the hoist pile, leaving both ladder toes accessible.
				_rail(post-z+Y*.135,post+Z*1.489+Y*.135)
			elif id=="basin" and dir<0:
				_rail(post-z+Y*.135,post-Z*.819+Y*.135)
				_rail(post+Z*.539+Y*.135,post+z+Y*.135)
			elif dir<0:_rail(post-z+Y*.135,post+z+Y*.135)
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
		Yard._strut(b,edge,c+Y*.198,.038,HARD)
	Yard._turn(b,c,Y,[[.0,.313],[.63,.313],[.678,.366],[.746,.364],[.777,.311],[.824,.303]],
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
	# The start switch is on the outside of the rail. Route the
	# conduit alongside it so no suspended lead cuts across the steps.
	var tap:=c+X*2.228-Z*.448+Y*.831
	b.block(tap,Vector3(.171,.241,.124),.029,TURQUOISE)
	b.box(tap+Z*.069,Vector3(.069,.083,.026),AMBER)
	var end:=drive+X*.574-Y*.131
	Yard._wire(b,[end,end-Z*.421,tap+Z*.027],.043,INK)
	b.pipe(tap-Y*.346,tap,.029,STEEL,6)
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
	var header:=rack-Z*1.992+Y*.367
	Works.main(b,header-X*2.532,header+X*2.532,.121,COPPER)
	for side:float in [-1.,1.]:
		var elbow:=header+X*side*2.472
		b.pipe(elbow-Y*.501,elbow+Y*.068,.124,STEEL,9)
		b.pipe(elbow-Y*.256,elbow-Y*.182,.157,OXIDE,9)
	_rail(rack-X*2.536+Z*2.198+Y*.138,rack+X*2.536+Z*2.198+Y*.138)

# The headwall at each sump is fed by a gallery below the slab. Flush
# covers trace that gallery to a powered tide gate. The check door opens
# with its own bank and stays closed when a crew pumps the pocket.
var outfall_gates:Array[MeshInstance3D]=[]

func _drain(k:int):
	var at:=pumps[k].position
	at.y=.014
	var exit:Vector3=[Vector3(at.x,0,-14.1),Vector3(15.53,0,2.83),Vector3(-27.32,0,at.z)][k]
	if k==1:
		# Penstock to the inlet. Sleeve the run under the return fill.
		var guide:=Vector3(machine.gate.x,0.,at.z)
		_gallery(at,guide,TURQUOISE)
		_gallery(guide,exit,TURQUOISE)
	else:_gallery(at,exit,TURQUOISE)
	var n:Vector3=[-Z,Z,-X][k]
	var t:=n.cross(Y)
	var lip:=exit+n*.23
	b.beam(lip-t*.639-Y*.26,lip+t*.639-Y*.26,.503,.981,INK)
	b.beam(lip-t*.618+Y*.23,lip+t*.618+Y*.23,.538,.131,HARD)
	for s:float in [-1.,1.]:
		var side:=lip+t*.606*s
		b.beam(side-Y*.896+n*.309,side+Y*.531+n*.309,.138,.173,STEEL)
		b.pipe(side+Y*.463+n*.309,side+Y*.647+n*.309,.096,RUST)
		# A guide shoe beside the moving leaf, outboard of the lintel.
		var guide:=lip+t*.505*s+n*.374
		b.beam(guide-Y*.598,guide+Y*.422,.048,.057,INK)
		Yard._strut(b,side+n*.311+Y*.314,side-n*.31,.068,OXIDE)
		for stripe in 2:
			b.box(side+n*.311+Y*(.13+stripe*.24),Vector3(.157,.097,.181),SAFE)
	b.beam(lip+n*.203+Y*.514-t*.613,lip+n*.203+Y*.514+t*.613,.148,.132,OXIDE)
	var leaf:=Batch.new()
	leaf.beam(-t*.475,t*.475,.072,.868,STEEL)
	for i in 6:
		var crossbar:=Y*(.134*i-.334)+n*.044
		leaf.beam(crossbar-t*.462,crossbar+t*.462,.048,.048,TURQUOISE)
	leaf.beam(-t*.414-Y*.379+n*.086,t*.414+Y*.379+n*.086,.044,.055,OXIDE)
	var door:=leaf.finish("SeawardShutter%d"%(k+1))
	door.position=lip+n*.384-Y*.28
	outfall_gates.append(door)
	add_child(door)

func _gallery(a:Vector3,z:Vector3,paint:Color):
	var count:=maxi(1,ceili(a.distance_to(z)/.665))
	var dir:=a.direction_to(z)
	var side:=dir.cross(Y).normalized()
	for j in count:
		var p:=a.lerp(z,(j+.5)/count)
		p.y=-.045
		b.line(p-dir*.319,p+dir*.319,.251,INK)
		b.line(p-dir*.306+Y*.007,p+dir*.306+Y*.007,.198,STEEL)
		if j%3==0:
			b.line(p-side*.071+Y*.011,p+side*.071+Y*.011,.203,paint)
			for i in 3:
				var slot:=p+Y*.016+dir*(i-1)*.056
				b.line(slot-side*.041,slot+side*.041,.022,BLACK)

func _barrier(p:Vector3,t:Vector3,index:int):
	var along:=t.cross(Y)
	for s:float in [-1.,1.]:
		var q:=p+t*.471*s
		b.block(q+Y*.032,Vector3(.179,.153,.173),.027,STEEL)
		b.pipe(q+Y*.076,q+Y*.599,.064,INK,7)
		b.pipe(q+Y*.579,q+Y*.634,.078,AMBER,7)
		b.beam(q+Y*.375,q+Y*.102+along*.24,.048,.039,OXIDE)
	var start:=p+Y*.414-t*.469
	b.beam(start,start+t*.941,.078,.124,OXIDE)
	for j in 4:
		var off:=start+t*(.062+j*.217)
		b.beam(off,off+t*.131,.085,.127,CHALK)
	b.box(p+Y*.263+t*.425,Vector3(.133,.153,.134),INK)
	if index%2==0:glow.box(p+Y*.571+t*.471,Vector3(.094,.062,.129),AMBER)

func _service():
	# A dry lap apron beyond the release stripe keeps wagons clear of the
	# east ramp. At the west weigh-in the gate leaves stay against the wall.
	for i in map.equipment.tracks.size():
		var track:Array=map.equipment.tracks[i]
		var old:=_at(track[0],-.028)
		for j in range(1,track.size()):
			var stop:=_at(track[j],-.028)
			var axis:=old.direction_to(stop)
			var t:=axis.cross(Y)
			b.line(old-axis*.29,stop+axis*.29,.821,BLACK)
			b.line(old-axis*.265+Y*.004,stop+axis*.266+Y*.004,.696,Color("766e59"))
			for s:float in [-1.,1.]:
				var a:=old+t*.197*s+Y*.017
				var z:=stop+t*.191*s+Y*.017
				b.line(a,z,.063,TIE)
				b.line(a+t*.128*s,z+t*.117*s,.026,HARD)
			if j==1 and i!=7:
				# The west stop of the P04 barrier must clear the live lane
				# in projection and the east foot must miss the hall plinth.
				var location:=old+axis*({1:2.03,3:2.517,6:4.202}.get(i,1.76) as float)
				_barrier(location-X*.225 if i==1 else location,t,i)
			elif i==7 and j==2:
				_barrier(old+axis*.81,t,i)
			elif i==7 and j==track.size()-2:
				_barrier(stop-axis*.72,t,i)
			old=stop
	for s:float in [-1.,1.]:
		var post:=Vector3(-26.24,0.,-7.+s*1.492)
		b.block(post+Y*.034,Vector3(.456,.141,.364),.056,STEEL)
		b.pipe(post,post+Y*1.26,.106,OXIDE)
		b.pipe(post+Y*1.161,post+Y*1.33,.113,HARD)
		glow.pipe(post+Y*1.292,post+Y*1.43,.071,LENS)
		b.beam(post+Y*.434,post-X*1.163+Y*.434,.074,.119,INK)
		for n in 4:
			var q:=post+Y*.437-X*(n*.283+.042)
			b.beam(q,q-X*.141,.084,.126,AMBER)
	# The keeper’s access crosses the inlet culvert in a short box culvert.
	var culvert:=Vector3(-21.799,-.036,1.089)
	b.block(culvert,Vector3(1.87,.159,.871),.046,STEEL)
	for side:float in [-1.,1.]:
		var edge:=culvert+Z*side*.422
		b.beam(edge+Y*.053-X*.902,edge+Y*.053+X*.902,.087,.043,OXIDE)
		b.beam(edge+Y*.086-X*.902,edge+Y*.086+X*.902,.072,.022,SAFE)
	# Each bay has a set of turned loading skids, removable stops and one
	# uninterrupted strip of hardstand. Loading is possible from either end.
	b.bay(machine.wash,[TURQUOISE,STEEL,STEEL,OXIDE])
	# Leave the hoist footing clear of the stores. Three narrower stalls
	# replace four full-size ones here. The west cradles keep all four.
	_stock(machine.cradles,4,.865,3.809)
	_stock(machine.stores+X*.859,3,.744,2.292)
	# The storage crossing is below the level road west of the ramp.
	_gallery(machine.manifold,Vector3(-15.,0.,-2.36),TURQUOISE)
	_gallery(Vector3(-15.,0.,-2.36),Vector3(-15.,0.,3.5),TURQUOISE)
	# The two delivery lines approach through submerged ports. Keep the
	# scraper walkway and its steps clear above the pipe elbows.
	for west in [true,false]:
		var dir:=X*(-1. if west else 1.)
		var port:Vector3=machine.basin+dir*2.414-Y*.249
		var knee:=port+dir*.84
		var rise:=knee+Y*.584
		b.pipe(port,knee,.121,STEEL,10)
		b.pipe(knee,rise,.128,TURQUOISE,10)
		b.pipe(rise-Y*.131,rise-Y*.067,.149,OXIDE,10)
		if west:b.supply(machine.screens+X*2.659+Y*.256,rise,.131,DECK)
		else:b.supply(rise,machine.tanks-X*1.594+Y*.36,.157,DECK)
	_gallery(machine.penstock,machine.gate,OXIDE)
	for k in 3:_drain(k)

func _stock(center:Vector3,count:int,pitch:float,width:float):
	b.block(center-Y*.065,Vector3(width,.084,1.67),.165,INK)
	for j in count+1:
		var head:=center+X*(j-count*.5)*pitch
		b.line(head-Z*.804,head+Z*.812,.043,HARD)
		if j==count:continue
		var bay:=head+X*pitch*.5
		b.block(bay-Z*.689+Y*.062,Vector3(.653,.163,.108),.026,AMBER)
		if j==1:
			for side:float in [-1.,1.]:
				var sole:=bay+X*side*.26+Y*.089
				b.beam(sole-Z*.587,sole+Z*.623,.114,.195,TIE)
			for r in 7:
				var lath:=bay+Y*.211+Z*(r*.183-.543)
				b.beam(lath-X*.359,lath+X*.356,.136,.085,TIE if r%3 else COPPER)
