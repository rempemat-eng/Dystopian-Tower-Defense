extends Node3D
## Modelled sandstone, asphalt, wash, salvage and dry brush, all in world space.
static var Map := preload("res://src/map.gd").new()
const Batch = preload("res://src/quarry_mesh.gd")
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

# Wind-scoured silt and pockets of exposed clay. Broad changes run along
# the cut. Small relief and scree follow deposits, leaving quiet patches.
var silt := FastNoiseLite.new()
var clay := Gradient.new()
const Asphalt := preload("res://src/asphalt.gd")

func _earth(p:Vector2) -> Color:
	var bend := silt.get_noise_2dv(p*.68)
	var grade := silt.get_noise_2d(p.x,p.y*1.52+bend*3.4)
	var grit := silt.get_noise_2d(p.x*4.1,p.y*7.74)
	var rim := smoothstep(10.5,16.85,absf(p.y)) + .68*smoothstep(21.3,29.91,absf(p.x))
	var salt := 1.0-smoothstep(.74,1.86,((p-Map.LAKE)/Map.BASIN).length()+.32*grade)
	var depth := .55 + .286*grade + .178*grit - .19*rim + .197*salt
	return clay.sample(clampf(depth,.04,1.))

func _sand():
	silt.seed = 594
	silt.frequency = .219
	silt.fractal_octaves = 4
	clay.offsets = PackedFloat32Array([0,.22,.38,.57,.78,1])
	clay.colors = PackedColorArray([c("574336"),c("70523f"),c("886748"),c("9e7954"),c("b18e69"),c("c6a982")])
	var prev := PackedColorArray()
	var old := PackedVector3Array()
	for j in 89:
		var row := PackedColorArray()
		var points := PackedVector3Array()
		for i in 115:
			var p := Vector2(i*.556-31.5,j*.548-22.4)+Vector2(rng.randf_range(-.092,.092),rng.randf_range(-.088,.1))
			row.append(_earth(p))
			points.append(at(p,-.053+.026*silt.get_noise_2dv(p*2.9)+rng.randf_range(-.009,.009)))
			if i==0 or j==0: continue
			b.quad(old[i-1],old[i],points[i],points[i-1],row[i])
			b.colors[-6] = prev[i-1]
			b.colors[-5] = prev[i]
			b.colors[-2] = row[i-1]
			b.colors[-1] = prev[i-1]
		prev = row
		old = points
	for i in 685:
		var p := Vector2(rng.randf_range(-28,28),rng.randf_range(-15,16))
		if Map.distance_to_road(p)<1.38 or ((p-Map.LAKE)/Map.BASIN).length()<1.13: continue
		var dense := silt.get_noise_2dv(p*1.38)
		var r := rng.randf_range(.04,.127)
		_debris(p,r,rng.randi_range(3,12) if dense>.02 else 2)
		if dense>.209:
			for j in rng.randi_range(1,3):
				_rock(p+Vector2(rng.randfn(0,.13),rng.randfn(0,.16)),r*rng.randf_range(.54,1.52),r*rng.randf_range(.33,1.06))
		elif dense<-.13:
			_brush(p,rng.randf_range(.09,.217))

func _debris(p:Vector2,r:float,count:int):
	var t := _earth(p)
	for j in count:
		var q := at(p+Vector2(rng.randfn(0,r*2.4),rng.randfn(0,r*1.23)),-.02+rng.randf_range(0,.005))
		var dx := Vector3.RIGHT.rotated(UP,rng.randf_range(-1.43,1.14))*r*rng.randf_range(.24,.84)
		var dz := dx.cross(UP)*rng.randf_range(.22,.71)
		var top := q+UP*rng.randf_range(.083,.63)*r
		if r<.085:
			b.triangle(q-dx,q-dz,q+dx+UP*r*.181,pick(["aa8859","b9a27f","806347","695441"]))
			b.triangle(q-dx,q+dx+UP*r*.181,q+dz,pick(["8e7c5c","705b42","bc9665"]))
			continue
		b.triangle(q-dx,q-dz,top,t.darkened(.29))
		b.triangle(q-dx,top,q+dz,t.darkened(.51))
		b.triangle(q+dz,top,q+dx,pick(["aa8859","b9a27f","806347","695441"]))
		b.triangle(q-dz,q+dx,top,pick(["8e7c5c","705b42","bc9665"]))

func _brush(p:Vector2,s:float):
	# Downwind broken blades; irregular dark root and pale seedheads.
	var pos := at(p,-.031)
	var lean := Vector3.RIGHT.rotated(UP,rng.randf_range(-.81,.49))*s*rng.randf_range(.2,.67)
	b.cap(b.ring(p.x,-.019,p.y,s*.79,s*.51,6),c("70523b"))
	for i in rng.randi_range(12,29):
		var a := Vector3.RIGHT.rotated(UP,rng.randf_range(0,TAU))
		var d := a.cross(UP)*s*rng.randf_range(.046,.131)
		var base := pos+a*s*rng.randf_range(.0,.35)
		var mid := base+UP*s*rng.randf_range(.29,.71)+a*s*.19
		var tip := mid+(lean+a*s*rng.randf_range(.34,.83))*rng.randf_range(.55,1.17)+UP*s*rng.randf_range(.21,1.21)
		b.quad(base-d,base+d,mid+d*.71,mid-d*.71,pick(["68553a","786241","87703e"]))
		b.triangle(mid-d*.71,mid+d*.71,tip,pick(["a48550","b59755","b7a271","8e854c","60623d"]))
		if i%5==1:
			b.triangle(tip-d,tip+d,tip+(tip-mid)*.26,c("c9af72"))

func _road(route:Array,first:int,last:int):
	# Sweep the camber through a loose shoulder. Wheel-polished bands
	# shift across the road; broken margins disappear under windblown grit.
	var previous: Array[Vector3] = []
	var old := Vector3.ZERO
	var old_n := Vector3.ZERO
	var palette := [c("92704f"),c("745841"),c("57483e"),c("4a423c"),c("47423f"),c("403b39"),c("484340")]
	for i in range(first,last+1):
		var p := at(route[i],.034)
		var d := at(route[mini(last,i+1)]-route[maxi(first,i-1)],0).normalized()
		var n := d.cross(UP)
		var section: Array[Vector3] = []
		for offset in [-1.34,-1.119,-1.026,-.945,-.81,-.51,-.191,0.,.191,.51,.81,.945,1.026,1.119,1.34]:
			var extent := absf(offset)
			var delta := 0.
			if extent>1.23: delta = rng.randf_range(-.118,.119)
			elif extent>.81: delta = rng.randf_range(-.031,.033)+.043*silt.get_noise_2dv(route[i]*4.+Vector2(offset,0.))
			elif extent>.0: delta = .12*silt.get_noise_2dv(route[i]*2.+Vector2(offset,0.))
			var h := -.066 if extent>1.23 else (-.01 if extent>1.07 else .018)
			if extent<.83: h = .027
			section.append(p+n*(offset+delta)+UP*(h-p.y))
		if i>first:
			for j in 14:
				var col:Color = palette[mini(j,13-j)]
				if j<4 or j>9:
					var wind := silt.get_noise_2dv(Vector2(section[j].x,section[j].z)*3.2)
					col=col.lerp(c("977550"),smoothstep(.091,.76,wind)*.75)
				Asphalt.panel(b,previous[j],section[j],section[j+1],previous[j+1],col)
			if fmod(Map.distances[i],1.366)<.724 and rng.randf()>.039:
				Asphalt.stripe(b,old,p,.059,pick(["bf995f","c39e63","d9ae62"]))
			for side in [-1.,1.]:
				if rng.randf()<.87:
					Asphalt.stripe(b,old+old_n*.88*side,p+n*.88*side,.038,c("bba682"))
				if rng.randf()<.41:
					var q:Vector3 = p+n*side*rng.randf_range(1.222,1.627)
					var u := Vector2(q.x,q.z)
					_debris(u,rng.randf_range(.049,.127),rng.randi_range(3,9))
					if rng.randf()<.36: _brush(u,rng.randf_range(.091,.19))
			if 81<i and i<101 and i%3==0:
				var base := p-n*1.06
				var yaw := atan2(-d.z,d.x)
				b.box(base+UP*.13,Vector3(.109,.35,.109),c("574a40"),yaw)
				b.box(base+UP*.28,Vector3(.42,.109,.11),c("cda15d") if i%2 else c("483d34"),yaw+.04)
		previous = section
		old = p
		old_n = n

func _kerb(a:Vector3,z:Vector3,slump:float):
	# Each tipped block has its own chipped corners. Damp footing, a
	# waterline stain, then the pale strip which has stayed above water.
	var d := a.direction_to(z)
	var n := d.cross(UP)
	var width := rng.randf_range(.051,.109)
	var base := a.lerp(z,rng.randf_range(-.01,.094))+n*rng.randf_range(-.045,.083)
	var end := a.lerp(z,rng.randf_range(.77,.998))+n*rng.randf_range(-.062,.033)
	var h := rng.randf_range(.095,.166)-slump
	var tilt := rng.randf_range(-.065,.055)
	var roll := rng.randf_range(-.035,.051)
	var toe := PackedVector3Array()
	var stain := PackedVector3Array()
	var top := PackedVector3Array()
	for index in 8:
		var step:Vector2 = [Vector2(.115,-1),Vector2(.89,-1),Vector2(1,-.63),Vector2(1,.71),
			Vector2(.81,1),Vector2(.09,1),Vector2(0,.71),Vector2(0,-.55)][index]
		var p := base.lerp(end,step.x)+n*step.y*width*rng.randf_range(.92,1.04)
		var drop := h+step.x*tilt+step.y*roll
		toe.append(p-UP*.072)
		stain.append(p+UP*(.021+rng.randf_range(-.021,.018)+.25*tilt*step.x-.5*slump))
		top.append(p+UP*(drop+rng.randf_range(-.009,.011))+n*roll*.46)
	b.band(toe,stain,pick(["4a4236","4d4d39","655343"]))
	b.band(stain,top,pick(["7b705d","695947","817566"]))
	b.cap(top,pick(["af9b78","998877","b7a58c","9e947d","817766"]))

func _reservoir():
	# Surveyed bank relative to the reservoir centre. The northwest inlet,
	# windward shingle bars and collapsed spill edge have different slopes.
	var bends := [
		Vector2(4.45,.05),Vector2(4.09,.57),Vector2(4.17,1.03),Vector2(3.46,1.29),
		Vector2(3.01,2.18),Vector2(2.46,2.57),Vector2(1.82,2.46),Vector2(1.28,2.87),
		Vector2(.51,3.05),Vector2(.31,2.74),Vector2(-.38,2.98),Vector2(-1.23,3.09),
		Vector2(-1.67,2.68),Vector2(-2.38,2.34),Vector2(-3.11,2.25),Vector2(-3.36,1.67),
		Vector2(-4.15,1.4),Vector2(-4.38,.56),Vector2(-4.09,-.07),Vector2(-4.62,-.6),
		Vector2(-4.33,-1.24),Vector2(-3.76,-1.46),Vector2(-3.57,-2.08),Vector2(-2.83,-2.18),
		Vector2(-1.94,-2.92),Vector2(-1.01,-2.66),Vector2(-.19,-2.99),Vector2(1.14,-2.97),
		Vector2(1.77,-2.46),Vector2(2.38,-2.67),Vector2(3.03,-2.21),Vector2(3.18,-1.87),
		Vector2(3.93,-1.59),Vector2(4.37,-.95),Vector2(4.23,-.57)]
	var shore := PackedVector2Array()
	for j in bends.size():
		var a:Vector2 = bends[j]
		var z:Vector2 = bends[(j+1)%bends.size()]
		var count := maxi(2,roundi(a.distance_to(z)/.18))
		for k in count:
			shore.append(a.lerp(z,k/float(count))+a.normalized()*rng.randf_range(-.067,.057))
	var center := at(Map.LAKE,.042)
	var layers := []
	for rel in shore:
		var normal := rel.normalized()
		var p := Map.LAKE+rel
		var wet := silt.get_noise_2dv(p*3.83)
		var stretch := clampf(.71+wet,.29,1.23)
		layers.append([
			at(p-normal*rng.randf_range(.32,1.24),.042),
			at(p-normal*rng.randf_range(.055,.28),.042),
			at(p,.043),
			at(p+normal*rng.randf_range(.051,.149)*stretch,.064+wet*.032),
			at(p+normal*rng.randf_range(.177,.391)*stretch,.044+rng.randf_range(-.039,.033)),
			at(p+normal*rng.randf_range(.43,.75)*stretch,-.077)])
	var palettes := [c("416461"),c("4d6962"),c("5d5441"),c("8d7758"),c("b09470")]
	for j in shore.size():
		var row:Array = layers[j]
		var next:Array = layers[(j+1)%shore.size()]
		b.triangle(center,row[0],next[0],c("375957"))
		for k in 5:
			var color:Color=palettes[k].darkened(rng.randf_range(-.11,.12))
			b.quad(row[k+1],next[k+1],next[k],row[k],color)
			var inner:Color = palettes[k-1] if k else c("375957")
			b.colors[-4] = inner
			b.colors[-3] = inner
			b.colors[-2] = inner
		var p:Vector3 = row[2]
		var z:Vector3 = next[2]
		var radial := center.direction_to(p)
		var wear := silt.get_noise_2d(p.x*3.88,p.z*4.51)
		var slump := smoothstep(.09,.33,wear)*.108
		if rng.randf()>.174+slump*3.36:
			_kerb(p,z,slump)
		if rng.randf()<.45+slump*3:
			for k in rng.randi_range(1,6):
				var chip := p.lerp(z,rng.randf())+radial*rng.randf_range(-.219,.513)
				var point := Vector2(chip.x,chip.z)
				var r := rng.randf_range(.035,.131)
				_rock(point,r,rng.randf_range(.057,.137))
				if k==1 and rng.randf()<.37: _brush(point,rng.randf_range(.128,.235))
		if slump>.041:
			for k in rng.randi_range(2,8):
				var scum := p.lerp(z,rng.randf())-radial*rng.randf_range(.007,.36)+UP*.004
				var d := p.direction_to(z)
				b.triangle(scum-d*rng.randf_range(.037,.16),scum+radial*.055,scum+d*.128,pick(["5a5c45","717053","464b3d"]))
	# Short broken wind streaks. Shelter under the shingle bar.
	for j in 58:
		var a := shore[rng.randi_range(0,shore.size()-1)]
		var q := center+at(a*rng.randf_range(.17,.87),.006)
		for k in rng.randi_range(1,5):
			var p := q+Vector3(rng.randfn(0,.15),0.,rng.randfn(0,.081))
			var end := p+Vector3(rng.randf_range(.067,.331),0.,rng.randf_range(-.053,.007))
			b.triangle(p,p+Vector3.BACK*rng.randf_range(.009,.031),end,pick(["5a7871","63837c","2d4e49"]))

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
	if r<.122:
		b.band(a,top,pick(["534338","57463b","684c38"]))
	else:
		b.band(a,m,pick(["534338","57463b","684c38"]))
		b.band(m,top,c("7d6149"))
	b.cap(top,pick(["9c7854","aa8b63","9a7554","847563","ae9777"]))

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
	var top_color := pick(["8a6045","8e6a52","9e7651","785745","8e6652"])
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
			var pos:Vector2 = p*band[1]*rng.randf_range(.949,1.058)
			next.append(Vector3(x+pos.x-.1*band[0],h*band[0]+pos.dot(slope)+rng.randf_range(-.056,.067),z+pos.y))
		b.band(base,next,c(band[2]).lerp(c("785340"),.711).darkened(rng.randf_range(-.04,.094)))
		base=next
	for i in base.size():
		var center := Vector3(x-.1,h+.043,z)
		b.triangle(center,base[i],base[(i+1)%base.size()],top_color)
		b.colors[-2] = top_color.darkened(.093)
		b.colors[-1] = top_color.darkened(.093)
	var center := Vector3(x-.1,h,z)
	# Hand-cut flakes just over the upwind edges and irregular split lines.
	for i in [0,1,3,5,6,8]:
		var a := base[i]+UP*.02
		var q := base[(i+1)%base.size()]+UP*.02
		var split := a.lerp(q,rng.randf_range(.13,.8))
		var inner := split.lerp(center+UP*.02,rng.randf_range(.12,.36))
		b.triangle(a,split,inner,top_color.lightened(.039) if i%2 else top_color.darkened(.16))
		if i%3:
			var crack := inner.lerp(center+.18*(q-a)+UP*.02,rng.randf_range(.17,.54))
			b.triangle(split,split.lerp(q,.08),inner,c("4d362b"))
			b.triangle(inner-.025*(q-a),inner+.025*(q-a),crack,c("704530"))
			b.line(crack,crack.lerp(center+UP*.02,.31),.032,c("8b5944"))

	# Broken capstone and scree are heaviest on the exposed side.
	var at_edge := Vector3.ZERO
	for q in base:
		if at_edge==Vector3.ZERO or Vector2(q.x,q.z).length()<Vector2(at_edge.x,at_edge.z).length():
			at_edge=q
	var edge := at_edge.lerp(center,.223)
	var edge_size := minf(w,d)
	var tint := pick(["83634f","855941","745347","977158","725240"])
	for i in rng.randi_range(2,5):
		var q := edge.lerp(center,rng.randf_range(-.03,.72))
		var radius := edge_size*rng.randf_range(.134,.539)
		q.x += rng.randfn(0.,radius*.661)
		q.z += rng.randfn(0.,radius*.435)
		_shale(q,radius,radius*rng.randf_range(.14,.388),tint,yaw+rng.randf_range(-.41,.439))
	for i in rng.randi_range(2,5):
		var p := Vector2(at_edge.x,at_edge.z)+Vector2(rng.randfn(.0,.63),rng.randfn(.0,.286))
		if p.y>11. and p.y<13.84: continue
		var r := rng.randf_range(.182,.873)
		var height := r*rng.randf_range(.36,1.44)
		_shale(at(p,-.036),r,height,tint,yaw+rng.randf_range(-.55,.31))
		if r>.5:
			_shale(at(p+Vector2(.061,-.023),height-.128),r*.762,height*.411,tint.darkened(.098),yaw)
		for j in rng.randi_range(2,5):
			var chip := p+Vector2(rng.randfn(0,r),rng.randfn(0,r*.66))
			_debris(chip,rng.randf_range(.08,.194),4)

func _shale(p:Vector3,r:float,h:float,tint:Color,yaw:float):
	var points := PackedVector3Array()
	var step := rng.randf_range(.37,.802)
	var slip := Vector3(rng.randf_range(-.126,.109),0,rng.randf_range(-.103,.121))
	var lean := Vector3(rng.randf_range(-.211,.238),0,rng.randf_range(-.212,.237))
	for i in 8:
		var a := TAU*(i+rng.randf_range(-.145,.145))/8.
		var offset := Vector3(cos(a),0,sin(a)*step).rotated(UP,yaw)*rng.randf_range(.743,1.234)*r
		points.append(offset+UP*offset.dot(lean))
	var prev := PackedVector3Array()
	for layer in [[-.4,1.077,.41],[.793,.967,.226],[1.,.786,-.061]]:
		var next := PackedVector3Array()
		for q in points:
			next.append(p+q*layer[1]+(UP*h+r*slip)*layer[0])
		if not prev.is_empty(): b.band(prev,next,tint.darkened(layer[2]))
		prev=next
	b.cap(prev,tint.lightened(.032))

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
		_ledge(slab[0]*1.4,slab[1]*1.35,slab[2]*1.4,slab[3]*1.35,slab[4]*.917,slab[5],slab[6])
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
		var angle := rng.randf_range(-PI,PI)
		for i in rng.randi_range(6,13):
			var spot:Vector2 = p+Vector2.from_angle(angle+rng.randfn(.0,1.224))*rng.randf_range(.17,.79)
			var r := rng.randf_range(.146,.398) if i<4 else rng.randf_range(.044,.158)
			_rock(spot,r,r*rng.randf_range(.46,1.193))
			_debris(spot,.089,4)
			if rng.randf()<.28: _brush(spot,rng.randf_range(.09,.247))
		_snag(p,rng.randf_range(1.19,1.865),angle)

func _snag(p:Vector2,h:float,angle:float):
	var base := at(p,-.033)
	var pos := base
	var wood := c("70533b")
	var pale := c("997759")
	for i in 6:
		var outward := Vector3.RIGHT.rotated(UP,angle+i*.98+rng.randf_range(-.19,.27))*h
		var root := base+outward*rng.randf_range(.096,.184)+UP*.087
		b.pipe(base+UP*h*.171,root,.058,wood,6,.041)
		b.pipe(root,base+outward.rotated(UP,.23)*rng.randf_range(.243,.357),.041,wood,6,.012)
	for i in 8:
		var run := Vector3.RIGHT.rotated(UP,angle+i*.771+rng.randf_range(-.56,.933))
		var tip := pos+UP*h*rng.randf_range(.082,.154)+run*rng.randf_range(.04,.119)
		var r := h*(.069-.0067*i)
		b.pipe(pos-UP*.012,tip,r,wood.lerp(pale,rng.randf()*.51),8,r*.79)
		if i and i<7:
			var a := tip
			var side := run.rotated(UP,rng.randf_range(-1.45,1.27))
			var spread := h*rng.randf_range(.048,.156)
			for j in rng.randi_range(2,5):
				var q := a+side*spread+UP*h*rng.randf_range(.008,.148)
				b.pipe(a,q,.039-.007*j,pale if j==3 else wood,6,.027-.006*j)
				if j>0:
					var fork := q+side.rotated(UP,rng.randf_range(-1.36,1.68))*.15+UP*rng.randf_range(-.052,.18)
					b.pipe(q,fork,.013,pale,5,.007)
					b.pipe(fork,fork+side*.108+UP*rng.randf_range(.038,.159),.007,wood,4,.003)
				a=q
				side=side.rotated(UP,rng.randf_range(-.64,.61))
		pos=tip

# Patched water main. Flanges, rings and repair sleeves follow the actual
# slope of the pipe. Joints collect rust under the lower edge of the sleeve.
func _run(start:Vector3,end:Vector3,radius:float,color:Color):
	var length := start.distance_to(end)
	var d := start.direction_to(end)
	var n := d.cross(UP)
	var mid := start.lerp(end,.5)
	var joint := start.lerp(end,rng.randf_range(.58,.79))
	b.pipe(start-d*.019,end+d*.019,radius,color,12)
	b.pipe(start-d*.05,start+d*.05,radius*1.24,c("453b33"),12)
	b.pipe(start-d*.032,start+d*.032,radius*1.31,pick(["906b48","867969","49443d"]),12)
	if length<1.12: return
	if rng.randf()<.44:
		b.pipe(joint-d*.179,joint+d*.179,radius*1.066,pick(["867665","684f3a","64615b"]),12)
		for s in [-1.,1.]:
			var p:Vector3 = joint+d*s*.127
			b.pipe(p-d*.023,p+d*.023,radius*1.14,c("483c32"),12)
	for i in rng.randi_range(3,9):
		var a := rng.randf_range(-1.13,1.13)
		var p := start.lerp(end,rng.randf_range(.05,.89))+(n*sin(a)+UP*cos(a))*(radius+.002)
		var edge := (n*cos(a)-UP*sin(a))*radius*rng.randf_range(.061,.276)
		b.triangle(p-edge,p+edge,p+d*rng.randf_range(.061,.241),pick(["5e4131","a36b40","546865","7c7561"]))
	var foot := Vector3(mid.x,-.01,mid.z)
	b.box(foot+UP*.049,Vector3(.215,.122,.214),c("827461"))
	b.box(foot+UP*.119,Vector3(.152,.116,.156),c("51433b"))
	b.pipe(mid-d*.029,mid+d*.029,radius*1.105,c("474039"),12)

func _handwheel(p:Vector3,radius:float):
	var hub := p+UP*.414
	b.pipe(p,p+UP*.162,.17,c("285b56"),12,.131)
	b.pipe(p+UP*.131,p+UP*.177,.184,c("595048"),12)
	b.pipe(p+UP*.176,p+UP*.273,.119,c("32726b"),12,.053)
	b.pipe(p+UP*.251,hub+UP*.039,.033,c("8e8370"))
	b.pipe(hub-UP*.035,hub+UP*.014,.061,c("c18838"))
	for i in 17:
		var d := Vector3.RIGHT.rotated(UP,i*TAU/17.)*radius
		var e := d.rotated(UP,TAU/17.)
		b.pipe(hub+d,hub+e,.022,c("d39e47" if i not in [2,3,12] else "955c31"),6)
		if i in [0,4,8,13]: b.pipe(hub-UP*.019,hub+d,.019,c("ac6d34"),5)

func _seal(p:Vector3):
	# Stencilled 06 on the two access covers of the buried crossing.
	b.block(p+UP*.118,Vector3(.421,.254,.341),.032,c("514b44"))
	b.block(p+UP*.255,Vector3(.451,.047,.36),.029,c("24615a"))
	var top := p+UP*.283
	for j in 2:
		var mid := top+Vector3.RIGHT*(j-.5)*.15
		var x := Vector3.RIGHT*.047
		var z := Vector3.BACK*.091
		var ink := c("e5d8ba")
		b.line(mid-x-z,mid-x+z,.022,ink)
		b.line(mid-x-z,mid+x-z,.022,ink)
		b.line(mid-x+z,mid+x+z,.022,ink)
		b.line(mid+x+z,mid+x-(z if not j else Vector3.ZERO),.022,ink)
		if j: b.line(mid-x,mid+x,.022,ink)
		for s in [-1.,1.]:
			var bolt:Vector3 = mid+Vector3(0,.002,.142*s)
			b.pipe(bolt,bolt+UP*.018,.014,c("8c7958"),6)

func _industry():
	var teal := c("2f726b")
	var last := Vector3(-26.22,.25,12.62)
	while last.x<24.5:
		var x := last.x+rng.randf_range(1.331,2.93)
		var bypass := smoothstep(-4.86,-.76,x)*(1.-smoothstep(4.,8.8,x))
		var end := Vector3(x,rng.randf_range(.225,.259),12.62+.69*bypass+rng.randf_range(-.076,.076))
		_run(last,end,.119,teal.lerp(c("366159"),rng.randf()))
		last=end
	# A branch at the tank and a short drop to the main.
	_run(Vector3(3.44,.253,11.67),Vector3(3.44,.243,13.31),.089,teal)
	_handwheel(Vector3(3.44,.251,13.29),.19)
	# The paired access covers explain where this feed dives under the bend.
	var pipe := [Vector3(17.83,.21,1.23),Vector3(17.78,.213,2.331),
		Vector3(16.26,.234,2.386),Vector3(14.134,.222,2.337),
		Vector3(14.17,.209,4.379),Vector3(14.148,.22,6.59)]
	for i in pipe.size()-1: _run(pipe[i],pipe[i+1],.078,teal)
	_run(Vector3(14.19,.193,9.365),Vector3(14.167,.24,10.795),.078,teal)
	_run(Vector3(14.167,.24,10.795),Vector3(14.121,.226,12.611),.078,teal)
	_handwheel(Vector3(14.121,.241,12.607),.209)
	for p in [Vector3(14.148,0,6.58),Vector3(14.19,0,9.396)]: _seal(p)
	# Twin sand filters feed the boiler from either side of the red isolator.
	var valve := Map.SCENERY[16][1] as Vector2
	for side in [-1,1]:
		var x:float=valve.x+1.22*side
		var z:=valve.y
		var foot:=b.ring(x,-.03,z,.61,.61,20)
		for band in [[.18,.61,"453344"],[.28,.48,"cab794"],[1.57,.48,"316565"],
				[1.71,.5,"bea376"],[1.82,.46,"423843"],[1.97,.22,"b27e52"]]:
			var top:=b.ring(x,band[0],z,band[1],band[1],20)
			b.band(foot,top,c(band[2]))
			foot=top
		b.cap(foot,c("d4c494"))
		_rust(x,z,.48,1.565,20,side)
		b.box(Vector3(x,.99,z+.48),Vector3(.11,1.,.06),c("ded29c"))
		b.box(Vector3(x,.63,z+.51),Vector3(.11,.39,.05),c("dc6435"))
	b.box(at(valve,.39),Vector3(3.,.21,.21),c("89543e"))
	for poles in [[7,8],[13,14]]:
		for sx in [-.564,0.,.564]:
			var start:Vector3 = at(Map.SCENERY[poles[0]][1],2.97)+Vector3.RIGHT*sx
			var end:Vector3 = at(Map.SCENERY[poles[1]][1],2.97)+Vector3.RIGHT.rotated(UP,Map.SCENERY[poles[1]][3])*sx
			var previous := start
			var drop := rng.randf_range(1.409,2.639)
			var offset := rng.randf_range(-.357,.626)
			for i in range(1,24):
				var t := i/23.
				var p := start.lerp(end,t)+Vector3(offset,-drop,offset*.37)*t*(1.-t)
				b.line(previous,p,.022,c("282420"))
				previous=p
	_header()
	_crossroads()
	# Pairs of worn chevrons give the direction on both approaches.
	for i in [11,49,97,117,136,183,211,254,280,312]:
		var along := at(Map.road[i].direction_to(Map.road[i+1]),0)
		var lateral := along.cross(UP)
		for j in 2:
			var point:=at(Map.road[i],.058)+along*(j*.328)
			for side in [-1,1]:
				Asphalt.stripe(b,point+lateral*(.251*side),point+along*.222,.068,c("d6b881"))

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
		var prev:=b.ring(x,.08,z,1,1,24)
		for row in [[.26,.98,"362c36"],[.35,.94,"bd8b61"],[1.31,.94,"2c5558"],
				[1.44,.95,"c39a65"],[1.56,.92,"272736"],[1.58,.83,"8c6956"],[1.8,.24,"325261"]]:
			var rim:=b.ring(x,row[0],z,row[1],row[1],24)
			b.band(prev,rim,c(row[2]))
			prev=rim
		b.cap(prev,c("b99258"))
		_rust(x,z,.94,1.31,24,side)
		# External hoop bands, a hatch and inlet on opposite sides.
		for h in [.518,1.251]:
			b.pipe(Vector3(x,h,z),Vector3(x,h+.043,z),.956,c("47443b"),24)
		var cap := Vector3(x-.54,1.733,z-.096)
		b.pipe(cap-UP*.16,cap+UP*.051,.184,c("474336"),14)
		b.pipe(cap+UP*.049,cap+UP*.084,.151,c("937752"),14)
		for j in 9:
			var bolt := cap+Vector3.RIGHT.rotated(UP,j*TAU/9.)*.159+UP*.048
			b.pipe(bolt,bolt+UP*.043,.024,c("665445"),6)
		# Interrupted white index stripes distinguish the return from the inlet.
		for j in (1 if side==-1 else 2):
			b.line(Vector3(x-.15,1.808,z-.07+j*.16),Vector3(x+.15,1.808,z-.07+j*.16),.101,c("cebf9c"))
		for j in 7:
			b.box(Vector3(x,.26+j*.185,z+.964),Vector3(.4,.052,.07),c("c0aa76"))
		for k in [-1,1]:
			b.box(Vector3(x+.225*k,.93,z+.964),Vector3(.056,1.62,.073),c("5d4141"))
		_run(Vector3(x,.266,z-.856),Vector3(x,.245,z-2.92),.161,c("996d39" if side==-1 else "336b65"))
	# The two pressured feeds are carried above the water on trestles.
	for z in [-.18,.29]:
		_run(Vector3(13.23,.27,z),Vector3(14.77,.279,z+.02),.089,c("2e645e"))
		_run(Vector3(14.77,.279,z+.02),Vector3(17.812,.289,z),.089,c("2e645e"))
		for x in [13.41,14.72,16.15,17.49]:
			b.box(Vector3(x,.135,z),Vector3(.119,.273,.228),c("49443a"))
	b.box(Vector3(13.53,.32,.05),Vector3(1.1,.18,1.38),c("4a3941"))
	b.box(Vector3(13.53,.77,.05),Vector3(.78,.76,.95),c("886449"))
	b.box(Vector3(13.53,1.13,.05),Vector3(1.036,.066,1.218),c("48372c"))
	for row in range(23):
		var z := .05+(row-11)*.054
		var a := Vector3(12.983,1.18,z)
		var end := a+Vector3(rng.randf_range(1.08,1.14),.054,.0)
		b.beam(a,end,.057,.046,pick(["845039","6e4837","97543a","8e4f38"]))
		b.pipe(a+UP*.023,end+UP*.023,.014,c("a56945"),5)
		if row%4==1:
			var mark := a.lerp(end,rng.randf_range(.04,.49))+UP*.039
			b.line(mark,mark+Vector3.RIGHT*rng.randf_range(.24,.49),.022,c("5e4a39"))
	for j in 6:
		var z := -.323+j*.155
		b.box(Vector3(13.109,.781,z),Vector3(.056,.691,.142),pick(["806147","786046","916d47"]))
	for j in 3:
		b.box(Vector3(13.53,.77+j*.077,.603),Vector3(.513,.037,.051),c("997958"))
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
	preload("res://src/asphalt.gd").new().lay(b,Map.road,.038,c("876548"),c("a38a63"),418,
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
	# Soil crushed beneath each foundation fades out into the existing
	# colour field. Uneven edges collect fragments of the same aggregate.
	for prop in Map.SCENERY:
		if prop[0] in ["buoy","valve"]: continue
		var p:Vector2 = prop[1]
		var radius:Vector2 = prop[2]
		if prop[0] in ["flag","pole"]: radius*=.48
		var apron := radius+Vector2(.33,.278)
		var prev := Vector3.ZERO
		var first := Vector3.ZERO
		for j in 24:
			var arm := Vector2.from_angle(j*TAU/23.)
			var dir := arm*apron*rng.randf_range(.894,1.26)/pow(pow(absf(arm.x),4.)+pow(absf(arm.y),4.),.25)
			var edge:Vector2 = p+dir.rotated(-prop[3])
			var q := at(edge,-.014)
			if j==0: first=q
			if j==23: q=first
			if j:
				b.triangle(at(p,-.017),prev,q,c("3a3029"))
				b.colors[-2]=_earth(Vector2(prev.x,prev.z)).darkened(.06)
				b.colors[-1]=_earth(Vector2(q.x,q.z)).darkened(.06)
			if j and rng.randf()<.45: _debris(edge,.076,rng.randi_range(3,6))
			prev=q
	# Interrupted service tracks between the machinery and the road.
	_tracks([Vector2(-8.41,10.54),Vector2(-9.4,10.18),Vector2(-10.5,9.9),Vector2(-11.8,8.42)])
	_tracks([Vector2(-14.6,-1.2),Vector2(-16.1,.2),Vector2(-17.5,.54),Vector2(-20.1,.11)])
	_tracks([Vector2(17.4,2.18),Vector2(18.1,4.7),Vector2(19.43,5.32),Vector2(20.47,6.03)])
	_tracks([Vector2(-11.54,-3.2),Vector2(-11.82,-6.52),Vector2(-14.31,-8.31),Vector2(-17.21,-8.86)])
	_tracks([Vector2(1.65,11.13),Vector2(2.66,8.6),Vector2(5.12,7.31),Vector2(7.7,6.18)])

	# Deliveries overlap at the shed and turn back along the utility line.
	_tracks([Vector2(10.6,8.88),Vector2(10.88,9.68),Vector2(11.41,10.38),Vector2(11.48,11.16),Vector2(11.29,12.08),Vector2(10.77,12.95)])
	_tracks([Vector2(11.44,10.4),Vector2(10.38,11.15),Vector2(9.32,11.41),Vector2(7.31,11.6),Vector2(4.59,11.19)])
	_tracks([Vector2(7.91,6.71),Vector2(6.17,6.53),Vector2(5.6,6.19),Vector2(4.61,5.28),Vector2(4.13,4.55)])
	_tracks([Vector2(14.8,1.73),Vector2(13.77,2.21),Vector2(12.83,2.97),Vector2(12.12,4.39),Vector2(12.23,5.33),Vector2(13.16,6.94)])

func _tracks(points:Array[Vector2]):
	var paint := Asphalt.new()
	var soil := _earth(points[1]).lerp(_earth(points[2]),.5)
	paint.tracks(b,points,-.009,soil,c("473730"),rng.randi_range(0,2741))
