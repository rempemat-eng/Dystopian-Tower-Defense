extends Node3D
## Salt Exchange. The saline bed sits below the simulation plane. Only the
## road and the eleven piles come up to tyre and foundation height.
const Wear := preload("res://src/asphalt.gd")
const MapDef := preload("res://src/map.gd")
const Batch := preload("res://src/fieldworks.gd")
const Signs := preload("res://src/soft_ground.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const BED := -.845
const INK := Color("21262e")
const BLUE := Color("354d5b")
const STEEL := Color("60666c")
const TEAL := Color("376e70")
const WATER := Color("75bfac")
const CAP := Color("ddd3b4")
const CAST := Color("aa9e8d")
const RUST := Color("824334")
const RED := Color("a75036")
const GOLD := Color("db9c40")
const PLUM := Color("644146")
const TIE := Color("684a44")
const FROST := Color("ddcebd")
var map: MapDef
var b:=Batch.new()
var sunlit:=Batch.new()
var rng:=RandomNumberGenerator.new()
var pans: Array[Vector3]=[]
var numbers: Array[MeshInstance3D]=[]
var plaques: Array[MeshInstance3D]=[]
var halite: Color
var brine: Color
var iron: Color

func _init(layout:MapDef):
	map=layout
	halite=map.palette.halite
	brine=map.palette.brine
	iron=map.palette.iron

func light(sun:DirectionalLight3D,camera:Camera3D):
	sun.position=Vector3(-15.,8.4,-8.5)
	sun.look_at(Vector3.ZERO)
	sun.light_color=Color("f7d7ab")
	sun.light_energy=1.
	camera.environment.ambient_light_color=Color("cbd6e5")
	camera.environment.ambient_light_energy=.54

const Freight:=preload("res://src/freight.gd")
var freight:Freight
var fixed_surface:MeshInstance3D

func _ready():
	rng.seed=138
	_salt_bed()
	_pans()
	_extraction()
	_causeway()
	# Three successive freight crossings leave parallel scars where brakes lock.
	var skids := [55,135,280,316]
	for i in map.equipment.crossings: skids.append(i-14)
	preload("res://src/asphalt.gd").new(true).lay(b,map.road,.036,Color("918575"),CAST,671,skids)
	freight=Freight.new(map,b)
	add_child(freight)
	for i in map.sites.size():
		_foundation(i,_at(map.sites[i]))
	_yard()
	fixed_surface=b.finish("SaltAndIron")
	add_child(fixed_surface)
	add_child(sunlit.finish("Reflections",true))
	add_child(Signs.new(map))
	b=null
	sunlit=null
	_drift()
	set_quality(2)
	advance(0.)

static func _at(p:Vector2,h:=0.) -> Vector3:
	return Vector3(p.x,h,p.y)

# Each plate is clipped by its neighbours. A narrow pale crust grows along
# the exposed edge and a few split lines cross the larger drying cells.
static func _clip(shape:PackedVector2Array,center:Vector2,other:Vector2) -> PackedVector2Array:
	var dir:=other-center
	var middle:=(center+other)*.5
	var result:=PackedVector2Array()
	var a:=shape[-1]
	var prev:=(a-middle).dot(dir)
	for point in shape:
		var side:=(point-middle).dot(dir)
		if (side>0)!=(prev>0):
			result.append(a.lerp(point,prev/(prev-side)))
		if side<=0: result.append(point)
		prev=side
		a=point
	return result

func _salt_bed():
	var grit:=FastNoiseLite.new()
	grit.seed=172
	grit.frequency=.071
	grit.fractal_octaves=2
	b.box(Vector3(0,BED-.073,0),Vector3(68,.12,52),Color("987767"))
	var seeds:={}
	for row in range(-12,13):
		for col in range(-16,17):
			var p:=Vector2(col+rng.randf_range(-.38,.38),row+rng.randf_range(-.40,.4))
			seeds[Vector2i(col,row)]=p*2.31
	for row in range(-10,11):
		for col in range(-14,15):
			var key:=Vector2i(col,row)
			var p:Vector2=seeds[key]
			var edge:=PackedVector2Array([p+Vector2(-3,-3),p+Vector2(3,-3),p+Vector2(3,3),p+Vector2(-3,3)])
			for i in range(-2,3):
				for j in range(-2,3):
					if i or j: edge=_clip(edge,p,seeds[key+Vector2i(i,j)])
			var n:=grit.get_noise_2dv(p)
			var level:=BED+.006*n
			var tint:=Color("bca38e").lerp(FROST,clampf(.48+.57*n+rng.randf_range(-.123,.123),.02,1.))
			var rim:=PackedVector3Array()
			var inside:=PackedVector3Array()
			var crack:=rng.randf_range(.002,.018)
			for v in edge:
				var outer:=_at(v.lerp(p,crack),level)
				if not rim.is_empty() and rim[-1].distance_to(outer)<.004: continue
				rim.append(outer)
				inside.append(_at(v.lerp(p,crack+.061),level+.014))
			if rim[-1].distance_to(rim[0])<.004:
				rim.resize(rim.size()-1)
				inside.resize(inside.size()-1)
			for i in rim.size():
				var j:=(i+1)%rim.size()
				b.quad(rim[i],rim[j],inside[j],inside[i],tint.lerp(halite,.45))
				b.triangle(inside[i],inside[j],_at(p,level+.009),tint)
			if rng.randf()<.26:
				b.triangle(inside[0],inside[0].lerp(inside[1],.071),_at(p,level+.021),tint.darkened(.075))

# Flat wind-scoured pans have straight levees and salt scallops on their
# leeward banks. The sun catches the western rim and picks out bubbles.
func _pan(x:float,z:float,w:float,h:float,yaw:float,color:Color):
	color=color.lerp(Color("a67170"),.69).lerp(TIE,.119)
	var p:=Vector3(x,BED+.052,z)
	var axis:=X.rotated(Y,yaw)
	var crosswise:=Z.rotated(Y,yaw)
	var grid:=b.rim(p,w,h,.184,yaw)
	# Some of the pans share an old straight berm. Others taper toward
	# an outlet, with a blistered crust along the unreinforced edge.
	grid[0]+=axis*.416
	grid[7]+=crosswise*.507
	grid[4]-=axis*rng.randf_range(.109,.673)
	grid[3]-=crosswise*rng.randf_range(.072,.397)
	var edge:=PackedVector3Array()
	var seed:=rng.randf_range(-3.,4.)
	for i in grid.size():
		var a:=grid[i]
		var q:=grid[(i+1)%grid.size()]
		var count:=ceili(a.distance_to(q)/.42)
		var out:=(q-a).normalized().cross(Y)
		for j in count:
			var at:=a.lerp(q,float(j)/count)
			var displacement:=.119*sin(at.x*1.22+at.z*.87+seed)+.094*cos(at.z*.94+at.x*.72)
			var shift:=displacement+rng.randf_range(-.085,.085)
			at+=out*shift*(1. if i==0 or i==6 else .37)
			edge.append(at)
	for row in [[.09,.09,Color("996f63")],[.17,.15,FROST],[.25,.13,Color("cba793")],
			[.34,.031,color.darkened(.21)],[.49,.033,color.lightened(.12)]]:
		var mid:Vector3=p+Y*row[1]
		var section:=PackedVector3Array()
		for point in edge:
			var ray:=point-p
			var k:float=1.-(.09+.045*row[0])/maxf(1.,ray.length())
			section.append(mid+(axis*ray.dot(axis)+crosswise*ray.dot(crosswise))*k)
		b.band(edge,section,row[2])
		edge=section
	for i in edge.size():
		var q:=edge[(i+1)%edge.size()]
		b.triangle(edge[i],q,p+Y*.033,color)
		for k in 2:
			var at:=edge[(i+k)%edge.size()]
			var amt:=.21+.13*cos(at.z*2.33+at.x*.66)
			b.colors[k-3]=color.lerp(FROST if (at-p).dot(axis)<0 else PLUM,amt)
		b.colors[-1]=color.lightened(.09)
		var length:=edge[i].distance_to(q)
		var steps:=ceili(length/.21)
		for j in steps:
			var t:=edge[i].lerp(q,j/float(steps))
			var u:=edge[i].direction_to(q)
			var normal:=u.cross(Y)
			var a:=t+Y*.017-normal*.014
			b.triangle(a,a+u*rng.randf_range(.09,.34),a+normal*rng.randf_range(.03,.21),color.lightened(.41))
	for i in ceili(w*h*3.5):
		var a:=p+Y*(.047+i*.00016)+axis*rng.randf_range(.72-w,w-.9)+crosswise*rng.randf_range(.72-h,h-.72)
		var length:=rng.randf_range(.11,.81)
		b.line(a-X*.052,a+X*length,.041+rng.randf()*.024,color.lightened(.19 if i%4 else .54))
		if i%5==0: pans.append(a+Y*.069)
	for j in 11:
		var k:=rng.randf_range(-.6,.6)
		var a:=p+Y*(.049+j*.001)+axis*(.85-w)+crosswise*(h-1.)*k
		sunlit.line(a,a+X*rng.randf_range(.15,1.03),.064,Color("ecd5ae69"))
	sunlit.pool(p+Y*.091-axis*(w-1.),Vector2(1.61,h*.82),Color("ebb78632"))

func _pans():
	_pan(-25.6,-12.6,4.83,3.56,.023,Color("c55877"))
	_pan(-25.45,-1.96,4.07,3.49,.038,Color("e57a86"))
	_pan(-16.6,-2.52,3.86,2.73,.017,Color("d26e7b"))
	_pan(-4.96,-11.42,3.33,2.61,-.042,Color("d15a78"))
	_pan(-22.38,8.29,7.98,3.64,-.033,Color("ce557d"))
	_pan(-16.4,18.3,13.33,3.22,.009,Color("e6797c"))
	_pan(-6.71,10.41,4.93,1.724,-.022,Color("e47c8c"))
	_pan(5.27,-11.64,3.62,2.69,-.058,Color("e98688"))
	_pan(15.37,-11.37,5.804,2.83,-.006,Color("d05a79"))
	_pan(25.57,-11.238,4.054,3.011,.023,Color("c75978"))
	_pan(24.15,-1.887,5.31,5.948,.016,Color("d46c84"))
	_pan(8.23,2.617,3.41,2.34,-.051,Color("e67d80"))
	_pan(7.58,10.415,5.944,1.823,.015,Color("d46283"))
	_pan(11.02,18.4,8.617,3.712,.023,Color("b44570"))
	_pan(24.64,18.1,4.419,3.671,-.018,Color("c4577a"))

# The blacktop is poured above the brine. The worn red lip, concrete
# abutments and striped joints show its depth even without cast shadows.
func _causeway():
	var previous: Array[Vector3]=[]
	var prev:=Vector3.ZERO
	var prev_n:=Vector3.ZERO
	var paint:=[INK,STEEL,iron,CAST,RUST,CAP,Color("454141"),Color("363536"),Color("3e3b39")]
	var next_joint:=.6
	for i in map.road.size():
		var p:=_at(map.road[i])
		var n:=Signs.edge(i,map.road)
		var d:=Y.cross(n)
		var row: Array[Vector3]=[]
		for layer in [[1.061,-.811],[1.061,-.47],[1.17,-.387],[1.17,-.18],[1.17,-.02],
				[1.046,.024],[.979,.024],[.734,.024],[.448,.024],[0.,.024],
				[-.448,.024],[-.734,.024],[-.979,.024],[-1.046,.024],[-1.17,-.02],
				[-1.17,-.18],[-1.17,-.387],[-1.061,-.47],[-1.061,-.811]]:
			var jitter:=rng.randf_range(-.024,.024) if absf(layer[0])>.917 else 0.
			row.append(p+n*(layer[0]+jitter)+Y*layer[1])
		if i:
			for j in 18:
				var tint:Color=paint[mini(j,17-j)]
				if j in [4,13] and i%7<=2: tint=CAP
				if j in [5,12] and i%11==2: tint=STEEL
				if j in [6,7,10,11]: tint=tint.darkened(.072*cos(i*.91+j*.89))
				Wear.panel(b,previous[j+1],row[j+1],row[j],previous[j],tint)
			var a:=prev+Y*.033
			var q:=p+Y*.033
			if fmod(map.distances[i],1.48)<.71 and i%38!=6:
				Wear.stripe(b,a,q,.083,Color("cfad76"))
			for side in [-1.,1.]:
				var width:=rng.randf_range(.31,.721)
				var chip:Vector3=q+n*side*width
				b.line(chip,chip-d*rng.randf_range(.06,.24),.033,STEEL if i%3 else INK)
				Wear.stripe(b,a+prev_n*.951*side,q+n*.951*side,.036,CAST)
			if map.distances[i]>next_joint:
				next_joint=map.distances[i]+rng.randf_range(3.84,5.26)
				b.line(q-n*1.042,q+n*1.042,.073,INK)
				for side in [-1.,1.]:
					var foot:Vector3=p+n*1.16*side
					b.beam(foot-Y*.819,foot-Y*.022,.31,.28,STEEL)
					b.beam(foot-Y*.15,foot+Y*.07,.306,.291,INK)
					b.beam(foot+Y*.067,foot+Y*.136,.239,.258,GOLD)
		prev=p
		prev_n=n
		previous=row
	for i in [13,15,17,113,119,276,281,413,415,417]:
		var p:=_at(map.road[i],.051)
		var n:=Signs.edge(i,map.road)
		for side in [-1,1]:
			Wear.stripe(b,p,p+n*side*.558-Y.cross(n)*.37,.119,GOLD)
	var exit:=_at(map.road[-1],.05)
	var out:=Signs.edge(map.road.size()-1,map.road)
	for row in 2:
		for j in 10:
			var q:=exit-Y.cross(out)*(1.24+.196*row)+out*.2*(j-5.)
			b.line(q,q+out*.20,.199,CAP if (j+row)%2 else INK)

# Stencil strokes are laid into the pile before the socket is filled.
# The same mark repeats on the small lip below a commissioned tower.
const STENCILS := [
	[[1.,2.,2.,1.,2.,7.],[.5,7.,3.5,7.]],
	[[.35,2.1,1.,1.,3.1,1.,3.75,1.8,3.75,2.98,.32,6.35,.32,7.,3.95,7.]],
	[[.26,1.,3.68,1.,3.68,2.,2.17,3.9,3.05,3.9,3.71,4.53,3.71,6.38,3.,7.,.95,7.,.17,6.23]],
	[[2.44,1.,.17,4.2,.17,5.22,4.1,5.22],[3.1,2.67,3.1,7.32]],
	[[3.99,1.,.58,1.,.58,3.76,2.8,3.76,3.67,4.47,3.67,6.26,2.94,7.,1.,7.,.2,6.23]],
	[[3.5,1.,1.45,1.,.38,2.11,.38,6.09,1.24,7.,2.95,7.,3.72,6.13,3.72,4.59,2.92,3.8,.38,3.8]],
	[[.17,2.,.17,1.,3.79,1.,3.79,1.97,1.19,7.19]],
	[[1.,1.,3.,1.,3.7,1.7,3.7,3.,.3,5.,.3,6.3,1.,7.,3.,7.,3.7,6.3,3.7,5.,.3,3.,.3,1.7,1.,1.]],
	[[.8,7.,2.6,7.,3.7,5.6,3.7,1.8,2.8,1.,1.,1.,.3,1.8,.3,3.4,1.,4.1,3.7,4.1]],
	[[-1.,2.,0.,1.,0.,7.],[2.4,1.,4.7,1.,5.3,2.,5.3,6.,4.7,7.,2.4,7.,1.8,6.,1.8,2.,2.4,1.]],
	[[-1.,2.,0.,1.,0.,7.],[3.,2.,4.,1.,4.,7.]]
]

func _digits(batch:Batch,i:int,p:Vector3,down:Vector3,unit:float,paint:Color):
	if i>=9:unit*=.84
	var normal:=down.cross(X).normalized()
	for stroke in STENCILS[i]:
		var prev:=Vector3.ZERO
		for k in range(0,stroke.size(),2):
			var point:Vector3=p+X*(stroke[k]-2.)*unit+down*(stroke[k+1]-4.)*unit
			if k:
				var along:=prev.direction_to(point)
				var offset:=along.cross(normal)*unit*.525
				var a:=prev-along*unit*.295
				var end:=point+along*unit*.295
				batch.quad(a-offset,end-offset,end+offset,a+offset,paint)
			prev=point

func _foundation(i:int,p:Vector3):
	# Timber piled docks on a cast footing. Keep the top at the existing
	# placement height, and angle the starter dock away from the bend.
	var yaw:=.121 if i==0 else b.wear.randf_range(-.064,.072)
	var across:=X.rotated(Y,yaw)
	var along:=Z.rotated(Y,yaw)
	var concrete:=Color("8a8074")
	var rail:=Color("504b43")
	b.block(p-Y*.611,Vector3(1.924,.53,1.823),.23,concrete,yaw)
	for s in [-1.,1.]:
		var foot:Vector3=p+across*.881*s
		b.beam(foot-along*1.072-Y*.362,foot+along*1.073-Y*.362,.219,.214,TIE)
		for t in [-1.,1.]:
			var pile:Vector3=foot+along*.857*t
			b.block(pile-Y*.578,Vector3(.241,.727,.252),.031,rail,yaw)
			b.block(pile-Y*.491,Vector3(.258,.073,.267),.031,STEEL,yaw)
	b.block(p-Y*.251,Vector3(2.183,.221,2.124),.11,INK,yaw)
	for j in 9:
		var mid:=p+along*(j-4)*.233-Y*.148
		var width:=1.16+b.wear.randf_range(-.048,.057)
		var plank:=TIE.lerp(CAST,b.wear.randf_range(.16,.61))
		b.beam(mid-across*width,mid+across*width,.226,.116,plank)
		for s in [-1.,1.]:
			var end:Vector3=mid+across*(width-.035)*s+Y*.061
			var cut:Vector3=end-across*s*b.wear.randf_range(.14,.36)
			b.triangle(end-along*.026,end+along*.013,cut,rail)
			if j%3==1: b.pipe(end-across*.109*s,end-across*.109*s+Y*.018,.039,STEEL,6)
	# Rubbed steel shoe flush with the deck. Only the exposed corners
	# carry survey paint, some lost under salt and passing pallet runners.
	b.block(p-Y*.094,Vector3(1.772,.08,1.818),.19,BLUE.lerp(INK,.39),yaw)
	for s in [-1.,1.]:
		var strike:Vector3=p+along*.996*s-Y*.078
		b.beam(strike-across*.892,strike+across*.887,.084,.038,rail)
		var q:Vector3=p+(across+along)*(.715*s)-Y*.049
		Wear.stripe(b,q,q-along*.34*s,.076,Color("d6ab67"))
		Wear.stripe(b,q,q-across*.296*s,.073,Color("d6ab67"))
		b.triangle(q+along*.052,q-across*.143*s,q-along*.08,RUST)
	var paint:=Batch.new()
	_digits(paint,i,p-Y*.041,Z*1.16,.112,CAP)
	var number:=paint.finish("Stencil%d"%(i+1))
	add_child(number)
	numbers.append(number)
	var tag:=Batch.new()
	# The western curve runs tight against the starter pile. Turn its
	# plate a little clockwise to clear the raised kerb.
	var lip:=p+(X*.691+Z*1.067 if i==0 else Z*1.261)+Y*.042
	var face:=Signs.FACE
	var rise:=Signs.RISE
	tag.block(lip-Y*.246,Vector3(.516,.26,.367),.056,INK)
	tag.quad(lip-X*.293+rise*.239,lip+X*.293+rise*.239,lip+X*.293-rise*.239,lip-X*.293-rise*.239,INK)
	_digits(tag,i,lip+face*.015,-rise,.052,CAP)
	var plaque:=tag.finish("Plate%d"%(i+1))
	plaque.hide()
	add_child(plaque)
	plaques.append(plaque)

# Once a plinth covers the paint, show only its small identification
# plate. Re-evaluate from the tower list on sale, replay or save restore.
func occupancy(towers:Array):
	for i in numbers.size():
		var occupied:=false
		for t in towers:
			if map.sites[i].distance_squared_to(Vector2(t.x,t.z))<.01:
				occupied=true
				break
		if plaques[i].visible!=occupied:
			plaques[i].visible=occupied
			numbers[i].visible=not occupied

# Raised freight lines and a turnout by the loading gantry. Separate the
# little paddle from the broad yellow facing plates on road soft spots.
func _track(path:Array):
	var old:Vector3
	var prev_n:Vector3
	for i in path.size():
		var p:=_at(path[i],BED+.107)
		var n:=_at(path[mini(i+1,path.size()-1)]-path[maxi(0,i-1)]).normalized().cross(Y)
		if i:
			var d:=old.direction_to(p)
			var count:=ceili(old.distance_to(p)/.494)
			var shoulder:=n*.781
			b.quad(old-prev_n*.781,p-shoulder,p+shoulder,old+prev_n*.781,Color("736c69"))
			for j in count:
				var t:=float(j)/count
				var q:=old.lerp(p,t)+Y*.045
				var normal:=prev_n.lerp(n,t).normalized()
				# The back and bottom of each sleeper are buried in ballast.
				var left:=q-normal*.661+Y*.058
				var right:=q+normal*.661+Y*.058
				var lip:=normal.cross(Y)*.084
				if lip.z<0.: lip=-lip
				b.line(left,right,.169,TIE if j%4 else PLUM)
				b.quad(left+lip,right+lip,right+lip-Y*.094,left+lip-Y*.094,iron)
				for end in [left,right]:
					b.quad(end-lip,end+lip,end+lip-Y*.094,end-lip-Y*.094,iron)
				for k in 2:
					var rock:=q+normal*(.713 if k else -.713)+d*.088
					# Split ballast along the sleepers, with a dirty underside.
					var tint:=CAST if rng.randf()>.42 else STEEL
					var along:=d.rotated(Y,rng.randf())*.129
					var across:=along.cross(Y)*.66
					var crest:=rock+Y*.056
					b.triangle(rock-along,rock-across,crest,tint)
					b.triangle(rock-across,rock+along,crest,tint.darkened(.16))
					b.triangle(rock+along,rock+across,crest,TIE)
					b.triangle(rock+across,rock-along,crest,tint.darkened(.26))
			for side in [-1,1]:
				var a:Vector3=old+prev_n*.403*side+Y*.131
				var z:Vector3=p+n*.403*side+Y*.131
				b.beam(a,z,.122,.128,INK)
				b.beam(a+Y*.077,z+Y*.077,.095,.044,CAST)
		old=p
		prev_n=n

func _switch(p:Vector3,flip:float):
	b.box(p+Y*.141,Vector3(.47,.369,.64),INK)
	b.pipe(p+Y*.2,p+Y*1.59,.07,INK)
	b.pipe(p+Y*.673,p+Y*1.039,.077,CAP)
	var seat:=p+Y*1.275
	var d:=Vector3(flip*.867,.5,0)
	b.beam(seat-d*.19,seat+d*.959,.29,.111,INK)
	b.beam(seat+d*.16,seat+d*.79,.177,.126,RED)
	b.beam(seat+d*.57,seat+d*.72,.201,.164,CAP)
	b.pipe(seat,seat+Z*.15,.231,INK)
	b.pipe(seat+Z*.146,seat+Z*.176,.161,GOLD)
	b.pipe(p+Y*.219,p+Y*.764-X*.322*flip,.045,RED)
	b.box(p+Y*.742-X*.344*flip,Vector3(.16,.17,.169),GOLD)

# Corrugated freight boxes. Door gear wraps the short end, with chipped
# owner stripes on the long side and rust bleeding off the roof ribs.
func _boxcar(p:Vector3,length:float,c:Color):
	var left:=p-X*length*.5
	var right:=p+X*length*.5
	b.block(p+Y*.518,Vector3(length,1.028,1.06),.064,c)
	for y in [.081,.993]:
		for s in [-1.,1.]:
			var a:Vector3=left+Y*y+Z*.519*s
			b.beam(a,a+X*length,.107,.093,c.darkened(.34))
	var count:=ceili(length/.232)
	for j in range(1,count):
		var q:=left+X*length*j/count
		b.box(q+Y*.538+Z*.534,Vector3(.071,.856,.049),c.darkened(.173))
		b.box(q+Y*1.046,Vector3(.066,.052,.949),c.lightened(.087))
		var bleed:=q+X*.036+Y*.96+Z*.539
		if j%3!=2:
			var end:=bleed-Y*(.19+.41*absf(sin(j+p.x)))
			b.triangle(bleed,bleed+X*.079,end,RUST)
			b.triangle(bleed+X*.086,bleed+X*.11,end+X*.072,TIE)
		if j%3:
			var lengthwise:=rng.randf_range(.062,.31)
			b.line(q-Z*.44+Y*1.082,q+Z*(lengthwise-.44)+Y*1.082,.082,c.lerp(TIE,.46))
	# Cut-out roof panel, welded seam and the serial stencil on the side.
	var patch:=right-X*1.181+Y*1.084
	b.line(patch-X*.469,patch+X*.469,.573,TIE)
	patch+=Y*.006
	b.line(patch-X*.421,patch+X*.421,.494,c.lerp(STEEL,.74))
	for side in [-1.,1.]:
		var edge:Vector3=patch+X*.412*side+Y*.007
		b.line(edge-Z*.207,edge+Z*.201,.042,CAST)
	for end in [left,right]:
		for side in [-1,1]:
			var a:Vector3=end+Z*.493*side
			b.box(a+Y*.527,Vector3(.103,1.109,.123),c.darkened(.42))
			b.box(a+Y*1.018,Vector3(.117,.134,.139),INK)
			a=end+Z*.227*side
			b.pipe(a+Y*.141,a+Y*.931,.048,CAST,6)
			b.box(a+Y*.346,Vector3(.167,.061,.191),STEEL)
	var tag:=left+Z*.583+Y*.687+X*.452
	b.box(tag,Vector3(.471,.239,.02),CAP)
	for i in 4:
		b.box(tag+X*(i-1.5)*.078+Z*.014,Vector3(.038,.123,.027),INK)
	b.box(right-X*.288+Z*.578+Y*.257,Vector3(.19,.119,.023),GOLD)

func _stack(p:Vector3):
	var upper:=p.x<0.
	var r:=2.294 if upper else 2.032
	var base:=p+Y*(BED+.197)
	b.block(base-Y*.06,Vector3(r*2.,.26,2.62),.197,TIE)
	_boxcar(base-Z*.596,r*1.83,RED if upper else STEEL)
	_boxcar(base+Z*.561,r*1.83,BLUE if upper else TEAL)
	_boxcar(base-Z*.567+Y*1.117+X*.22,r*1.42,TEAL if upper else RED)
	if upper: _boxcar(base+Z*.596+Y*1.117-X*.409,r*1.33,RUST)

var trolleys: Array[Node3D]=[]
var tracks: Array[Vector3]=[]

func _gantry(p:Vector3,w:float):
	var rail:=p+Y*(BED+2.59)
	for side in [-1.,1.]:
		var foot:Vector3=p+X*side*w+Y*(BED+.148)
		for t in [-1.,1.]:
			var t1:Vector3=foot+Z*.867*t
			var top:Vector3=rail+X*side*w+Z*.217*t
			b.block(t1,Vector3(.43,.39,.643),.073,INK)
			b.beam(t1,top,.157,.19,RED)
			b.beam(t1,t1.lerp(top,.21),.22,.215,GOLD)
			b.beam(t1.lerp(top,.17),top-Z*.434*t,.084,.084,RUST)
			b.beam(top-X*.69*side,top-Y*.81,.139,.143,RED)
		b.beam(foot-Z*1.198,foot+Z*1.198,.257,.24,INK)
		b.beam(foot-Z*1.198+Y*.195,foot+Z*1.198+Y*.195,.155,.112,RUST)
	for side in [-1.,1.]:
		var a:Vector3=rail+Z*.264*side-X*(w+.321)
		var step:=X*(w+.321)*.25
		b.beam(a,a+step*8.,.18,.19,INK)
		b.beam(a+Y*.48,a+step*8.+Y*.48,.148,.112,GOLD)
		for j in [1,3,4,6]:
			var weld:Vector3=a+step*j+Y*.541
			b.triangle(weld-X*.186-Z*.061,weld+X*.254,weld+Z*.061,RUST)
			b.line(weld-Z*.091+Y*.005,weld+Z*.091+Y*.005,.066,STEEL)
		for j in 8:
			var q:=a+step*j
			b.beam(q,q+step+Y*.478,.092,.086,RED)
			b.beam(q+Y*.478,q+step,.098,.088,RUST)
	var bridge:=Batch.new()
	bridge.block(Vector3.ZERO,Vector3(.91,.398,.91),.075,GOLD)
	bridge.block(Y*.325,Vector3(.801,.26,.704),.053,INK)
	for side in [-1.,1.]:
		bridge.pipe(X*side*.241,X*side*.241-Y*1.049,.035,INK)
	bridge.block(-Y*1.039,Vector3(.921,.231,.44),.035,STEEL)
	bridge.block(-Y*1.393,Vector3(.862,.517,.871),.071,TEAL)
	bridge.box(-Y*1.337+Z*.439,Vector3(.621,.069,.031),FROST)
	var trolley:=bridge.finish("Spreader")
	add_child(trolley)
	trolleys.append(trolley)
	tracks.append(rail+Y*.258)

func _yard():
	_track([Vector2(-31,-15.8),Vector2(31,-15.8)])
	_track([Vector2(-31,13.36),Vector2(31,13.36)])
	_track([Vector2(-31,2.21),Vector2(-15.5,2.21),Vector2(-13.72,2.62),
		Vector2(-12.92,3.92),Vector2(-12.42,9.42),Vector2(-11.28,11.43),
		Vector2(-9.21,12.97),Vector2(-7.3,13.36)])
	_track([Vector2(8.,-15.8),Vector2(8.93,-15.3),Vector2(9.32,-14.43),
		Vector2(9.43,-9.13),Vector2(9.96,-8.1),Vector2(10.83,-7.62),Vector2(17.36,-7.62)])
	_switch(Vector3(-9.226,BED,11.707),-1.)
	_switch(Vector3(-14.15,BED,1.386),1.)
	_switch(Vector3(10.94,BED,-6.457),-1.)
	_switch(Vector3(14.79,BED,12.348),1.)
	_boxcar(Vector3(-24.11,BED+.446,2.21),3.81,TEAL)
	_boxcar(Vector3(-20.08,BED+.446,2.21),3.83,RUST)
	_boxcar(Vector3(16.77,BED+.455,13.36),4.7,RED)
	_boxcar(Vector3(21.33,BED+.455,13.36),3.82,BLUE)
	_gantry(Vector3(14.34,0,-7.592),2.17)
	for item in map.SCENERY:
		var p:=_at(item[1])
		match item[0]:
			"stack": _stack(p)
			"gantry": _gantry(p,1.39)
			"crane": _crane(p)
			"depot": _depot(p)


const Crane:=preload("res://src/salt_crane.gd")
var crane:Crane

func _crane(p:Vector3):
	crane=Crane.new(map)
	crane.position=p
	add_child(crane)

func hoist(source:Vector2,phase:float):
	crane.hoist(source,phase)

func _depot(p:Vector3):
	var tank:=p+X*.467
	b.block(tank-Y*.467,Vector3(2.546,.885,2.992),.276,INK)
	b.block(tank+Y*.048,Vector3(2.471,.163,2.868),.107,CAST)
	b.block(tank+Y*.317,Vector3(2.048,.491,2.372),.237,BLUE)
	b.block(tank+Y*1.219,Vector3(2.052,1.371,2.267),.262,TEAL)
	b.block(tank+Y*1.931,Vector3(2.174,.203,2.386),.126,INK)
	for j in 5:
		var strip:=tank+Y*2.054+Z*(j-2)*.391
		b.beam(strip-X*1.01,strip+X*1.01,.327,.104,TEAL if j%2 else BLUE)
	for s in [-1.,1.]:
		var base:Vector3=tank+X*.752*s
		b.pipe(base+Z*1.168,base+Y*1.919+Z*1.168,.104,BLUE)
		b.pipe(base+Z*1.168+Y*1.447,base+Y*1.626+Z*1.168,.124,CAP)
		var a:Vector3=tank-X*1.211+Z*.848*s
		b.pipe(a+Y*.072,a+Y*1.622,.136,INK)
		b.pipe(a+Y*1.482,a+Y*1.482+X*.307,.139,BLUE)
		for h in [.306,.671,1.011]:
			b.pipe(a+Y*h,a+Y*(h+.092),.162,GOLD)
	b.pipe(tank+Y*2.082,tank+Y*2.29,.587,INK,12)
	b.pipe(tank+Y*2.271,tank+Y*2.349,.489,TEAL,12)
	b.pipe(tank+Y*2.35,tank+Y*2.414,.213,CAP,8)
	var rise:=Signs.RISE
	var face:=Signs.FACE
	var panel:=tank+Y*1.137+Z*1.447
	b.pipe(panel-face*.167,panel+face*.139,.678,INK,12)
	b.pipe(panel+face*.141,panel+face*.164,.591,BLUE,12)
	var drop:=panel+face*.206-rise*.122
	sunlit.triangle(drop-X*.299,drop+X*.299,drop+rise*.607,WATER)
	for j in 8:
		var a:=PI*j/8.
		var next:=PI*(j+1)/8.
		sunlit.triangle(drop,drop+(X*cos(a)-rise*sin(a))*.299,drop+(X*cos(next)-rise*sin(next))*.299,WATER)


# The renderer reuses scenery between runs. Bind the new timetable even
# when a replay starts at the same stop and no scenery swap is needed.
func bind_traffic(traffic):
	freight.traffic=traffic

func advance(time:float):
	freight.update()
	crane.advance(time)
	_weather(time)
	for i in trolleys.size():
		trolleys[i].position=tracks[i]+X*(1.19-i*.546)*sin(time*.67+i*2.4)

# Irregular loose salt, with a hard cap and leeward streaks. The
# stockpiles sit below the causeway and out of the sight-blocker list.
func _heap(p:Vector3,width:float,h:float):
	var ring:=b.ring(p.x,p.y,p.z,width,width*.65,13,.11)
	var middle:=PackedVector3Array()
	var last:=PackedVector3Array()
	var top:=p+X*.214+Y*h
	for i in ring.size():
		var ray:=(ring[i]-p)*rng.randf_range(.772,1.08)
		ring[i]=p+ray+Y*.057
		middle.append(p+X*.131+ray*rng.randf_range(.47,.667)+Y*h*rng.randf_range(.343,.619))
		last.append(top+ray*rng.randf_range(.083,.214))
	for i in ring.size():
		var j:=(i+1)%ring.size()
		b.quad(ring[i],ring[j],middle[j],middle[i],Color("b19a83") if i%4 else CAST)
		b.quad(middle[i],middle[j],last[j],last[i],FROST if i%3 else halite)
		if i%2==0:
			var base:=ring[i]+Y*.007
			b.triangle(base,base+X*rng.randf_range(.47,1.21),base+Z*.104,halite)
	b.cap(last,FROST)
	for i in 17:
		var a:=rng.randf_range(.0,TAU)
		var q:=p+Vector3(cos(a),.0,sin(a)*.68)*width*rng.randf_range(.871,1.34)
		var r:=rng.randf_range(.032,.15)
		var plate:=q+Y*(.091+r*.5)
		var ridge:=X.rotated(Y,a)*r*.835
		var side:=Z.rotated(Y,a)*r*.59
		b.quad(plate-ridge,plate-side,plate+ridge,plate+side,halite)
		b.triangle(plate-ridge,plate+side,plate-Y*r,CAST)
		b.triangle(plate+side,plate+ridge,plate-Y*r,TIE)

func _sluice(p:Vector3,yaw:float):
	var x:=X.rotated(Y,yaw)
	var z:=Z.rotated(Y,yaw)
	b.block(p+Y*.173,Vector3(1.04,.46,.794),.098,PLUM,yaw)
	b.block(p+Y*.417,Vector3(.949,.212,.817),.097,RUST,yaw)
	for side in [-1.,1.]:
		var a:Vector3=p+x*.217*side+Y*.477
		b.pipe(a,a+z*.871,.119,STEEL)
		b.pipe(a+z*.435,a+z*.567,.149,INK)
		b.pipe(a+z*.871+Y*.09,a+z*.871-Y*.409,.107,TEAL)
		sunlit.pool(a+z*.878-Y*.369,Vector2(.48,.148),Color("ffecc089"))
	var top:=p+Y*.941
	b.pipe(p+Y*.484,top,.069,INK)
	var rim:=b.ring(top.x,top.y,top.z,.271,.27,8)
	for j in 8:
		b.beam(rim[j],rim[(j+1)%8],.086,.081,RED)
		if j%2==0: b.beam(top,rim[j],.048,.05,RUST)

func _extraction():
	for row in [[-28.7,3.24,1.58,.89],[-27.1,3.55,.88,.488],[-17.1,-11.94,1.47,.81],
		[-15.74,-11.28,.91,.512],[-15.39,-12.164,1.043,.679],[-11.11,-3.346,.821,.539],
		[-7.751,-3.946,.977,.56],[-10.54,8.854,1.436,.825],[-9.661,9.12,.831,.522],
		[8.741,4.911,.868,.616],[15.4,10.18,1.61,.926],[17.223,10.081,.971,.576],
		[12.2,.045,1.156,.831],[13.11,.551,.74,.467],[25.51,10.248,1.266,.836]]:
		_heap(Vector3(row[0],BED,row[1]),row[2],row[3])
	# The run of iron pipes follows the headwalls, with two meter boxes
	# over the lip at each pair of shallow basins.
	for line in [[-28.34,-5.29,-13.61,-5.29],[-13.61,-5.29,-13.61,-3.09],
		[22.45,4.155,28.84,4.155],[2.06,12.179,13.41,12.179],
		[-28.71,4.25,-15.69,4.25],[10.91,-8.64,27.996,-8.64]]:
		var a:=Vector3(line[0],BED+.424,line[1])
		var end:=Vector3(line[2],BED+.424,line[3])
		b.supply(a,end,.111,BED,PLUM.lerp(TEAL,.58))
	# Line shed in the gap between the western siding and the salt flats.
	# The tower sockets at x=-13.5 and the gate swing stay unobstructed.
	var shop:=Vector3(-15.292,BED+.27,7.416)
	# A strip of compacted salt extends over the tail of the old brine pan.
	b.block(shop-Y*.241,Vector3(4.347,.501,2.989),.211,TIE,-.019)
	b.block(shop-Y*.036,Vector3(4.316,.131,2.811),.146,CAST,-.019)
	for i in 22:
		var crumb:=shop+X*rng.randf_range(-1.96,1.343)+Z*rng.randf_range(1.356,1.624)
		b.block(crumb-Y*rng.randf_range(.051,.124),Vector3(.234,.204,.148),.066,FROST,rng.randf_range(-1.215,1.01))
	b.bay(shop,[BLUE,STEEL,STEEL,CAST,RED,BLUE,STEEL])
	b.supply(Vector3(-15.73,BED+.424,4.24),shop+Y*.383+Z*.082,.121,BED)
	var taps:=b.feed([Vector3(-26.209,BED,3.816),Vector3(-20.132,BED,3.671),Vector3(-15.648,BED,4.732)])
	b.lead(taps[-1]+Z*.636,shop+Y*1.624-X*1.41-Z*.77,.341)
	b.fence(shop-X*2.061+Z*1.353,shop-X*.271+Z*1.317,2)
	_sluice(Vector3(-24.72,BED,-5.29),.0)
	_sluice(Vector3(-17.5,BED,-5.29),.0)
	_sluice(Vector3(-19.12,BED,4.25),.0)
	_sluice(Vector3(8.65,BED,12.179),PI)
	_sluice(Vector3(23.9,BED,4.155),PI)
	_sluice(Vector3(15.18,BED,-8.64),PI)
	# Worn drag trails from the piles, separate from the dark road.
	for trace in [[15.71,10.61,19.77,10.01],[-16.21,-12.01,-13.11,-9.11],
				[25.11,10.,27.,6.501],[-11.23,-3.06,-9.14,-4.91]]:
		var p:=Vector3(trace[0],BED+.03,trace[1])
		var end:=Vector3(trace[2],BED+.03,trace[3])
		var n:=p.direction_to(end).cross(Y)
		for j in 3:
			b.line(p+n*.123*j,end+n*.123*j,.058,Color("a27861"))

var wind:MultiMeshInstance3D
var glints:MultiMeshInstance3D
const DRIFTS:=[
	Vector2(-21.,-7.5),Vector2(-11.5,-7.5),Vector2(-7.8,-4.73),Vector2(-1.3,-8.13),
	Vector2(3.6,-6.32),Vector2(9.2,-7.8),Vector2(16.,-2.91),Vector2(-22.,1.83),
	Vector2(-19.5,3.31),Vector2(-16.5,7.55),Vector2(-9.93,6.92),Vector2(-2.93,4.57),
	Vector2(1.91,6.51),Vector2(9.86,5.69),Vector2(12.11,7.47),Vector2(16.4,8.917)
]

func _drift():
	var veil:=Batch.new()
	veil.pool(Vector3.ZERO,Vector2.ONE,Color.WHITE)
	var template:=veil.finish("SaltMist",true)
	wind=MultiMeshInstance3D.new()
	wind.multimesh=MultiMesh.new()
	wind.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	wind.multimesh.mesh=template.mesh
	wind.multimesh.use_colors=true
	wind.multimesh.instance_count=DRIFTS.size()*4
	wind.material_override=template.material_override
	wind.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wind)
	glints=MultiMeshInstance3D.new()
	glints.multimesh=MultiMesh.new()
	glints.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	glints.multimesh.mesh=BoxMesh.new()
	glints.multimesh.use_colors=true
	glints.multimesh.instance_count=pans.size()+84
	glints.material_override=template.material_override
	glints.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glints)
	template.free()

static func _crosswind(i:int,t:float)->Vector3:
	return _at(DRIFTS[i]*1.33+Vector2(t*6.,-.71*t+.09*sin(13.*t+i)),BED+.43+.16*t)

var layers:=4

func set_quality(tier:int):
	layers=[1,2,4][tier]
	wind.multimesh.visible_instance_count=DRIFTS.size()*layers
	glints.multimesh.visible_instance_count=pans.size()+[18,42,84][tier]

func _weather(time:float):
	for i in DRIFTS.size():
		var f:=fmod(time*(.203+.023*(i%4))+i*.327,1.)
		for j in layers:
			var origin:=_crosswind(i,f)-X*.447*j+Z*.161*sin(1.4*j+f*5.)-Y*.017*j
			var radii:=Vector3(.96+.337*j+.83*f,1.,.176+.066*j+.051*f)
			var basis:=Basis.from_scale(radii).rotated(Y,.093+.055*cos(4.*f+.43*j))
			wind.multimesh.set_instance_transform(i*layers+j,Transform3D(basis,origin))
			wind.multimesh.set_instance_color(i*layers+j,Color(halite,.137*sin(f*PI)))
	for i in glints.multimesh.visible_instance_count:
		var origin:Vector3
		var dims:Vector3
		var tint:Color
		if i<pans.size():
			var f:=fmod(time*.488+i*.524,1.)
			origin=pans[i]+X*.192*f
			dims=Vector3(.187+f*.396,.029,.054)
			tint=Color(Color("e8cd9e"),.462*sin(f*PI))
		else:
			var f:=fmod(time*.34+i*.215,1.)
			origin=_crosswind(i%DRIFTS.size(),f)+Z*.49*sin(i*4.12)+Y*.098
			dims=Vector3(.146+.074*(i%5),.032,.04)
			tint=Color(FROST,.47*sin(f*PI))
		glints.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(dims),origin))
		glints.multimesh.set_instance_color(i,tint)
