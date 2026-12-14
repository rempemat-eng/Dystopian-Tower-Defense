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
	var rim := smoothstep(6.8,11.9,absf(p.y)) + .68*smoothstep(14.8,20.7,absf(p.x))
	var salt := 1.0-smoothstep(.85,1.73,((p-Map.LAKE)/Map.BASIN).length()+.18*grade)
	var seam := smoothstep(.1,.76,grade + .17*grit)
	var depth := .57 + .21*grade + .16*grit + .1*seam - .32*rim + .29*salt
	return clay.sample(snappedf(clampf(depth,.04,1.),.055))

func _sand():
	silt.seed = 594
	silt.frequency = .14
	silt.fractal_octaves = 3
	clay.offsets = PackedFloat32Array([0,.22,.38,.64,.79,1])
	clay.colors = PackedColorArray([c("713537"),c("9e5133"),c("b87440"),c("d1914f"),c("dfad68"),c("e5c17f")])
	var prev := PackedColorArray()
	for j in 62:
		var row := PackedColorArray()
		for i in 89:
			var p := Vector2(i*.5-22,j*.5-14)
			row.append(_earth(p))
			if i==0 or j==0: continue
			var a := at(p,-.06)
			var r := Vector3.RIGHT*.5
			var d := Vector3.BACK*.5
			b.quad(a-r-d,a-d,a,a-r,row[i])
			b.colors[-6] = prev[i-1]
			b.colors[-5] = prev[i]
			b.colors[-2] = row[i-1]
			b.colors[-1] = prev[i-1]
		prev = row
	# Tapered drifts with a small slip face. Grease, dust and repairs near
	# the road are drawn above this layer.
	for i in 375:
		var p := Vector2(rng.randf_range(-21,21),rng.randf_range(-11,11))
		var tone := _earth(p)
		var length := rng.randf_range(.28,1.52)
		var ridge := at(p,-.056+i*.000031)
		var wind := Vector3(1,0,.17*sin(p.x*.8+p.y)).normalized()
		var across := wind.cross(UP)*rng.randf_range(.05,.23)
		var rear := ridge-wind*length
		var tip := ridge+wind*length*.58
		var crest := ridge+across*.29
		b.triangle(rear,crest,ridge+across,tone.lerp(c("ffd78e"),.14))
		b.triangle(ridge+across,crest,tip,tone.lerp(c("ffd78e"),.1))
		b.triangle(rear,ridge-across*.38,crest,tone.lerp(c("893e36"),.27))
		if i%3==0:
			b.line(rear+across*.7,crest+across,.035,tone.lerp(c("ffd78e"),.29))
	for i in 470:
		var p := Vector2(rng.randf_range(-20,20),rng.randf_range(-11,11))
		if Map.distance_to_road(p)<1.3 or ((p-Map.LAKE)/Map.BASIN).length()<1.12: continue
		for j in 3:
			var pos := p+Vector2(rng.randf_range(-.23,.23),rng.randf_range(-.12,.12))
			b.cap(b.ring(pos.x,-.036+j*.001,pos.y,rng.randf_range(.05,.16),.048,5),pick(["cd8245","e9ba78","a65335","e39856"]))
		if i%5==0: _rock(p,rng.randf_range(.07,.2),rng.randf_range(.06,.15))
		elif i%4==0: _brush(p,rng.randf_range(.08,.17))

func _brush(p:Vector2,s:float):
	for i in 7:
		var a := Vector3.RIGHT.rotated(UP,i*2.4)
		var d := a.cross(UP)*s*.21
		var base := at(p,-.056)+a*s*.23
		var tip := base+a*s*.6+UP*rng.randf_range(.6,1.95)*s
		b.triangle(base-d,base+d,tip,pick(["f5c15b","957340","ffe676","a66239"]))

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
			var palette := ["b76c40","935536","472f36","704940","624944","503f3c","624b44"]
			for j in 14:
				var col := c(palette[mini(j,13-j)])
				b.quad(previous[j],section[j],section[j+1],previous[j+1],col)
			if fmod(length,1.36)<.74 and i%37!=3:
				b.line(old,p,.084,pick(["de9f50","d7a45a","f6bb65"]))
			for signum in [-1,1]:
				if fmod(length,2.0)<1.8:
					b.line(old+old_n*.88*signum,p+n*.88*signum,.047,c("c88b5c"))
				if rng.randf()<.63:
					var q:Vector3 = p+n*signum*rng.randf_range(1.11,1.4)
					b.box(q-UP*.044,Vector3(.13,.068,.114),pick(["9d5433","804238","d38140"]),length)
			if length-prev_dist>2.3:
				prev_dist = length
				for k in 4:
					var point := p+n*rng.randf_range(-.65,.65)
					b.line(point,point-d*rng.randf_range(.09,.39),.03,c("392f34"))
			if -3.8 < p.x and p.x<2.6 and p.z< -3 and (i-first)%3==0:
				# Salvaged rail on the high side of the spillway.
				var signum := -1
				var base := p+n*signum*1.06
				var yaw := atan2(-d.z,d.x)
				b.box(base+UP*.13,Vector3(.15,.35,.15),c("452e34"),yaw)
				b.box(base+UP*.28,Vector3(.52,.14,.14),c("ffb030") if i%2 else c("433540"),yaw)
		previous = section
		old = p
		old_n = n

func _reservoir():
	var o := Map.LAKE
	var prev:PackedVector3Array
	var levels := [[1.1,-.053,"d58d49"],[1.025,.02,"f9ce82"],[.96,.04,"fff1aa"],[.89,.038,"65d5c1"],[.81,.04,"29aaa9"],[.66,.042,"22868c"]]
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
		b.box(at(p,.052),Vector3(rng.randf_range(.11,.41),.008,.037),pick(["72cdb5","4ea59b","8cddc3"]))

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
	b.band(a,m,pick(["723438","9f4832","803637"]))
	b.band(m,top,c("c97545"))
	b.cap(top,pick(["df8955","d48c55","db7746"]))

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
	var top_color := pick(["c6693a","be6841","dc8b50","d78346"])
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
		b.band(base,next,c(band[2]))
		base=next
	b.cap(base,top_color)
	var center := Vector3(x-.1,h,z)
	# Hand-cut flakes just over the upwind edges and irregular split lines.
	for i in [0,1,3,5,6,8]:
		var a := base[i]+UP*.02
		var q := base[(i+1)%base.size()]+UP*.02
		var split := a.lerp(q,rng.randf_range(.13,.8))
		var inner := split.lerp(center+UP*.02,rng.randf_range(.12,.36))
		b.triangle(a,split,inner,c("e89952") if i%2 else c("a45434"))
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
		[-20.7,-9.02,1.47,1.57,2.88,.13,0],[-21.2,-.68,1.86,3.04,1.48,.07,2],
		[-20.7,1.91,1.76,1.27,3.45,-.18,0],[-21.2,4.17,1.64,1.72,2.5,.27,0],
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
		_ledge(slab[0],slab[1],slab[2],slab[3],slab[4],slab[5],slab[6])
	# Collapsed sections. These talus fans ease the transition to open sand.
	for center in [Vector2(-18.5,-9.97),Vector2(-12.3,-9.58),Vector2(-10.5,-9.57),
			Vector2(-4.4,-9.74),Vector2(4.5,-10),Vector2(8.4,-10.44),Vector2(13.5,-10.1),
			Vector2(18.1,-9.6),Vector2(-18.7,9.8),Vector2(-14.7,10.6),Vector2(-9.54,10.28),
			Vector2(-4.3,10.9),Vector2(3.8,10.25),Vector2(6.2,10.1),Vector2(17.9,9.9),
			Vector2(-19.68,2.4),Vector2(19.92,-6.84)]:
		for i in 11:
			var p:Vector2 = center+Vector2(rng.randf_range(-1.32,1.23),rng.randf_range(-.44,.55))
			var r := rng.randf_range(.1,.68) if i<4 else rng.randf_range(.08,.25)
			_rock(p,r,r*rng.randf_range(.48,1.35))
	for p in Map.CACTI:
		for i in 3: _rock(p+Vector2(.29*i,.1),.35-i*.058,.44-i*.13)
		_cactus(p,rng.randf_range(1.35,2.32))

func _cactus(p:Vector2,h:float):
	var tint := c("52825b")
	for s in [-1,0,1]:
		var q := at(p,0) + Vector3(s*.31,h*(.46+.09*s),0)
		var foot := q if s!=0 else at(p,-.06)
		var end := Vector3(q.x,h*(.69+s*.13 if s else 1.0),q.z)
		var r := .091 if s else .138
		var tip := b.ring(end.x,end.y,end.z,r,r,7)
		b.band(b.ring(foot.x,foot.y,foot.z,r,r,7),tip,tint)
		b.cap(tip,c("b2ce65"))
		if s: b.box(q-Vector3(s*.14,0,0),Vector3(.4,.154,.148),tint)

func _industry():
	# Pipeline at the southern edge and poles running to the depot.
	for z in [9.85,10.24]:
		b.box(Vector3(13,.18,z),Vector3(12,.31,.31),c("76534a"))
		b.box(Vector3(13,.34,z-.07),Vector3(12,.044,.14),c("b48160"))
		for x in range(7,20):
			b.box(Vector3(x,.18,z),Vector3(.13,.46,.44),c("43333c"))
	for sx in [-.564,.564]:
		var previous := Vector3.ZERO
		for i in 17:
			var t := i/16.0
			var p := Vector3(18.5+.4*t+sx,2.97-2.5*t*(1-t),-3.6+t*3.8)
			if i: b.line(previous,p,.042,c("292230"))
			previous = p
	# Entry arrows.
	for x in [-19.68,-19.22,-18.76]:
		for d in [-1,1]:
			b.line(Vector3(x,.044,-5.6+d*.51),Vector3(x+.32,.044,-5.6),.145,c("ffe891"))

func _wear():
	# Repaired stretches, chewed-up shoulders and braking marks at tight bends.
	for i in range(4,Map.road.size()-4):
		var p := Map.road[i]
		var d := p.direction_to(Map.road[i+1])
		var n := d.orthogonal()
		if i%19==5:
			var q := p+n*rng.randf_range(-.9,.28)
			for k in 6:
				var r := q+n*.12+d*rng.randf_range(-.18,.18)
				b.line(at(q,.048),at(r,.048),.038,c("382d32"))
				if k==3: b.line(at(q,.047),at(q-n*.09+d*.16,.047),.029,c("452f32"))
				q = r
		if i%7==0:
			var shoulder := p+n*(1.44 if sin(i*.13)>0 else -1.44)
			for j in 5:
				var q := shoulder+Vector2(rng.randf_range(-.23,.23),rng.randf_range(-.25,.25))
				b.cap(b.ring(q.x,.013+j*.001,q.y,.035+rng.randf()*.068,.036,5),pick(["d8964c","94513a","ab6639"]))
		for j in 3:
			var q := p+n*rng.randf_range(-.84,.84)
			b.line(at(q,.039),at(q+d*rng.randf_range(.04,.14),.039),.032,pick(["75544a","49383a","835b49"]))
		if i in [54,132,192,300,379,425]:
			for s in [-1,1]:
				for j in 9:
					var u := Map.road[i+j]
					var v := Map.road[i+j+1]
					var off:Vector2 = n*s*.45
					b.line(at(u+off,.045),at(v+off,.045),.077,c("443438"))
	# Riveted plates on the narrow causeway beside the reservoir.
	for i in range(245,266):
		var center := at(Map.road[i],.057)
		var axis := at(Map.road[i].direction_to(Map.road[i+1]),0)
		var lateral := axis.cross(UP)
		var yaw := atan2(-axis.z,axis.x)
		for side in [-1,1]:
			var rail:Vector3 = center+lateral*side*1.1
			b.box(rail,Vector3(.255,.17,.17),c("533e39"),yaw)
			if i%4==0:
				b.box(rail+.17*UP,Vector3(.13,.41,.18),c("322633"),yaw)
				b.box(rail+.35*UP,Vector3(.15,.065,.2),c("ffb645"),yaw)
			b.box(rail+.23*UP,Vector3(.25,.109,.1),c("9f6240"),yaw)
		if i in [245,246,264,265]:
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
			b.cap(b.ring(a.x,-.012,a.y,.13,.06,5),pick(["854039","b56037","e0944f"]))
		var base_color := _earth(p).lerp(c("712c2e"),.41)
		for j in 4:
			var ring := PackedVector3Array()
			var bias := Vector2(.26,.22) if j==2 else Vector2.ZERO
			for edge in rim:
				ring.append(at(p+bias+edge*(1.05-.14*j),-.027+.004*j))
			b.cap(ring,[base_color,c("924736"),c("5a3032"),c("422834")][j])
	for cactus in Map.CACTI:
		b.cap(b.ring(cactus.x+.18,-.026,cactus.y+.04,.64,.34,7),c("7c3b34"))
	# The disused water main runs from the weigh house to the basin.
	for x in [-1.68,-1.35]:
		for i in 7:
			var z := 3.77+i*.57
			b.box(Vector3(x,.064,z),Vector3(.25,.18,.58),c("775044"))
			b.box(Vector3(x-.053,.163,z),Vector3(.12,.021,.57),c("bf7651"))
			if i%2==0:
				b.box(Vector3(x,.104,z-.24),Vector3(.31,.28,.085),c("40323b"))
	# Interrupted service tracks between the machinery and the road.
	_tracks([Vector2(-15.9,7.43),Vector2(-12.48,8.04),Vector2(-10.85,7.88),Vector2(-8.24,5.36)])
	_tracks([Vector2(-4.63,4.06),Vector2(-3.8,5.86),Vector2(-3.57,7.83),Vector2(.65,8.62)])
	_tracks([Vector2(17.4,5.45),Vector2(14.32,5.66),Vector2(11.43,8.72),Vector2(13.81,9.6)])
	_tracks([Vector2(-11.54,-5.2),Vector2(-11.82,-6.52),Vector2(-16.31,-8.31),Vector2(-13.21,-2.86)])
	_tracks([Vector2(5.67,-7.48),Vector2(7.77,-7.9),Vector2(8.23,-5.25),Vector2(8.81,-3.77)])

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
				b.line(tire+across*.12,tire+across*.12+direction*.14,.044,tint.lerp(c("ffd396"),.33))
			b.line(tire,tire+direction*.137,.197,tint.lerp(c("853d33"),strength*.55))
			var lay := tire + UP*.004
			b.line(lay,lay+across*.1+direction*.047,.066,tint.lerp(c("592936"),strength))
			b.line(lay,lay-across*.1+direction*.047,.066,tint.lerp(c("592936"),strength))
