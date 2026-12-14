extends Node3D
## Modelled sandstone, asphalt, wash, salvage and dry brush, all in world space.
const Map = preload("res://src/map.gd")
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

func _ready():
	rng.seed = 944
	b.box(Vector3(0,-.31,0),Vector3(47,.5,28),c("dea063"))
	_sand()
	_road(Map.road,0,Map.road.size()-1)
	_wear()
	_reservoir()
	_border()
	_industry()
	_footings()
	add_child(b.mesh())
	b = null

func _sand():
	for i in 265:
		var p := Vector2(rng.randf_range(-21,21),rng.randf_range(-12,12))
		var r := rng.randf_range(.14,1.42)
		var tint := pick(["e3a865","d18e52","e9ab6a","edb46d","df9855","da9759"])
		b.cap(b.ring(p.x,-.057+i*.000023,p.y,r,r*rng.randf_range(.16,.62),7,r),tint)
	for i in 470:
		var p := Vector2(rng.randf_range(-20,20),rng.randf_range(-11,11))
		if Map.distance_to_road(p)<1.2 or ((p-Map.LAKE)/Map.BASIN).length()<1.12: continue
		for j in 3:
			var pos := p+Vector2(rng.randf_range(-.23,.23),rng.randf_range(-.12,.12))
			b.cap(b.ring(pos.x,-.036+j*.001,pos.y,rng.randf_range(.05,.16),.048,5),pick(["cd8245","ffce81","d38952","e39856"]))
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
	var yaw := rng.randf_range(-.6,.6)
	var a := b.ring(p.x,-.055,p.y,r,.82*r,6,yaw)
	var m := b.ring(p.x,.55*h,p.y,r*.82,.71*r,6,yaw)
	var top := b.ring(p.x-.09*r,h,p.y,r*.48,.41*r,6,yaw)
	b.band(a,m,pick(["903e35","a44b30","943c30"]))
	b.band(m,top,c("dd733b"))
	b.cap(top,c("ffad55"))

func _mesa(x:float,z:float,r:float,h:float):
	var yaw := rng.randf_range(-.42,.42)
	var last := b.ring(x,-.15,z,r*1.08,r*.88,7,yaw)
	for entry in [[.09,1.0,"93402f"],[.34,.94,"ae4e34"],[.39,.91,"843337"],
			[.46,.96,"ed8740"],[.66,.83,"c45b32"],[.71,.8,"9e4034"],
			[.85,.77,"d46433"],[.92,.85,"9d4132"],[.97,.84,"ee823e"],[1,.78,"ffb760"]]:
		var edge := b.ring(x-r*.09*entry[0],h*entry[0],z,r*entry[1],r*.8*entry[1],7,yaw)
		b.band(last,edge,c(entry[2]))
		last = edge
	b.cap(last,c("df8749"))
	for j in range(4):
		var a := last[j]
		var q := last[j+1]
		var flake := a.lerp(q,.32)
		var inner := Vector3(x,h,z)
		b.triangle(flake+UP*.006,q+UP*.006,flake.lerp(inner,.24)+UP*.006,c("f3a356"))
		if j%2==0: b.line(flake+UP*.01,flake.lerp(inner,.39)+UP*.01,.039,c("ac593a"))

func _border():
	for side in [-1,1]:
		for i in 34:
			var x := -21+i*1.28
			var z:float = side*(11.43+sin(i*.75)*.43+rng.randf_range(-.15,.27))
			var h := rng.randf_range(.95,3.62)
			if side>0: h *= .31 if absf(x)<4.1 else .48
			_mesa(x,z,rng.randf_range(.85,2.13),h)
			for j in 4:
				_rock(Vector2(x+j*.28,z-side*1.07),rng.randf_range(.15,.59),rng.randf_range(.2,.63))
		for i in 17:
			var pos := Vector2((21.14+sin(i*1.19)*.57)*side,-11+i*1.42)
			if Map.distance_to_road(pos)>2.08:
				_mesa(pos.x,pos.y,1.84,rng.randf_range(1.5,3.5))
				_rock(pos-Vector2(1.18*side,0),.78,.71)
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
	# Cold packed earth beneath machinery. Keep subtle streaks confined to
	# the service aprons and give every installation a visible foundation.
	for prop in Map.SCENERY:
		if prop[0] in ["buoy","valve","flag"]: continue
		var p:Vector2 = prop[1]
		var r:Vector2 = prop[2]
		for j in 2:
			var k := 1.0-j*.22
			b.cap(b.ring(p.x,-.028+.003*j,p.y,(r.x+.55)*k,(r.y+.51)*k,9,.23),c("b86d40" if j==0 else "894738"))
		for j in 13:
			var a := p+Vector2.from_angle(j*2.39)*(r+Vector2(.45,.48))
			b.cap(b.ring(a.x,-.019,a.y,.13,.06,6),pick(["955138","df924e","e8a453"]))
	# The disused water main runs from the weigh house to the basin.
	for x in [-1.68,-1.35]:
		for i in 7:
			var z := 3.77+i*.57
			b.box(Vector3(x,.064,z),Vector3(.25,.18,.58),c("775044"))
			b.box(Vector3(x-.053,.163,z),Vector3(.12,.021,.57),c("bf7651"))
			if i%2==0:
				b.box(Vector3(x,.104,z-.24),Vector3(.31,.28,.085),c("40323b"))
	# Tire ruts from the salvage yard, interrupted where the sand has drifted.
	for s in [-1,1]:
		for i in 36:
			var p := Vector2(-15.25+i*.154,7.65+s*.45+sin(i*.177)*.34)
			if i%11<8:
				b.box(at(p,-.019),Vector3(.082,.013,.18),c("bd7e4c"),.27*s)
