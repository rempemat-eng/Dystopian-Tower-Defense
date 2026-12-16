extends Node3D
## Limekiln Cut at shift change. All distances are in simulation metres.
## The weighbridge is the seam between the two feeder grades and the road
## to the water silo. Static detail shares one mesh, with a second for light.
const Wear := preload("res://src/asphalt.gd")
const Scale := preload("res://src/grade_traffic.gd")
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
var discharge:MeshInstance3D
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
	b.fixed_upright=true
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
	# Stop the wheel paths before the common scale plate.
	var wear := preload("res://src/asphalt.gd").new(true)
	wear.lay(b,map.lower.slice(0,merge-4),.037,slate,DUST,316,[43,112,155])
	wear.lay(b,map.road.slice(0,merge-4),.037,slate,DUST,221,[62,98,137])
	wear.lay(b,map.road.slice(merge+16),.037,slate,DUST,485,[25,72,112,196,295,352,476])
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
	sun.position = Vector3(-14.,10.,1.9)
	sun.look_at(Vector3.ZERO)
	sun.light_color = Color("f8ede0")
	sun.light_energy = .97
	camera.environment.ambient_light_color = Color("b1c4db")
	camera.environment.ambient_light_energy = .44

static func _at(p:Vector2,y:=0.0) -> Vector3:
	return Vector3(p.x,y,p.y)

func _pick(paints:Array) -> Color:
	return paints[rng.randi_range(0,paints.size()-1)]

var geology := preload("res://src/geology.gd").new(16409)

func _stone(p:Vector3,r:float,h:float):
	geology.stone(b,p,r,r*rng.randf_range(.437,1.08),h,rng.randf_range(-1.12,1.337),
		IRON.lerp(slate,.28),_pick([slate,TIN,DUST]),_pick([IVORY,chalk,DUST]))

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
	# Continue the same strata beyond both banks of the Fit view.
	for j in range(-8,89):
		var row := PackedColorArray()
		for i in 103:
			var p:=Vector2(-31.875+TILE*i,-23+TILE*j)
			row.append(_ground(p))
			if i==0 or prev.is_empty(): continue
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
		var d:=(X+Z*.31).rotated(UP,.35*roundf(p.x*.25)+.68*dust.get_noise_2dv(p))
		var n:=d.cross(UP)
		if j%6==0:
			var length:=rng.randf_range(.47,1.78)
			for i in 3:
				var f:=near+n*.109*i+d*rng.randf_range(-.151,.142)
				b.triangle(f,f+d*length*rng.randf_range(.49,1.),f+n*.068,tint.lerp(slate,.35))
				b.triangle(f,f-n*.048,f+d*length,tint.lerp(chalk,.261))
		else:
			var r:=rng.randf_range(.045,.2)
			b.quad(near-d*r,near-n*r*.35,near+d*r,near+n*r*.45,tint.lerp(_pick([IRON,chalk,IVORY]),.43))
	for prop in map.SCENERY:
		if prop[0] in ["service","apron","tow_bay","stack"]: continue
		var p:=_at(prop[1],-.04)
		var r:Vector2=prop[2]
		# The clinker drums stand on their own sill. The scenery box includes
		# maintenance access and must not be painted as a rust shadow.
		for k in (0 if prop[0]=="duct" else 3):
			var scale_factor:=1.12-.13*k
			var edge:=b.rim(p+UP*.006*k,r.x*scale_factor,r.y*scale_factor,.44,prop[3])
			for j in edge.size():
				edge[j]+=X*.14*sin(j*3.17+k*1.6)+Z*.14*cos(j*2.49+k)
			if prop[0] in ["terrace","tailings","face"]:
				# Slumped chalk and aggregate around the foot of the ledge.
				# Reserve the squared steel footings for buildings.
				edge.clear()
				for n in 29:
					var a:=TAU*n/29.
					var broken:=.92+.091*sin(5.31*a)+.119*cos(8.72*a+k*.47)
					edge.append(p+UP*.006*k+Vector3(r.x*cos(a),0,r.y*sin(a))*broken*scale_factor)
				b.cap(edge,slate.lerp(IRON,.32*k))
			else:b.cap(edge,[slate,PLATE,INK][k])
		for i in 15:
			var a := rng.randf_range(0.,TAU)
			var v:=p+Vector3(r.x*cos(a),0,r.y*sin(a))*rng.randf_range(.86,1.31)
			if map.distance_to_road(Vector2(v.x,v.z))>1.7:
				_stone(v,rng.randf_range(.06,.21),rng.randf_range(.07,.22))

func _lane(path:Array,last:int,paint:Color):
	var old: Array[Vector3] = []
	var length:=0.
	var prev:=Vector3.ZERO
	var normal:=Vector3.ZERO
	var seam:=map.distances.bsearch(map.merge)
	for i in range(last+1):
		var p:=_at(path[i],.034)
		var d:=_at(path[mini(last,i+1)]-path[maxi(0,i-1)]).normalized()
		var n:=d.cross(UP)
		# The high grade turns 30 degrees at the scale. Rotating both
		# verges over just one sample turns the inside edge back on itself.
		# Fan the asphalt joints across two metres of apron. Keep the
		# centreline, paint and traffic on their original survey stations.
		var rim:=n
		var along:float=map.distances[i]-map.merge
		if last>seam and absf(along)<1.:
			var incoming:=_at(path[seam]-path[seam-1]).normalized()
			var outgoing:=_at(path[seam+1]-path[seam]).normalized()
			rim=incoming.slerp(outgoing,.5+.5*along).cross(UP)
		var section:Array[Vector3]=[]
		for s in [-1.39,-1.12,-1.01,-.91,-.68,-.38,0.,.38,.68,.91,1.01,1.12,1.39]:
			var h:float = -.06 if absf(s)>1.2 else (.024 if absf(s)<1. else .012)
			var offset:float = s+(rng.randf_range(-.15,.15) if absf(s)>1.2 else (rng.randf_range(-.026,.026) if absf(s)>.85 else 0.))
			section.append(p+rim*offset+UP*(h-p.y))
		if i>0:
			length+=prev.distance_to(p)
			var colors:=[slate,INK,Color("746b5e"),Color("393a3d"),Color("313236"),Color("373839")]
			for j in 12:
				var tint:Color=colors[mini(j,11-j)]
				if j in [3,4,7,8]: tint=tint.darkened(.081*sin(length*3.5+.95*j))
				Wear.panel(b,old,section,j,tint)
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
				var on_apron:=i>seam-44 and i<seam+10
				if i%17 and not on_apron:
					Wear.stripe(b,a,u,.035,Color("c7b991"))
				if i%6==0 and not on_apron and not (i>seam and i<seam+47):
					var lamp:Vector3 = p+n*1.36*side
					b.box(lamp,Vector3(.114,.08,.114),INK)
					var lens:=lamp+UP*.051
					b.line(lens-X*.043,lens+X*.043,.078,paint)
				if i%4==1 and not on_apron:
					var chip:Vector3=p+n*side*rng.randf_range(1.39,1.48)
					_stone(chip-UP*.088,rng.randf_range(.071,.163),rng.randf_range(.071,.16))
				var patch:Vector3=p+n*side*rng.randf_range(.08,.74)
				b.line(patch,patch+d*.13,.034,_pick([Color("666562"),Color("252629")]))
		old=section
		prev=p
		normal=n
	for i in [15,17,19]:
		var center:=_at(path[i],.05)
		var away:=_at(path[i]-path[i+1]).normalized()
		for side in [-1,1]:
			Wear.stripe(b,center,center+away*.34+away.cross(UP)*.53*side,.128,paint)

# Remnant limestone spurs inside the quarry. Detached blocks weather
# away from the high wall along the original limestone bedding plane.
func _bench(p:Vector3,w:float,d:float,h:float,yaw:float):
	var stain:=_pick([Color("7e8782"),Color("737e7c"),Color("787d74")])
	var origin:=p-UP*.094
	geology.stone(b,origin,w,d,h,yaw,IRON,stain,chalk)
	for i in 5:
		var a:=rng.randf_range(0,TAU)
		var offset:=Vector3(w*cos(a),0,d*sin(a)).rotated(UP,yaw)
		var foot:=origin+offset*rng.randf_range(.53,.912)
		var k:=rng.randf_range(.24,.48)
		geology.stone(b,foot,w*k,d*k,h*rng.randf_range(.28,.769),yaw+rng.randf_range(-.33,.31),IRON,slate,stain)
		for j in 3:
			_stone(foot+offset*.296+X*rng.randfn(0,.113),rng.randf_range(.091,.228),rng.randf_range(.172,.282))

# An abandoned drill bench. Pale fresh breaks sit on a darker seam.
# The remnant is bare rock with no landing for a ladder or railing.
func _terrace(ledge:Vector3):
	var old:=rng.state
	var courses:=[
		[-2.36,-.11,-.08,1.53,1.07, .84, .14],[-.32, .08,-.08,1.69,1.01,1.21,-.17],
		[ 1.83,-.12,-.13,1.99,1.08, .86, .06],[2.77, .48,-.11, .83, .71, .53,-.25],
		[-1.56,-.19, .24,1.81, .91, .92,-.11],[ .21,-.12, .74,1.27,1.11,1.26, .11],
		[ 1.77,-.17, .55,1.62, .89, .51,-.22],[1.64,-.28, .83,1.23, .78, .68, .19],
		[-1.16,-.46, .84,1.18, .83, .62,-.17],[-.71,-.42,1.24,.83, .68, .62, .04]]
	for layer in courses:
		var q:=ledge+Vector3(layer[0],layer[2],layer[1])
		geology.stone(b,q,layer[3],layer[4],layer[5],layer[6],IRON,
			_pick([TIN,slate,Color("717470")]),_pick([DUST,IVORY,chalk]))
	for k in 76:
		var dx:=rng.randf_range(-3.63,3.462)
		var toe:=ledge+X*dx+Z*(1.02+.112*sin(5.8*dx)+rng.randf_range(-.207,.202))
		var size:=rng.randf_range(.064,.304)
		geology.stone(b,toe-UP*.066,size*1.4,size*.69,size*rng.randf_range(.7,1.48),
			rng.randf_range(-.67,.572),IRON,slate,_pick([DUST,IVORY,TIN]))
	rng.state=old

func _faces():
	var lime:=[Color("374049"),Color("647074"),Color("a4a79b"),Color("cdbfa0")]
	geology.escarpment(b,Vector3(31.,-.071,-15.47),Vector3(-31.,-.071,-15.394),2.431,lime,true)
	geology.escarpment(b,Vector3(-31.,-.078,17.65),Vector3(31.,-.078,17.77),1.41,lime,true)
	# Leave deliberate cuts at the high adit, the yard approaches and the
	# depot road. The moving freight consist also needs a clear through line.
	for stretch in [[-28.,-7.17,1.14],[-28.,5.83,7.39],[28.,-.87,-7.36],[28.,7.34,4.98]]:
		geology.escarpment(b,Vector3(stretch[0],-.073,stretch[1]),
			Vector3(stretch[0]+.18,-.073,stretch[2]),2.24,lime,true)
	# Exposed overburden on the inside of the headland and the two
	# disconnected work ledges. Keep the turning arcs open.
	_terrace(origins.terrace)
	_bench(origins.tailings-X*1.21,1.21,1.17,2.26,-.16)
	_bench(origins.tailings+X*1.1,1.26,1.02,1.68,.14)
	var ledge:Vector3=origins.face
	_bench(ledge-X*1.46,.98,.82,1.84,.17)
	_bench(ledge+X*.05,1.06,.81,2.54,-.04)
	_bench(ledge+X*1.77,.83,.99,1.76,-.25)
	for x in [-24.8,-18.7,-14.64,-8.13,-5.02,.3,4.34,8.2,14.9,19.1,24.8]:
		for j in 12:
			var q:=Vector3(x+rng.randf_range(-1.29,1.39),-.057,-14.03+rng.randf_range(-.43,.34))
			_stone(q,rng.randf_range(.09,.41),rng.randf_range(.057,.31))
	for p in [Vector3(-16,0,-13.75),Vector3(-7.5,0,-13.817),Vector3(19.51,0,-13.738)]:
		for side in [-1,1]:
			b.pipe(p+X*.21*side,p+X*.21*side+UP*1.96,.038,RUST)
		for k in 9:
			var v:Vector3=p+UP*(.12+.22*k)
			b.beam(v-X*.22,v+X*.22,.074,.048,amber if k%3==0 else TIN)

# Keep gantry stock, tucked sheet hems and cast Barlow stencils in the
# quarry's existing static surface. A service rail is .85 m above its deck.
const Shop=preload("res://src/yard_steel.gd")
const COLD:=Color("677d83")
const OCHRE:=Color("b77c35")
const SOOT:=Color("25292b")
const BRICK:=Color("884933")
const REPAIR:=Color("416863")

func _railings(a:Vector3,end:Vector3,count:int,h:=.85):
	var outward:=a.direction_to(end).cross(UP)
	var last:=a+UP*h
	for i in count+1:
		var foot:=a.lerp(end,float(i)/count)
		var top:=foot+UP*(h+.012*sin(i*2.62))+outward*(.02*sin(i*3.12))
		Shop._strut(b,foot-UP*.057,top,.048,IRON)
		if i:
			Shop._strut(b,last,top,.046,OCHRE)
			Shop._strut(b,last-UP*h*.453,top-UP*h*.451,.031,TIN)
		last=top

func _ladder(a:Vector3,width:Vector3,height:float,tab:=Vector3.ZERO):
	for s:float in [-1.,1.]:
		var toe:=a+width*s
		Shop._strut(b,toe,toe+UP*(height+.28),.055,IRON)
		if tab!=Vector3.ZERO:
			var lug:=toe+UP*(height-.024)
			Shop._strut(b,lug,lug+tab,.044,PLATE)
		Shop._strut(b,toe+UP*(height-.187),toe+UP*(height+.292),.061,OCHRE)
	var steps:=maxi(2,roundi(height/.265))
	for i in steps:
		var rung:=a+UP*(height*(i+.65)/steps)
		Shop._strut(b,rung-width,rung+width,.052,DUST if i%4 else RUST)

func _walk(a:Vector3,end:Vector3,w:float):
	var side:=a.direction_to(end).cross(UP).normalized()
	b.beam(a,end,w,.073,IRON)
	var count:=maxi(1,ceili(a.distance_to(end)/.216))
	for i in count:
		var pt:=a.lerp(end,(i+.5)/count)+UP*.045
		Shop._face(b,pt,(end-a)*.47/count,-side*w*.462,COLD if i%6 else PLATE)

func _rack(a:Vector3,end:Vector3,w:float,posts:int):
	var side:=a.direction_to(end).cross(UP).normalized()
	_walk(a,end,w)
	_railings(a+side*w*.462,end+side*w*.462,posts)
	for i in posts+1:
		var pivot:=a.lerp(end,float(i)/posts)
		var chord:=Vector3(pivot.x,0,pivot.z)+side*w*.27
		Shop._strut(b,chord,pivot+side*w*.27,.083,PLATE)
		Shop._strut(b,pivot+side*w*.27-UP*.37,pivot-side*w*.44,.076,COLD)

# Small inspection labels sit on enamel plates, inclined to shed rain.
func _tag(a:Vector3,w:float,code:String,c:Color):
	Shop.plant_plate(b,a,code,c,w*.63)
	if code in ["C3","K2"]:return # On existing hopper ribs and kiln stays.
	for side:float in [-1.,1.]:
		var tab:=a+X*.137*side
		Shop._strut(b,tab-Z*.027,tab-Z*.158,.042,IRON)

func _flange(a:Vector3,d:Vector3,r:float,c:Color):
	Shop._turn(b,a,d,[[-.038,r],[.026,r],[.036,r*.95]],[c,TIN],12,false)

# Individual rolled courses. Erosion follows the lower joint, then trails
# down the shell. The roof has standing seams and an offset inspection cap.
func _lid(p:Vector3,r:float,stock:Color):
	Shop._turn(b,p,UP,[[0,r],[.052,r],[.273,.257*r],[.34,.231*r]],[IRON,stock,TIN],20)
	for j in 10:
		var v:=Z.rotated(UP,j*TAU/10)
		Shop._strut(b,p+v*r+UP*.059,p+v*r*.253+UP*.289,.033,PLATE if j%4==0 else COLD)
	var access:=p+UP*.195-X*.512*r+Z*.147*r
	Shop._turn(b,access,UP,[[0,.148],[.104,.149],[.138,.136]],[IRON,DUST],9)
	Shop._strut(b,access+UP*.16-X*.086,access+UP*.16+X*.074,.031,SOOT)

func _weep(hub:Vector3,r:float,k:int,drop:float):
	for j in k:
		var v:=Z.rotated(UP,(j-k*.48)*2.53/k)
		var crossbar:=v.cross(UP)
		var a:=hub+v*r
		var tail:=a-UP*drop*(.41+.57*absf(sin(j*8.13+hub.x)))+crossbar*.009
		b.triangle(a-crossbar*.089,a+crossbar*.042,tail,RUST)
		b.triangle(a+crossbar*.064,a+crossbar*.096,tail.lerp(a,.29)+crossbar*.08,PLATE)

func _lamp(p:Vector3,height:float):
	b.pipe(p,p+UP*height,.053,INK)
	b.pipe(p,p+UP*(height*.34),.086,amber)
	var head:=p+UP*height
	b.block(head,Vector3(.38,.22,.32),.065,IRON)
	Shop._face(b,head+UP*.116,X*.224,-Z*.193,TIN)
	Shop._face(b,head+UP*.112+Z*.204,X*.204,UP*.031,PLATE)
	glow.box(head+Z*.158,Vector3(.266,.139,.032),LAMP)
	glow.pool(p+UP*.068,Vector2(1.18,.82),Color(FIRE,.43))
	glow.pool(head+Z*.21,Vector2(.58,.61),Color(amber,.43))

# A 2.05 m live plate sits between fixed, slightly flared lips. The
# load cells work under the axles. Both ends of a long body can project
# beyond them without hanging over a gap or hiding the support apron.
const TAPER:=.46
func _apron(at:Vector3,outward:Vector3,approach:bool):
	var across:=outward.cross(UP)
	var toe:=at+outward*TAPER-UP*(.004 if approach else .016)
	b.quad(at-across*1.02,toe-across*1.105,toe+across*1.105,at+across*1.02,PLATE)
	# Rolled wheel paths terminate at the dark joint. Recess the two
	# fasteners into the lip rather than planting another raised bollard.
	for side:float in [-1.,1.]:
		var edge:=across*side
		var a:=at+edge*.39+UP*.001
		var z:=toe+edge*.40+UP*.001
		b.line(a,z,.17,TIN)
		var tie:=at.lerp(toe,.48)+edge*.82+UP*.002
		b.line(tie-outward*.063,tie+outward*.063,.137,IRON)
		b.line(tie+UP*.001-outward*.026,tie+UP*.001+outward*.026,.053,DUST)
	var lip:=at+UP*.003
	b.line(lip-across*.972,lip+across*.972,.052,INK)

func _bridge(i:int):
	# Paint only the stop lines here. The real Spillway grates sit on the
	# carriageway at the valve stations and are drawn by soft_ground.gd.
	var seam:=_at(map.road[i],.045)
	for grade in 2:
		var path:=map.route(grade)
		var station:=map.lengths(grade).bsearch(map.merge-Scale.THROAT)
		var t:=_at(path[station-1]).direction_to(_at(path[station+1]))
		var edge:=t.cross(UP)
		var bar:=_at(path[station],.052)
		b.line(bar-edge*.89,bar+edge*.89,.12,IVORY)
		for s:float in [-1.,1.]:
			b.line(bar+edge*.18*s-t*.117,bar+edge*.82*s-t*.117,.06,amber)
	var d:=_at(map.road[i+26]-map.road[i]).normalized()
	var n:=d.cross(UP)
	var p:=seam+d*Scale.SCALE_ENTRY
	# One dry, unmarked, level island covers the two overlapping road ends.
	b.line(seam-d*1.71,p-d*TAPER,2.05,Color("353637"))
	for s:float in [-1.,1.]:
		var tip:=seam+d*.98+UP*.002
		b.line(tip,tip-d*.51+n*.38*s,.072,IVORY)
	p+=UP*.004
	b.line(p,p+d*Scale.SCALE_LENGTH,2.04,IRON)
	_apron(p,-d,true)
	_apron(p+d*Scale.SCALE_LENGTH,d,false)
	var cell:=Scale.SCALE_LENGTH/10.
	for k in 10:
		var q:=p+d*((k+.5)*cell)+UP*.004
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
		var beam:Vector3=p+n*1.25*side
		b.beam(beam,beam+d*Scale.SCALE_LENGTH,.17,.16,INK)
		for k in 10:
			var u:=beam+d*cell*k+UP*.084
			b.line(u-n*.081,u+n*.081+d*.096,.112,amber)
		var lamp:Vector3=p+n*map.rules.LAMP_OUTSET*side-UP*.004
		_lamp(lamp,.46)
		_lamp(lamp+d*map.rules.lamp_run(side),.46)

# Two faded chevrons at the approach and exit of each turning bench
# make the direction of the return leg legible before the first train.
func _return_arrows(merge:int) -> void:
	for station in [3,7,12,19,21,27,30,32]:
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
	# Splayed firebrick bellies, dark courses at the ash doors and an open
	# throat with a recessed hot lining. The two kettles share one charger.
	Shop._turn(b,p,UP,[[-.048,r*1.042],[h*.102,r*1.039],[h*.144,r],[h*.459,r*.959],
		[h*.537,r*.953],[h*.662,r*.703],[h*.736,r*.554],[h*.884,r*.556],
		[h*.945,r*.592],[h*.992,r*.588],[h,r*.434],[h-.106,r*.414]],
		[IRON,COLD,BRICK,RUST,PLATE,TIN,BRICK,IRON,RUST,DUST,SOOT],22,false)
	for i in 12:
		var v:=Z.rotated(UP,TAU*(i+.51)/12)
		var heel:=p+v*r+UP*h*.126
		Shop._strut(b,heel,p+v*r*.951+UP*h*.532,.052,PLATE)
		if i%2:
			Shop._strut(b,p+v*r*.953+UP*h*.525,p+v*r*.561+UP*h*.742,.046,SOOT)
		var arch:=p+v*r*.51+UP*h
		Shop._face(b,arch+UP*.01,v.cross(UP)*.014,v*.092,INK)
	for course in [[.146,1.024],[.479,.981],[.762,.578],[.926,.615]]:
		var ring:=p+UP*h*float(course[0])
		var radius:=r*float(course[1])
		Shop._turn(b,ring,UP,[[-.036,radius],[.038,radius],[.052,radius*.978]],[IRON,COLD],20,false)
	# Split bands have seams and dogs where the jacket can expand.
	for i in 8:
		var out:=Z.rotated(UP,(i+.33)*TAU/8.)
		for band in [[.479,.981],[.762,.578]]:
			var at:=p+out*r*float(band[1])+UP*h*float(band[0])
			b.pipe(at-out*.025,at+out*.036,.047,TIN,10)
			b.pipe(at+out*.035,at+out*.056,.026,SOOT,6)
	_weep(p+UP*h*.921,r*.586,6,.275)
	Shop._disk(glow,p+UP*(h-.065),UP,r*.423,FIRE,18)
	Shop._disk(glow,p+UP*(h-.061),UP,r*.281,amber,14)
	glow.pool(p+UP*(h+.013),Vector2(.84,.79)*r,Color(FIRE,.29))
	var door:=p+UP*h*.296+Z*r
	Shop._panel(b,door+Z*.145,X*.432*r,UP*h*.184,.298,IRON,.29)
	Shop._panel(glow,door+Z*.157,X*.301*r,UP*h*.136,0.,FIRE,.3)
	Shop._face(glow,door+Z*.173,X*.212*r,UP*h*.085,LAMP)
	for j in 4:
		var q:=door+Z*.195+X*(j-1.5)*.135*r
		Shop._strut(b,q-UP*h*.144,q+UP*h*.144,.038,SOOT)
	for s:float in [-1.,1.]:
		var q:=door+Z*.176+UP*s*h*.131
		Shop._strut(b,q-X*.365*r,q+X*.365*r,.046,PLATE)
		Shop._disk(b,q+Z*.017+X*.35*r*s,Z,.037,DUST,6)
	var tray:=door-UP*h*.173
	b.beam(tray-X*.46,tray+X*.46,.458,.082,TIN)
	glow.pool(p+Z*(r+.332)+UP*.035,Vector2(1.28,.862),Color(FIRE,.34))

func _foundry():
	var p:Vector3=origins.kiln
	_kiln(p-X*.93-Z*.16,1.04,2.73)
	_kiln(p+X*1.059+Z*.12,.86,2.17)
	var base:=p+X*.18-Z*1.181
	Shop._turn(b,base,UP,[[0,.312],[.342,.303],[2.26,.219],[2.544,.211],[2.776,.202],
		[3.024,.198],[3.237,.197],[3.388,.208],[3.47,.239],[3.48,.165]],
		[SOOT,PLATE,IVORY,RED,IVORY,RED,TIN,IRON,SOOT],14)
	kilns.append(base+UP*3.5)
	for t:float in [-1.,1.]:
		var pipe:=base+UP*1.66
		b.pipe(pipe,pipe+X*t,.122,RED)
		b.pipe(pipe+X*t,pipe+X*t+Z*1.024,.122,TIN)
		_flange(pipe+X*t+Z*.179,Z,.158,IRON)
	# The shared chimney sits between the two rear feeds. Keep the
	# service walk behind the stack, with the ladder at its open end.
	var bridge:=p+UP*1.46-Z*1.748
	_rack(bridge+X*1.769,bridge-X*1.784,.411,5)
	_ladder(p+X*1.876-Z*1.748,Z*.17,1.46,-X*.146)
	# Angle-iron bin with a folded hopper lip, four legs and a narrow
	# inspection walk tucked along the uphill side of the conveyor.
	var feeder:Vector3=origins.conveyor
	belt_base=feeder-X*2.18+UP*.53
	belt_top=p-X*.96+UP*3.553-Z*.17
	# Put the feed bin above the moving load. Its trestles straddle
	# both sides of the belt and leave an open throat between them.
	var bottom:=belt_base+UP*.471-X*.134
	var lo:=b.rim(bottom+UP*.239,.262,.245,.058,0)
	var hi:=b.rim(bottom+UP*.843,.568,.574,.076,0)
	b.band(lo,hi,BRICK)
	b.band(hi,b.rim(bottom+UP*.921,.567,.578,.073,0),TIN)
	b.cap(hi,SOOT)
	for s:float in [-1.,1.]:
		for e:float in [-1.,1.]:
			var toe:=bottom+X*.394*s+Z*.459*e
			Shop._strut(b,Vector3(toe.x,0,toe.z),toe+UP*.748,.083,IRON)
	var bearer:=belt_base+X*.26-UP*.244
	b.beam(bearer-Z*.469,bearer+Z*.469,.099,.098,IRON)
	for i in 9:
		_stone(bottom+UP*.83+X*.244*(i%3-1)+Z*.251*(i/3-1),.22,rng.randf_range(.12,.31))
	b.beam(belt_base,belt_top,.68,.12,INK)
	var step:=(belt_top-belt_base)/12.
	for s:float in [-1.,1.]:
		var a:=belt_base+Z*.35*s
		b.beam(a,a+step*12.,.068,.082,OCHRE)
		b.beam(a-UP*.318,a+step*12.-UP*.318,.072,.074,PLATE)
		for i in 12:
			var q:=a+step*i
			Shop._strut(b,q,q+step-UP*.318,.048,RUST)
			Shop._strut(b,q-UP*.318,q+step,.043,TIN)
			if i in [3,8]:
				var foot:=Vector3(q.x,0,q.z)
				b.beam(foot,q,.107,.102,IRON)
				b.box(foot+UP*.096,Vector3(.308,.215,.294),PLATE)
				Shop._strut(b,foot+UP*.15,q-UP*.39-Z*.706*s,.047,COLD)
				if s<0:
					Shop._strut(b,q-UP*.281,q-Z*.419-UP*.196,.073,COLD)
			if i%2:
				Shop._disk(b,q+Z*.041*s,Z*s,.072,IRON,8)
				Shop._disk(b,q+Z*.049*s,Z*s,.038,DUST,7)
	var start:=belt_base+step*1.624-Z*.622-UP*.159
	var end:=belt_base+step*9.93-Z*.621-UP*.159
	_walk(start,end,.365)
	var access:=belt_base+step*4.25-Z*.898-UP*.159
	_railings(start-Z*.158,access-step*.61+Z*.118,2,.644)
	_railings(access+step*.61+Z*.118,end-Z*.158,4,.644)
	_ladder(Vector3(access.x,0,access.z),X*.146,access.y,Z*.154)
	Shop._strut(b,p-X*.424+Z*.64+UP*1.439,p+X*.114+Z*.899+UP*1.467,.083,IRON)
	Shop._strut(b,p+X*.694+Z*.789+UP*1.439,p+X*.114+Z*.899+UP*1.467,.083,IRON)
	_tag(p+X*.115+Z*.916+UP*1.47,.355,"K2",REPAIR)
	# Survey the lower edge perpendicular to the sloping .12 m belt.
	# The centre still travels .18 m vertically above the conveyor axis.
	var along:=step.normalized()
	var across:=along.cross(UP).normalized()
	var normal:=across.cross(along)
	var item:=Batch.new()
	var crust:=item.rim(UP*.097,.115,.176,.061,.13)
	for j in crust.size():
		crust[j].y+=.048*sin(2.43*j)
	item.band(item.rim(UP*(.06-.18*normal.y),.176,.196,.036,-.154),crust,slate)
	item.cap(crust,chalk)
	item.block(X*.059+UP*.099+Z*.048,Vector3(.14,.094,.164),.031,IVORY,.229)
	var load_model:=item.finish("Limestone")
	for i in 7:
		var piece:MeshInstance3D=load_model if i==0 else load_model.duplicate()
		var seat:=Basis(along,normal,across).rotated(normal,.34*sin(3.73*i))
		piece.basis=seat.scaled_local(Vector3(.93+.14*cos(1.7*i),1.,1.+.07*sin(3.*i)))
		add_child(piece)
		loads.append(piece)
	# A single falling stone takes over at the nose. The seven carriers
	# remain in contact with the inclined run throughout.
	discharge=load_model.duplicate()
	discharge.name="Discharge"
	add_child(discharge)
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
	# Bolted wear plates along the hopper and a folded access flap on
	# its west cheek. Keep the moving flywheel faces unobstructed.
	Shop._turn(b,p+Vector3(.914,.299,-.464),UP,[[0,.079],[1.291,.067]],[IRON],7)
	_ladder(p-X*1.307+Z*.084,Z*.173,1.739,X*.382)
	# The two centre ribs used to break through the painted number.
	var plate:=p+UP*1.838+Z*1.01
	_tag(plate,.409,"C3",PLATE)
	for s:float in [-1.,1.]:
		var lug:=plate+X*.193*s
		b.pipe(lug-Z*.264,lug-Z*.024,.038,IRON)
		var cheek:=p+Vector3(.837*s,1.807,.812)
		Shop._face(b,cheek,X*.309,UP*.222+Z*.087,IRON)
		_type_stripes(cheek+Z*.021,X*.289,UP*.154+Z*.068)
		var hood:=p+Vector3(.54*s,1.34,1.044)
		Shop._face(b,hood,X*.526,Z*.207-UP*.051,RUST)
	Shop._rib(b,p+UP*.844-Z*.76,X*.87,UP*.301,PLATE,9)
	var fly:=Batch.new()
	Shop._turn(fly,Vector3.ZERO,Z,[[0,.448],[.19,.451],[.246,.419],[.251,.343],[.047,.344]],
		[SOOT,TIN,OCHRE,PLATE],18,false)
	for k in 7:
		var tip:=X.rotated(Z,TAU*k/7.)
		Shop._strut(fly,Z*.213,tip*.389+Z*.22,.071,OCHRE)
		Shop._disk(fly,tip*.379+Z*.256,Z,.021,DUST,5)
	Shop._turn(fly,Z*.11,Z,[[0,.147],[.17,.123],[.189,.069]],[IRON,COLD],10)
	var casting:=fly.finish("Flywheel")
	for i in 2:
		var wheel:MeshInstance3D=casting if i==0 else casting.duplicate()
		# Each flywheel seats on a stub shaft proud of the casing.
		wheel.position=p+UP*.858+Z*.781+X*(i-.5)*1.08
		b.pipe(wheel.position-Z*.101,wheel.position+Z*.168,.097,IRON,12)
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
	for side:float in [-1.,1.]:
		var lip:=p+UP*.216+Z*1.71*side
		for i in 8:
			var at:=lip+X*(i-3.5)*.536
			Shop._face(b,at,X*.255,-Z*.129,COLD if i%3 else slate)
			Shop._face(b,at+UP*.005-X*.101,X*.024,-Z*.123,IRON)
		var anchor:Vector3=p+Z*1.625*side
		for j in 6:
			var post:=anchor+X*.747*(j-2.5)
			Shop._strut(b,post,post+UP*.65,.061,IRON)
			Shop._strut(b,post+UP*.55,post+UP*.665,.067,OCHRE)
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
	var pier:=p+X*1.116+Z*1.521+UP*.357
	_walk(pier,pier-Z*1.249,.435)
	for s:float in [-1.,1.]:
		_railings(pier+X*.204*s,pier+X*.204*s-Z*1.234,3,.549)
		Shop._strut(b,pier+X*.192*s-Z*1.154,pier+X*.192*s-Z*1.157-UP*.349,.073,IRON)
	Shop._rib(b,at+UP*.511+Z*.521,X*.267,UP*.206,TIN,5)
	Shop._seal(b,at+UP*.964,X*.256,-Z*.281)
	_lamp(p+X*2.3-Z*1.16,1.36)

func _gantry(p:Vector3):
	# Narrow-gauge material crane. Establish a true wheelbase, jib root,
	# rear ballast and the open space between the ropes and the boom.
	var pad:=p+X*.681+Z*.104
	for i in 7:
		var sleeper:=pad+Z*(i-3)*.46
		Shop._face(b,sleeper+UP*.021,X*.913,-Z*.071,PLATE)
	for s:float in [-1.,1.]:
		var rail:=pad+X*.709*s
		b.beam(rail-Z*1.598+UP*.068,rail+Z*1.603+UP*.068,.103,.093,TIN)
		b.beam(rail-Z*.878+UP*.326,rail+Z*.883+UP*.326,.21,.137,IRON)
		for z:float in [-.677,.677]:
			var wheel:=rail+Z*z+UP*.248
			Shop._turn(b,wheel-X*.121,X,[[0,.134],[.219,.138],[.246,.095]],[SOOT,TIN],10)
	b.block(pad+UP*.468,Vector3(1.926,.237,1.74),.128,IRON)
	Shop._turn(b,pad,UP,[[.581,.71],[.652,.74],[.798,.686]],[TIN,RUST],14)
	Shop._panel(b,pad+UP*1.007,X*1.091,-Z*.907,.228,Color("9f6639"))
	var deck:=pad+UP*1.023
	for i in 9:
		Shop._face(b,deck+Z*(i-4)*.184,X*.967,-Z*.084,PLATE if i%2 else COLD)
	var seat:=deck+X*.122+Z*.397
	Shop._panel(b,seat+UP*.984,X*.483,-Z*.424,.958,BRICK)
	for i in 3:
		var pane:=seat+X*(i-1)*.281+UP*.626+Z*.432
		Shop._face(b,pane,X*.133,UP*.266,SOOT)
		Shop._face(b,pane+Z*.01,X*.113,UP*.239,Color("405558"))
		b.triangle(pane-X*.106+UP*.229+Z*.016,pane+X*.111+UP*.229+Z*.016,pane-X*.097+UP*(.021+.046*i)+Z*.016,Color("96a69d"))
		Shop._face(b,pane-UP*.401,X*.038,UP*.093-X*.035,IRON)
	var roof:=seat+UP*1.034
	Shop._panel(b,roof,X*.579,-Z*.529,.081,OCHRE)
	Shop._face(b,roof+UP*.007-X*.246,X*.067,-Z*.512,IVORY)
	Shop._stamp(b,roof+X*.151+UP*.008,X*.204,-Z*.188,"04")
	for i in 4:
		var slot:=roof-X*.409+Z*(i-1.5)*.164
		Shop._face(b,slot+UP*.012,X*.063,-Z*.042,PLATE)
	var counterweight:=deck+X*.77-Z*.355
	Shop._panel(b,counterweight+UP*.449,X*.272,-Z*.431,.451,TIN)
	Shop._rib(b,counterweight+UP*.227+Z*.438,X*.259,UP*.197,IRON)
	_type_stripes(counterweight+UP*.454,X*.239,-Z*.37)
	_ladder(pad+X*.831+Z*.91,X*.142,1.007)
	_railings(deck-X*.799-Z*.882,deck+X*.711-Z*.882,3,.591)
	var foot:=deck-X*.797+UP*.18
	var tip:=pad-X*2.166+UP*3.686-Z*.148
	var spur:=X*.406+UP*.172
	var sheave:=tip+spur*.471
	var fall:=2.309
	for s:float in [-1.,1.]:
		var a:=foot+Z*.317*s
		var end:=tip+Z*.19*s
		b.beam(a,end,.081,.114,OCHRE)
		b.beam(a+spur,end+spur,.072,.084,BRICK)
		for j in 6:
			var lo:=a.lerp(end,j/6.)
			var hi:=a.lerp(end,(j+1)/6.)
			Shop._strut(b,lo,hi+spur,.052,PLATE)
			Shop._strut(b,lo+spur,hi,.043,OCHRE)
			Shop._strut(b,lo,lo+spur,.047,TIN)
		Shop._strut(b,end,end+spur,.072,IRON)
		Shop._strut(b,a,deck-X*.519+Z*.349*s,.131,IRON)
		Shop._disk(b,a+Z*.06*s,Z*s,.098,TIN)
		var rear:=deck+X*.646+UP*1.131+Z*.651*s
		Shop._strut(b,rear,deck+X*.839+Z*.656*s,.067,TIN)
		Shop._strut(b,rear,end+spur,.028,SOOT)
		Shop._strut(b,sheave+Z*.184*s,sheave+Z*.184*s-UP*fall,.024,IRON)
	Shop._turn(b,sheave-Z*.248,Z,[[0,.143],[.458,.141],[.494,.127],[.503,.079]],[INK,TIN,OCHRE],11)
	var hook:=sheave-UP*fall
	b.block(hook,Vector3(.448,.227,.566),.064,IRON)
	for s:float in [-1.,1.]:
		var joint:=hook+X*.424*s-UP*.274
		b.beam(hook,joint,.481,.112,BRICK)
		b.beam(joint,hook-UP*.576+X*.051*s,.537,.113,OCHRE)
		Shop._disk(b,joint+Z*.269,Z,.069,TIN)
	_lamp(pad+X*.543+Z*1.411,1.682)

func _service():
	_crusher(origins.crusher)
	_settling_pond(origins.cut)
	# The loading jib faces the mineral siding, not the traffic. Keep the
	# local carriage rails on a fixed plinth whose corners all land on fill.
	var pier:Vector3=origins.gantry+X*.681+Z*.104
	b.block(pier-UP*.013,Vector3(3.46,.138,2.652),.088,slate)
	var start:=b.verts.size()
	var lamps:=glow.verts.size()
	_gantry(origins.gantry)
	for batch:Batch in [b,glow]:
		var first:=start if batch==b else lamps
		for k in range(first,batch.verts.size()):
			batch.verts[k]=pier+(batch.verts[k]-pier).rotated(UP,PI/2)
			batch.normals[k]=batch.normals[k].rotated(UP,PI/2)
	_stack(origins.stack)
	_slaker(origins.slaker)
	_duct(origins.duct)
	_glider_mat()
	# Lower the switch house roof without changing the depth of the
	# stairs. Keep its rear eave out of the projected traffic lane.
	start=b.verts.size()
	lamps=glow.verts.size()
	_switch_house(origins.head)
	for batch:Batch in [b,glow]:
		for k in range(start if batch==b else lamps,batch.verts.size()):
			batch.verts[k]*=MapDef.MAPS[1].HOUSE_SCALE
			batch.normals[k]=(batch.normals[k]/MapDef.MAPS[1].HOUSE_SCALE).normalized()
	_yards()
	_water_and_power()
	_bay_and_scale()

# Rejects pile up in the loading bay. Courses of cut blocks make the
# pile read differently from the sawed benches on the quarry walls.
func _stack(p:Vector3) -> void:
	# The east end is an empty loading stand with room to unload.
	# Cast the slab under the skids and leave the fork aisle clear.
	b.block(p-UP*.062,Vector3(6.23,.089,2.704),.159,IRON)
	for i in 4:
		for j in 2:
			var center:=p+X*(i-1.5)*1.55+Z*(j-.5)*1.336
			var slab:=slate.lerp(DUST,.208+.064*sin(i*7.+j))
			b.block(center-UP*.017,Vector3(1.521,.034,1.307),.059,slab)
			if i<2:continue
			var edge:=center+Z*(.548 if j else -.548)+UP*.006
			b.line(edge-X*.622,edge+X*.582,.056,IVORY if i==3 else OCHRE)
			for s:float in [-1.,1.]:
				var scuff:=center+X*(.292*s+.038*j)+UP*.003
				b.line(scuff-Z*.433,scuff+Z*.381+X*.054,.091,TIN)
	# A pair of stained hardwood bearers awaits the next lift.
	for s:float in [-1.,1.]:
		var rail:=p+X*(1.516+s*.598)-Z*.559+UP*.044
		b.box(rail,Vector3(.153,.09,.936),Batch.TIMBER,.027*s)
		b.line(rail-Z*.437+UP*.049,rail+Z*.392-X*.028*s+UP*.049,.117,Batch.PINE)
	for z in 2:
		for i in 2:
			var base:=p+X*(1.124*i-2.53)+Z*1.18*(z-.5)
			for side in [-1,1]:
				var skid:Vector3=base+X*.36*side
				b.box(skid+UP*.068,Vector3(.118,.161,1.13),RUST)
			var h:=rng.randi_range(1,3)
			for j in h:
				var q:=base+UP*(.378+.46*j)
				b.block(q,Vector3(1.06,.46,.992),.09,_pick([chalk,IVORY,DUST]),rng.randf_range(-.051,.051))
			var top:=base+UP*(.152+.46*h)
			for side in [-1,1]:
				var strap:Vector3=top+X*.32*side
				b.line(strap-Z*.5,strap+Z*.5,.066,IRON)
				b.beam(strap+Z*.508,strap+Z*.508-UP*.46*h,.066,.026,IRON)

# Return lines join the safety-coloured mixing columns beyond
# the basin. Overflow pipes discharge back across its retaining wall.
func _slaker(p:Vector3) -> void:
	# Three plate-built blend hoppers. The older vat sits proud of two
	# shorter replacements. A single deck serves all three outlets.
	b.block(p+UP*.083,Vector3(6.82,.213,2.99),.211,slate)
	for i in 8:
		Shop._face(b,p+UP*.198+X*(i-3.5)*.794,X*.39,-Z*1.416,TIN if i%3 else DUST)
	for i in 3:
		var base:=p+X*2.079*(i-1)+UP*.205
		var h:float=[2.592,2.021,2.186][i]
		var paint:Color=[DUST,Color("89968d"),Color("928d79")][i]
		Shop._turn(b,base,UP,[[0,.266],[.191,.315],[.633,.903],[.714,.91],[1.293,.907],
			[1.372,.912],[h-.144,.907],[h,.919]],[IRON,PLATE,COLD,paint,REPAIR,paint.darkened(.083),TIN],22)
		for lift:float in [.641,1.329,h-.067]:
			var ring:=base+UP*lift
			Shop._turn(b,ring,UP,[[0,.935],[.061,.932],[.071,.921]],[RUST if lift==1.329 else IRON,COLD],20,false)
		_weep(base+UP*1.372,.923,10,.476)
		for j in 7:
			var normal:=Z.rotated(UP,(j-3)*.421)
			var at:=base+normal*.912
			Shop._strut(b,at+UP*.714,at+UP*(h-.14),.022,COLD if j!=4 else RUST)
		_lid(base+UP*h,.957,VERDIGRIS if i!=1 else COLD)
		for s:float in [-1.,1.]:
			var foot:=base+X*.585*s+Z*.485
			Shop._strut(b,foot,foot+UP*.717,.138,IRON)
			Shop._strut(b,foot,X*.218*s+base+UP*.511+Z*.641,.057,TIN)
		_tag(base+UP*(h-.405)+Z*.969,.368,"S"+str(i+1),REPAIR if i!=2 else PLATE)
		b.pipe(base+UP*.412,base+UP*.412+Z*1.336,.096,REPAIR)
		_flange(base+UP*.412+Z*.841,Z,.136,RUST)
		var trunk:=base+UP*(h+.356)+Z*.072
		var tie:=trunk+UP*.315
		Shop._turn(b,trunk,UP,[[-.038,.083],[.334,.079]],[IRON],9)
		b.pipe(tie,tie-Z*.932,.069,VERDIGRIS)
		b.pipe(tie-Z*.919,base+UP*1.42-Z*.931,.073,TIN)
	# Service platform bridges the outlet pipes and their clamps.
	var front:=p+UP*.922+Z*1.198
	_walk(front-X*3.14,front+X*3.195,.392)
	_railings(front-X*3.131+Z*.187,front+X*3.156+Z*.187,8,.528)
	for i in 6:
		var q:=front+X*(i-2.5)*1.172
		# Plant the legs against the inside stringer, clear of the main.
		q-=Z*.149
		Shop._strut(b,q-UP*.758,q,.071,IRON)
	_ladder(p+X*3.249+UP*.188+Z*1.198,Z*.154,.734,-X*.097)
	_ladder(p+X*3.122+UP*.188-Z*.081,Z*.197,2.122)
	var high:=p-Z*1.246+UP*2.31
	_walk(high-X*2.618,high+X*3.117,.397)
	_railings(high-X*2.624-Z*.193,high+X*3.117-Z*.193,6,.695)
	_walk(high+X*3.176,high+X*3.182+Z*.946,.307)
	for i in 3:
		Shop._strut(b,high+X*2.07*(i-1)-UP*2.19,high+X*2.07*(i-1),.093,PLATE)
	b.supply(p+X*2.32+Z*1.34+UP*.61,p-X*5.42+Z*1.34+UP*.61,.145,.0,VERDIGRIS)
	var elbow:=p-X*5.42+Z*1.34+UP*.61
	b.pipe(elbow,elbow-Z*2.59,.145,VERDIGRIS)
	b.pipe(elbow-Z*2.59,elbow-Z*2.59-UP*.59,.145,IRON)
	_lamp(p-X*3.31+Z*1.15,1.37)

# Crushed chalk graded up to the recovery deck. Both flight paths stop
# here. A wing and threshold keys distinguish it from the adjacent road.
func _glider_mat() -> void:
	var end:=_at(map.sky.back())
	var t:=end.direction_to(_at(map.sky[-4]))
	var n:=t.cross(UP)
	var toe:=end+t*1.714
	var rise:=toe+UP*.079
	var lip:=toe+t*.216
	b.quad(rise-n*.582,lip-n*.582,lip+n*.582,rise+n*.582,TIN)
	for s:float in [-1.,1.]:
		var tail:=n*.582*s
		var base:=(n*.659*s)-UP*.064
		if s>0:b.quad(rise+tail,lip+tail,lip+base,toe+base,TIN)
		else:b.quad(lip+tail,rise+tail,toe+base,lip+base,TIN)
	var prior:=[]
	for j in 9:
		var p:=lip+t*.093*j
		var row:=[p-n*(.639+.031*cos(j*2.31))-UP*.064,p-n*.582,p+n*.582,
			p+n*(.644+.026*sin(j*1.91))-UP*.064]
		if prior:
			for k in 3:
				b.quad(prior[k],row[k],row[k+1],prior[k+1],
					slate.lightened(.035*sin(j*2.17)) if k==1 else DUST)
		prior=row
	var limit:=lip+t*.744
	b.quad(prior[1],limit+t*.063-n*.59-UP*.064,limit+t*.048+n*.605-UP*.064,prior[2],DUST)
	var wing:=lip+t*.135+UP*.011
	for s:float in [-1.,1.]:
		var tip:=wing+t*.184+n*.401*s
		if s<0:b.quad(wing-t*.079,tip,tip+t*.069,wing+t*.084,IVORY)
		else:b.quad(wing+t*.084,tip+t*.069,tip,wing-t*.079,IVORY)
		var edge:=n*.491*s+UP*.009
		b.line(lip+edge,limit+edge,.043,IVORY)
		for k in 2:
			var key:=limit+n*(.09+.186*k)*s+UP*.009
			b.line(key,key-t*.173,.098,IVORY)
	b.line(wing-t*.114+UP*.002,wing+t*.363+UP*.002,.065,IVORY)
	b.line(wing+t*.326-n*.121+UP*.004,wing+t*.326+n*.121+UP*.004,.062,IVORY)

# Two air-cooled clinker drums. Shell ties and casting bands sit proud
# of the rust. The water return tucks behind the open end of each drum.
func _duct(p:Vector3) -> void:
	# The saddles bear on a shared concrete sill with three expansion joints.
	b.block(p-UP*.038,Vector3(5.824,.096,2.196),.081,slate)
	for i in 3:
		var joint:=p+X*(i-1)*1.453+UP*.014
		b.line(joint-Z*1.097,joint+Z*1.097,.024,IRON)
	for row in 2:
		var a:=p-X*2.95+Z*1.12*(row-.5)+UP*.74
		var d:=X*5.88+UP*(.51-.27*row)
		var axis:=d.normalized()
		var up:=Z.cross(axis)
		var colour:=PLATE if row else BRICK
		Shop._turn(b,a,axis,[[0,.391],[.164,.469],[1.224,.483],[2.391,.479],[3.481,.471],[4.697,.483],
			[5.717,.475],[5.916,.401],[6.046,.359],[6.047,.251],[5.917,.244]],
			[IRON,colour,colour.lightened(.073),RUST,colour,colour.lightened(.044),TIN,PLATE,SOOT,IRON],18)
		Shop._disk(glow,a+axis*5.94,axis,.244,FIRE,14)
		glow.pool(a+d+Z*.401,Vector2(1.02,.571),Color(FIRE,.34))
		for j in 6:
			var ring:=a+d*(.068+.174*j)
			_flange(ring,axis,.507,IRON if j%2 else COLD)
			if j%2==0:
				var foot:=Vector3(ring.x,0,ring.z)
				b.block(foot+UP*.113,Vector3(.426,.263,.921),.047,slate)
				for side:float in [-1.,1.]:
					Shop._strut(b,foot+Z*.406*side+UP*.214,ring+Z*.337*side-UP*.293,.114,IRON)
		for j in 5:
			var radial:=up.rotated(axis,-.903+.589*j)
			Shop._strut(b,a+axis*.179+radial*.478,a+axis*5.668+radial*.476,.027,TIN if j==2 else PLATE)
		for j in 8:
			var edge:=a+axis*(.255+j*.657)+up*.49
			b.triangle(edge,edge+axis*.357,edge+axis*.218+Z*.071,BRICK if j%3 else COLD)
		var casing:=a+axis*3.421
		Shop._turn(b,casing,axis,[[0,.532],[.156,.532]],[IRON],16,false)
		for j in 11:
			var at:=casing+up.rotated(axis,-1.36+.27*j)*.536
			Shop._strut(b,at,at+axis*.156,.049,COLD)
	for side:float in [-1.,1.]:
		var vent:=p+X*side*1.27-Z*.55+UP*.64
		Shop._turn(b,vent,UP,[[.474,.221],[.687,.219],[.771,.139],[1.632,.134],[1.727,.182],[1.776,.182],[1.78,.123]],
			[PLATE,IRON,TIN,IRON,OCHRE,SOOT],11)
		var tip:=vent+UP*1.785
		for k:float in [-1.,1.]:
			Shop._strut(b,tip+k*X*.131,tip+k*X*.131+UP*.146,.021,IRON)
		Shop._turn(b,tip,UP,[[.115,.24],[.205,.029]],[BRICK],10)
	var sidecar:=p+Z*1.294+UP*.391
	_walk(sidecar-X*2.068,sidecar+X*2.791,.343)
	_railings(sidecar-X*2.065+Z*.117,sidecar+X*2.796+Z*.117,6,.651)
	for k in 5:
		var toe:=sidecar+X*(k*1.131-1.94)
		Shop._strut(b,toe-UP*.434,toe,.084,IRON)
	_type_stripes(p+X*1.632+Z*.54+UP*1.479,X*.312,Z*.106)

func _type_stripes(a:Vector3,w:Vector3,h:Vector3):
	for j in 3:
		Shop._face(b,a+w*(j-1)*.478,w*.114,h+w*.158,IVORY if j==0 else OCHRE)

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
	# The dispatch desk uses a wall conduit below the eaves. The old aerial
	# lead and its far insulator projected onto the high grade.
	b.pipe(p+X*2.804+Z*1.254,p+X*2.804+Z*1.254+UP*1.071,.026,IRON)
	b.block(p+X*2.804+Z*1.254+UP*.53,Vector3(.198,.277,.124),.012,TIN)
	for x in [-2.441,-1.029,.331,1.61]:
		var front:Vector3=p+X*x+Z*1.243
		b.box(front+UP*.539,Vector3(.108,1.106,.107),RUST)
		b.box(front+UP*1.146,Vector3(.158,.178,.131),DUST)
	b.pump_motor(p-X*1.631+Z*1.492)
	b.fence(p-X*.56+Z*1.477,p+X*1.285+Z*1.443,2)
	# Salt-streaked glazing in individual timber rebates. Three lamps remain
	# lit at the dispatch desk. The stairs turn beside the loading shutter.
	for j in 9:
		var window:=p+X*(.443*(j-4)-.376)+Z*1.156+UP*1.794
		Shop._face(b,window,X*.213,UP*.317,Batch.TIMBER)
		var colour:=LAMP.darkened(.226) if j in [4,5,6] else Color("394a4b")
		Shop._face(b,window+Z*.011,X*.183,UP*.279,colour)
		var a:=window+Z*.018+UP*.262
		b.triangle(a-X*.171,a+X*.176,a-X*.171-UP*(.127+.108*cos(j*1.69)),IVORY if j==4 else COLD)
		Shop._face(b,window+Z*.026+UP*.11,X*.178,UP*.016,IRON)
	var sill:=p+Vector3(-.368,1.469,1.203)
	b.beam(sill-X*2.099,sill+X*2.088,.169,.083,Batch.TIMBER)
	var rooflight:=ridge+Z*.596+X*.966
	var slope:=Z*.298-UP*.087
	Shop._panel(b,rooflight-UP*.039,X*.711,-slope,.116,PLATE)
	for i in 4:
		var pane:=rooflight-UP*.021+X*(i-1.5)*.331
		Shop._face(b,pane,X*.146,-slope*.912,Color("465862"))
		Shop._face(b,pane+UP*.012-slope*.412,X*.143,-slope*.247,Color("a6b9b6"))
	var roof_sign:Vector3=p+MapDef.MAPS[1].PLATE_CENTER/MapDef.MAPS[1].HOUSE_SCALE
	Shop._face(b,roof_sign,MapDef.MAPS[1].PLATE_X,-MapDef.MAPS[1].PLATE_Z/MapDef.MAPS[1].HOUSE_SCALE,REPAIR)
	Shop._stamp(b,roof_sign+UP*.013,X*.332,-slope*.393,"LK 02")
	_railings(p+Vector3(-.674,1.245,1.325),p+Vector3(1.635,1.245,1.325),4,.48)
	Shop._rib(b,p+Vector3(.611,.516,1.212),X*.842,UP*.502,COLD,14)
	Shop._case(b,p+Vector3(1.678,.034,1.442),.23,.164,.34,PLATE)
	var start:=p+Vector3(3.109,.074,1.41)
	var end:=p+Vector3(1.846,1.241,1.41)
	_railings(start+Z*.24,end+Z*.24,3,.514)
	for j in 7:
		var step:=start.lerp(end,(j+.54)/7.)
		b.box(step,Vector3(.216,.089,.496),TIN)
		Shop._face(b,step+UP*.047+X*.068,X*.032,-Z*.221,OCHRE if j%3==0 else DUST)
	for s:float in [-1.,1.]:
		Shop._strut(b,start+Z*.181*s,end+Z*.181*s,.09,PLATE)
	_lamp(p-X*2.81+Z*1.27,1.88)


func _depot(p:Vector3):
	# The road ends at the same droplet mark as the relief valves. Keep
	# the finish stripe on the road so no gantry hides the last vehicles.
	var road:Array=map.road
	var nose:=_at(road[-1],.067)
	var out:=_at(road[-1]-road[-4]).normalized()
	var n:=out.cross(UP)
	var line:=nose-out*.18
	for j in 2:
		for i in 10:
			var a:=line+out*j*.2+n*(i*.2-1.)
			b.line(a,a+n*.201,.199,IVORY if (i+j)%2 else INK)
	for side in [-1,1]:
		_lamp(line+n*1.52*side,.86)
	var body:=p-X*.89
	b.block(body+UP*.104,Vector3(2.17,.246,2.42),.186,slate)
	for s:float in [-1.,1.]:
		var first:=body+Z*.698*s
		for t:float in [-1.,1.]:
			var toe:=first+X*.759*t
			b.block(toe+UP*.343,Vector3(.327,.297,.323),.034,DUST)
			Shop._strut(b,toe+UP*.36,first+X*.612*t+UP*1.241,.114,IRON)
			Shop._strut(b,toe+UP*.452,first-X*.614*t+UP*1.164,.063,TIN if s>0 else PLATE)
		b.beam(first-X*.952+UP*1.112,first+X*.949+UP*1.112,.177,.185,IRON)
	# Raised tin tank. The banding doubles as the junction cover for the
	# short return line to the mixing house.
	Shop._turn(b,body,UP,[[1.134,.975],[1.211,1.053],[1.43,1.044],[1.964,1.04],[2.342,1.052],
		[2.43,1.049],[2.876,1.04],[3.05,1.064]],[IRON,PLATE,blue,VERDIGRIS,IVORY,blue,REPAIR],26)
	for h:float in [1.216,1.485,2.325,2.962]:
		Shop._turn(b,body+UP*h,UP,[[0,1.073],[.06,1.075],[.074,1.052]],[IRON,COLD],24,false)
	_weep(body+UP*2.956,1.055,9,.39)
	_lid(body+UP*3.039,1.136,REPAIR)
	var vent:=body+UP*3.337
	Shop._turn(b,vent,UP,[[0,.144],[.184,.128],[.206,.168],[.239,.165]],[COLD,IRON,TIN],12)
	var elbow:=body-X*1.197+UP*.58
	b.pipe(elbow,elbow+X*.761,.136,blue)
	b.pipe(elbow-UP*.26,elbow+UP*1.546,.138,blue)
	b.pipe(elbow+UP*1.461,elbow+X*.409+UP*1.461,.14,blue)
	for h:float in [.02,.471,1.212]:
		_flange(elbow+UP*h,UP,.172,IVORY)
	# Face the curved shell. The old square ladder floated off both
	# the drum and the outer lip of the service walk.
	var normal:=(X*.50+Z*.866).normalized()
	var rail:=UP.cross(normal)*.146
	var foot:=body+normal*1.197+UP*.216
	_ladder(foot,rail,2.83,Z*.251)
	for side:float in [-1.,1.]:
		for h:float in [1.132,2.419]:
			var seat:=foot+rail*side+UP*h
			Shop._strut(b,seat,seat-normal*.195,.041,PLATE)
	var plinth:=body+UP*3.046
	_walk(plinth-X*.486+Z*1.319,plinth+X*1.092+Z*1.319,.302)
	_railings(plinth-X*.489+Z*1.419,plinth+X*1.102+Z*1.419,3,.506)
	for s:float in [-1.,1.]:
		Shop._strut(b,plinth+X*.528*s+Z*1.41,plinth+X*.521*s+Z*.854-UP*.429,.052,PLATE)
	Shop.tank_plate(b,body+UP*2.131,1.048,PLATE)

func _rail():
	# A narrow-gauge line beyond the playable boundary. Sleepers, ballast
	# and a single direction of traffic keep it distinct from the lanes.
	# Gauge the through line to the outermost edge of the depot sign,
	# including a loaded wagon on the nearest rail.
	var track:=Z*16.531
	_loading_siding(track)
	b.box(track-UP*.041,Vector3(62.,.072,1.45),INK)
	for i in 107:
		var p:=track+X*(.583*(i-53)+rng.randf_range(-.047,.064))+Z*rng.randf_range(-.041,.051)
		var yaw:=rng.randf_range(-.053,.071)
		var length:=Z.rotated(UP,yaw)*(.603+.046*cos(i*5.721))
		Shop._face(b,p+UP*.096,X*.087,-length,PLATE if i%4 else Batch.PINE)
		Shop._face(b,p+UP*.053+length,X*.089,UP*.043,Batch.TIMBER)
		for s:float in [-1.,1.]:
			Shop._face(b,p+UP*.101+Z*.385*s,X*.107,-Z*.107,IRON)
		if i%3==1:Shop._face(b,p+UP*.105+Z*.493,X*.021,-Z*.02,DUST)
		if i%17==7:
			_lamp(p+Z*.978,.49)
	for side in [-1.,1.]:
		b.box(track+Z*.385*side+UP*.136,Vector3(62.,.125,.116),TIN)
		b.box(track+Z*.385*side+UP*.201,Vector3(62.,.039,.078),DUST)
	var train:=Batch.new()
	for k in 3:
		var p:=track-X*1.86*k
		train.box(p+UP*.494,Vector3(1.687,.14,.18),IRON)
		if k:train.pipe(p+UP*.484+X*.789,p+UP*.484+X*1.071,.048,TIN)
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
			Shop._face(train,q,X*.066,UP*.05+Z*.014-X*.024,OCHRE if j==1 else IVORY)
		Shop._face(train,p+Z*.573+UP*1.194,X*.581,UP*.03,PLATE)
		Shop._strut(train,p-X*.784+UP*.891+Z*.509,p-X*.784+UP*1.286+Z*.581,.046,IRON)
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
	var cycle:=time*.16
	for i in loads.size():
		loads[i].position=belt_base.lerp(belt_top,fmod(cycle+float(i)/loads.size(),1.))+UP*.18
	# Inherit the orientation of the stone that just left. Roll over
	# the nose before dropping through the hot lining, clear of the steel.
	var passed:=floori(cycle*loads.size())
	var elapsed:=(cycle*loads.size()-passed)/(.16*loads.size())
	var fall:=maxf(0.,elapsed-.178)
	var release:float=1.-exp(-elapsed*3.7)
	discharge.visible=fall<.381
	discharge.basis=Basis(Z,-4.3*elapsed)*loads[posmod(-passed,loads.size())].basis
	discharge.position=belt_top+X*(.298*release)+UP*(.18+.12*release-9.81*fall*fall)
	for i in rollers.size():
		rollers[i].rotation.z=(1-2*i)*fmod(time*1.51,TAU)
	carts.position.x=37.-fmod(time*1.17+12.7,68.)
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
	return RIMS[i]*Vector3(1.4,1.,1.49)+X*(8.7*f-j*.68)+UP*(lift+.107*j)+Z*(.08-.082*j)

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

# Local roads use folded gravel shoulders, different paint and narrower
# wheel tracks so they never suggest a third entrance to the convoy.
func _track(points:Array, width:=1.22):
	var prev:=Vector3.ZERO
	var side:=Vector3.ZERO
	for i in points.size():
		var p:Vector3 = points[i]+UP*.004
		var tangent:Vector3=points[maxi(i-1,0)].direction_to(points[mini(i+1,points.size()-1)])
		var edge:=tangent.cross(UP)
		if i>0:
			for width_mul:float in [1.15,1.]:
				var w:=width*.5*width_mul
				var rise:=UP*(.004 if width_mul==1. else 0.)
				b.quad(prev-side*w+rise,p-edge*w+rise,p+edge*w+rise,prev+side*w+rise,
					Color("676864") if width_mul==1. else Color("888a7e"))
			for s:float in [-1.,1.]:
				var a:=prev+side*.28*width*s+UP*.009
				var end:=p+edge*.28*width*s+UP*.009
				b.line(a,end,.074,Color("565954"))
		prev=p
		side=edge

func _gate(p:Vector3,width:=1.62):
	for s:float in [-1.,1.]:
		var foot:=p+Z*width*.5*s
		b.block(foot+UP*.195,Vector3(.203,.483,.224),.054,TIN)
		b.pipe(foot+UP*.398,foot+UP*.842,.065,IRON,6)
		Shop._disk(b,foot+UP*.857,UP,.074,amber)
	var a:=p-Z*width*.5+UP*.679
	b.beam(a,a+Z*width,.095,.085,IVORY)
	for k in 4:
		var at:=a+Z*width*.25*k
		b.beam(at,at+Z*width*.123,.102,.092,BRICK)

func _yards():
	# Adit cut from solid rock. Both posts have shoulders outside the
	# painted lane. Plate ties and the deep lintel carry the upper bench.
	var mouth:=Vector3(-26.27,0,-9.61)
	for s:float in [-1.,1.]:
		var foot:=mouth+Z*1.79*s
		b.block(foot+UP*1.17,Vector3(1.94,2.48,.57),.124,TIN)
		for k in 3:
			var post:=foot+X*.615*(k-1)
			b.beam(post,post+UP*2.24,.157,.715,IRON)
		_type_stripes(foot+X*.989+UP*.59,Z*.18,UP*.42)
		b.beam(foot+UP*2.24-X*1.04,foot+UP*2.24+X*1.04,.741,.259,INK)
	Shop._panel(b,mouth+UP*2.67,X*1.18,-Z*2.22,.27,PLATE)
	for i in 8:
		var a:=mouth+UP*2.696+Z*(i-3.5)*.509
		b.beam(a-X*1.064,a+X*1.038,.122,.068,TIN)
	_tag(mouth+UP*2.635+Z*2.23,.45,"02",REPAIR)
	# Rail grade open on shift. Both barrier arms are upright.
	for s:float in [-1.,1.]:
		var hinge:=Vector3(26.63,.38,-10.39+1.59*s)
		b.block(hinge-UP*.193,Vector3(.281,.48,.261),.042,TIN)
		for k in 6:
			var a:=hinge+UP*.239*k
			b.beam(a,a+UP*.24,.119,.089,IVORY if k%2 else RED)
	# Western service loop and parking. The duct is behind the parking row.
	_track([Vector3(-31,0,2.51),Vector3(-18.3,0,2.51),Vector3(-17.42,0,2.87),
		Vector3(-17.36,0,3.47),Vector3(-18.18,0,3.96),Vector3(-31.,0,3.96)],1.11)
	_gate(Vector3(-25.7,0,2.51),1.36)
	_gate(Vector3(-26.29,0,3.96),1.36)
	for k in 5:
		var bay:=Vector3(-24.12+k*1.13,.026,5.09)
		b.line(bay-Z*.665,bay+Z*.679,.99,TIN)
		b.line(bay+X*.492-Z*.664+UP*.011,bay+X*.492+Z*.674+UP*.011,.045,DUST)
		if k in [0,2,3]:
			const Pool=preload("res://src/yard_trucks.gd")
			var job:=Pool.METER if k==0 else (Pool.SAMPLE if k==2 else Pool.LADDER)
			b.park(bay,-PI*.5+.017*(k-2),job,VERDIGRIS if k==0 else BRICK)
	# Loading yard has separate entry and exit gates and a fenced back edge.
	_track([Vector3(31,0,1.29),Vector3(21.66,0,1.29),Vector3(20.46,0,1.81),
		Vector3(20.15,0,3.11),Vector3(20.18,0,5.76),Vector3(21.22,0,6.85),
		Vector3(22.68,0,7.06),Vector3(31,0,7.06)],1.6)
	_gate(Vector3(25.81,0,1.29),1.95)
	_gate(Vector3(25.14,0,7.06),1.95)
	b.fence(Vector3(17.124,0,.48),Vector3(17.251,0,8.56),7)
	b.fence(Vector3(17.124,0,.48),Vector3(25.87,0,.36),7)
	b.bay(Vector3(24.108,-.076,9.405),[TIN,PLATE,TIN,DUST,TIN,TIN,RUST])
	_tag(Vector3(23.18,1.18,10.446),.335,"02",REPAIR)

func _bay_and_scale():
	# Recovery slip broadens along the shoulder, leaving both tapers open.
	var bay:Vector3=origins.tow_bay
	var axis:=(X-Z*.157).normalized()
	var side:=axis.cross(UP)
	var a:=bay-axis*1.878
	var end:=bay+axis*1.737
	var v:=a-axis*1.336+side*.949
	var u:=end+axis*1.346+side*.914
	b.quad(v,a-side*.627,end-side*.614,u,TIN)
	b.quad(v,u,u+side*.39,v+side*.392,TIN)
	for j in 8:
		var bar:=a.lerp(end,j/8.)-side*.416+UP*.028
		b.line(bar,bar+axis*.269,.049,IVORY)
	# The dispatcher can see both grades through the wide southern pane.
	var office:Vector3=origins.office
	b.block(office+UP*.503,Vector3(2.49,1.12,1.414),.13,REPAIR)
	for k in 4:
		var pane:=office+UP*.704+Z*.713+X*(k-1.5)*.527
		Shop._face(b,pane,X*.229,UP*.192,INK)
		Shop._face(b,pane+Z*.009,X*.207,UP*.165,LAMP if k==1 else COLD)
	b.roof(office+UP*1.345-Z*.791,Z*1.59-UP*.221,2.681,[TIN,DUST,TIN,IRON,PLATE])
	_tag(office+Z*.796+UP*.342,.278,"05",BRICK)
	b.beam(office+Z*.701+UP*.342,office+Z*.768+UP*.342,.29,.052,IRON)
	var panel:=office+X*1.235+UP*.53
	b.pipe(panel,panel+X*.263,.059,INK)
	b.pipe(panel+X*.263,panel+X*.263-UP*.592,.059,TIN)
	for step in 3:
		var cover:=panel+X*.263-UP*.501+Z*(.671+.312*step)
		b.line(cover-X*.14,cover+X*.14,.126,TIN)
	# Beyond the checker the truck can leave the main lane, draw its
	# release and rejoin the town road. The fill pipe is sleeved below it.
	var nose:=_at(map.DEPOT)
	_track([nose,Vector3(-24.,0,11.23),Vector3(-31.,0,11.19)],1.86)
	_track([nose-X*.1,Vector3(-21.8,0,9.48),Vector3(-24.81,0,9.48),
		Vector3(-27.49,0,11.21)],1.3)
	b.pipe(Vector3(-23.46,0,8.674),Vector3(-23.46,1.046,8.674),.108,VERDIGRIS)
	_flange(Vector3(-23.46,.61,8.674),UP,.147,IVORY)
	b.beam(Vector3(-23.581,1.06,8.674),Vector3(-23.225,1.06,8.674),.18,.144,REPAIR)

func _water_and_power():
	var slaker:Vector3=origins.slaker
	b.fence(slaker-X*2.82-Z*1.78,slaker+X*3.086-Z*1.797,5)
	var taps:=b.feed([Vector3(30,0,-6.19), Vector3(25.694,0,-5.938), Vector3(17.31,0,-5.78)])
	# Keep the service drop on the vat side of the pole and outside the
	# mixer shell. Its riser sits on the back corner of the service walk.
	var corner:=slaker+X*3.117-Z*1.439+UP*3.004
	b.lead(taps[1]+Z*Batch.PIN_SPACING,b.service_eye(corner,corner+UP*.335),.106)
	var gland:=Vector3(taps[2].x,.414,taps[2].z)
	b.pipe(taps[2],gland-UP*.52,.046,IRON)
	b.block(gland,Vector3(.279,.428,.186),.039,PLATE)
	b.beam(gland+Z*.093-X*.084,gland+Z*.093+X*.084,.019,.073,OCHRE)
	# The wash header ends at the settling basin. The buried connection
	# crosses the siding under a sleeve, then the exposed main turns west.
	var elbow:=slaker-X*5.42+Z*1.34+UP*.61
	b.pipe(elbow,Vector3(16.2,.494,-2.33),.122,VERDIGRIS)
	b.pipe(Vector3(16.2,.494,-2.33),Vector3(15.37,.272,-2.33),.121,REPAIR)
	var north:=Vector3(16.157,0.,10.56)
	var elbow_base:=Vector3(16.157,0.,13.72)
	var west:=Vector3(5.39,0.,13.72)
	var east:=Vector3(10.69,0.,13.72)
	_siding_crossing(north,elbow_base)
	_siding_crossing(west,east)
	b.supply(Vector3(16.2,.494,-2.33),_downturn(north,Z),.123,-.054)
	b.supply(_downturn(elbow_base,X),_downturn(east,-X),.137,-.053)
	# Follow the outer edge of the service verge, clear of the crew
	# footings. Retain the original sleeve below the spur and silo tee.
	var run:=Vector3(2.42,.436,14.107)
	var bend:=Vector3(-16.02,.38,14.078)
	b.supply(_downturn(west,X),run,.137,-.053)
	b.supply(run,bend,.137,-.053)
	# Lift the return over the silo plinth. Seat its final saddles on
	# concrete and terminate the short bend at the blue riser.
	# The receiving gauge picks up the low section at its collar.
	var coupling:=Vector3(-20.32,.357,13.72)
	var lift:=Vector3(-21.86,.357,13.72)
	var sill:=Vector3(-22.734,.551,13.72)
	var tee:=Vector3(-24.887,.55,13.72)
	b.supply(bend,coupling,.137,-.053)
	b.pipe(coupling,lift,.137,VERDIGRIS)
	b.pipe(lift,sill,.137,VERDIGRIS)
	b.supply(sill,tee,.137,.216)
	b.pipe(tee,tee+Z*.32,.147,IRON)

# The teal witness stripe lies above ballast but passes beneath every
# sleeper. Only the two flanged risers reach the surface.
func _siding_crossing(a:Vector3,end:Vector3):
	b.pipe(a-UP*.462,end-UP*.462,.145,IRON,12)
	b.sleeve(a,end,TIN,VERDIGRIS,.019)

func _downturn(foot:Vector3,forward:Vector3)->Vector3:
	var start:=foot+UP*.464-forward*.272
	var axis:=forward.cross(UP)
	var rim:=PackedVector3Array()
	for i in 7:
		var radial:=UP.rotated(axis,-i*PI/12.)
		var ring:=PackedVector3Array()
		for j in 12:
			var phi:=TAU*j/12.
			ring.append(start-UP*.272+radial*(.272+.142*cos(phi))-axis*.142*sin(phi))
		if i:b.band(rim,ring,Batch.ENAMEL if i!=5 else REPAIR)
		rim=ring
	b.pipe(foot+UP*.197,foot-UP*.469,.143,IRON,12)
	_flange(start-forward*.052,forward,.179,Batch.LINEN)
	_flange(foot+UP*.112,UP,.199,OCHRE)
	for j in 6:
		var stud:=foot+UP*.15+X.rotated(UP,TAU*j/6.)*.165
		b.pipe(stud-UP*.018,stud+UP*.013,.021,DUST,5)
	return start

func _loading_siding(track:Vector3):
	# A real branch from the through line, with throw lever, dead-end beam
	# and a stationary wagon parked under the hook.
	var p:=track+X*1.24
	for i in range(1,41):
		var t:=i/40.
		var q:=Vector3(1.24+25.1*t,0,lerpf(track.z,11.953,smoothstep(0.,.524,t)))
		var side:=p.direction_to(q).cross(UP)
		b.line(p+UP*.011,q+UP*.011,1.23,SOOT)
		b.beam(q-side*.59+UP*.057,q+side*.595+UP*.057,.168,.098,PLATE)
		for sign_side:float in [-1.,1.]:
			b.beam(p+side*.385*sign_side+UP*.153,q+side*.385*sign_side+UP*.153,.089,.09,TIN)
		p=q
	b.beam(p-Z*.61+UP*.414,p+Z*.61+UP*.414,.257,.264,BRICK)
	for s:float in [-1.,1.]:
		b.beam(p+Z*.48*s,p+Z*.48*s+UP*.43,.117,.12,IRON)
	b.pipe(track+X*1.435-Z*.834,track+X*1.287-Z*.834+UP*.566,.047,OCHRE)
	for x:float in [17.54,19.61,21.688,23.763]:
		var at:=Vector3(x,0,11.953)
		for s:float in [-1.,1.]:
			var axle:=at+UP*.367+X*.515*s
			b.pipe(axle-Z*.494,axle+Z*.494,.171,INK)
		b.block(at+UP*.551,Vector3(1.934,.219,1.09),.074,PLATE)
		for s:float in [-1.,1.]:
			b.beam(at+Z*.533*s+UP*.667-X*.86,at+Z*.533*s+UP*.667+X*.86,.054,.068,TIN)
			b.beam(at+X*.888*s+UP*.837-Z*.517,at+X*.888*s+UP*.837+Z*.517,.071,.449,TIN)
