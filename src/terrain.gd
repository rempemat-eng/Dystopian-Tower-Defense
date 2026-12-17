extends Node3D
## Modelled sandstone, asphalt, wash, salvage and dry brush, all in world space.
static var Map := preload("res://src/map.gd").new()
const Batch = preload("res://src/quarry_mesh.gd")
const UP = Vector3.UP
const Service := preload("res://src/pass_service.gd")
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
	b.fixed_upright=true
	rng.seed = 944
	_sand()
	_road(Map.road,0,Map.road.size()-1)
	_wear()
	_reservoir()
	_border()
	_industry()
	_footings()
	Service.new().paint(self)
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

var sand_mesh:=false

func _sand():
	silt.seed = 594
	silt.frequency = .219
	silt.fractal_octaves = 4
	clay.offsets = PackedFloat32Array([0,.22,.38,.57,.78,1])
	clay.colors = PackedColorArray([c("574336"),c("70523f"),c("886748"),c("9e7954"),c("b18e69"),c("c6a982")])
	var prev := PackedColorArray()
	var old := PackedVector3Array()
	for j in 89:
		# Fan out the outer rows beyond the cliffs for the low Fit sightline.
		# Reuse the same grid and random stream under the playable landscape.
		var fringe:=.70*(maxi(0,j-79)-maxi(0,8-j))
		var row := PackedColorArray()
		var points := PackedVector3Array()
		for i in 115:
			var p := Vector2(i*.556-31.5,j*.548-22.4+fringe)+Vector2(rng.randf_range(-.092,.092),rng.randf_range(-.088,.1))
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
	sand_mesh=true
	for i in 685:
		var p := Vector2(rng.randf_range(-28,28),rng.randf_range(-15,16))
		if Map.distance_to_road(p)<1.7 or ((p-Map.LAKE)/Map.BASIN).length()<1.46: continue
		var dense := silt.get_noise_2dv(p*1.38)
		var r := rng.randf_range(.04,.127)
		_debris(p,r,rng.randi_range(3,12) if dense>.02 else 2)
		if dense>.209:
			for j in rng.randi_range(1,3):
				_rock(p+Vector2(rng.randfn(0,.13),rng.randfn(0,.16)),r*rng.randf_range(.54,1.52),r*rng.randf_range(.33,1.06))
		elif dense<-.13:
			_brush(p,rng.randf_range(.09,.217))

# Intersect the same jittered triangles the player sees. Sampling the
# source noise again missed the slope and left some chips standing proud.
func _sand_at(p:Vector2)->float:
	if sand_mesh:
		var col:=floori((p.x+31.5)/.556)
		var row:=floori((p.y+22.4)/.548)
		var origin:=at(p,0.)
		for shift in [0,-1,1,-114,114,-113,113,-115,115]:
			var face:int=(col+114*row+shift)*6
			if face<0 or face>=114*88*6:continue
			for i:int in [face,face+3]:
				var hit=Geometry3D.ray_intersects_triangle(origin,Vector3.DOWN,b.verts[i],b.verts[i+1],b.verts[i+2])
				if hit!=null:return hit.y
	return -.053+.026*silt.get_noise_2dv(p*2.9)

func _debris(p:Vector2,r:float,count:int):
	var t := _earth(p)
	for j in count:
		var spot:=p+Vector2(rng.randfn(0,r*2.4),rng.randfn(0,r*1.23))
		var sand:=_sand_at(spot)+rng.randf_range(0,.003)
		var dx := Vector3.RIGHT.rotated(UP,rng.randf_range(-1.43,1.14))*r*rng.randf_range(.24,.84)
		var dz := dx.cross(UP)*rng.randf_range(.22,.71)
		# An exposed stone is lower than its narrow radius, with enough
		# buried mass to keep the smallest pebbles from standing on end.
		var top:=sand+clampf(rng.randf_range(.083,.63)*r,.004,.004+dz.length()*.31)
		var cap:=pick(["aa8859","b9a27f","806347","695441"])
		var flank:=pick(["8e7c5c","705b42","bc9665"])
		# The sand falls to -.088 m. Seat every stone below that floor.
		var q:=at(spot,-.091)
		Asphalt.stone(b,q,dx,dz,top-q.y,cap.lerp(t,.46),flank.lerp(t,.61).darkened(.08))

func _brush(p:Vector2,s:float):
	# Keep trodden verges and poured footings short, without reseeding the rest of the site.
	if Map.distance_to_road(p)<1.77:s*=.48
	elif Map.bounds.has_point(p):
		# A seedhead reaches 2.24 times the stem size. Keep it below
		# a skid on free-build ground as well as the fixed starting sites.
		s=minf(s,.136)
	# No upright seedheads through parked stock or a shed floor.
	for prop in Map.SCENERY:
		var local:Vector2=(p-prop[1]).rotated(prop[3])
		if absf(local.x)<prop[2].x+.13 and absf(local.y)<prop[2].y+.13:
			s=minf(s,.021)
			break
	for pad in Map.sites:
		if p.distance_squared_to(pad)<1.44:
			s*=.31
			break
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
	var prior_paint:=PackedColorArray()
	var prior_normal:=PackedVector3Array()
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
			if extent>1.23:
				delta = rng.randf_range(-.118,.119)
				if offset>0:
					delta=lerpf(delta,Service.KERB-extent+delta*.092,Service.stop_lip(route[i]))
			elif extent>.81: delta = rng.randf_range(-.031,.033)+.043*silt.get_noise_2dv(route[i]*4.+Vector2(offset,0.))
			elif extent>.0: delta = .12*silt.get_noise_2dv(route[i]*2.+Vector2(offset,0.))
			var h := -.066 if extent>1.23 else (-.01 if extent>1.07 else .018)
			if extent<.83: h = .027
			section.append(p+n*(offset+delta)+UP*(h-p.y))
		# Continuous colour and fall from camber through windblown silt.
		# Each joint belongs to both adjacent panels, including the edge
		# that crosses the tessellated sand at a different pitch.
		var paint:=PackedColorArray()
		var slope:=PackedVector3Array()
		for j in section.size():
			var v:=section[j]
			var k:=mini(j,14-j)
			var col:Color=palette[mini(k,6)]
			if k==0:
				col=_earth(Vector2(v.x,v.z))
			elif k<4:
				var wind:=silt.get_noise_2dv(Vector2(v.x,v.z)*3.2)
				col=col.lerp(c("977550"),smoothstep(.091,.76,wind)*.75)
			paint.append(Asphalt._paving(v,section[7],col))
			var crossfall:=section[mini(14,j+1)]-section[maxi(0,j-1)]
			slope.append(crossfall.cross(d).normalized() if k else UP)
		if i>first:
			for j in 14:
				b.quad(previous[j],section[j],section[j+1],previous[j+1],prior_paint[j])
				b.colors[-5]=paint[j]
				b.colors[-4]=paint[j+1]
				b.colors[-3]=paint[j+1]
				b.colors[-2]=prior_paint[j+1]
				b.normals[-6]=prior_normal[j]
				b.normals[-5]=slope[j]
				b.normals[-4]=slope[j+1]
				b.normals[-3]=slope[j+1]
				b.normals[-2]=prior_normal[j+1]
				b.normals[-1]=prior_normal[j]
			if fmod(Map.distances[i],1.366)<.724 and rng.randf()>.039:
				Asphalt.stripe(b,old,p,.059,pick(["bf995f","c39e63","d9ae62"]),old_n,n)
			for side in [-1.,1.]:
				if rng.randf()<.87:
					Asphalt.stripe(b,old+old_n*.88*side,p+n*.88*side,.038,c("bba682"),old_n,n)
				if rng.randf()<.41:
					var q:Vector3 = p+n*side*rng.randf_range(1.222,1.627)
					var u := Vector2(q.x,q.z)
					_debris(u,rng.randf_range(.049,.127),rng.randi_range(3,9))
					if rng.randf()<.36 and Map.distance_to_road(u)>1.37: _brush(u,rng.randf_range(.091,.19))
		previous = section
		prior_paint=paint
		prior_normal=slope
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
	var bends := Service.BANK
	var shore := PackedVector2Array()
	for j in bends.size():
		var a:Vector2 = bends[j]*Service.SHORE_SCALE
		var z:Vector2 = bends[(j+1)%bends.size()]*Service.SHORE_SCALE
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

var geology := preload("res://src/geology.gd").new(4487)

func _rock(p:Vector2,r:float,h:float):
	if Map.bounds.grow(1.5).has_point(p):h=minf(h,.331)
	var depth := r*rng.randf_range(.473,.938)
	var face := pick(["7d6048","77523d","8c684a","826553"])
	var cap := pick(["967251","ac8968","9d7855","8b765c","ad9977"])
	geology.stone(b,at(p,-.056),r,depth,h+.056,rng.randf_range(-1.26,1.17),c("574235"),face,cap)

func _border():
	# A connected sandstone escarpment turns at the cut. Leave a true
	# notch in the west wall at the road, low stone behind the mains.
	var sand := [c("543c32"),c("875c44"),c("b88a62"),c("ceb68d")]
	geology.escarpment(b,Vector3(31.,-.065,-12.91),Vector3(-31.,-.065,-13.44),2.78,sand)
	geology.escarpment(b,Vector3(-31.,-.066,14.583),Vector3(31.,-.066,14.78),1.03,sand)
	geology.escarpment(b,Vector3(-27.33,-.064,-15.84),Vector3(-26.8,-.064,-3.97),2.86,sand)
	geology.escarpment(b,Vector3(-26.98,-.064,2.27),Vector3(-27.09,-.064,6.55),2.07,sand)
	geology.escarpment(b,Vector3(-27.12,-.064,12.53),Vector3(-27.72,-.064,16.9),2.13,sand)
	geology.escarpment(b,Vector3(27.415,-.064,16.67),Vector3(27.069,-.064,-15.72),2.601,sand)
	# Collapsed sections. These talus fans ease the transition to open sand.
	for center in [Vector2(-18.5,-9.97),Vector2(-12.3,-9.58),Vector2(-10.5,-9.57),
			Vector2(-4.4,-9.74),Vector2(4.5,-10),Vector2(8.4,-10.44),Vector2(13.5,-10.1),
			Vector2(18.1,-9.6),Vector2(-18.7,9.8),Vector2(-14.7,10.6),Vector2(-9.54,10.28),
			Vector2(-4.3,10.9),Vector2(3.8,10.25),Vector2(6.2,10.1),Vector2(17.9,9.9),
			Vector2(-19.68,-2.4),Vector2(19.92,-6.84)]:
		for i in 11:
			var p:Vector2 = center*Vector2(1.4,1.35)+Vector2(rng.randf_range(-1.32,1.23),rng.randf_range(-.44,.55))
			var r := rng.randf_range(.1,.68) if i<4 else rng.randf_range(.08,.25)
			if Map.distance_to_road(p)>1.48+r*1.5 and absf(p.y-13.27)>r+.35: _rock(p,r,r*rng.randf_range(.48,1.35))
	for p in Map.CACTI:
		var angle := rng.randf_range(-PI,PI)
		for i in rng.randi_range(6,13):
			var spot:Vector2 = p+Vector2.from_angle(angle+rng.randfn(.0,1.224))*rng.randf_range(.17,.79)
			var r := rng.randf_range(.146,.398) if i<4 else rng.randf_range(.044,.158)
			if Map.distance_to_road(spot)<1.36+r*1.26: continue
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
		var tip := pos+UP*h*rng.randf_range(.082,.154)+run*rng.randf_range(.018,.055)
		var r := h*(.069-.0067*i)
		b.pipe(pos-UP*.012,tip,r,wood.lerp(pale,rng.randf()*.51),8,r*.79)
		if i and i<7:
			var a := tip
			var side := run.rotated(UP,rng.randf_range(-1.45,1.27))
			# Crown cropped back to the surveyed island.
			var spread := h*rng.randf_range(.022,.051)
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
	b.box(foot+UP*.021,Vector3(.215,.212,.214),c("827461"))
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
	# Lift the 06 lid clear of the pipe flange, even at a repair joint.
	b.block(p+UP*.148,Vector3(.477,.436,.437),.032,c("514b44"))
	b.block(p+UP*.381,Vector3(.503,.047,.464),.029,c("24615a"))
	var top := p+UP*.409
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

# Isolation valves straddle the two buried road crossings. Each visible
# tee turns down through a bolted collar, well back from the riding line.
func _road_sleeve(north:Vector2,south:Vector2):
	var bronze:=c("94673e")
	var enamel:=c("285b56")
	b.pipe(at(north,-.24),at(south,-.24),.104,enamel,10)
	for foot in [at(north,0.),at(south,0.)]:
		b.block(foot,Vector3(.621,.124,.59),.063,c("796956"))
		b.pipe(foot-UP*.259,foot+UP*.255,.144,enamel,12)
		b.pipe(foot+UP*.061,foot+UP*.098,.211,c("413b35"),12)
		for j in 6:
			var stud:Vector3=foot+UP*.098+Vector3.RIGHT.rotated(UP,TAU*j/6.)*.179
			b.pipe(stud,stud+UP*.027,.021,bronze,6)
		_handwheel(foot+UP*.219,.253)

# Separate the inlet and discharge from the sight glass on the filter.
# Both pipes enter the steel side through a flange above the concrete boot.
const FILTER_ELBOWS:=[
	[Vector3(5.875,.467,4.937),Vector3(5.875,.225,5.464)],
	[Vector3(6.374,.513,4.927),Vector3(6.837,.225,4.927)]]

func _filter_connections():
	for pair in FILTER_ELBOWS:
		var nozzle:Vector3=pair[0]
		var toe:Vector3=pair[1]
		var knee:=Vector3(toe.x,nozzle.y,toe.z)
		var axis:=nozzle.direction_to(knee)
		var flange:=nozzle+axis*.218
		b.pipe(nozzle,knee+axis*.049,.103,c("336b65"),12)
		b.pipe(toe-UP*.076,knee+UP*.038,.106,c("35615a"),12)
		b.pipe(flange-axis*.041,flange+axis*.041,.146,c("584437"),12)
		b.pipe(flange+axis*.016,flange+axis*.048,.149,c("ab7144"),12)
		b.block(Vector3(toe.x,.026,toe.z),Vector3(.327,.236,.34),.043,c("71594a"))
		b.pipe(toe+UP*.097,toe+UP*.149,.112,c("48413b"),12)

func _industry():
	var teal := c("2f726b")
	_filter_connections()
	for route in Service.MAIN:
		for j in range(1,route.size()):
			var length:float=route[j].distance_to(route[j-1])
			var spans:=ceili(length/2.12)
			var start:=at(route[j-1],.225)
			if j==1:
				if route==Service.MAIN[0]:start=FILTER_ELBOWS[0][1]
				elif route==Service.MAIN[3]:start=FILTER_ELBOWS[1][1]
			for i in range(1,spans+1):
				var end:=at(route[j-1].lerp(route[j],i/float(spans)),.225)
				if i!=spans:end+=Vector3.RIGHT.rotated(UP,1.52)*rng.randf_range(-.04,.04)
				_run(start,end,.104,teal)
				start=end
	for p in [Service.MAIN[1][-1],Service.MAIN[2][0]]:
		b.pipe(at(p,-.323),at(p,.235),.119,teal,10)
		_seal(at(p,0.))
	b.pipe(at(Service.MAIN[1][-1],-.32),at(Service.MAIN[2][0],-.32),.104,teal,10)
	b.sleeve(at(Service.MAIN[1][-1],0.),at(Service.MAIN[2][0],0.),c("76695a"),teal)
	for crossing in Service.ROAD_SLEEVES:
		_road_sleeve(crossing[0],crossing[1])
	# The southern take-off runs down to the coast. A branch supplies the shop.
	_run(Vector3(-4.9,.225,13.27),Vector3(-4.93,.225,11.04),.094,teal)
	_run(Vector3(-6.02,.225,13.27),Vector3(-6.09,.226,14.95),.11,teal)
	_seal(Vector3(-6.09,0,14.95))
	_handwheel(Vector3(-6.02,.225,13.27),.208)
	# Approach the meter along the apron instead of through the canopy.
	var depot_join:=Vector3(-22.128,.326,6.488)
	var draw:=at(Service.DEPOT_TEE,.225)
	b.pipe(draw,depot_join,.109,teal,12)
	var direction:=draw.direction_to(depot_join)
	for f:float in [.276,.776]:
		var hub:=draw.lerp(depot_join,f)
		b.pipe(hub-direction*.047,hub+direction*.047,.14,c("805638"),12)
		b.block(Vector3(hub.x,.033,hub.z),Vector3(.158,2.*(hub.y-.126),.183),.027,c("70665a"))
	# Wind pump overflows at the waterline.
	_run(Vector3(18.41,.225,2.86),Vector3(18.41,-.071,2.86),.104,teal)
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
	_header()
	_crossroads()
	# Pairs of worn chevrons give the direction on both approaches.
	for i in [11,73,135,174,227,262,314,408,449,519,566,616]:
		var along := at(Map.road[i].direction_to(Map.road[i+1]),0)
		var lateral := along.cross(UP)
		for j in 2:
			var point:=at(Map.road[i],.058)+along*(j*.328)
			for side in [-1,1]:
				Asphalt.stripe(b,point+lateral*(.251*side),point+along*.222,.068,c("d6b881"))

func _crossroads():
	# Flush scale, surveyed stop bars and a keep-clear box. The south
	# approach and westbound return are straight through the centre.
	b.block(UP*.032,Vector3(2.65,.057,2.65),.292,c("48403b"))
	for axis in [Vector3.BACK,Vector3.LEFT]:
		var side:Vector3=axis.cross(UP)
		for lane in [-1.,1.]:
			var start:Vector3 = UP*.066+side*lane*.96
			b.line(start-axis*.98,start+axis*.98,.063,c("d5b266"))
		# The north approach has a drain immediately before the box.
		# Keep the stop line on asphalt, clear of the working rim.
		var bar:Vector3 = UP*.068-axis*(2.72 if axis==Vector3.BACK else 2.25)
		for i in 5:
			var tooth:Vector3 = bar+side*(i-2)*.346
			b.line(tooth,tooth+axis*.18,.207,c("dec697"))
	for k in [-1.,1.]:
		var axis := Vector3(k,0,1).normalized()
		for i in range(-2,3):
			var center:=UP*.065+axis.cross(UP)*i*.446
			var arm:=axis*(1.34-absf(i)*.446)
			b.line(center-arm,center+arm,.033,c("b59150"))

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
		# Stays enter each curved course. The climbing face clears
		# both proud hoops, and the feet land on the plinth.
		for j in 10:
			b.box(Vector3(x,.199+j*.141,z+1.071),Vector3(.304,.029,.029),c("c0aa76"))
		for k:float in [-1.,1.]:
			var toe:=Vector3(x+.149*k,.079,z+1.071)
			b.beam(toe,toe+UP*1.656,.031,.036,c("5d4141"))
			b.box(toe+UP*.018,Vector3(.073,.039,.084),c("494039"))
			for level:float in [.18,.651,1.272]:
				var seat:=toe+UP*level
				b.beam(seat,seat-Vector3.BACK*.182,.039,.036,c("544436"))
		_run(Vector3(x,.266,z-.856),Vector3(x,.245,z-2.92),.161,c("996d39" if side==-1 else "336b65"))
	_intake_walk()

# Timber bents carry two continuous stringers above the suction line.
# The upshore bay opens to steps, with a returned guard at the wet end.
func _intake_walk():
	var iron:=c("53473a")
	var yellow:=c("b58a4b")
	var timber:=c("76513a")
	var x_posts:=[7.061,8.52,9.78]
	for z:float in [4.26,5.29]:
		b.beam(Vector3(7.011,.471,z),Vector3(9.947,.471,z),.094,.12,iron)
		for x:float in x_posts:
			var foot:=Vector3(x,-.84,z)
			b.pipe(foot,Vector3(x,.529,z),.076,timber,9)
			b.pipe(Vector3(x,.311,z),Vector3(x,.393,z),.096,c("855b39"),9)
			b.beam(Vector3(x,.024,z),Vector3(x+(.406 if x<9. else -.406),.462,z),.075,.079,iron)
	for x:float in x_posts:
		b.beam(Vector3(x,.449,4.173),Vector3(x,.449,5.393),.106,.108,iron)
	for i in 18:
		var x:=7.08+i*.164
		b.box(Vector3(x,.588,4.8),Vector3(.159,.12,1.19+rng.randf_range(-.04,.052)),pick(["7d5b41","977557","917655"]))
		for z:float in [4.26,5.29]:
			b.pipe(Vector3(x,.645,z),Vector3(x,.66,z),.014,iron,6)
	# Both rails return to the shore steps. Leave a full-width
	# opening between them for maintenance access from the dry shore.
	for rail in [[7.061,4.26],[7.061,5.29],[8.52,5.29],[9.78,5.29],[9.78,4.26],[8.52,4.26],[7.708,4.26]]:
		var toe:=Vector3(rail[0],.622,rail[1])
		b.pipe(toe,toe+UP*.574,.024,iron,8)
		b.pipe(toe,toe+UP*.089,.043,c("8f6239"),8)
	for h:float in [1.168,.916]:
		var color:=yellow if h>1. else iron
		var path:=[Vector3(7.061,h,4.26),Vector3(7.061,h,5.29),Vector3(9.78,h,5.29),Vector3(9.78,h,4.26),Vector3(7.708,h,4.26)]
		for i in range(1,path.size()):
			b.pipe(path[i-1],path[i],.027,color,8)
		for x:float in [7.061,7.708]:
			b.pipe(Vector3(x,h,4.26),Vector3(x,h-.478,3.535),.027,color,8)
	for x:float in [7.061,7.708]:
		b.pipe(Vector3(x,-.112,3.535),Vector3(x,.719,3.535),.027,iron,8)
		b.beam(Vector3(x,-.049,3.388),Vector3(x,.529,4.26),.072,.107,iron)
	for i in 4:
		var tread:=Vector3(7.384,.084+i*.133,3.45+i*.214)
		b.box(tread,Vector3(.69,.083,.221),timber if i%2 else iron)
		b.line(tread-Vector3(.302,-.044,.082),tread+Vector3(.302,.044,-.082),.028,yellow)
	# A flanged pickup drops through the outboard bay into the pool.
	var intake:Vector2=Service.MAIN[3][-1]
	var neck:=at(intake,.225)
	_run(neck,at(intake,-.764),.134,c("366059"))
	b.pipe(neck-UP*.123,neck+UP*.089,.154,iron,12)
	b.pipe(neck-Vector3(.218,0,0),neck-Vector3(.149,0,0),.143,c("976244"),12)
	b.pipe(at(intake,-.772),at(intake,-.416),.191,iron,10)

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
	for trail in Service.TRAILS:
		var line:Array[Vector2]=[]
		line.assign(trail)
		_tracks(line)

func _tracks(points:Array[Vector2]):
	var paint := Asphalt.new()
	var soil := _earth(points[1]).lerp(_earth(points[2]),.5)
	paint.tracks(b,points,.009,soil,c("473730"),rng.randi_range(0,2741))
