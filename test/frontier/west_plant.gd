extends RefCounted
## Western yards. All dimensions in metres. Stamps, catches and anchors
## belong to the opaque yard batch, never to separate labels or overlays.
const B=preload("res://src/fieldworks.gd")
const Stencil=preload("res://src/yard_steel.gd")
const Wear=preload("res://src/asphalt.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const OX=Color("7d4934")
const CAST=Color("383735")
const FIBRE=Color("b6a785")
const STEEL=Color("8b897d")
const ZINC=Color("57645d")
const BONE=Color("dac59c")

# A hard-packed drive has two eroded shoulders, a dark wheel run and
# tyre transfer. Use the same trajectory for the roadbed and tyre marks.
static func drive(b:B,route:Array,seed_:int,base:Color,level:float,half:float):
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_
	var previous:=[]
	var points:=[]
	for i in range(1,route.size()):
		var a:Vector2=route[i-1]
		var e:Vector2=route[i]
		var n:=maxi(1,roundi(e.distance_to(a)/.362))
		for k in n:points.append(a.lerp(e,k/float(n)))
	points.append(route.back())
	for i in points.size():
		var c:Vector2=points[i]
		var axis:Vector2=points[maxi(i-1,0)].direction_to(points[mini(i+1,points.size()-1)])
		var right:=Vector3(-axis.y,0.,axis.x)
		var p:=Vector3(c.x,level,c.y)
		var row:=[]
		for offset:float in [-1.,-.71,-.28,.24,.65,1.]:
			var ripple:=rng.randf_range(-.147,.109)*absf(offset)
			row.append(p+right*((offset+ripple)*half))
		if i:
			for j in 5:
				var tint:=base.darkened([.036,.132,.076,.12,.025][j]+rng.randf_range(-.026,.032))
				b.quad(previous[j],row[j],row[j+1],previous[j+1],tint)
			var lip:Vector3=row[0 if i%2 else -1]
			b.triangle(lip,lip+right*(.086 if i%2 else -.079)+Y*.002,lip+right.cross(Y)*.082,base.darkened(.23))
		previous=row
	Wear.new(true).tracks(b,route,level+.004,base.lightened(.104),base.darkened(.54),seed_)

# Both yards draw glass and cases from the same shelf. Feed pressure
# comes from the tank behind the case. The raised brass float and lamp
# are separate moving parts. Quantities belong on the player's ledger.
const Kit=preload("res://test/frontier/regions/site_kit.gd")
const ZERO=Vector3(0,Kit.GLASS_Y,.10)
const TOP=Kit.LID+.01
static func meter(b:B,base:Vector3,feed:Vector3,shade:Color)->MeshInstance3D:
	Kit.sight(b,base,ZINC)
	# Both ports meet the shell at their own height. The upper one
	# returns displaced air while the sight glass fills from below.
	for y:float in [.275,1.167]:
		var tap:=base+Y*y-Z*.1
		var bend:=Vector3(tap.x,tap.y,feed.z)
		var join:=Vector3(feed.x,tap.y,feed.z)
		b.pipe(tap,bend,.027,ZINC)
		b.pipe(bend,join,.027,ZINC)
		var outward:=bend.direction_to(join)
		b.pipe(bend+outward*.139,bend+outward*.218,.041,OX,10)
	Stencil._stamp(b,base+Y*1.228+Z*.079,X*.089,Y*.027,"WATER")
	var glass:=Kit.level(shade).finish("Stock")
	glass.position=base+ZERO
	return glass

# Tank numbers sit on two clips curved around the skin beside the ladder.
# Vents and hatch dogs sit above the coping rather than breaking through it.
static func cap(b:B,p:Vector3,r:float,h:float,hatch:float,serial:String,shade:Color):
	var hub:=p+Y*h
	b.pipe(hub-Y*.011,hub+Y*.043,hatch*.82,shade,16)
	b.pipe(hub+Y*.043,hub+Y*.052,hatch*.607,ZINC,16)
	for i in 6:
		var point:=hub+X.rotated(Y,i*PI/3.)*(hatch*.716)
		b.pipe(point+Y*.036,point+Y*.067,.022,STEEL,6)
	for side:float in [-1.,1.]:
		var stem:=hub+X*side*hatch*.21
		b.pipe(stem+Y*.041,stem+Y*.126,.021,OX,6)
	b.pipe(hub-X*hatch*.21+Y*.121,hub+X*hatch*.21+Y*.121,.022,OX,6)
	var dir:=Z.rotated(Y,-.704)
	var cross:=X.rotated(Y,-.704)
	var plate:=p+dir*(r+.069)+Y*h*(.729 if serial=="05" else .593)
	for side:float in [-1.,1.]:
		var bolt:=plate+cross*side*.155
		b.pipe(bolt-dir*.126,bolt+dir*.028,.019,STEEL)
	b.beam(plate-cross*.19,plate+cross*.19,.041,.187,CAST)
	Stencil._stamp(b,plate+dir*.024,cross*.081,Y*.059,serial)
	# Local water stains and plate repairs follow individual lap seams.
	for index:int in [1,3,7,9,11,15]:
		var normal:=Z.rotated(Y,(index+.23)*PI/8.)
		var tangent:=normal.cross(Y)
		var q:=p+normal*(r+.009)+Y*h*(.66+.046*(index%3))
		var tip:=q-Y*h*(.076+.043*(index%5))
		b.triangle(q,q+tangent*.071,tip,OX)
		b.triangle(tip,tangent*.037+q,tip+Y*.039+tangent*.033,shade.darkened(.32))

# Rag mill's last stage returns the screened wash to the pulper. The
# screened bays are joined below the grated crosswalk. Dog-legged pairs
# reach past the guard ends to dismountable risers beside the paving.
const WASH_WEST:=Vector3(-10.94,0.,13.095)
const WASH_EAST:=Vector3(10.16,0.,13.035)

static func wash_return(b:B):
	var rng:=RandomNumberGenerator.new()
	rng.seed=62151
	var west:=WASH_WEST
	var east:=WASH_EAST
	var depth:=Z*3.947
	var paints:=[Color("47564d"),Color("58685d"),Color("6c7566"),Color("686f5f")]
	var walls:=[west,west.lerp(east,.34),west.lerp(east,.532),west.lerp(east,.729),east]
	for i in 4:
		var start:Vector3=walls[i]
		var stop:Vector3=walls[i+1]
		var span:=stop-start
		var tint:Color=paints[i]
		var old:=[]
		for j in 16:
			var row:=[]
			for k in 8:
				var p:=start+span*j/15.+depth*k/7.-Y*.009
				var rim:=minf(minf(j,15-j)*.4,minf(k,7-k)*.55)
				var shade:=tint.darkened(.26*(1.-smoothstep(0.,.89,rim))+.072*sin(.7*j+.8*k))
				row.append([p,shade])
				if k and j:
					b.quad(old[k-1][0],row[k-1][0],p,old[k][0],shade)
					b.colors[-6]=old[k-1][1]
					b.colors[-5]=row[k-1][1]
					b.colors[-2]=old[k][1]
					b.colors[-1]=old[k-1][1]
			old=row
		# Pollen rafts in the lee of the partitions, short wind lanes
		# on the open water. Keep opacity and contrast below the roads.
		for j in 43:
			var fleck:=start+span*rng.randf_range(.048,.783)+depth*rng.randf_range(.032,.93)-Y*.004
			var run:Vector3=span*rng.randf_range(.015,.134)
			b.line(fleck,fleck+run,.011,tint.lightened(.124))
			if j<19:
				var f:=start+span*rng.randf_range(.021,.077)+depth*rng.randf_range(.124,.765)
				b.triangle(f,f+run,f+Z*rng.randf_range(.026,.094),Color("8a8a6c"))
		for j in 8:
			var a:=start.lerp(stop,j/8.)
			var e:=start.lerp(stop,(j+1)/8.)
			b.beam(a,e,.225,.274,STEEL.darkened(rng.randf_range(.031,.24)))
			b.beam(a+depth,e+depth,.27,.279,ZINC)
			b.beam(a-Y*.013+Z*.12,e-Y*.013+Z*.12,.037,.072,OX)
	for q:Vector3 in walls:
		b.beam(q,q+depth,.221,.241,STEEL)
	# Grating for the rake hands, with a single rail along the moving side.
	var bridge:Vector3=walls[2]
	for offset:int in [0,1]:
		var heel:=bridge-Z*(.172+.313*offset)
		b.block(heel+Y*(.086-.063*offset),Vector3(.902,.216-.097*offset,.332),.021,ZINC)
		var lip:=heel-Z*.129+Y*(.198-.111*offset)
		b.line(lip-X*.391,lip+X*.391,.047,FIBRE)
	for side:float in [-1.,1.]:
		var beam:=bridge+X*side*.349+Y*.18
		b.beam(beam,beam+depth,.084,.135,OX)
	for i in 34:
		var grate:=bridge+Z*(.056+i*.116)+Y*.283
		b.beam(grate-X*.43,grate+X*.43,.091,.066,STEEL if i%4 else ZINC)
	for i in 4:
		var joint:=bridge+X*.372+depth*(i+.067)/3.13+Y*.233
		b.pipe(joint,joint+Y*.727,.034,CAST)
		if i<3:
			for h:float in [.381,.703]:
				b.pipe(joint+Y*h,joint+Y*h+depth/3.13,.028,OX if h>.5 else ZINC)
	# Short guards either side of the exposed suction and discharge
	# bends. Rake hands approach from the open end of the crossing.
	for i in 2:
		var inner:Vector3=(west+X*1.45) if i==0 else (east-X*1.45)
		var far:=inner+X*(2.674 if i==0 else -2.565)
		for j in 3:
			var stem:=inner.lerp(far,.5*j)
			b.pipe(stem+Y*.067,stem+Y*.75,.038,ZINC)
			b.pipe(stem+Y*.142,stem+Y*.199,.058,OX)
		for h:float in [.438,.744]:
			b.pipe(inner+Y*h,far+Y*h,.029,CAST if h<.5 else OX)
		var lip:Vector3=(west+X*.88) if not i else (east-X*.82)
		var stance:=1. if not i else -1.
		pump_elbow(b,lip,stance)

static func pump_elbow(b:B,lip:Vector3,stance:float):
	# The two drops used to align exactly along the viewing direction.
	# A lateral header lets a hand get at the wet-end union from the bank.
	var along:=X*stance
	var stub:=lip-Z*.408-along*.493
	var heel:=stub+Y*.572
	var tip:=heel+along*.754
	var toe:=tip+Z*1.174
	b.block(stub+Y*.011,Vector3(.477,.136,.468),.047,STEEL)
	b.pipe(stub+Y*.069,stub+Y*.142,.177,ZINC,14)
	b.pipe(stub+Y*.128,heel,.107,ZINC,12)
	# Cast return fittings straddle the ends of the welded straight spans.
	for joint:Vector3 in [heel,tip,toe]:
		b.block(joint,Vector3(.249,.245,.246),.059,OX)
	b.pipe(heel,tip,.113,OX,12)
	b.pipe(tip,toe,.113,ZINC,12)
	b.pipe(toe,toe-Y*.623,.108,CAST,12)
	for at:Vector3 in [tip+Z*.114,toe-Z*.163]:
		b.pipe(at-Z*.036,at+Z*.036,.141,STEEL,14)
	var union:=tip-along*.392
	b.pipe(union-X*.062,union+X*.062,.158,ZINC,16)
	for j in 6:
		var bolt:=union+Y.rotated(X,j*TAU/6)*.128
		b.pipe(bolt-X*.081,bolt+X*.081,.014,STEEL,6)
	var seat:=tip+Z*.408
	b.beam(seat-Y*.474,seat-Y*.107,.169,.137,CAST)
	b.block(seat-Y*.122,Vector3(.22,.066,.133),.018,STEEL)
