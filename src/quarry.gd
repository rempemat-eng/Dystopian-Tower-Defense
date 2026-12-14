extends Node3D
## Limekiln Cut at shift change. All distances are in simulation metres.
## The weighbridge is the seam between the two feeder grades and the road
## to the water silo. Static detail shares one mesh, with a second for light.
const Wear := preload("res://src/asphalt.gd")
const MapDef := preload("res://src/map.gd")
const Batch := preload("res://src/fieldworks.gd")
const Signs := preload("res://src/soft_ground.gd")
const X := Vector3.RIGHT
const UP := Vector3.UP
const Z := Vector3.BACK
const INK := Color("212630")
const IRON := Color("343841")
const TIN := Color("606875")
const DUST := Color("94988f")
const IVORY := Color("c1bdaf")
const MOSS := Color("3c5b52")
const VERDIGRIS := Color("4a7972")
const RUST := Color("934c32")
const RED := Color("813931")
const PLATE := Color("5d413c")
const LAMP := Color("f3d896")
const FIRE := Color("e66831")
var map: MapDef
var chalk: Color
var slate: Color
var blue: Color
var sky: Color
var amber: Color
var b := Batch.new()
var glow := Batch.new()
var rng := RandomNumberGenerator.new()
var dust := FastNoiseLite.new()
var clay := Gradient.new()
var origins := {}
var kilns: Array[Vector3] = []
var sparks: MultiMeshInstance3D
var haze: MultiMeshInstance3D
var carts: Node3D
var loads: Array[MeshInstance3D] = []
var rollers: Array[MeshInstance3D] = []
var belt_base: Vector3
var belt_top: Vector3

func _init(layout: MapDef):
	map=layout
	chalk=map.palette.get("chalk",Color("a4aba3"))
	slate=map.palette.get("slate",Color("596971"))
	blue=map.palette.get("blue",Color("335c6e"))
	sky=map.palette.get("sky",Color("7fc8b7"))
	amber=map.palette.get("amber",Color("e4aa54"))

var fixed_surface:MeshInstance3D

func _ready():
	rng.seed = 27
	for item in map.SCENERY:
		origins[item[0]] = _at(item[1])
	_floor()
	_faces()
	# Paint the two approaches only up to the merge. The shared lane is
	# a single unbroken surface even when the tangent changes at the join.
	var merge := 0
	while map.road[merge]!=map.lower[merge]:
		merge+=1
	_lane(map.lower,merge,sky)
	_lane(map.road,map.road.size()-1,amber)
	# Chalk deposits stop at the weighbridge. The lower cut has a sharp
	# hairpin and gets a separate skid path before the shared lane.
	var wear := preload("res://src/asphalt.gd").new(true)
	wear.lay(b,map.lower.slice(0,merge-4),.037,slate,DUST,316,[20,33,77])
	wear.lay(b,map.road.slice(0,merge-4),.037,slate,DUST,221,[11,80])
	wear.lay(b,map.road.slice(merge+16),.037,slate,DUST,485,[18,83,177,241,322])
	_bridge(merge)
	_return_arrows(merge)
	_foundry()
	_service()
	_depot(origins.depot)
	_rail()
	fixed_surface=b.finish("ChalkAndSteel")
	add_child(fixed_surface)
	add_child(glow.finish("FurnaceLight",true))
	add_child(Signs.new(map))
	_ash()
	_weather()
	b = null
	glow = null
	set_quality(2)
	advance(0.)

func light(sun:DirectionalLight3D,camera:Camera3D):
	sun.position = Vector3(13,9,-5)
	sun.look_at(Vector3.ZERO)
	sun.light_color = Color("c9dcf3")
	sun.light_energy = .97
	camera.environment.ambient_light_color = Color("b1c4db")
	camera.environment.ambient_light_energy = .44

static func _at(p:Vector2,y:=0.0) -> Vector3:
	return Vector3(p.x,y,p.y)

func _pick(paints:Array) -> Color:
	return paints[rng.randi_range(0,paints.size()-1)]

func _stone(p:Vector3,r:float,h:float):
	var tilt := rng.randf_range(-.85,.85)
	var ratio := rng.randf_range(.51,1.13)
	# Crushed limestone stays faceted, even along the two fine shoulders.
	# Small chips only need their exposed planes and a shaded slip face.
	if r<.17:
		var blade := X.rotated(UP,tilt)*r
		var lip := blade.cross(UP)*ratio
		var ridge := p+UP*h+blade*rng.randf_range(-.37,.46)+lip*rng.randf_range(-.28,.36)
		var base := _pick([slate,IRON,TIN])
		var face := _pick([chalk,DUST,slate])
		b.triangle(p-blade,p-lip,ridge,face)
		b.triangle(p-lip,p+blade,ridge,face.darkened(.135))
		b.triangle(p+blade,p+lip,ridge,base)
		b.triangle(p+lip,p-blade,ridge,face.darkened(.28))
		return
	var upper := b.rim(p+UP*h,r*.61,r*ratio*.82,r*.24,tilt)
	for i in upper.size():
		upper[i].y += (upper[i].x-p.x)*.17
	b.band(b.rim(p-X*h*.13,r,r*ratio,r*.43,tilt),upper,_pick([slate,IRON,TIN]))
	b.cap(upper,_pick([chalk,DUST,slate]))

# The floor is a single tessellated field. A pale slurry plume flows out
# from the kilns, with colder, darker shelf gravel along the perimeter.
func _ground(p:Vector2) -> Color:
	var w := dust.get_noise_2d(p.x,p.y*1.28+.47*sin(p.x*.84))
	var grain := dust.get_noise_2d(p.x*2.1,p.y*5.2)
	var rim := smoothstep(11.,16.2,absf(p.y))+.6*smoothstep(22.,29.,absf(p.x))
	var slurry := 1.-smoothstep(1.0,6.,absf(p.y-2.+.7*sin(p.x*.72))+.29*absf(p.x+19.))
	var grade := .64+.34*w+.12*grain+.24*slurry-.31*rim
	return clay.sample(snappedf(clampf(grade,.02,.99),.04))

func _floor():
	dust.frequency=.125
	dust.seed=799
	dust.fractal_octaves=3
	clay.offsets=PackedFloat32Array([.0,.23,.48,.7,1.])
	clay.colors=PackedColorArray([Color("2b323c"),Color("434a50"),slate,Color("818b87"),chalk])
	var prev := PackedColorArray()
	const TILE := .625
	for j in 78:
		var row := PackedColorArray()
		for i in 103:
			var p:=Vector2(-31.875+TILE*i,-23+TILE*j)
			row.append(_ground(p))
			if i==0 or j==0: continue
			var a := _at(p,-.06)
			b.quad(a-(X+Z)*TILE,a-Z*TILE,a,a-X*TILE,row[i])
			b.colors[-6]=prev[i-1]
			b.colors[-5]=prev[i]
			b.colors[-2]=row[i-1]
			b.colors[-1]=prev[i-1]
		prev=row
	# Parallel saw marks, flakes of calcite and compressed wheel tracks.
	for j in 875:
		var p:=Vector2(rng.randf_range(-28,28),rng.randf_range(-14,14))
		var tint:=_ground(p)
		var near:=_at(p,-.056+.000022*j)
		var d:=(X+Z*.31).rotated(UP,.42*roundf(p.x*.25))
		var n:=d.cross(UP)
		if j%6==0:
			var length:=rng.randf_range(.47,1.78)
			for i in 3:
				var f:=near+n*.135*i
				b.triangle(f,f+d*length*rng.randf_range(.49,1.),f+n*.068,tint.lerp(slate,.6))
				b.triangle(f,f-n*.048,f+d*length,tint.lerp(chalk,.39))
		else:
			var r:=rng.randf_range(.045,.2)
			b.quad(near-d*r,near-n*r*.35,near+d*r,near+n*r*.45,tint.lerp(_pick([IRON,chalk,IVORY]),.43))
	for prop in map.SCENERY:
		var p:=_at(prop[1],-.04)
		var r:Vector2=prop[2]
		for k in 3:
			var scale_factor:=1.12-.13*k
			var edge:=b.rim(p+UP*.006*k,r.x*scale_factor,r.y*scale_factor,.44,prop[3])
			for j in edge.size():
				edge[j]+=X*.14*sin(j*3.17+k*1.6)+Z*.14*cos(j*2.49+k)
			b.cap(edge,[slate,PLATE,INK][k])
		for i in 15:
			var a := rng.randf_range(0.,TAU)
			var v:=p+Vector3(r.x*cos(a),0,r.y*sin(a))*rng.randf_range(.86,1.31)
			_stone(v,rng.randf_range(.06,.21),rng.randf_range(.07,.22))

func _lane(path:Array,last:int,paint:Color):
	var old: Array[Vector3] = []
	var length:=0.
	var prev:=Vector3.ZERO
	var normal:=Vector3.ZERO
	for i in range(last+1):
		var p:=_at(path[i],.034)
		var d:=_at(path[mini(last,i+1)]-path[maxi(0,i-1)]).normalized()
		var n:=d.cross(UP)
		var section:Array[Vector3]=[]
		for s in [-1.39,-1.12,-1.01,-.91,-.68,-.38,0.,.38,.68,.91,1.01,1.12,1.39]:
			var h:float = -.06 if absf(s)>1.2 else (.024 if absf(s)<1. else .012)
			var offset:float = s+(rng.randf_range(-.15,.15) if absf(s)>1.2 else (rng.randf_range(-.026,.026) if absf(s)>.85 else 0.))
			section.append(p+n*offset+UP*(h-p.y))
		if i>0:
			length+=prev.distance_to(p)
			var colors:=[slate,INK,Color("746b5e"),Color("393a3d"),Color("313236"),Color("373839")]
			for j in 12:
				var tint:Color=colors[mini(j,11-j)]
				if j in [3,4,7,8]: tint=tint.darkened(.081*sin(length*3.5+.95*j))
				Wear.panel(b,old[j],section[j],section[j+1],old[j+1],tint)
			if fmod(length,1.4)<.66 and i%39!=3:
				Wear.stripe(b,prev,p,.085,Color("c0aa76"))
			# Coloured castings in the first few metres match the arrows.
			if i<21 and i%3:
				for s in [-1.,1.]:
					var from:Vector3=prev+normal*s*.945+UP*.01
					Wear.stripe(b,from,p+n*s*.945+UP*.01,.085,paint)
			for side in [-1.,1.]:
				var a:Vector3=prev+normal*.887*side
				var u:Vector3=p+n*.887*side
				if i%17:
					Wear.stripe(b,a,u,.035,Color("c7b991"))
				if i%4==0:
					var lamp:Vector3 = p+n*1.077*side
					b.box(lamp,Vector3(.114,.08,.114),INK)
					var lens:=lamp+UP*.051
					b.line(lens-X*.043,lens+X*.043,.078,paint)
				if i%3:
					var chip:Vector3=p+n*side*rng.randf_range(1.15,1.39)
					_stone(chip-UP*.088,rng.randf_range(.071,.163),rng.randf_range(.071,.16))
				var patch:Vector3=p+n*side*rng.randf_range(.08,.74)
				b.line(patch,patch+d*.13,.034,_pick([Color("666562"),Color("252629")]))
		old=section
		prev=p
		normal=n
	for i in [12,14,16]:
		var center:=_at(path[i],.05)
		var away:=_at(path[i]-path[i+1]).normalized()
		for side in [-1,1]:
			Wear.stripe(b,center,center+away*.34+away.cross(UP)*.53*side,.128,paint)

# Three benches are visible in the cut faces. Saw lines split them into
# blocks on the same bedding planes instead of independent piles of stones.
func _bench(p:Vector3,w:float,d:float,h:float,yaw:float):
	var base := b.rim(p,w,d,.46,yaw)
	var face := _pick([Color("78817c"),Color("87837d"),Color("989581")])
	for layer in [[.16,1.,INK],[.51,.934,slate],[.56,.953,DUST],
			[.59,.954,IRON],[.90,.89,face],[.96,.88,TIN],[1.,.87,chalk]]:
		var q:Vector3=p+UP*h*layer[0]+X*.14*layer[0]
		var edge:=b.rim(q,w*layer[1],d*layer[1],.33,yaw)
		for j in edge.size():
			edge[j]+=X*(.071*sin(j*1.738+p.z)+rng.randf_range(-.053,.071))+Z*(.087*cos(j*2.082+p.x)+rng.randf_range(-.069,.059))
			edge[j].y+=h*.051*sin(j*2.4+p.x+p.z)
		b.band(base,edge,layer[2])
		base=edge
	b.cap(base,face)
	var center:=p+X*.14+UP*(h+.023)
	for i in [0,2,4,6]:
		var a:=base[i]+UP*.023
		var z:=base[i+1]+UP*.023
		var split:=a.lerp(z,rng.randf_range(.28,.81))
		var pit:=split.lerp(center,.34)
		b.triangle(a,split,pit,chalk)
		b.triangle(split,split.lerp(z,.14),pit,TIN)
		b.line(pit,pit.lerp(center,.53),.034,slate)
		if i==4:
			var v:=split-UP*h*.42+Z*.035
			b.pipe(split,v,.032,IRON,4)
			for j in 5:
				var tip:=v.lerp(z,.15+j*.125)
				b.pipe(tip,tip+UP*.13,.014,TIN,4)

func _faces():
	# Terraced quarry benches with two uneven cuts for the approaches.
	for side in [-1,1]:
		var x := -30.
		while x<31.:
			var w:=rng.randf_range(1.51,3.61)
			var z:=rng.randf_range(-15.1,-14.3) if side<0 else rng.randf_range(16.8,17.6)
			var h:=rng.randf_range(1.64,4.1) if side<0 else rng.randf_range(.8,2.08)
			_bench(Vector3(x,-.074,z),w,rng.randf_range(1.27,1.88),h,rng.randf_range(-.24,.2))
			x+=w*1.54
		for j in 7:
			var p:=Vector3(side*rng.randf_range(28.,28.9),-.06,-4.16+j*3.12)
			_bench(p,rng.randf_range(1.45,2.2),2.28,rng.randf_range(2.23,3.77),rng.randf_range(-.22,.19))
	# Exposed overburden on the inside of the headland and the two
	# disconnected work ledges. Keep the turning arcs open.
	var ledge:Vector3=origins.terrace
	for i in 3:
		_bench(ledge+X*2.43*(i-1),1.42,1.1,[1.22,1.72,1.36][i],-.08+i*.09)
	_bench(origins.tailings-X*1.21,1.21,1.17,2.26,-.16)
	_bench(origins.tailings+X*1.1,1.26,1.02,1.68,.14)
	ledge=origins.face
	_bench(ledge-X*1.46,.98,.82,1.84,.17)
	_bench(ledge+X*.05,1.06,.81,2.54,-.04)
	_bench(ledge+X*1.77,.83,.99,1.76,-.25)
	for x in [-24.8,-18.7,-14.64,-8.13,-5.02,.3,4.34,8.2,14.9,19.1,24.8]:
		for j in 12:
			var q:=Vector3(x+rng.randf_range(-1.29,1.39),-.057,-12.75+rng.randf_range(-.43,.34))
			_stone(q,rng.randf_range(.09,.41),rng.randf_range(.057,.31))
	for p in [Vector3(-16,0,-9.61),Vector3(-7.5,0,-13.09),Vector3(11.46,0,3.12),Vector3(19.51,0,-13.45)]:
		for side in [-1,1]:
			b.pipe(p+X*.21*side,p+X*.21*side+UP*1.96,.038,RUST)
		for k in 9:
			var v:Vector3=p+UP*(.12+.22*k)
			b.beam(v-X*.22,v+X*.22,.074,.048,amber if k%3==0 else TIN)

func _lamp(p:Vector3,height:float):
	b.pipe(p,p+UP*height,.053,INK)
	b.pipe(p,p+UP*(height*.34),.086,amber)
	var head:=p+UP*height
	b.block(head,Vector3(.38,.22,.32),.065,IRON)
	glow.box(head+Z*.158,Vector3(.266,.139,.032),LAMP)
	glow.pool(p+UP*.068,Vector2(1.18,.82),Color(FIRE,.43))
	glow.pool(head+Z*.21,Vector2(.58,.61),Color(amber,.43))

func _bridge(i:int):
	var p:=_at(map.road[i],.049)
	# The scale deck runs parallel to the common throat. Thin surface
	# plates preserve the apparent height of the ground contact shadows.
	var d:=_at(map.road[i+13]-map.road[i]).normalized()
	var n:=d.cross(UP)
	# The apron covers the seam where the two edge stripes meet. A
	# broken stop line distinguishes the gate from the other grates.
	var apron:=p-d*.39
	b.pipe(apron-UP*.016,apron-UP*.008,1.24,Color("363536"),12)
	for side in [-1,1]:
		var from:Vector3=p+X*.43*side-Z*.94
		var to:Vector3=from+X*.79*side+Z*.58
		b.line(from,to,.117,IVORY)
		b.line(from+Z*.16,to+Z*.16,.048,amber)
	b.line(p,p+d*1.98,2.04,IRON)
	for k in 10:
		var q:=p+d*(.14+.183*k)+UP*.004
		b.line(q-n*.87,q+n*.87,.142,Color("635e54"))
		# Polished by the same wheel paths, oily where engines idle.
		for off in [-.39,.39]:
			var stripe:Vector3 = q+n*off+UP*.002
			b.line(stripe-d*.067,stripe+d*.067,.155,TIN if k%3 else IRON)
		var drip := q+UP*.003+n*.071*sin(k*1.92)
		b.triangle(drip-n*.09,drip+n*.135,drip+d*.059,INK)
		for side in [-1,1]:
			var tip:Vector3=q+n*.63*side+UP*.005
			b.line(tip-n*.094,tip+n*.094,.061,INK)
	for side in [-1,1]:
		var beam:Vector3=p+n*1.076*side
		b.beam(beam,beam+d*2.05,.17,.16,INK)
		for k in 10:
			var u:=beam+d*.206*k+UP*.084
			b.line(u-n*.081,u+n*.081+d*.096,.112,amber)
		_lamp(beam+n*.074*side,.46)
		_lamp(beam+n*.074*side+d*2.,.46)

# Two faded chevrons at the approach and exit of each turning bench
# make the direction of the return leg legible before the first train.
func _return_arrows(merge:int) -> void:
	for station in [8,11,17,20]:
		var index: int = merge+station*MapDef.STEP
		var p:=_at(map.road[index],.053)
		var d:=_at(map.road[index+1]-map.road[index-1]).normalized()
		var n:=d.cross(UP)
		for j in 2:
			var tip:=p+d*(.53*j)
			for side in [-1,1]:
				b.line(tip,tip-d*.31+n*.41*side,.113,Color("d2b78c"))

func _kiln(p:Vector3,r:float,h:float):
	kilns.append(p+UP*h)
	var ring:=b.ring(p.x,-.04,p.z,r*1.1,r*1.1,12)
	# Firebrick, steel corsets and refractory lip.
	for row in [[.11,1.04,IRON],[.16,1.03,TIN],[.5,.97,RUST],[.6,.88,RED],
		[.69,.65,IRON],[.77,.58,PLATE],[.91,.58,RUST],[.96,.65,amber],[1.,.64,IRON]]:
		var next:=b.ring(p.x,row[0]*h,p.z,r*row[1],r*row[1],12)
		b.band(ring,next,row[2])
		ring=next
	b.cap(ring,INK)
	# Tide marks of soot below the lip. Each facet has a different run length.
	for k in 6:
		var a := ring[k]
		var v := ring[k+1]
		var ray := (a.lerp(v,.5)-p-UP*h).normalized()
		var top := a.lerp(v,.5)+ray*.025-UP*h*.082
		var tangent := a.direction_to(v)
		var end := top-UP*h*(.062+.071*absf(sin(p.x+k)))
		b.triangle(top-tangent*.103,top+tangent*.11,end,INK)
		b.triangle(top+tangent*.13,top+tangent*.173,end+tangent*.127,PLATE)
	for k in 12:
		var outward:=Vector3(cos(k*TAU/12.),0,sin(k*TAU/12.))
		b.beam(p+outward*r*1.04+UP*h*.13,p+outward*r*.91+UP*h*.58,.085,.10,PLATE)
	for row in [[.155,1.06],[.41,1.04],[.57,.94],[.82,.61]]:
		var v:Vector3=p+UP*row[0]*h
		b.pipe(v,v+.101*UP,r*row[1],IRON,12)
		b.pipe(v+.071*UP,v+.095*UP,r*(row[1]+.014),TIN,12)
	for k in 3:
		var rim:=glow.ring(p.x,h+.005+k*.009,p.z,r*(.53-.17*k),r*(.53-.17*k),12)
		glow.cap(rim,[FIRE,amber,LAMP][k])
	glow.pool(p+UP*(h+.05),Vector2(1.12,1.02)*r,Color(FIRE,.42))
	var door:=p+UP*h*.27+Z*r
	b.block(door,Vector3(.88*r,h*.47,.37),.08,IRON)
	glow.box(door+Z*.191,Vector3(.53*r,.33*h,.025),FIRE)
	glow.box(door+Z*.211,Vector3(.41*r,.21*h,.025),LAMP)
	for k in 3:
		b.box(door+Z*.25+UP*(.17*k-.17),Vector3(.63*r,.044,.058),INK)
	glow.pool(door+Z*.19-UP*.07,Vector2(.87,1.16),Color(FIRE,.41))
	glow.pool(p+Z*(r+.34)+UP*.031,Vector2(1.52,1.06),Color(FIRE,.38))

func _foundry():
	var p:Vector3 = origins.kiln
	_kiln(p-X*.87-Z*.16,1.04,2.73)
	_kiln(p+X*1.+Z*.12,.86,2.17)
	# Stack, white service bands and a duct feeding the taller kiln.
	var base:=p+X*.18-Z*.89
	b.pipe(base,base+UP*3.35,.26,PLATE,10,.168)
	for h in [2.2,2.65,3.1]:
		var q:Vector3=base+UP*h
		b.pipe(q,q+UP*.22,.215,IVORY)
		b.pipe(q+UP*.21,q+UP*.25,.22,IRON)
	b.pipe(base+UP*3.33,base+UP*3.46,.244,INK)
	glow.pipe(base+UP*3.46,base+UP*3.49,.17,FIRE)
	kilns.append(base+UP*3.5)
	for t in [-1,1]:
		var pipe:=base+UP*1.66
		b.pipe(pipe,pipe+X*t*1.,.122,RED)
		b.pipe(pipe+X*t*1.,pipe+X*t*1.+Z*.57,.122,TIN)
	# The incline delivers blocks from a hopper at the foot of the cut.
	var feeder:Vector3=origins.conveyor
	belt_base=feeder-X*2.18+UP*.53
	belt_top=p-X*1.16+UP*2.71-Z*.17
	var bottom:=belt_base-UP*.54-X*.134
	b.block(bottom+UP*.38,Vector3(.91,.94,1.05),.17,PLATE)
	b.block(bottom+UP*.85,Vector3(1.13,.36,1.19),.11,RUST)
	for i in 9:
		_stone(bottom+UP*.95+X*.26*(i%3-1)+Z*.26*(i/3-1),.22,rng.randf_range(.12,.31))
	b.beam(belt_base,belt_top,.68,.12,INK)
	var step:=(belt_top-belt_base)/12.
	for s in [-1,1]:
		var a:Vector3=belt_base+Z*.35*s
		b.beam(a,a+step*12.,.068,.082,amber)
		b.beam(a-UP*.39,a+step*12.-UP*.39,.068,.073,RUST)
		for i in 12:
			var q:=a+step*i
			b.beam(q,q+step-UP*.39,.049,.05,amber if i%2 else RUST)
			b.beam(q-UP*.39,q+step,.042,.05,TIN)
			if i in [3,8]:
				var foot:=Vector3(q.x,0,q.z)
				b.beam(foot,q,.135,.124,IRON)
				b.box(foot+UP*.096,Vector3(.31,.225,.29),PLATE)
	# One shared mobile chalk load, tracking the deck at a fixed pitch.
	var item:=Batch.new()
	item.block(Vector3.ZERO,Vector3(.28,.19,.39),.075,chalk)
	item.block(Vector3(-.06,.106,.05),Vector3(.14,.112,.19),.032,IVORY)
	var load_model:=item.finish("Limestone")
	for i in 7:
		var piece:MeshInstance3D=load_model if i==0 else load_model.duplicate()
		piece.rotation.z=atan2(step.y,step.x)
		add_child(piece)
		loads.append(piece)
	_lamp(p+X*2.+Z*.97,1.15)

func _crusher(p:Vector3):
	# An open hopper and a pair of linked flywheels. The discharge chute
	# terminates just inside the concrete slab.
	b.block(p+UP*.16,Vector3(2.72,.34,1.91),.3,IRON)
	for side in [-1.,1.]:
		var foot:Vector3=p+X*1.06*side+UP*.25
		for t in [-1.,1.]:
			var leg:Vector3=foot+Z*.59*t
			b.beam(leg,leg-X*.19*side+UP*1.36,.17,.15,RUST)
	b.block(p+UP*.94,Vector3(2.05,.79,1.43),.16,PLATE)
	var edge:=b.rim(p+UP*1.24,.82,.57,.086,0.)
	for step in [[1.53,.91,.62,IRON],[2.12,1.33,.88,RUST],[2.24,1.35,.92,amber]]:
		var next:=b.rim(p+UP*step[0],step[1],step[2],.11,0.)
		b.band(edge,next,step[3])
		edge=next
	b.cap(edge,INK)
	for i in 21:
		var rock:=p+UP*2.22+X*(.339*(i%7-3)+rng.randf_range(-.161,.143))+Z*(.419*(i/7-1)+rng.randf_range(-.126,.182))
		_stone(rock,rng.randf_range(.22,.39),rng.randf_range(.09,.37))
	for k in 6:
		var a:=p+UP*1.47+Z*.637+X*(k-2.5)*.31
		b.beam(a,a+UP*.64+Z*.266+X*(k-2.5)*.142,.066,.051,PLATE)
	var fly:=Batch.new()
	fly.pipe(Vector3.ZERO,Z*.21,.5,INK,12)
	fly.pipe(Z*.21,Z*.253,.431,amber,12)
	fly.pipe(Z*.253,Z*.264,.328,RED,12)
	for k in 6:
		var tip:=X.rotated(Z,TAU*k/6.)
		fly.beam(Z*.295,tip*.383+Z*.295,.073,.106,amber)
	fly.pipe(Z*.24,Z*.407,.137,IRON)
	var casting:=fly.finish("Flywheel")
	for i in 2:
		var wheel:MeshInstance3D=casting if i==0 else casting.duplicate()
		wheel.position=p+UP*.858+Z*.69+X*(i-.5)*1.08
		add_child(wheel)
		rollers.append(wheel)
	_lamp(p-X*1.28+Z*.72,1.25)

func _settling_pond(p:Vector3):
	# From rough blasted rock down through three wet benches into the
	# green lime slurry. Offset each course to suggest depth below grade.
	var edge:=b.rim(p,2.78,1.85,.69,.0)
	for step in [[2.67,1.74,.18,0.,DUST],[2.39,1.49,.2,0.,chalk],
		[2.28,1.36,.055,.08,slate],[2.07,1.26,.057,.119,VERDIGRIS],
		[1.93,1.12,.034,.182,INK],[1.79,.97,.036,.19,MOSS]]:
		var next:=b.rim(p+UP*step[2]+Z*step[3],step[0],step[1],.65,-.019)
		b.band(edge,next,step[4])
		edge=next
	b.cap(edge,Color("366f66"))
	for i in [-2,-1,0,1,2]:
		var rear:Vector3=p+X*.72*i-Z*1.66+UP*.21
		var front:Vector3=p+X*.72*i+Z*1.65+UP*.21
		b.line(rear+Z*.133,rear-Z*.18,.067,TIN)
		b.line(front+Z*.181,front-Z*.176,.046,slate)
	for j in 26:
		var a:=p+X*rng.randf_range(-1.31,1.)+Z*rng.randf_range(-.52,.91)+UP*(.041+.0007*j)
		b.line(a,a+X*rng.randf_range(.09,.48)+Z*.01,.045,_pick([sky,VERDIGRIS,MOSS]))
	for side in [-1.,1.]:
		var anchor:Vector3=p+Z*1.625*side
		for j in 6:
			var post:=anchor+X*.747*(j-2.5)
			b.pipe(post,post+UP*.6,.036,IRON)
			b.pipe(post+UP*.5,post+UP*.65,.044,amber)
		b.beam(anchor-X*1.9+UP*.55,anchor+X*1.9+UP*.55,.056,.065,RUST)
	# Sluice and two overflow flanges at the western end.
	var at:=p-X*2.46-Z*.26
	b.block(at+UP*.46,Vector3(.75,.91,1.01),.116,PLATE)
	for j in 2:
		var from:=at+Z*.42*(j-.5)+UP*.74
		b.pipe(from,from+X*1.14,.157,VERDIGRIS)
		b.pipe(from+X*.49,from+X*.61,.216,IRON)
		b.pipe(from+X*1.14+UP*.095,from+X*1.14-UP*.39,.15,slate)
		glow.pipe(from+X*1.14-UP*.39,from+X*1.14-UP*.705,.063,Color(sky,.54))
		glow.pool(from+X*1.14-UP*.682,Vector2(.49,.27),Color(sky,.71))
	_lamp(p+X*2.3-Z*1.16,1.36)

func _gantry(p:Vector3):
	# Rail crane, dog-leg boom and a two-rope grab kept over the apron.
	var pad:=p+X*.68+Z*.183
	for s in [-1.,1.]:
		var tie:Vector3=p+X*.704*s+X*.65
		b.beam(tie-Z*1.61,tie+Z*1.61,.135,.146,TIN)
		b.beam(tie-Z*.85+UP*.22,tie+Z*.85+UP*.22,.27,.34,INK)
	b.block(pad+UP*.417,Vector3(1.98,.391,1.76),.162,RUST)
	b.pipe(pad+UP*.62,pad+UP*.884,.75,INK,12)
	b.block(pad+UP*1.08,Vector3(2.22,.48,1.67),.17,amber)
	b.block(pad+UP*1.66+X*.258,Vector3(1.09,.83,1.51),.078,RUST)
	b.block(pad+UP*1.829+X*.244,Vector3(1.14,.46,1.545),.066,INK)
	b.block(pad+UP*2.131+X*.22,Vector3(1.37,.18,1.72),.09,amber)
	for j in 3:
		var pane:=pad+X*(.285+.302*(j-1))+UP*1.826+Z*.781
		b.box(pane,Vector3(.226,.291,.026),slate)
		b.box(pane+UP*.091+Z*.021,Vector3(.205,.062,.014),sky)
		b.box(pad-X*.24+X*.197*j+Z*.852+UP*1.079,Vector3(.117,.272,.04),INK)
	for j in 4:
		var top:=pad+X*.22-Z*(j-1.5)*.31+UP*2.22
		b.beam(top-X*.66,top+X*.66,.061,.053,RUST)
	var foot:=pad-X*.81+UP*1.15
	var tip:=pad-X*2.17+UP*3.73-Z*.19
	var spur:=X*.411+UP*.147
	for s in [-1.,1.]:
		var a:Vector3=foot+Z*.341*s
		var end:Vector3=tip+Z*.195*s
		b.beam(a,end,.091,.13,amber)
		b.beam(a+spur,end+spur,.089,.11,RUST)
		for j in 6:
			var lo:=a.lerp(end,j/6.)
			var hi:=a.lerp(end,(j+1)/6.)
			b.beam(lo,hi+spur,.068,.065,RUST)
			b.beam(lo+spur,hi,.052,.054,amber)
		var abutment:Vector3=pad+X*.71+Z*.66*s+UP*2.2
		b.pipe(abutment,end+spur,.03,INK)
		b.pipe(end,end-UP*2.591,.027,IRON)
	b.pipe(tip-Z*.32,tip+Z*.32,.21,INK)
	b.pipe(tip+Z*.32,tip+Z*.36,.133,amber)
	var hook:=tip-UP*2.62
	b.block(hook,Vector3(.56,.33,.83),.08,IRON)
	for s in [-1.,1.]:
		var joint:Vector3=hook+X*.46*s-UP*.31
		b.beam(hook,joint,.71,.184,RUST)
		b.beam(joint,hook-UP*.61+X*.061*s,.76,.137,amber)
	_lamp(pad+X*.96+Z*.73,1.8)

func _service():
	_crusher(origins.crusher)
	_settling_pond(origins.cut)
	_gantry(origins.gantry)
	_stack(origins.stack)
	_slaker(origins.slaker)
	_duct(origins.duct)
	# Dust-sealed motor shelter, railings and a return pipe at the slaker.
	var plant:Vector3=origins.slaker
	b.fence(plant-X*2.831-Z*1.316,plant+X*3.126-Z*1.392,5)
	var taps:=b.feed([plant+X*3.199-Z*1.166,plant+X*1.088+Z*2.967,plant+X*.727+Z*6.619])
	b.bay(Vector3(19.131,-.076,9.699),[TIN,PLATE,TIN,DUST,TIN,TIN,RUST])
	b.supply(plant+X*1.103+Z*1.34+UP*.382,Vector3(22.754,.294,6.907),.103,-.064)
	b.supply(Vector3(22.754,.294,6.907),Vector3(21.018,.302,9.533),.103,-.064)
	b.fence(Vector3(15.31,-.052,11.051),Vector3(17.447,-.073,11.254),2)
	b.lead(taps[-1],Vector3(20.92,1.54,8.704),.483)
	_switch_house(origins.head)

# Rejects pile up in the loading bay. Courses of cut blocks make the
# pile read differently from the sawed benches on the quarry walls.
func _stack(p:Vector3) -> void:
	for z in 2:
		for i in 2:
			var base:=p+X*(1.124*i-2.53)+Z*1.18*(z-.5)
			for side in [-1,1]:
				var skid:Vector3=base+X*.36*side
				b.box(skid+UP*.068,Vector3(.118,.161,1.13),RUST)
			var h:=rng.randi_range(1,3)
			for j in h:
				var q:=base+UP*(.358+.46*j)
				b.block(q,Vector3(1.06,.438,.992),.09,_pick([chalk,IVORY,DUST]),rng.randf_range(-.051,.051))
			var top:=base+UP*(.16+.46*h)
			for side in [-1,1]:
				var strap:Vector3=top+X*.32*side
				b.line(strap-Z*.5,strap+Z*.5,.066,IRON)
				b.beam(strap+Z*.508,strap+Z*.508-UP*.46*h,.066,.026,IRON)

# Return lines join the safety-coloured mixing columns beyond
# the basin. Overflow pipes discharge back across its retaining wall.
func _slaker(p:Vector3) -> void:
	b.block(p+UP*.098,Vector3(6.87,.21,2.97),.34,slate)
	for i in 3:
		var base:=p+X*2.08*(i-1)+UP*.18
		var h:=2.61 if i==0 else 2.07
		b.pipe(base,base+UP*.65,.41,PLATE,12,.94)
		b.pipe(base+UP*.65,base+UP*h,.927,DUST,12)
		b.pipe(base+UP*h,base+UP*(h+.38),.966,VERDIGRIS,12,.329)
		b.pipe(base+UP*(h+.38),base+UP*(h+.54),.23,IRON)
		for y in [.61,.79,1.37,h-.09]:
			var ring:Vector3=base+UP*y
			b.pipe(ring,ring+UP*.108,.972,RUST if y==1.37 else TIN,12)
		for side in [-1,1]:
			var post:Vector3=base+X*.62*side+Z*.63
			b.beam(post,post+UP*.7,.132,.135,IRON)
		# Dust cakes on the upper ring. Rust in the seam runs down to the next one.
		for j in 6:
			var radial := Z.rotated(UP,(j-3)*PI/6.)
			var left := radial.cross(UP)
			var start := base+UP*1.374+radial*.907
			var drip := start-UP*(.19+.225*absf(cos(i+j*1.74)))
			b.triangle(start-left*.093,start+left*.054,drip,RUST)
			b.triangle(start+left*.063,start+left*.09,drip+left*.077,PLATE)
		for j in (i+1):
			var dash:=base+UP*1.79+Z*.931+X*.17*(j-i*.5)
			b.box(dash,Vector3(.102,.33,.054),RED)
		var pipe:=base+UP*.43
		b.pipe(pipe,pipe+Z*1.34,.106,IRON)
	b.supply(p+X*2.32+Z*1.34+UP*.61,p-X*5.42+Z*1.34+UP*.61,.145,.0,VERDIGRIS)
	var elbow:=p-X*5.42+Z*1.34+UP*.61
	b.pipe(elbow,elbow-Z*2.59,.145,VERDIGRIS)
	b.pipe(elbow-Z*2.59,elbow-Z*2.59-UP*.59,.145,IRON)
	_lamp(p-X*3.31+Z*1.15,1.37)

# A pair of clinker cooling drums on a common cradle. The two discharge
# ends run at different heights to fit the narrow bench by the depot.
func _duct(p:Vector3) -> void:
	for row in 2:
		var a:=p-X*2.95+Z*1.12*(row-.5)+UP*.74
		var d:=X*5.88+UP*(.51-.27*row)
		b.pipe(a,a+d,.472,PLATE if row else RUST,12)
		for j in 9:
			var ring:=a+d*(.048+.114*j)
			b.pipe(ring,ring+d*.02,.531,TIN if j%3 else INK,12)
			if j%3==0:
				var foot:=Vector3(ring.x,0,ring.z)
				b.box(foot+UP*ring.y*.28,Vector3(.35,ring.y*.61,1.),slate)
		b.pipe(a+d,a+d+X*.16,.396,INK,12)
		glow.pipe(a+d+X*.16,a+d+X*.18,.228,FIRE,12)
		glow.pool(a+d+Z*.41,Vector2(1.27,.72),Color(FIRE,.56))
	for side in [-1,1]:
		var vent:Vector3=p+X*side*1.27-Z*.55+UP*.64
		b.pipe(vent,vent+UP*1.86,.191,TIN)
		b.pipe(vent+UP*1.75,vent+UP*1.86,.234,amber)
		b.pipe(vent+UP*1.86,vent+UP*1.89,.191,INK)

# The switch house watches both rims of the cut. A continuous row of
# windows and a traversing access stair distinguish it from a depot.
func _switch_house(p:Vector3) -> void:
	b.block(p+UP*.52,Vector3(5.91,1.09,2.39),.08,PLATE)
	b.box(p+UP*1.156,Vector3(6.08,.181,2.58),VERDIGRIS)
	b.block(p+UP*1.74-X*.37,Vector3(4.29,1.04,2.28),.11,IRON)
	b.block(p+UP*2.31-X*.37,Vector3(4.61,.139,2.47),.16,IRON)
	var ridge:=p+UP*2.898-X*.37-Z*.193
	b.roof(ridge,Z*1.579-UP*.462,4.832,[TIN,DUST,TIN,RUST,PLATE,TIN,TIN,TIN])
	b.roof(ridge,-Z*1.22-UP*.463,4.85,[TIN,TIN,TIN,DUST,RED,PLATE,TIN,DUST],false)
	b.roof(p+X*2.408+UP*1.889-Z*.835,Z*1.763-UP*.359,1.233,[PLATE,RUST,TIN])
	for x in [1.956,2.873]:
		b.beam(p+X*x+Z*.712+UP*1.18,p+X*x+Z*.712+UP*1.579,.078,.069,PLATE)
	b.lead(ridge-X*1.2+UP*.662,p+X*2.886+UP*1.77-Z*.862,.66)
	for x in [-2.441,-1.029,.331,1.61]:
		var front:Vector3=p+X*x+Z*1.243
		b.box(front+UP*.539,Vector3(.108,1.106,.107),RUST)
		b.box(front+UP*1.146,Vector3(.158,.178,.131),DUST)
	b.pump_motor(p-X*1.631+Z*1.492)
	b.fence(p-X*.56+Z*1.477,p+X*1.409+Z*1.443,2)
	for j in 9:
		var window:=p+X*(.445*(j-4)-.37)+Z*1.155+UP*1.8
		b.box(window,Vector3(.394,.555,.069),LAMP if j in [4,5,6] else VERDIGRIS)
	for j in 6:
		var step:=p+X*(3.11-.17*j)+Z*1.34+UP*(.11+.19*j)
		b.box(step,Vector3(.187,.174,.58),TIN)
	var mast:=p-X*1.61+UP*2.33
	b.pipe(mast,mast+UP*1.93,.061,RUST)
	glow.box(mast+UP*1.94,Vector3(.147,.138,.138),FIRE)
	for j in 3:
		var bar:=mast+UP*(.83+.39*j)
		b.beam(bar-X*.31,bar+X*.31,.077,.058,IRON)
	_lamp(p-X*2.81+Z*1.27,1.88)


func _depot(p:Vector3):
	# The road ends at the same droplet mark as the relief valves. Keep
	# the finish stripe on the road so no gantry hides the last vehicles.
	var road:Array=map.road
	var nose:=_at(road[-1],.067)
	var out:=_at(road[-1]-road[-4]).normalized()
	var n:=out.cross(UP)
	var line:=nose-out*1.34
	for j in 2:
		for i in 10:
			var a:=line+out*j*.2+n*(i*.2-1.)
			b.line(a,a+n*.201,.199,IVORY if (i+j)%2 else INK)
	for side in [-1,1]:
		_lamp(line+n*1.194*side,.86)
	var body:=p-X*.89
	b.block(body+UP*.243,Vector3(2.04,.53,2.47),.291,IRON)
	for side in [-1,1]:
		var a:Vector3=body+Z*.759*side
		b.beam(a-X*.69+UP*.42,a-X*.624+UP*1.24,.159,.131,RUST)
		b.beam(a+X*.69+UP*.42,a+X*.624+UP*1.24,.159,.131,RUST)
		b.beam(a-X*.69+UP*.49,a+X*.624+UP*1.22,.096,.115,TIN)
	b.pipe(body+UP*1.18,body+UP*3.,1.04,blue,16)
	for h in [1.12,1.36,2.79,3.01]:
		var a:Vector3=body+UP*h
		b.pipe(a,a+UP*.082,1.107,IRON,16)
		b.pipe(a+UP*.062,a+UP*.11,1.099,IVORY,16)
	var roof:=body+UP*3.114
	b.pipe(roof,roof+UP*.306,1.144,VERDIGRIS,16,.451)
	b.pipe(roof+UP*.267,roof+UP*.404,.39,IRON,12)
	b.pipe(roof+UP*.404,roof+UP*.45,.3,TIN,12)
	# Relief pipe and handwheel over the supply manifold.
	var elbow:=body-X*1.206+UP*.63
	b.pipe(elbow,elbow+X*.731,.177,blue)
	b.pipe(elbow-UP*.17,elbow+UP*1.5,.176,blue)
	b.pipe(elbow+UP*1.464,elbow+X*.419+UP*1.464,.184,blue)
	for h in [.02,.43,1.29]:
		var a:Vector3=elbow+UP*h
		b.pipe(a,a+UP*.105,.213,IVORY)
	for i in 8:
		var a:=body+X*.838+Z*.881+UP*(1.13+i*.236)
		b.beam(a-X*.136,a+X*.136,.058,.042,amber)
	for s in [-1.,1.]:
		var a:Vector3=body+X*(.838+s*.136)+Z*.881+UP*1.13
		b.pipe(a,a+UP*1.8,.036,INK)
	var panel:=body+UP*2.08+Z*1.38
	var rise:=Vector3(0,.661438,-.75)
	var face:=Vector3(0,.75,.661438)
	b.pipe(panel-face*.13,panel+face*.131,.683,INK,12)
	b.pipe(panel+face*.132,panel+face*.168,.597,blue,12)
	var drop:=panel+face*.215-rise*.125
	glow.triangle(drop-X*.295,drop+X*.295,drop+rise*.61,sky)
	for j in 8:
		var a:=PI*j/8.
		var next:=PI*(j+1)/8.
		glow.triangle(drop,drop+(X*cos(a)-rise*sin(a))*.295,drop+(X*cos(next)-rise*sin(next))*.295,sky)
	glow.pool(p+UP*.019,Vector2(2.74,2.37),Color(sky,.21))

func _rail():
	# A narrow-gauge line beyond the playable boundary. Sleepers, ballast
	# and a single direction of traffic keep it distinct from the lanes.
	var track:=Z*14.02
	b.box(track-UP*.041,Vector3(62.,.072,1.45),INK)
	for i in 107:
		var p:=track+X*(.583*(i-53)+rng.randf_range(-.047,.064))+Z*rng.randf_range(-.041,.051)
		b.box(p+UP*.038,Vector3(.174,.11,1.21),PLATE,rng.randf_range(-.053,.071))
		if i%17==7:
			_lamp(p+Z*.72,.49)
	for side in [-1.,1.]:
		b.box(track+Z*.385*side+UP*.136,Vector3(62.,.125,.116),TIN)
		b.box(track+Z*.385*side+UP*.201,Vector3(62.,.039,.078),DUST)
	var train:=Batch.new()
	for k in 3:
		var p:=track-X*1.86*k
		train.box(p+UP*.494,Vector3(1.91,.14,.18),IRON)
		for j in [-1.,1.]:
			var axle:Vector3=p+UP*.421+X*.48*j
			train.pipe(axle-Z*.494,axle+Z*.494,.206,INK)
			train.pipe(axle+Z*.494,axle+Z*.563,.106,TIN)
		var top:=train.rim(p+UP*1.21,.84,.554,.113,0.)
		train.band(train.rim(p+UP*.556,.663,.391,.083,0.),top,RUST if k!=1 else PLATE)
		train.cap(top,INK)
		for j in 4:
			var foot:=p+X*.391*(j-1.5)+UP*.557+Z*.394
			train.beam(foot,foot+Z*.165+UP*.658,.073,.049,TIN)
		train.box(p+UP*1.2+Z*.567,Vector3(1.501,.094,.05),amber)
		for j in 5:
			var q:=p+X*.269*(j-2)+UP*1.258+Z*(.08 if j%2 else -.078)
			var h:=rng.randf_range(.131,.429)
			var crust:=train.rim(q+UP*h,.143,.227,.06,rng.randf_range(-.5,.5))
			train.band(train.rim(q-UP*.071,.21,.284,.074,.18),crust,slate if j%2 else TIN)
			train.cap(crust,DUST if j%2 else chalk)
		for j in 3:
			var q:=p+Z*.523+UP*.934+X*.39*(j-1)
			train.box(q,Vector3(.166,.091,.034),IVORY)
	carts=train.finish("OreTrain")
	add_child(carts)

func _ash():
	sparks=MultiMeshInstance3D.new()
	var cube:=BoxMesh.new()
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	cube.material=mat
	sparks.multimesh=MultiMesh.new()
	sparks.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	sparks.multimesh.mesh=cube
	sparks.multimesh.use_colors=true
	sparks.multimesh.instance_count=61
	sparks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sparks)

# The scene follows simulation time, so planning holds the belt, train and
# particles in place. No particles, lights or timers are spawned per frame.
var wisps:=WISPS
var puffs:=PUFFS

func set_quality(tier:int):
	wisps=tier+1
	puffs=[3,4,PUFFS][tier]
	haze.multimesh.visible_instance_count=kilns.size()*puffs+RIMS.size()*wisps
	sparks.multimesh.visible_instance_count=[26,39,61][tier]

func advance(time:float):
	_wind(time)
	for i in loads.size():
		loads[i].position=belt_base.lerp(belt_top,fmod(time*.16+float(i)/loads.size(),1.))+UP*.18
	for i in rollers.size():
		rollers[i].rotation.z=(1-2*i)*fmod(time*1.51,TAU)
	carts.position.x=fmod(time*1.17+12.7,68.)-31.
	for i in sparks.multimesh.visible_instance_count:
		var p:Vector3
		var size:Vector3
		var tint:Color
		if i<23:
			var f:=fmod(time*(.53+.089*(i%3))+.341*i,1.)
			p=kilns[i%kilns.size()]+Vector3(cos(i*3.49)*.266+.69*f*f,f*1.28,.163*sin(i*.93))
			size=Vector3(.065,.064+.056*f,.052)
			tint=Color(1.,.639,.244,.78*(1.-f))
		elif i<33:
			var f:=fmod(time*.537+.621*i,1.)
			p=origins.cut+Vector3(1.07*cos(i*2.61+f*.3),.069,.11+.53*sin(i*1.76))
			size=Vector3(.12+.249*f,.019,.051)
			tint=Color(sky,.73*sin(f*PI))
		else:
			var f:=fmod(time*.145+i*.469,1.)
			p=_gust(i%RIMS.size(),i%WISPS,f)+UP*.22*sin(i*2.27)
			size=Vector3(.13+.46*f,.024,.016)
			tint=Color(IVORY,.38*sin(f*PI))
		sparks.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(size),p))
		sparks.multimesh.set_instance_color(i,tint)

# Wind strips pale chalk from the benches above and below the board.
# The active road stays clear for the Tipper's own dust cloud.
const RIMS := [
	Vector3(-20.6,.93,-9.05),Vector3(-13.1,1.04,-9.39),Vector3(-7.9,.83,-9.14),
	Vector3(.24,1.17,-9.36),Vector3(6.26,.97,-9.19),Vector3(13.18,1.38,-9.1),
	Vector3(-20.1,1.38,12.68),Vector3(-13.1,1.19,12.51),Vector3(-6.33,1.42,12.53),
	Vector3(1.37,1.28,12.72),Vector3(8.3,1.32,12.68),Vector3(14.15,1.1,12.67)
]
const PUFFS := 6
const WISPS := 3

func _weather():
	var sprite:=Batch.new()
	var edge:=PackedVector3Array([
		Vector3(-1.,.03,0.),Vector3(-.71,-.53,0.),Vector3(-.44,-.58,0.),
		Vector3(-.05,-.97,0.),Vector3(.46,-.75,0.),Vector3(.89,-.42,0.),
		Vector3(.81,-.09,0.),Vector3(1.,.32,0.),Vector3(.69,.93,0.),
		Vector3(.23,.83,0.),Vector3(-.18,1.,0.),Vector3(-.79,.65,0.)
	])
	for j in edge.size():
		sprite.triangle(Vector3.ZERO,edge[j],edge[(j+1)%edge.size()],Color.WHITE)
		sprite.colors[-2]=Color(Color.WHITE,0)
		sprite.colors[-1]=Color(Color.WHITE,0)
	var sheet:=sprite.finish("Chalk")
	var mat:=sheet.material_override as StandardMaterial3D
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	haze=MultiMeshInstance3D.new()
	haze.multimesh=MultiMesh.new()
	haze.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	haze.multimesh.use_colors=true
	haze.multimesh.mesh=sheet.mesh
	haze.material_override=mat
	haze.multimesh.instance_count=kilns.size()*PUFFS+RIMS.size()*WISPS
	haze.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(haze)
	sheet.free()

func _cloud(i:int,p:Vector3,w:float,h:float,color:Color):
	var billboard:=Basis(X*w,Signs.RISE*h,Signs.FACE)
	haze.multimesh.set_instance_transform(i,Transform3D(billboard,p))
	haze.multimesh.set_instance_color(i,color)

func _plume(i:int,f:float) -> Vector3:
	var rise:=.94 if i==2 else 1.93
	return kilns[i]+UP*(.126+rise*f)+X*(.91*f*f+.118*sin(i+f*9.))-Z*.09*f

static func _gust(i:int,j:int,f:float) -> Vector3:
	var lift:=.129*sin(i*1.58+j+f*4.7)
	return RIMS[i]*Vector3(1.4,1.,1.38)+X*(8.7*f-j*.68)+UP*(lift+.107*j)+Z*(.08-.082*j)

func _wind(time:float):
	var id:=0
	for k in kilns.size():
		for j in puffs:
			var f:=fmod(time*(.33+.042*k)+float(j)/puffs+.138*k,1.)
			var width:=(.262+f*.665)*(.66 if k==2 else 1.)
			var smoke:=Color("bf7244").lerp(Color("464342"),smoothstep(.08,.41,f))
			if k==2: smoke=Color("bebab1")
			smoke.a=.53*sin(f*PI)
			_cloud(id,_plume(k,f),width,width*.81,smoke)
			id+=1
	for i in RIMS.size():
		var f:=fmod(time*(.139+.014*(i%4))+.614*i,1.)
		for j in wisps:
			var tint:=Color(IVORY,.16*sin(f*PI)*(1.-.25*j))
			_cloud(id,_gust(i,j,f),1.31+.62*j+.66*f,.164+.117*j+.084*f,tint)
			id+=1
