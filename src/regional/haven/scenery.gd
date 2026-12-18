extends "res://src/regional/site.gd"
## Haven. West of the wall the ash flats the raiders cross; inside, kept
## streets, Lantern park, the canal and the glass dome of the seed vault.
const B=preload("res://src/fieldworks.gd")
const Geology=preload("res://src/geology.gd")
const Dressing=preload("res://src/regional/dressing.gd")
const Reg=preload("res://src/regional/haven/register.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const ASH:=Color("98806a")
const DUST:=Color("b09676")
const SCORCH:=Color("4d433e")
const LAWN:=Color("58803c")
const MEADOW:=Color("7a9a4a")
const PAVING:=Color("aba596")
const FLAG:=Color("c5b291")
const KERB:=Color("d3cdbd")
const WALK:=Color("b9b3a5")
const STONE:=Color("bcae93")
const STONE_DARK:=Color("8c7f6a")
const WATER:=Color("3c7c86")
const GLASS:=Color("a6d4cf")
const FRAME:=Color("ece6d6")
const TERRACOTTA:=Color("a85a3b")
const SLATE:=Color("4c5762")
const LEAF:=[Color("4b7633"),Color("5a873a"),Color("699140"),Color("41662d"),Color("6f9a46")]
const BLOSSOM:=[Color("dc9aa8"),Color("e8b8c0"),Color("cf8296")]
const BARK:=Color("5a4636")
const PANEL:=Color("2b3c57")
const BANNER:=Color("3c7a4e")
const IRON:=Color("3a3f43")
const LAMP:=Color("2f4a40")
const WALLS:=[Color("e4ddcc"),Color("d8c9aa"),Color("cfb99b"),Color("ebe4d5"),Color("c8cec4"),Color("dcbb90"),Color("d2d9d6")]
const WINDOW:=Color("2e3a45")
const SHUTTER:=[Color("3f7a6a"),Color("7a4a35"),Color("41607f"),Color("6c7d43")]
const AWNING:=[Color("2f8d84"),Color("d29b3d"),Color("b4513e"),Color("3d6f9a"),Color("6c8f3b")]
const PRODUCE:=[Color("c0412f"),Color("e39b2c"),Color("6ea13c"),Color("e3cf4a"),Color("8b3f6b")]

var rng:=RandomNumberGenerator.new()
var noise:=FastNoiseLite.new()
var stones:Geology
var rotors:Array[Node3D]=[]

func stock_pin()->Vector3:return Vector3(19.2,1.35,0.)

func light(sun,camera):
	# Late sun from the ash flats, warm on the city.
	sun.position=Vector3(-15.,10.5,7.)
	sun.light_color=Color("ffd9ae")
	sun.light_energy=1.16
	camera.environment.ambient_light_energy=.45
	camera.environment.ambient_light_color=Color("c3d3cf")

func build_site(map):
	rng.seed=7741
	noise.seed=2026
	noise.frequency=.11
	stones=Geology.new(5113)
	var b:=B.new()
	_ground(b)
	_pavements(b,map)
	_waterways(b)
	_park(b)
	_wall(b)
	for item:Array in map.SCENERY:
		var at:=Vector3(item[1].x,0.,item[1].y)
		match item[0]:
			"gatehouse":_gatehouse(b,at)
			"vault":_vault(b,at)
			"clinic":_clinic(b,at)
			"tower":_water_tower(b,at)
			"glasshouse":_glasshouse(b,at,item[2].x*2.,item[2].y*2.)
			"stalls":_market(b,at,item[2].x*2.)
			"turbine":_turbine(b,at)
			"wreck":_wreck(b,at,item[3])
			"barricade":_barricade(b,at)
			"traps":_traps(b,at,item[2])
			"homes":_quarter(b,at,item[2])
			"tree":_tree(b,at)
	_homes(b)
	_flats(b)
	fixed_surface.add_child(b.finish("Haven"))

func advance(time:float):
	for i in rotors.size():
		rotors[i].rotation.x=time*1.3+i*1.9

# Faces built from four corners turn to face out whichever way they were listed.
func _face(b:B,a:Vector3,c1:Vector3,c2:Vector3,d:Vector3,col:Color,out:=Y):
	if (c2-a).cross(c1-a).dot(out)<0.:b.quad(a,d,c2,c1,col)
	else:b.quad(a,c1,c2,d,col)

func _distance(p:Vector2,lines:Array)->float:
	var best:=INF
	for line:Array in lines:
		for i in line.size()-1:
			best=minf(best,Geometry2D.get_closest_point_to_segment(p,line[i],line[i+1]).distance_to(p))
	return best

# --- Ground --------------------------------------------------------------

func _ground_colour(q:Vector2)->Color:
	var n:=noise.get_noise_2d(q.x,q.y)
	var broad:=noise.get_noise_2d(q.x*.23+40.,q.y*.23)
	var road:=_distance(q,[Reg.NORTH,Reg.SOUTH,Reg.BOULEVARD])
	var inside:=smoothstep(Reg.WALL_X-.6,Reg.WALL_X+.5,q.x)
	var ash:=ASH.lerp(DUST,clampf(.5+.9*n+.45*broad,0.,1.))
	ash=ash.darkened(.1*(1.-smoothstep(1.3,3.4,road)))
	for z:float in Reg.GATES:
		var d:=Vector2(q.x-(Reg.WALL_X-1.8),(q.y-z)*.8).length()
		ash=ash.lerp(SCORCH,(1.-smoothstep(.6,3.8,d))*.45)
	ash=ash.lerp(SCORCH,(1.-smoothstep(.3,2.4,q.distance_to(Vector2(-15.6,.2))))*.35)
	var green:=LAWN.lerp(MEADOW,clampf(.45+.8*n+.35*broad,0.,1.))
	var city:=green.lerp(PAVING.darkened(.04+.04*n),1.-smoothstep(2.3,2.55,road))
	if q.y>8.85 and q.y<13.1 and q.x>-11.9 and q.x<-.1:city=FLAG.darkened(.04+.05*n)
	if q.y<-11.4 or q.y>12.9:city=PAVING.lerp(green,.25+.3*n)
	var court:=Vector2((q.x-21.)/5.2,q.y/4.4).length()
	city=city.lerp(FLAG.darkened(.03*n),1.-smoothstep(.92,1.,court))
	var colour:=ash.lerp(city,inside)
	return colour.darkened(.2*(1.-smoothstep(.5,1.3,absf(q.x-Reg.WALL_X))))

func _ground(b:B):
	var prev:=[]
	for zi in 91:
		var row:=[]
		for xi in 149:
			var q:=Vector3((xi-74)*.5,-.003,(zi-45)*.46)
			row.append([q,_ground_colour(Vector2(q.x,q.z))])
			if xi and zi:
				var corners:=[prev[xi-1],prev[xi],row[xi],row[xi-1]]
				b.quad(corners[0][0],corners[1][0],corners[2][0],corners[3][0],corners[0][1])
				var k:=b.colors.size()-6
				for idx in [0,1,2,2,3,0]:
					b.colors[k]=corners[idx][1]
					k+=1
		prev=row

# Kerbed pavements and lamps line every street inside the wall. A strip
# stops where it would run onto another carriageway.
func _pavements(b:B,map):
	var lines:=[Reg.NORTH,Reg.SOUTH,Reg.BOULEVARD]
	var end:int=map.lower_distances.bsearch(map.merge)
	for path:Array in [map.road,map.lower.slice(0,end+1)]:
		for side:float in [-1.,1.]:
			var last:=[]
			var last_ok:=false
			var travel:=0.
			var next_joint:=.6
			var next_lamp:=2.6 if side>0. else 5.
			for i in path.size():
				var p:Vector2=path[i]
				if i:travel+=p.distance_to(path[i-1])
				var axis:Vector2=path[maxi(0,i-1)].direction_to(path[mini(path.size()-1,i+1)])
				var n:=axis.orthogonal()*side
				var row:=[]
				for off:float in [1.3,1.42,2.08]:
					var at:=p+n*off
					row.append(Vector3(at.x,.034 if off<2. else .03,at.y))
				var ok:bool=p.x>Reg.WALL_X+1. and _distance(p+n*1.75,lines)>1.5 and absf(p.x-9.6)>1.25
				if i and ok and last_ok:
					_face(b,last[0],row[0],row[1],last[1],KERB)
					_face(b,last[1],row[1],row[2],last[2],WALK.darkened(.03*sin(travel*.7)))
					_face(b,last[0]-Y*.03,row[0]-Y*.03,row[0],last[0],KERB.darkened(.18),Vector3(-n.x,0,-n.y))
					if travel>next_joint:
						b.line(row[1]+Y*.002,row[2]+Y*.002,.018,WALK.darkened(.16))
					if travel>next_lamp:
						_lamp(b,Vector3(p.x+n.x*1.88,0.,p.y+n.y*1.88),Vector3(-n.x,0.,-n.y))
				if travel>next_joint:next_joint=travel+.6
				if travel>next_lamp:next_lamp=travel+5.4
				last=row
				last_ok=ok

func _lamp(b:B,foot:Vector3,toward:Vector3):
	b.pipe(foot,foot+Y*1.22,.034,LAMP,6,.026)
	b.pipe(foot+Y*1.18,foot+Y*1.22+toward*.26,.018,LAMP,5)
	var head:=foot+Y*1.17+toward*.28
	b.block(head,Vector3(.16,.07,.11),.015,LAMP,atan2(toward.x,toward.z))
	b.box(head-Y*.06,Vector3(.1,.025,.07),Color("f6e3a8"),atan2(toward.x,toward.z))

# --- Water ---------------------------------------------------------------

func _waterways(b:B):
	for item:Array in Reg.WORKS:
		if item[0]=="canal":_canal(b,item[1],item[2])
	# The boulevard crosses on a stone bridge with low parapets.
	for side:float in [-1.,1.]:
		var z:=side*1.52
		b.block(Vector3(9.6,.17,z),Vector3(2.5,.3,.16),.02,STONE)
		b.box(Vector3(9.6,0.,z+side*.12),Vector3(2.2,.03,.14),STONE_DARK)
		for x:float in [8.35,10.85]:
			b.block(Vector3(x,.24,z),Vector3(.24,.46,.24),.02,STONE.darkened(.06))
		_face(b,Vector3(8.8,.008,side*1.62),Vector3(10.4,.008,side*1.62),Vector3(10.4,.008,side*2.05),Vector3(8.8,.008,side*2.05),WATER.darkened(.35))

func _canal(b:B,centre:Vector2,half:Vector2):
	var x0:=centre.x-half.x
	var x1:=centre.x+half.x
	var z0:=centre.y-half.y
	var z1:=centre.y+half.y
	_face(b,Vector3(x0,.006,z0),Vector3(x1,.006,z0),Vector3(x1,.006,z1),Vector3(x0,.006,z1),WATER)
	# Glints and the shade under each bank.
	var long:=half.x>half.y
	for k in int((half.x if long else half.y)*2.6):
		var t:=rng.randf_range(-1.,1.)
		var s:=rng.randf_range(-.6,.6)
		var at:=Vector3(centre.x+(t*half.x if long else s*half.x),.009,centre.y+(s*half.y if long else t*half.y))
		var run:=(X if long else Z)*rng.randf_range(.25,.7)
		b.line(at-run*.5,at+run*.5,.025,WATER.lightened(.28))
	var shade:=WATER.darkened(.3)
	if long:
		for z in [z0,z1-.16]:_face(b,Vector3(x0,.008,z),Vector3(x1,.008,z),Vector3(x1,.008,z+.16),Vector3(x0,.008,z+.16),shade)
	else:
		for x in [x0,x1-.16]:_face(b,Vector3(x,.008,z0),Vector3(x+.16,.008,z0),Vector3(x+.16,.008,z1),Vector3(x,.008,z1),shade)
	# Coping stones along both banks.
	var edges:=[[Vector3(x0,0,z0-.18),Vector3(x1,0,z0)],[Vector3(x0,0,z1),Vector3(x1,0,z1+.18)]] if long else [[Vector3(x0-.18,0,z0),Vector3(x0,0,z1)],[Vector3(x1,0,z0),Vector3(x1+.18,0,z1)]]
	for e:Array in edges:
		var lo:Vector3=e[0]
		var hi:Vector3=e[1]
		var size:=hi-lo
		b.box((lo+hi)*.5,Vector3(absf(size.x),.06,absf(size.z)),STONE)

# --- Lantern park ----------------------------------------------------------

func _park(b:B):
	var pond:=Vector3(Reg.POND.x,0.,Reg.POND.y)
	# Gravel walks from the street corners to the pond.
	for end:Vector2 in Reg.WALKS:
		var a:=Vector3(end.x,.008,end.y)
		var to:=pond+(a-pond).normalized()*1.75+Y*.008
		b.line(a,to,.46,Color("cdbd9a"))
		b.line(a+Y*.001,to+Y*.001,.34,Color("d6c8a6"))
	var ring_out:=b.ring(pond.x,.012,pond.z,2.12,1.72,28)
	var ring_in:=b.ring(pond.x,.012,pond.z,1.75,1.36,28)
	for i in 28:
		var j:=(i+1)%28
		_face(b,ring_in[i],ring_out[i],ring_out[j],ring_in[j],Color("d3c5a3"))
	# Pond, stone rim and the fountain.
	var water:=b.ring(pond.x,.02,pond.z,1.5,1.1,26)
	var rim_top:=b.ring(pond.x,.1,pond.z,1.6,1.2,26)
	var rim_low:=b.ring(pond.x,0.,pond.z,1.6,1.2,26)
	b.band(rim_low,rim_top,STONE.darkened(.08))
	var rim_in:=b.ring(pond.x,.1,pond.z,1.5,1.1,26)
	for i in 26:
		var j:=(i+1)%26
		_face(b,rim_in[i],rim_top[i],rim_top[j],rim_in[j],STONE)
	b.cap(water,WATER.lightened(.05))
	for k in 18:
		var t:=rng.randf_range(0.,TAU)
		var r:=rng.randf_range(.35,1.2)
		var at:=pond+Vector3(cos(t)*r,.024,sin(t)*r*.72)
		b.line(at-X*.12,at+X*.12,.02,WATER.lightened(.35))
	b.pipe(pond,pond+Y*.2,.42,STONE,16)
	b.cap(b.ring(pond.x,.2,pond.z,.42,.42,16),WATER.lightened(.15))
	b.pipe(pond,pond+Y*.62,.07,STONE.darkened(.05),8)
	b.pipe(pond+Y*.4,pond+Y*.46,.2,STONE,12)
	for k in 8:
		var arc:=Vector3(cos(k*TAU/8.),0.,sin(k*TAU/8.))
		b.pipe(pond+Y*.62,pond+arc*.3+Y*.48,.022,Color("e4f3f4"),4,.012)
		b.pipe(pond+arc*.3+Y*.48,pond+arc*.42+Y*.21,.02,Color("d6edf0"),4,.01)
	# Flower beds and benches around the walks.
	for bed:Vector2 in [Vector2(-9.,-1.3),Vector2(-3.9,1.6),Vector2(-8.8,1.9),Vector2(-3.8,-1.4),Vector2(-2.2,-6.6+9.),Vector2(2.4,-4.)]:
		_bed(b,Vector3(bed.x,0.,bed.y),rng.randf_range(.5,.75),rng.randf_range(.3,.42))
	for bench:Vector2 in [Vector2(-8.6,.2),Vector2(-4.6,.2),Vector2(-6.6,-1.9),Vector2(-6.6,2.25)]:
		_bench(b,Vector3(bench.x,0.,bench.y),0. if absf(bench.x+6.6)<.1 else PI*.5)
	# Beds along the canal side of Canal street and the market edge.
	for x:float in [-11.,-7.,-2.6,1.6]:
		_bed(b,Vector3(x,0.,-9.55),.8,.28)
	for x:float in [-10.8,-7.2,-3.]:
		_bed(b,Vector3(x,0.,10.15),.55,.26)

func _bed(b:B,c:Vector3,rx:float,rz:float):
	var soil:=b.ring(c.x,.012,c.z,rx,rz,14)
	b.cap(soil,Color("6e5642"))
	var edge:=b.ring(c.x,.04,c.z,rx+.05,rz+.05,14)
	b.band(b.ring(c.x,0.,c.z,rx+.05,rz+.05,14),edge,STONE)
	var bloom:Color=PRODUCE[rng.randi_range(0,PRODUCE.size()-1)].lightened(.15)
	for k in int(rx*rz*150.):
		var t:=rng.randf_range(0.,TAU)
		var r:=sqrt(rng.randf())*.85
		var at:=c+Vector3(cos(t)*rx*r,.02,sin(t)*rz*r)
		var tone:Color=bloom if rng.randf()<.6 else LEAF[rng.randi_range(0,3)]
		b.box(at,Vector3(.05,rng.randf_range(.04,.09),.05),tone.darkened(rng.randf_range(0.,.15)),rng.randf_range(0.,PI))

func _bench(b:B,c:Vector3,yaw:float):
	var along:=X.rotated(Y,yaw)
	var back:=Z.rotated(Y,yaw)
	b.box(c+Y*.12,Vector3(.6,.035,.16),Color("8a6243"),yaw)
	b.box(c+Y*.15+back*.08,Vector3(.6,.14,.03),Color("8a6243"),yaw)
	for s:float in [-.25,.25]:
		b.box(c+along*s,Vector3(.04,.12,.14),IRON,yaw)

# --- The wall ------------------------------------------------------------

func _wall(b:B):
	var x:=Reg.WALL_X
	var spans:=[[-19.5,-8.2],[-4.6,5.],[8.6,19.5]]
	for span:Array in spans:
		var z0:float=span[0]
		var z1:float=span[1]
		var mid:=(z0+z1)*.5
		var length:=z1-z0
		b.box(Vector3(x,0.,mid),Vector3(1.2,.24,length),STONE_DARK)
		b.box(Vector3(x,0.,mid),Vector3(1.02,1.95,length),STONE)
		b.box(Vector3(x,1.82,mid),Vector3(.66,.14,length),STONE.darkened(.12))
		for y:float in [.52,1.02,1.5]:
			b.box(Vector3(x+.512,y,mid),Vector3(.012,.03,length),STONE.darkened(.14))
		var z:=z0+.22
		while z<z1-.1:
			for side:float in [-1.,1.]:
				b.box(Vector3(x+side*.4,1.95,z),Vector3(.22,.26,.28),STONE.lightened(.04))
			z+=.5
		z=z0+1.2
		while z<z1-.8:
			b.box(Vector3(x+.68,0.,z),Vector3(.38,1.55,.52),STONE.darkened(.05))
			b.box(Vector3(x+.68,1.55,z),Vector3(.34,.09,.48),STONE.lightened(.05))
			z+=2.8
		for k in int(length*1.6):
			var at:=Vector3(x-.512,rng.randf_range(.05,1.2),rng.randf_range(z0,z1))
			b.box(at,Vector3(.012,rng.randf_range(.2,.55),rng.randf_range(.25,.8)),SCORCH.lerp(STONE_DARK,rng.randf()))
		# Rubble and shell scars at the foot of the outer face.
		for k in int(length*.9):
			var at:=Vector3(x-rng.randf_range(.7,1.5),0.,rng.randf_range(z0,z1))
			var size:=rng.randf_range(.08,.22)
			stones.stone(b,at-Y*.03,size,size*.8,size*.7,rng.randf_range(-PI,PI),STONE_DARK.darkened(.3),STONE_DARK,STONE)
	# The two gates stand open. Each leaf swings back against the wall.
	for gz:float in Reg.GATES:
		for side:float in [-1.,1.]:
			var hinge:=Vector3(x+.55,0.,gz+side*1.72)
			var leaf_end:=hinge+X.rotated(Y,side*.22)*1.62
			var mid:=(hinge+leaf_end)*.5
			var yaw:=atan2(-(leaf_end-hinge).z,(leaf_end-hinge).x)
			b.box(mid,Vector3(1.62,1.72,.1),IRON,yaw)
			for y:float in [.28,.82,1.4]:
				b.box(mid+Y*y-Y*.04,Vector3(1.64,.09,.13),Color("5b5148"),yaw)
		# Scorched sill and a dropped portcullis bar across the verge.
		b.box(Vector3(x,0.,gz),Vector3(1.2,.025,3.2),STONE_DARK.darkened(.18))

func _gatehouse(b:B,c:Vector3):
	b.box(c,Vector3(2.3,.3,2.3),STONE_DARK)
	b.box(c,Vector3(2.,3.1,2.),STONE)
	b.box(c+Y*3.1,Vector3(2.14,.14,2.14),STONE.lightened(.05))
	for y:float in [1.,2.05]:
		b.box(c+Y*y,Vector3(2.03,.04,2.03),STONE.darkened(.12))
	for k in 4:
		for t:float in [-.78,-.26,.26,.78]:
			var along:Vector3=(X if k<2 else Z)*t
			var out:Vector3=(Z if k<2 else X)*(.96 if k%2 else -.96)
			b.box(c+Y*3.24+along+out,Vector3(.24,.26,.24),STONE.lightened(.04))
	var copper:=Color("6c9a88")
	var eaves:=b.ring(c.x,3.26,c.z,.98,.98,4,PI*.25)
	for i in 4:b.triangle(eaves[i],eaves[(i+1)%4],c+Y*4.15,copper.darkened(.1*(i%2)))
	# Arrow slits and a banner on each face toward the camera and the city.
	for face:Vector3 in [Z,-Z]:
		for y:float in [1.1,1.9]:
			for t:float in [-.45,.45]:
				b.box(c+face*1.002+Y*y+X*t,Vector3(.09,.36,.012),Color("2b2a29"))
		var top:=c+face*1.008+Y*2.95
		var cloth:=[top+X*.3,top-X*.3,top-X*.3-Y*1.25,top+X*.3-Y*1.25]
		_face(b,cloth[0],cloth[1],cloth[2],cloth[3],BANNER,face)
		_face(b,cloth[2]+face*.002,cloth[3]+face*.002,top-Y*1.47+face*.002,top-Y*1.47+face*.002,BANNER,face)
		var mark:=top-Y*.55+face*.004
		_face(b,mark+Y*.16,mark+X*.12,mark-Y*.16,mark-X*.12,Color("e6d7a6"),face)
	b.pipe(c+Y*4.1,c+Y*4.9,.025,IRON,5)
	var flag:=c+Y*4.85
	_face(b,flag,flag+Vector3(.72,-.04,.06),flag+Vector3(.7,-.36,.08),flag-Y*.34,BANNER.lightened(.08),Z)
	b.block(c+Y*3.4+X*.7+Z*.7,Vector3(.18,.14,.18),.02,IRON)

func _traps(b:B,c:Vector3,half:Vector2):
	# Rows of steel hedgehogs keep trucks off the wall face.
	var z:=c.z-half.y+.3
	while z<c.z+half.y-.2:
		var at:=Vector3(c.x+rng.randf_range(-.1,.1),.22,z)
		var spin:=rng.randf_range(-.5,.5)
		for axis:Vector3 in [Vector3(1,.55,.2),Vector3(-.3,.55,1),Vector3(.5,-.4,-.8)]:
			var d:=axis.normalized().rotated(Y,spin)*.32
			b.beam(at-d,at+d,.05,.05,IRON.lightened(.1))
		z+=.72

# --- Civic buildings --------------------------------------------------------

func _vault(b:B,c:Vector3):
	# Stepped plinth, a ribbed glass dome and a round door facing the road.
	for k in 3:
		var r:=2.7-k*.2
		var lo:=b.ring(c.x,k*.12,c.z,r,r,16,PI/16.)
		var hi:=b.ring(c.x,k*.12+.12,c.z,r,r,16,PI/16.)
		b.band(lo,hi,STONE.darkened(.04*k))
		b.cap(hi,STONE.lightened(.03*k))
	var base:=.36
	var radius:=2.2
	var rows:=[]
	for k in 8:
		var phi:=PI*.5*k/7.
		rows.append(b.ring(c.x,base+.15+2.05*sin(phi),c.z,radius*cos(phi)+.001,radius*cos(phi)+.001,20))
	b.band(b.ring(c.x,base,c.z,radius,radius,20),rows[0],STONE.darkened(.1))
	for k in 7:
		var top:PackedVector3Array=rows[k+1]
		var low:PackedVector3Array=rows[k]
		for i in 20:
			var j:=(i+1)%20
			var tint:=GLASS.lerp(Color("cbeae4"),k/7.).darkened(.05 if (i+k)%2 else 0.)
			_face(b,low[i],low[j],top[j],top[i],tint,(low[i]-c).normalized())
	for i in 20:
		for k in 7:
			b.pipe(rows[k][i],rows[k+1][i],.02,FRAME,4)
	for k in range(1,7):
		var ring:PackedVector3Array=rows[k]
		for i in 20:b.pipe(ring[i],ring[(i+1)%20],.016,FRAME,4)
	var crown:=c+Y*(base+2.2)
	b.pipe(crown,crown+Y*.24,.2,FRAME,10,.14)
	b.pipe(crown+Y*.24,crown+Y*.5,.04,Color("d6b45c"),6,.01)
	# The door: a stone portal and a steel wheel with the seed mark.
	var door:=c-X*(radius+.12)+Y*base
	b.box(door-X*.06,Vector3(.5,1.3,1.5),STONE.lightened(.05))
	b.box(door-X*.06+Y*1.3,Vector3(.6,.12,1.62),STONE)
	var face:=door-X*.32+Y*.62
	var wheel:=PackedVector3Array()
	for i in 18:
		var t:=TAU*i/18.
		wheel.append(face+Y*cos(t)*.48+Z*sin(t)*.48)
	for i in range(1,17):_face(b,wheel[0],wheel[i],wheel[i+1],wheel[0],Color("8f979b"),-X)
	for i in 4:
		var t:=PI*.25+i*PI*.5
		b.pipe(face,face+(Y*cos(t)+Z*sin(t))*.42-X*.02,.022,Color("c5ccd0"),4)
	_face(b,face-X*.01+Y*.16,face-X*.01+Z*.1,face-X*.01-Y*.16,face-X*.01-Z*.1,Color("d6b45c"),-X)
	# Clipped hedges ring the forecourt.
	for k in 14:
		var t:=PI*.62+k*PI*.13
		if absf(wrapf(t,-PI,PI))<.62 or absf(wrapf(t-PI,-PI,PI))<.42:continue
		var at:=c+Vector3(cos(t)*3.3,0.,sin(t)*3.)
		b.block(at+Y*.17,Vector3(.7,.34,.36),.05,LEAF[3],-t+PI*.5)

func _clinic(b:B,c:Vector3):
	_house(b,c,3.6,2.6,1.62,0.,Color("ecebe4"),3)
	var top:=c+Y*1.7
	b.box(top,Vector3(1.,.025,.32),Color("3f8a52"))
	b.box(top,Vector3(.32,.025,1.),Color("3f8a52"))
	_bed(b,c+Vector3(-2.3,0.,-1.6),.5,.3)

func _water_tower(b:B,c:Vector3):
	for k in 4:
		var foot:=c+Vector3(cos(k*PI*.5+PI*.25),0.,sin(k*PI*.5+PI*.25))*.72
		b.pipe(foot,c+Y*2.1+(foot-c)*.6,.05,Color("5c6b66"),6)
	b.pipe(c+Y*2.05,c+Y*2.95,.82,Color("e6e0cf"),20)
	b.pipe(c+Y*2.48,c+Y*2.66,.83,BANNER,20)
	var rim:=b.ring(c.x,2.95,c.z,.86,.86,20)
	for i in 20:b.triangle(rim[i],rim[(i+1)%20],c+Y*3.38,SLATE.darkened(.05*(i%2)))

func _glasshouse(b:B,c:Vector3,w:float,d:float):
	b.box(c,Vector3(w,.22,d),STONE.darkened(.05))
	b.box(c+Y*.22,Vector3(w-.04,.56,d-.04),GLASS.lerp(LEAF[1],.22))
	var ridge:=Y*1.2
	var e0:=c+Y*.78-X*(w*.5-.02)
	var e1:=c+Y*.78+X*(w*.5-.02)
	for side:float in [-1.,1.]:
		var s:=Z*side*(d*.5-.02)
		_face(b,e0+s,e1+s,e1+ridge-Y*.78,e0+ridge-Y*.78,GLASS.lerp(Color("d6efe9"),.35 if side>0. else .1),Z*side+Y)
	for end:float in [-1.,1.]:
		var p:=c+X*end*(w*.5-.02)
		b.triangle(p+Y*.78-Z*(d*.5-.02),p+Y*.78+Z*(d*.5-.02),p+Y*1.2,GLASS)
		b.triangle(p+Y*.78+Z*(d*.5-.02),p+Y*.78-Z*(d*.5-.02),p+Y*1.2,GLASS)
	var x0:=c.x-w*.5+.1
	var count:=int(w/.5)
	for k in count+1:
		var x:=x0+k*(w-.2)/count
		for side:float in [-1.,1.]:
			var low:=Vector3(x,.22,c.z+side*(d*.5-.01))
			b.pipe(low,low+Y*.56,.012,FRAME,4)
			b.pipe(low+Y*.56,Vector3(x,1.2,c.z),.012,FRAME,4)
	b.pipe(c+Y*1.2-X*w*.5,c+Y*1.2+X*w*.5,.022,FRAME,4)

func _market(b:B,c:Vector3,length:float):
	var count:=int(length/1.15)
	for k in count:
		var at:=c+X*(-length*.5+.58+k*1.15)
		b.box(at,Vector3(.92,.38,.55),Color("8b6a4c"))
		for s:Vector3 in [Vector3(-.44,0,-.25),Vector3(.44,0,-.25),Vector3(-.44,0,.25),Vector3(.44,0,.25)]:
			b.pipe(at+s,at+s+Y*(.82 if s.z<0. else .72),.018,Color("6b5441"),4)
		var main:Color=AWNING[k%AWNING.size()]
		for stripe in 6:
			var x0:=-.5+stripe/6.
			var x1:=-.5+(stripe+1)/6.
			var tint:=main if stripe%2 else Color("efe6d2")
			_face(b,at+Vector3(x0,.84,-.3),at+Vector3(x1,.84,-.3),at+Vector3(x1,.7,.42),at+Vector3(x0,.7,.42),tint,Y+Z*.3)
		for crate in 3:
			var spot:=at+Vector3(-.28+crate*.28,.38,.06)
			b.box(spot,Vector3(.22,.07,.18),Color("a7825a"))
			b.box(spot+Y*.07,Vector3(.18,.04,.14),PRODUCE[(k*3+crate)%PRODUCE.size()])

func _solar(b:B,c:Vector3,half:Vector2):
	var z:=c.z-half.y+.4
	while z<c.z+half.y-.2:
		var x:=c.x-half.x+.3
		while x<c.x+half.x-.3:
			var lo:=Vector3(x,.3,z+.28)
			var hi:=Vector3(x,.58,z-.2)
			_face(b,lo,lo+X*.86,hi+X*.86,hi,PANEL,Z+Y)
			var lift:=(Z+Y).normalized()*.004
			for t:float in [.34,.67]:
				var a:=lo.lerp(hi,t)+lift
				_face(b,a,a+X*.86,a+X*.86+(hi-lo)*.03,a+(hi-lo)*.03,PANEL.lightened(.3),Z+Y)
			for t:float in [.29,.57]:
				var a:=lo+X*(.86*t)+lift
				_face(b,a,a+X*.012,a+X*.012+(hi-lo),a+(hi-lo),PANEL.lightened(.3),Z+Y)
			b.box(Vector3(x+.43,0.,z),Vector3(.05,.34,.05),Color("6b6f72"))
			x+=.92
		z+=1.05

func _turbine(b:B,c:Vector3):
	b.box(c,Vector3(.5,.12,.5),STONE.darkened(.05))
	b.pipe(c,c+Y*4.1,.13,Color("ece9e1"),10,.075)
	var hub:=c+Y*4.16
	b.block(hub+X*.08,Vector3(.46,.2,.2),.04,Color("e3dfd5"))
	var rotor:=B.new()
	rotor.pipe(-X*.08,-X*.26,.08,Color("e9e5dc"),8,.02)
	for k in 3:
		var t:=k*TAU/3.
		var tip:=(Y*cos(t)+Z*sin(t))*1.72
		rotor.beam(-X*.12,tip-X*.12,.13,.03,Color("f1eee7"))
	var mesh:=rotor.finish("Rotor")
	mesh.position=hub-X*.12
	add_child(mesh)
	rotors.append(mesh)

# --- Homes ----------------------------------------------------------------

# Rendered houses: plinth, string courses, windows with sills on every face,
# shutters on the street side, then one of a flat garden roof, a solar roof
# or a tiled pitched roof.
func _house(b:B,c:Vector3,w:float,d:float,h:float,yaw:float,wall:Color,roof:int):
	var ax:=X.rotated(Y,yaw)
	var az:=Z.rotated(Y,yaw)
	b.box(c,Vector3(w+.06,.16,d+.06),wall.darkened(.28),yaw)
	b.box(c,Vector3(w,h,d),wall,yaw)
	var floors:=maxi(1,int((h-.1)/.6))
	for f in floors:
		var y:=.36+f*(h-.3)/floors
		if f:b.box(c+Y*(y-.2),Vector3(w+.03,.03,d+.03),wall.lightened(.1),yaw)
		for face in 4:
			var out:Vector3=[az,-az,ax,-ax][face]
			var along:Vector3=[ax,ax,az,az][face]
			var span:float=w if face<2 else d
			var depth:float=d if face<2 else w
			var count:=maxi(1,int((span-.25)/.46))
			for k in count:
				var t:=((k+.5)/count-.5)*(span-.3)
				var at:=c+out*(depth*.5+.006)+along*t+Y*y
				_face(b,at-along*.1-Y*.13,at+along*.1-Y*.13,at+along*.1+Y*.13,at-along*.1+Y*.13,WINDOW,out)
				_face(b,at-along*.13-Y*.17,at+along*.13-Y*.17,at+along*.13-Y*.135,at-along*.13-Y*.135,wall.lightened(.16),out)
				if face==0 and (k+f)%2==0:
					var tone:Color=SHUTTER[(k+f*2)%SHUTTER.size()]
					for s:float in [-1.,1.]:
						var e:=at+along*s*.16+out*.002
						_face(b,e-along*.05-Y*.13,e+along*.05-Y*.13,e+along*.05+Y*.13,e-along*.05+Y*.13,tone,out)
	var top:=c+Y*h
	match roof:
		0:
			b.box(top,Vector3(w,.08,d),wall.lightened(.06),yaw)
			b.box(top+Y*.08,Vector3(w-.3,.05,d-.3),Color("6f8c46"),yaw)
			for k in int(w*d*1.6):
				var at:=top+Y*.12+ax*rng.randf_range(-w*.4,w*.4)+az*rng.randf_range(-d*.4,d*.4)
				_blob(b,at,rng.randf_range(.1,.17),rng.randf_range(.08,.14),LEAF[rng.randi_range(0,4)])
		1:
			b.box(top,Vector3(w,.08,d),Color("a4a39d"),yaw)
			var rows:=maxi(1,int((d-.3)/.5))
			for r in rows:
				var z:=-d*.5+.3+r*(d-.5)/maxf(1,rows-1) if rows>1 else 0.
				var base:=top+Y*.1+az*z
				var lo:=base+az*.17
				var hi:=base-az*.17+Y*.14
				_face(b,lo-ax*(w*.5-.2),lo+ax*(w*.5-.2),hi+ax*(w*.5-.2),hi-ax*(w*.5-.2),PANEL,az+Y)
		3:
			b.box(top,Vector3(w,.08,d),wall.lightened(.04),yaw)
			b.box(top+Y*.08,Vector3(w-.08,.06,d-.08),wall.darkened(.06),yaw)
			b.box(top+Y*.08,Vector3(w-.2,.065,d-.2),Color("c9c6bd"),yaw)
		_:
			var rise:=minf(w,d)*.34
			var ridge_long:=w>=d
			var long_axis:=ax if ridge_long else az
			var short_axis:=az if ridge_long else ax
			var half_long:=(w if ridge_long else d)*.5+.06
			var half_short:=(d if ridge_long else w)*.5+.08
			for side:float in [-1.,1.]:
				var eave:=top+short_axis*side*half_short-Y*.04
				var crest:=top+Y*rise
				for k in 4:
					var a:=eave.lerp(crest,k/4.)
					var e:=eave.lerp(crest,(k+1)/4.)
					var tone:=TERRACOTTA.darkened((.08 if side<0. else 0.)+(.06 if k%2 else 0.))
					_face(b,a-long_axis*half_long,a+long_axis*half_long,e+long_axis*half_long,e-long_axis*half_long,tone,short_axis*side+Y)
			for end:float in [-1.,1.]:
				var p:=top+long_axis*end*(half_long-.06)
				_face(b,p-short_axis*(half_short-.08),p+short_axis*(half_short-.08),p+Y*rise,p+Y*rise,wall,long_axis*end)
			b.box(top+Y*rise-Y*.03,Vector3(w+.12 if ridge_long else .1,.06,.1 if ridge_long else d+.12),TERRACOTTA.darkened(.25),yaw)

func _blob(b:B,c:Vector3,r:float,h:float,col:Color):
	var low:=b.ring(c.x,c.y,c.z,r*.8,r*.8,7)
	var mid:=b.ring(c.x,c.y+h*.45,c.z,r,r,7,.3)
	var high:=b.ring(c.x,c.y+h*.85,c.z,r*.62,r*.62,7,.6)
	b.band(low,mid,col.darkened(.2))
	b.band(mid,high,col)
	b.cap(high,col.lightened(.1))

func _tree(b:B,c:Vector3):
	var kind:=rng.randi_range(0,9)
	if kind==0:
		# Cypress
		b.pipe(c,c+Y*.3,.05,BARK,5)
		var rings:=[]
		for k in 6:
			var t:=k/5.
			var r:=.32*sin(PI*minf(1.,.18+t*.82))*(1.-t*.55)
			rings.append(b.ring(c.x,.25+t*1.9,c.z,r+.01,r+.01,8,k*.4))
		for k in 5:b.band(rings[k],rings[k+1],LEAF[3].lightened(.05*k))
		b.cap(rings[5],LEAF[2])
		return
	var size:=rng.randf_range(.56,.8)
	var height:=rng.randf_range(.8,1.08)
	b.pipe(c,c+Y*height,.055,BARK,6,.04)
	var crown:Color=BLOSSOM[rng.randi_range(0,2)] if kind==1 else LEAF[rng.randi_range(0,4)]
	for k in 3:
		var off:=Vector3(rng.randf_range(-.22,.22),rng.randf_range(0.,.2),rng.randf_range(-.18,.18))*size*1.6
		var r:=size*rng.randf_range(.62,.85)
		_canopy(b,c+Y*(height-.05)+off,r,r*rng.randf_range(.8,1.),crown.darkened(rng.randf_range(-.05,.12)))

func _canopy(b:B,c:Vector3,r:float,h:float,col:Color):
	var rows:=[]
	for k in 5:
		var phi:=-.55+k*(PI*.5+.55)/4.
		var rad:=r*cos(phi)*(1.+rng.randf_range(-.06,.06))
		rows.append(b.ring(c.x,c.y+h*(sin(phi)+.55),c.z,rad+.01,rad+.01,9,k*.35))
	b.cap(rows[0],col.darkened(.35))
	for k in 4:b.band(rows[k],rows[k+1],col.darkened(.22-.1*k))
	b.cap(rows[4],col.lightened(.12))

func _quarter(b:B,c:Vector3,half:Vector2):
	_face(b,Vector3(c.x-half.x+.4,.006,c.z-.35),Vector3(c.x+half.x-.4,.006,c.z-.35),Vector3(c.x+half.x-.4,.006,c.z+.35),Vector3(c.x-half.x+.4,.006,c.z+.35),PAVING)
	for row:float in [-1.,1.]:
		var x:=c.x-half.x+.45
		var k:=0
		while x<c.x+half.x-1.6:
			var w:=rng.randf_range(1.9,2.6)
			var at:=Vector3(x+w*.5,0.,c.z+row*1.55)
			_house(b,at,w,1.75,rng.randf_range(1.45,2.2),0.,WALLS[rng.randi_range(0,WALLS.size()-1)],[1,2,0,2,1][k%5])
			# Garden plot toward the lane, with a low fence.
			var front:=at.z-row*1.08
			_bed(b,Vector3(at.x-.35,0.,front),.32,.16)
			b.box(Vector3(at.x,0.,at.z-row*.98),Vector3(w,.12,.03),Color("e9e4d8"))
			x+=w+rng.randf_range(.2,.4)
			k+=1
	for k in 4:
		_tree(b,Vector3(c.x-half.x+1.2+k*2.4,0.,c.z+rng.randf_range(-.15,.15)))

func _homes(b:B):
	# Canal terraces to the north, a quieter street to the south and the
	# east town behind the vault. All stand beyond the play edge.
	var x:=-11.6
	while x<8.4:
		var w:=rng.randf_range(2.2,3.6)
		_house(b,Vector3(x+w*.5,0.,-13.4-rng.randf_range(0.,.3)),w,2.3,rng.randf_range(2.,3.2),0.,WALLS[rng.randi_range(0,WALLS.size()-1)],rng.randi_range(0,2))
		x+=w+rng.randf_range(.25,.55)
	x=-11.6
	while x<8.6:
		var w:=rng.randf_range(2.,3.2)
		_house(b,Vector3(x+w*.5,0.,14.3+rng.randf_range(0.,.4)),w,2.,rng.randf_range(1.4,2.),0.,WALLS[rng.randi_range(0,WALLS.size()-1)],rng.randi_range(0,2))
		x+=w+rng.randf_range(.35,.7)
	for spot:Vector2 in [Vector2(27.2,-3.4),Vector2(27.6,1.6),Vector2(27.,6.4),Vector2(26.6,-8.6),Vector2(21.,12.8),Vector2(15.6,12.9),Vector2(12.4,-12.6),Vector2(19.2,-12.8),Vector2(24.8,-12.6)]:
		_house(b,Vector3(spot.x,0.,spot.y),rng.randf_range(2.4,3.4),rng.randf_range(2.,2.6),rng.randf_range(1.6,2.8),0.,WALLS[rng.randi_range(0,WALLS.size()-1)],rng.randi_range(0,2))
	# Street trees along the terraces.
	for k in 16:
		_tree(b,Vector3(-11.+k*1.32+rng.randf_range(-.2,.2),0.,-11.85+rng.randf_range(-.1,.1)))

# --- The ash flats ----------------------------------------------------------

func _wreck(b:B,c:Vector3,yaw:float):
	var rust:=Color("7a4a33").lerp(Color("5d5149"),rng.randf())
	var ax:=X.rotated(Y,-yaw)
	b.box(c+Y*.12,Vector3(1.62,.32,.78),rust,-yaw)
	b.box(c+Y*.44-ax*.1,Vector3(.8,.26,.68),rust.darkened(.12),-yaw)
	for s:float in [-1.,1.]:
		var side:=Z.rotated(Y,-yaw)*s*.345
		b.box(c+Y*.48-ax*.1+side,Vector3(.66,.14,.012),Color("1f1d1c"),-yaw)
	for k in 4:
		var w:=c+ax*(.52 if k<2 else -.52)+Z.rotated(Y,-yaw)*(.4 if k%2 else -.4)
		b.pipe(w+Y*.02,w+Y*.06,.15,Color("252220"),8)
	_scorch(b,c,1.3)

func _barricade(b:B,c:Vector3):
	for k in 5:
		var z:=c.z-1.4+k*.7
		var at:=Vector3(c.x,0.,z)
		b.beam(at+Vector3(-.4,0,-.3),at+Vector3(.35,.62,.28),.08,.08,Color("5b4532"))
		b.beam(at+Vector3(.4,0,-.3),at+Vector3(-.35,.62,.28),.08,.08,Color("4f3c2c"))
		b.beam(at+Vector3(-.5,.3,0),at+Vector3(.5,.3,0),.07,.07,Color("6b5038"))
	for k in 3:
		var p:=c+Vector3(rng.randf_range(-.6,.6),0.,rng.randf_range(-1.6,1.6))
		b.pipe(p,p+Y*.24,.09,Color("7d3f2c"),10)
	for k in 4:
		var p:=c+Vector3(.75,k*.06,rng.randf_range(-.2,.2))
		b.pipe(p,p+Y*.055,.15,Color("262321"),12)
	_scorch(b,c,2.)

func _scorch(b:B,c:Vector3,r:float):
	var ring:=PackedVector3Array()
	for i in 14:
		var t:=TAU*i/14.
		var k:=r*.62*rng.randf_range(.6,1.)
		ring.append(Vector3(c.x+cos(t)*k,.004,c.z+sin(t)*k*.85))
	var burn:=SCORCH.lerp(ASH,.35)
	for i in 14:
		b.triangle(c+Y*.005,ring[(i+1)%14],ring[i],burn)
		b.colors[-1]=Color(ASH,0.)
		b.colors[-2]=Color(ASH,0.)

func _flats(b:B):
	# Dead trees, stone and abandoned cars on the raiders' side.
	for k in 26:
		var at:=Vector2(rng.randf_range(-34.,-13.8),rng.randf_range(-19.,19.))
		if _distance(at,[Reg.NORTH,Reg.SOUTH])<2.4:continue
		var p:=Vector3(at.x,0.,at.y)
		match k%3:
			0:Dressing._snag(b,rng,p,rng.randf_range(1.,1.6),rng.randf_range(-PI,PI),false)
			1:
				for s in rng.randi_range(2,4):
					var size:=rng.randf_range(.18,.42)
					var q:=p+Vector3(rng.randf_range(-.6,.6),0.,rng.randf_range(-.5,.5))
					stones.stone(b,q-Y*.05,size,size*.8,size*rng.randf_range(.6,1.),rng.randf_range(-PI,PI),Color("5e4a3b"),Color("8a7058"),Color("a88c6c"))
			_:
				if absf(at.y)<11.:_wreck(b,p,rng.randf_range(-PI,PI))
	# A raider camp beyond the western ridge.
	for spot:Vector2 in [Vector2(-31.,-1.6),Vector2(-32.4,1.4),Vector2(-30.2,3.2)]:
		var c:=Vector3(spot.x,0.,spot.y)
		var ridge:=c+Y*.7
		for side:float in [-1.,1.]:
			_face(b,c+Vector3(-.6,0,side*.55),c+Vector3(.6,0,side*.55),ridge+X*.6,ridge-X*.6,Color("5d5345").darkened(.1 if side>0. else 0.),Z*side+Y)
		_scorch(b,c+Vector3(1.4,0,.3),.7)
	for spot:Vector2 in [Vector2(-28.6,.2),Vector2(-29.4,-4.)]:
		var c:=Vector3(spot.x,0.,spot.y)
		b.pipe(c,c+Y*1.6,.05,Color("4a3a2c"),5)
		b.pipe(c+Y*1.3-X*.4,c+Y*1.3+X*.4,.03,Color("4a3a2c"),5)
		b.pipe(c+Y*1.6,c+Y*1.75,.1,Color("8f8a80"),6)
