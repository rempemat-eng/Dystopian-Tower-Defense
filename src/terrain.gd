extends Node3D
## Modelled sandstone, asphalt, wash, salvage and dry brush, all in world space.
static var Map := preload("res://src/map.gd").new()
const Batch = preload("res://src/props.gd")
const UP = Vector3.UP
var rng := RandomNumberGenerator.new()
var b := Batch.new()

func c(hex:String) -> Color:
	return Color(hex).srgb_to_linear()

func pick(palette:Array) -> Color:
	return c(palette[rng.randi_range(0,palette.size()-1)])

func at(p:Vector2,y:float) -> Vector3:
	return Vector3(p.x,y,p.y)

var fixed_surface:MeshInstance3D

func _ready():
	rng.seed = 944
	_sand()
	_road(Map.road,0,Map.road.size()-1)
	_wear()
	_reservoir()
	_border()
	_industry()
	_footings()
	fixed_surface=b.mesh()
	add_child(fixed_surface)
	b = null

# Long, wind-stretched seams rather than independent spots of noise.
# Dark iron-bearing scree at the edge of the cut gives way to sand, then
# chalky salt near the basin. The field is sampled once into vertex colors.
var silt := FastNoiseLite.new()
var clay := Gradient.new()

func _earth(p:Vector2) -> Color:
	var bend := sin(.31*p.x+.21*p.y)+.52*sin(.73*p.x-.4*p.y)
	var grade := silt.get_noise_2d(p.x,p.y*1.76+bend)
	var grit := silt.get_noise_2d(p.x*2.9,p.y*9.8)
	var rim := smoothstep(10.5,16.85,absf(p.y)) + .68*smoothstep(21.3,29.91,absf(p.x))
	var salt := 1.0-smoothstep(.85,1.73,((p-Map.LAKE)/Map.BASIN).length()+.18*grade)
	var seam := smoothstep(.1,.76,grade + .17*grit)
	var depth := .57 + .21*grade + .16*grit + .1*seam - .32*rim + .29*salt
	return clay.sample(snappedf(clampf(depth,.04,1.),.055))

func _sand():
	silt.seed = 594
	silt.frequency = .14
	silt.fractal_octaves = 3
	clay.offsets = PackedFloat32Array([0,.22,.38,.64,.79,1])
	clay.colors = PackedColorArray([c("613d37"),c("8a5138"),c("9f6843"),c("ba8550"),c("cfa469"),c("d9bc89")])
	var prev := PackedColorArray()
	for j in 69:
		var row := PackedColorArray()
		for i in 91:
			var p := Vector2(i*.7-31.5,j*.7-22.4)
			row.append(_earth(p))
			if i==0 or j==0: continue
			var a := at(p,-.06)
			var r := Vector3.RIGHT*.7
			var d := Vector3.BACK*.7
			b.quad(a-r-d,a-d,a,a-r,row[i])
			b.colors[-6] = prev[i-1]
			b.colors[-5] = prev[i]
			b.colors[-2] = row[i-1]
			b.colors[-1] = prev[i-1]
		prev = row
	# Tapered drifts with a small slip face. Grease, dust and repairs near
	# the road are drawn above this layer.
	for i in 516:
		var p := Vector2(rng.randf_range(-30,30),rng.randf_range(-16,16))
		var tone := _earth(p)
		var length := rng.randf_range(.28,1.52)
		var ridge := at(p,-.056+i*.000031)
		var wind := Vector3(1,0,.17*sin(p.x*.8+p.y)).normalized()
		var across := wind.cross(UP)*rng.randf_range(.05,.23)
		var rear := ridge-wind*length
		var tip := ridge+wind*length*.58
		var crest := ridge+across*.29
		b.triangle(rear,crest,ridge+across,tone.lerp(c("deb377"),.14))
		b.triangle(ridge+across,crest,tip,tone.lerp(c("deb377"),.1))
		b.triangle(rear,ridge-across*.38,crest,tone.lerp(c("754838"),.27))
		if i%3==0:
			b.line(rear+across*.7,crest+across,.035,tone.lerp(c("deb377"),.29))
	for i in 616:
		var p := Vector2(rng.randf_range(-28,28),rng.randf_range(-16,16))
		if Map.distance_to_road(p)<1.3 or ((p-Map.LAKE)/Map.BASIN).length()<1.12: continue
		for j in 3:
			var pos := p+Vector2(rng.randf_range(-.23,.23),rng.randf_range(-.12,.12))
			var q := at(pos,-.036+j*.001)
			var dx := Vector3.RIGHT*rng.randf_range(.05,.16)
			b.triangle(q-dx,q+dx,q+Vector3.BACK*.081,pick(["bb8555","cba777","874d36","cd975f"]))
		if i%5==0: _rock(p,rng.randf_range(.07,.2),rng.randf_range(.06,.15))
		elif i%4==0: _brush(p,rng.randf_range(.08,.17))

func _brush(p:Vector2,s:float):
	for i in 7:
		var a := Vector3.RIGHT.rotated(UP,i*2.4)
		var d := a.cross(UP)*s*.21
		var base := at(p,-.056)+a*s*.23
		var tip := base+a*s*.6+UP*rng.randf_range(.6,1.95)*s
		b.triangle(base-d,base+d,tip,pick(["bc9558","806942","d0ba6c","85543a"]))

func _road(route:Array,first:int,last:int):
	# Sweep a cambered road ribbon with a raised edge and eroded shoulders.
	var previous: Array = []
	var length := 0.0
	var old := Vector3.ZERO
	var old_n := Vector3.ZERO
	var prev_dist := 0.0
	for i in range(first,last+1):
		var p := at(route[i],.034)
		var d := at(route[mini(last,i+1)]-route[maxi(first,i-1)],0).normalized()
		var n := d.cross(UP)
		var section := []
		for offset in [-1.44,-1.17,-1.07,-.98,-.82,-.64,-.37,0,.37,.64,.82,.98,1.07,1.17,1.44]:
			var h := -.06 if absf(offset)>1.23 else (-.01 if absf(offset)>1.07 else .018)
			if absf(offset)<.83: h = .027
			section.append(p+n*(offset+(rng.randf_range(-.13,.13) if absf(offset)>1.23 else 0))+UP*(h-p.y))
		if i>first:
			length += old.distance_to(p)
			var palette := ["a87149","866143","342f30","595048","484341","383536","4c4745"]
			for j in 14:
				var col := c(palette[mini(j,13-j)])
				var scale := .073*sin(length*3.6+j*.66)+.06*sin(length*1.36)
				col = col.darkened(scale)
				b.quad(previous[j],section[j],section[j+1],previous[j+1],col)
			if fmod(length,1.36)<.74 and i%37!=3:
				b.line(old,p,.081+.017*sin(i*3.4),pick(["b8985d","b7a06a","d9ae62"]))
			for signum in [-1,1]:
				if fmod(length,2.0)<1.78 and sin(i*2.6+signum)>-.93:
					b.line(old+old_n*.88*signum,p+n*.88*signum,.047,c("a88964"))
				if rng.randf()<.63:
					var q:Vector3 = p+n*signum*rng.randf_range(1.11,1.4)
					b.triangle(q-d*.082,q+d*.08,q+n*.103,pick(["894f35","664338","b37a42"]))
			if length-prev_dist>2.3:
				prev_dist = length
				for k in 4:
					var point := p+n*rng.randf_range(-.65,.65)
					b.line(point,point-d*rng.randf_range(.09,.39),.03,c("2d2a29"))
			if 81 < i and i < 101 and (i-first)%3==0:
				# Salvaged rail on the high side of the spillway.
				var signum := -1
				var base := p+n*signum*1.06
				var yaw := atan2(-d.z,d.x)
				b.box(base+UP*.13,Vector3(.15,.35,.15),c("452e34"),yaw)
				b.box(base+UP*.28,Vector3(.52,.14,.14),c("dca141") if i%2 else c("433540"),yaw)
		previous = section
		old = p
		old_n = n

func _reservoir():
	var o := Map.LAKE
	var prev:PackedVector3Array
	var levels := [[1.1,-.053,"b97846"],[1.025,.02,"cda870"],[.96,.04,"d6c293"],[.89,.038,"67a996"],[.81,.04,"408c83"],[.66,.042,"306c70"]]
	for level in levels:
		var rim := b.ring(o.x,level[1],o.y,Map.BASIN.x*level[0],Map.BASIN.y*level[0],18)
		for i in rim.size(): rim[i] += Vector3(sin(i*2.3)*.11,0,cos(i*1.2)*.12)
		if prev: b.band(prev,rim,c(level[2]))
		prev = rim
	b.cap(prev,c("217c86"))
	for i in 24:
		var a := rng.randf_range(0,TAU)
		var p := o+Map.BASIN*Vector2.from_angle(a)*rng.randf_range(.89,1.03)
		_rock(p,rng.randf_range(.09,.23),rng.randf_range(.07,.32))
	for i in 28:
		var p := o+Map.BASIN*Vector2.from_angle(i*1.77)*rng.randf_range(.11,.82)
		b.box(at(p,.052),Vector3(rng.randf_range(.11,.41),.008,.037),pick(["7bb29e","4b978f","94c0a1"]))

func _rock(p:Vector2,r:float,h:float):
	# Weathered talus. Elongated sherds and broad chips with a broken edge.
	var yaw := rng.randf_range(-.81,.81)
	var ratio := rng.randf_range(.4,.95)
	var a := b.ring(p.x,-.06,p.y,r,ratio*r,rng.randi_range(4,8),yaw)
	var m := PackedVector3Array()
	var top := PackedVector3Array()
	for v in a:
		var q := v-at(p,-.06)
		var rim := q*rng.randf_range(.61,.98)
		m.append(at(p,h*rng.randf_range(.42,.84))+rim)
		top.append(at(p,h-.16*rim.x)+rim*.61)
	b.band(a,m,pick(["613531","814735","754338"]))
	b.band(m,top,c("a76140"))
	b.cap(top,pick(["c58054","b78252","be6a40"]))

# Real ledges share bedding planes. Wide shelves divide into narrow spurs,
# often with a pale cap on top of a maroon undercut. For the larger shelves
# the joints on the cap continue down the face as dark seams.
const BEDS := [
	[[.11,.98,"692a32"],[.24,1.0,"9d4b39"],[.57,.90,"a84229"],[.62,.91,"de7541"],
	 [.65,.94,"763139"],[.88,.91,"a14b37"],[.95,.93,"7c3033"],[1,.86,"ef954a"]],
	[[.23,.93,"622e34"],[.28,.91,"b5583b"],[.32,.96,"e08043"],[.41,.97,"8c382f"],
	 [.43,.90,"6c2a36"],[.74,.82,"cc6435"],[.91,.83,"b54f31"],[1,.79,"dfa359"]],
	[[.19,.97,"80332b"],[.41,.95,"a64d35"],[.47,.91,"6a2933"],[.71,.88,"c26343"],
	 [.78,.87,"93392d"],[.87,.91,"763033"],[.96,.93,"bc5b36"],[1,.85,"da7137"]]
]

func _ledge(x:float,z:float,w:float,d:float,h:float,yaw:float,kind:int):
	var top_color := pick(["a85839","a2603c","be7951","b66e41"])
	var points := [
		Vector2(-.99,-.34),Vector2(-.69,-.9),Vector2(.19,-.95),Vector2(.82,-.89),
		Vector2(.99,-.51),Vector2(.96,.55),Vector2(.63,.92),Vector2(-.54,.95),
		Vector2(-.93,.72)]
	var base := PackedVector3Array()
	var shape := PackedVector2Array()
	var slope := Vector2(rng.randf_range(-.11,.12),rng.randf_range(-.18,.18))
	for point in points:
		var p:Vector2 = (point+Vector2(rng.randf_range(-.12,.12),rng.randf_range(-.11,.11))) * Vector2(w,d)
		p = p.rotated(yaw)
		shape.append(p)
		base.append(Vector3(x+p.x,-.1,z+p.y))
	for band in BEDS[kind]:
		var next := PackedVector3Array()
		for p in shape:
			var pos:Vector2 = p*band[1]
			next.append(Vector3(x+pos.x-.1*band[0],h*band[0]+pos.dot(slope),z+pos.y))
		b.band(base,next,c(band[2]).lerp(c("593d30"),.34))
		base=next
	b.cap(base,top_color)
	var center := Vector3(x-.1,h,z)
	# Hand-cut flakes just over the upwind edges and irregular split lines.
	for i in [0,1,3,5,6,8]:
		var a := base[i]+UP*.02
		var q := base[(i+1)%base.size()]+UP*.02
		var split := a.lerp(q,rng.randf_range(.13,.8))
		var inner := split.lerp(center+UP*.02,rng.randf_range(.12,.36))
		b.triangle(a,split,inner,c("c9915c") if i%2 else c("8c4e3b"))
		if i%3:
			var crack := inner.lerp(center+.18*(q-a)+UP*.02,rng.randf_range(.17,.54))
			b.triangle(split,split.lerp(q,.08),inner,c("713030"))
			b.triangle(inner-.025*(q-a),inner+.025*(q-a),crack,c("8f4132"))
			b.line(crack,crack.lerp(center+UP*.02,.31),.032,c("ad5840"))

func _border():
	# Half-width, half-depth, height, tilt and strata for each main slab.
	# West cut for the road. Low southern ledges frame the yard and pipe.
	for slab in [
		[-20.2,-11.65,1.21,1.7,3.1,.17,0],[-18.3,-11.55,1.88,1.58,2,-.24,1],
		[-15.7,-11.95,2.97,1.43,2.6,.24,1],[-12.3,-11.4,1.56,1.61,4.3,-.03,0],
		[-10.4,-11.1,1.14,1.62,3.7,-.22,0],[-8.1,-11.7,2.13,1.18,2.9,.12,2],
		[-4.6,-11.5,3.07,1.75,2.1,.22,2],[-2.7,-11.1,2.53,1.45,1.37,.14,1],
		[.77,-11.7,2.6,1.51,2.16,-.25,1],[3.1,-11.26,1.03,1.25,3.44,.1,0],
		[5.2,-11.75,1.8,1.25,3.06,-.15,0],[8.5,-11.78,3.55,1.58,1.83,.1,2],
		[11.6,-11.75,2.42,1.36,1.04,.13,2],[14.96,-11.85,2.02,1.64,4.12,-.28,1],
		[17.28,-11.2,1.62,1.48,4.2,.21,1],[19.3,-11.2,1.3,1.41,3.41,.04,2],
		[-19.1,11.82,2.67,1.62,1.78,-.11,1],[-16.4,11.94,1.31,1.01,1.55,-.27,2],
		[-14.67,11.9,1.1,1.5,1.31,.33,2],[-11.9,12.03,3.7,1.44,1.26,-.17,0],
		[-7.9,11.35,1.73,1.63,.76,-.21,1],[-5.1,12.29,2.36,1.6,1.24,.21,1],
		[-2.5,12.45,1.46,1.27,1.41,-.21,0],[.72,12.82,2.73,1.3,1.39,.21,0],
		[4.26,11.75,1.45,1.29,1.2,-.31,2],[5.77,11.74,1.21,1.22,1.05,.01,2],
		[7.93,12.34,1.56,1.12,.82,.28,2],[11.64,12.2,3.71,1.39,.87,.04,1],
		[15.18,12.09,1.81,1.18,1.43,.13,1],[18.37,12,2.56,1.66,2.04,-.15,0],
		[-20.7,-9.02,1.47,1.57,2.88,.13,0],[-21.2,-1.38,1.86,2.89,1.48,.07,2],
		[-20.7,-5.91,1.76,1.27,3.45,-.18,0],[-21.2,6.17,1.64,1.72,2.5,.27,0],
		[-20.9,8.74,1.82,2.97,2.92,-.1,1],[20.83,-8.82,1.58,2.72,2.71,-.29,2],
		[21.04,-6.13,1.47,1.11,4.37,.1,0],[21.1,-3.1,1.9,2.28,1.96,-.15,2],
		[21.4,.74,1.63,2.73,3.27,.04,2],[21.43,5.7,1.61,2.52,2.22,.1,1],
		[20.4,9.6,1.64,2.31,1.64,-.17,0],
		[-17.2,11.95,1.07,1.12,2.32,.43,0],[-9.7,10.45,1.54,.62,.56,-.25,2],
		[-3.48,11.17,1.6,.62,.78,-.27,2],[5.61,12.12,.62,1.21,1.85,.72,1],
		[14.2,12.32,1.62,.82,1.92,-.04,0],[18.32,10.7,1.18,.53,1.28,-.11,1],
		[-16.,-10.23,2.24,.64,.87,-.35,2],[-6.7,-11.23,1.4,1,3.6,.44,0],
		[7.31,-10.66,1.11,.73,.83,-.04,1],[13.8,-11.68,1.43,1.68,1.27,-.46,1]
	]:
		_ledge(slab[0]*1.4,slab[1]*1.35,slab[2]*1.4,slab[3]*1.35,slab[4]*1.19,slab[5],slab[6])
	# Collapsed sections. These talus fans ease the transition to open sand.
	for center in [Vector2(-18.5,-9.97),Vector2(-12.3,-9.58),Vector2(-10.5,-9.57),
			Vector2(-4.4,-9.74),Vector2(4.5,-10),Vector2(8.4,-10.44),Vector2(13.5,-10.1),
			Vector2(18.1,-9.6),Vector2(-18.7,9.8),Vector2(-14.7,10.6),Vector2(-9.54,10.28),
			Vector2(-4.3,10.9),Vector2(3.8,10.25),Vector2(6.2,10.1),Vector2(17.9,9.9),
			Vector2(-19.68,-2.4),Vector2(19.92,-6.84)]:
		for i in 11:
			var p:Vector2 = center*Vector2(1.4,1.35)+Vector2(rng.randf_range(-1.32,1.23),rng.randf_range(-.44,.55))
			var r := rng.randf_range(.1,.68) if i<4 else rng.randf_range(.08,.25)
			_rock(p,r,r*rng.randf_range(.48,1.35))
	for p in Map.CACTI:
		for i in 3: _rock(p+Vector2(.29*i,.1),.35-i*.058,.44-i*.13)
		_cactus(p,rng.randf_range(1.35,2.32))

func _cactus(p:Vector2,h:float):
	var tint := c("536345")
	for s in [-1,0,1]:
		var q := at(p,0) + Vector3(s*.31,h*(.46+.09*s),0)
		var foot := q if s!=0 else at(p,-.06)
		var end := Vector3(q.x,h*(.69+s*.13 if s else 1.0),q.z)
		var r := .091 if s else .138
		var tip := b.ring(end.x,end.y,end.z,r,r,7)
		b.band(b.ring(foot.x,foot.y,foot.z,r,r,7),tip,tint)
		b.cap(tip,c("9f9e5a"))
		if s: b.box(q-Vector3(s*.14,0,0),Vector3(.4,.154,.148),tint)

func _industry():
	# The depot's return main and the bare pressure pipe share a saddle.
	for z in [12.45,12.97]:
		b.box(Vector3(-1,.18,z),Vector3(49,.36,.36),c("583c3d"))
		b.box(Vector3(-1,.34,z),Vector3(49,.12,.29),c("386968" if z<12.7 else "995539"))
		for x in range(-25,24,2):
			b.box(Vector3(x,.24,z),Vector3(.16,.53,.52),c("43333c"))
			b.box(Vector3(x,.49,z),Vector3(.16,.06,.34),c("9e7852"))
			# Flaking jackets and steel splice plates, welded where the pipe split.
			var center := Vector3(x+.86+.23*sin(x*z),.406,z)
			b.triangle(center-Vector3(.59,0,.12),center+Vector3(.41+.31*cos(x*1.29+z),0,.074),center+Vector3(-.35,0,.11),c("713d2f"))
			if x in [-17,-9,-3,7,15]:
				b.line(center+UP*.003-Vector3.RIGHT*.28,center+UP*.003+Vector3.RIGHT*.28,.27,c("8b8071"))
				for dx in [-.23,.23]:
					var p:Vector3 = center+UP*.007+Vector3.RIGHT*dx
					b.line(p-Vector3.BACK*.14,p+Vector3.BACK*.14,.052,c("433538"))
	# Twin sand filters feed the boiler from either side of the red isolator.
	var valve := Map.SCENERY[16][1] as Vector2
	for side in [-1,1]:
		var x:float=valve.x+1.22*side
		var z:=valve.y
		var foot:=b.ring(x,-.03,z,.61,.61,10)
		for band in [[.18,.61,"453344"],[.28,.48,"cab794"],[1.57,.48,"316565"],
				[1.71,.5,"bea376"],[1.82,.46,"423843"],[1.97,.22,"b27e52"]]:
			var top:=b.ring(x,band[0],z,band[1],band[1],10)
			b.band(foot,top,c(band[2]))
			foot=top
		b.cap(foot,c("d4c494"))
		_rust(x,z,.48,1.565,10,side)
		b.box(Vector3(x,.99,z+.48),Vector3(.11,1.,.06),c("ded29c"))
		b.box(Vector3(x,.63,z+.51),Vector3(.11,.39,.05),c("dc6435"))
	b.box(at(valve,.39),Vector3(3.,.21,.21),c("89543e"))
	for poles in [[7,8],[13,14]]:
		var start := at(Map.SCENERY[poles[0]][1],2.97)
		var end := at(Map.SCENERY[poles[1]][1],2.97)
		for sx in [-.564,.564]:
			var previous := Vector3.ZERO
			for i in 17:
				var t := i/16.0
				var p := start.lerp(end,t)+Vector3(sx,-2.5*t*(1-t),0)
				if i: b.line(previous,p,.042,c("292230"))
				previous=p
	_header()
	_crossroads()
	# Pairs of worn chevrons give the direction on both approaches.
	for i in [11,49,97,117,136,183,211,254,280,312]:
		var along := at(Map.road[i].direction_to(Map.road[i+1]),0)
		var lateral := along.cross(UP)
		for j in 2:
			var point:=at(Map.road[i],.058)+along*(j*.43)
			for side in [-1,1]:
				b.line(point+lateral*(.4*side),point+along*.29,.126,c("e2bc71"))

func _crossroads():
	# Flush, octagonal load plate with a cross-hatched keep-clear box.
	# Extending above the camber of BOTH ribbons prevents coplanar shimmer.
	b.cap(b.ring(0,.059,0,1.84,1.84,8,PI/8),c("322934"))
	b.cap(b.ring(0,.061,0,1.56,1.56,8,PI/8),c("473d42"))
	for k in [-1,1]:
		var axis := Vector3(k,0,1).normalized()
		var side := axis.cross(UP)
		for lane in [-1,1]:
			var start:Vector3 = UP*.066+side*lane*.88
			b.line(start-axis*1.34,start+axis*1.34,.096,c("d5b266"))
		for j in [-1,0,1]:
			var stripe:Vector3 = UP*.064+side*j*.45
			b.line(stripe-axis*.8,stripe+axis*.8,.043,c("ad865a"))
		var bar := UP*.068-axis*2.22
		for i in 5:
			var tooth := bar+side*(i-2)*.346
			b.line(tooth,tooth+axis*.22,.194,c("dec697"))

func _header():
	# Twin flocculation drums feed the pump jack west of the crossing.
	var pad := Map.SCENERY[12][1] as Vector2
	b.box(at(pad,.005),Vector3(5.2,.15,2.88),c("634d49"))
	for side in [-1,1]:
		var x:float=pad.x+1.54*side
		var z:=pad.y
		var prev:=b.ring(x,.08,z,1,1,12)
		for row in [[.26,.98,"362c36"],[.35,.94,"bd8b61"],[1.31,.94,"2c5558"],
				[1.44,.95,"c39a65"],[1.56,.92,"272736"],[1.58,.83,"8c6956"],[1.8,.24,"325261"]]:
			var rim:=b.ring(x,row[0],z,row[1],row[1],12)
			b.band(prev,rim,c(row[2]))
			prev=rim
		b.cap(prev,c("b99258"))
		_rust(x,z,.94,1.31,12,side)
		# Interrupted white index stripes distinguish the return from the inlet.
		for j in (1 if side==-1 else 2):
			b.line(Vector3(x-.15,1.808,z-.07+j*.16),Vector3(x+.15,1.808,z-.07+j*.16),.101,c("cebf9c"))
		for j in 7:
			b.box(Vector3(x,.26+j*.185,z+.964),Vector3(.4,.052,.07),c("c0aa76"))
		for k in [-1,1]:
			b.box(Vector3(x+.225*k,.93,z+.964),Vector3(.056,1.62,.073),c("5d4141"))
		b.box(Vector3(x,.24,z-1.9),Vector3(.24,.24,2.13),c("543331"))
		b.box(Vector3(x,.36,z-1.9),Vector3(.13,.07,2.13),c("d5884d"))
	# Gauge shelter at the reservoir intake. The pipe stays inside the basin.
	for z in [-.18,.29]:
		b.box(Vector3(15.52,.16,z),Vector3(4.62,.16,.22),c("284753"))
		b.box(Vector3(15.52,.25,z),Vector3(4.62,.08,.16),c("b38457"))
		for j in 6:
			b.box(Vector3(13.43+j*.76,.24,z),Vector3(.13,.18,.27),c("3a3641"))
	b.box(Vector3(13.53,.32,.05),Vector3(1.1,.18,1.38),c("4a3941"))
	b.box(Vector3(13.53,.77,.05),Vector3(.78,.76,.95),c("b76835"))
	b.box(Vector3(13.53,1.13,.05),Vector3(1.1,.22,1.3),c("7a462f"))
	for row in range(5):
		b.box(Vector3(13.53,1.25,.05+(row-2)*.25),Vector3(1.12,.08,.215),c("c4934c"))
	b.box(Vector3(13.23,1.42,-.29),Vector3(.15,.44,.15),c("2d3841"))
	b.box(Vector3(13.23,1.61,-.29),Vector3(.22,.11,.22),c("c1482a"))
	b.box(Vector3(13.53,.88,.55),Vector3(.56,.28,.088),c("293644"))

# Cast iron leaches under the collars. Draw the drips on the facets of the tank.
func _rust(x:float,z:float,r:float,h:float,count:int,side:int):
	var edge := b.ring(x,h,z,r+.006,r+.006,count)
	for i in range(count>>1):
		var origin := edge[i].lerp(edge[i+1],.42+.23*sin(i*3.43+side))
		var tangent := edge[i].direction_to(edge[i+1])
		var width := .045+.025*sin(i*7.5+side)
		var length := .28+.21*sin(i*5.76+x)
		b.triangle(origin-tangent*width,origin+tangent*width,origin-UP*length,c("8c492f"))
		var seam := origin+tangent*(width+.015)
		b.triangle(seam,seam+tangent*.038,seam-UP*length*.58,c("533931"))

func _wear():
	preload("res://src/asphalt.gd").new().lay(b,Map.road,.038,c("977454"),c("b78c5d"),418,
		[32,72,112,146,177,218,278,321])
	# Riveted plates on the narrow causeway beside the reservoir.
	for i in range(180,193):
		var center := at(Map.road[i],.057)
		var axis := at(Map.road[i].direction_to(Map.road[i+1]),0)
		var lateral := axis.cross(UP)
		var yaw := atan2(-axis.z,axis.x)
		for side in [-1,1]:
			var rail:Vector3 = center+lateral*side*1.1
			b.box(rail,Vector3(.48,.17,.17),c("533e39"),yaw)
			if i%4==0:
				b.box(rail+.17*UP,Vector3(.13,.41,.18),c("322633"),yaw)
				b.box(rail+.35*UP,Vector3(.15,.065,.2),c("ffb645"),yaw)
			b.box(rail+.23*UP,Vector3(.49,.109,.1),c("9f6240"),yaw)
		if i in [180,181,191,192]:
			b.box(center,Vector3(.23,.018,2.1),c("463942"),yaw)
			for side in range(-4,5):
				b.box(center+lateral*.215*side+.014*UP,Vector3(.16,.021,.088),c("d09551"),yaw+.4)

func _footings():
	# Scoured soil, a cool cast shadow, then a much smaller contact patch.
	# Baked into the terrain so machinery stays grounded with shadows off.
	for prop in Map.SCENERY:
		if prop[0] in ["buoy","valve"]: continue
		var p:Vector2 = prop[1]
		var r:Vector2 = prop[2]
		var apron := r+Vector2(.55,.39)
		if prop[0] in ["flag","pole"]: apron*=.52
		var rim := PackedVector2Array()
		for j in 13:
			var edge := Vector2.from_angle(j*TAU/13.)*apron*rng.randf_range(.91,1.1)
			rim.append(edge.rotated(-prop[3]))
			var a := p+edge.rotated(-prop[3])
			b.cap(b.ring(a.x,-.012,a.y,.13,.06,5),pick(["734035","985834","bd7f49"]))
		var base_color := _earth(p).lerp(c("593632"),.54)
		for j in 4:
			var ring := PackedVector3Array()
			var bias := Vector2(.26,.22) if j==2 else Vector2.ZERO
			for edge in rim:
				ring.append(at(p+bias+edge*(1.05-.14*j),-.027+.004*j))
			b.cap(ring,[base_color,c("764533"),c("4f3531"),c("35292a")][j])
	for cactus in Map.CACTI:
		b.cap(b.ring(cactus.x+.18,-.026,cactus.y+.04,.64,.34,7),c("663c33"))
	# Interrupted service tracks between the machinery and the road.
	_tracks([Vector2(-8.41,10.54),Vector2(-9.4,10.18),Vector2(-10.5,9.9),Vector2(-11.8,8.42)])
	_tracks([Vector2(-14.6,-1.2),Vector2(-16.1,.2),Vector2(-17.5,.54),Vector2(-20.1,.11)])
	_tracks([Vector2(17.4,2.18),Vector2(18.1,4.7),Vector2(19.43,5.32),Vector2(20.47,6.03)])
	_tracks([Vector2(-11.54,-3.2),Vector2(-11.82,-6.52),Vector2(-14.31,-8.31),Vector2(-17.21,-8.86)])
	_tracks([Vector2(1.65,11.13),Vector2(2.66,8.6),Vector2(5.12,7.31),Vector2(7.7,6.18)])

func _tracks(points:Array[Vector2]):
	var trail := Curve2D.new()
	trail.bake_interval = .085
	trail.add_point(points[0],Vector2.ZERO,points[1]-points[0])
	trail.add_point(points[3],points[2]-points[3])
	var distance := trail.get_baked_length()
	for i in range(ceili(distance/.136)):
		var s := i*.136
		var p := trail.sample_baked(s)
		var axis := p.direction_to(trail.sample_baked(minf(s+.06,distance)))
		var n := axis.orthogonal()
		var crosswind := sin(p.y*5.72+p.x*1.9)
		var strength := .34+.12*crosswind
		if crosswind<-.75 and rng.randf()<.62: continue
		for signum in [-1,1]:
			if i%4==0 and rng.randf()<.38: continue
			var hub:Vector2 = p+n*.44*signum
			var tire := at(hub,-.009)
			var direction := at(axis,0)
			var across := at(n,0)
			var tint := _earth(hub)
			# Casting a highlight along the displaced lip makes the imprint
			# legible even where the same tread crosses sand of another color.
			if crosswind>-.2:
				b.line(tire+across*.12,tire+across*.12+direction*.14,.044,tint.lerp(c("d8b47f"),.33))
			b.line(tire,tire+direction*.137,.197,tint.lerp(c("853d33"),strength*.55))
			var lay := tire + UP*.004
			b.line(lay,lay+across*.1+direction*.047,.066,tint.lerp(c("592936"),strength))
			b.line(lay,lay-across*.1+direction*.047,.066,tint.lerp(c("592936"),strength))
