extends "res://src/fieldworks.gd"
## Access and utility survey. Placement, shoulders, gravel tracks and
## the drawn waterline reference these same coordinates in plan.
const SHORE_SCALE := Vector2(1.24,1.035)
const BANK := [
		Vector2(4.45,.05),Vector2(4.09,.57),Vector2(4.17,1.03),Vector2(3.46,1.29),
		Vector2(3.01,2.18),Vector2(2.46,2.57),Vector2(1.82,2.46),Vector2(1.28,2.87),
		Vector2(.51,3.05),Vector2(.31,2.74),Vector2(-.38,2.98),Vector2(-1.23,3.09),
		Vector2(-1.67,2.68),Vector2(-2.38,2.34),Vector2(-3.11,2.25),Vector2(-3.36,1.67),
		Vector2(-4.15,1.4),Vector2(-4.38,.56),Vector2(-4.09,-.07),Vector2(-4.62,-.6),
		Vector2(-4.33,-1.24),Vector2(-3.76,-1.46),Vector2(-3.57,-2.08),Vector2(-2.83,-2.18),
		Vector2(-1.94,-2.92),Vector2(-1.01,-2.66),Vector2(-.19,-2.99),Vector2(1.14,-2.97),
		Vector2(1.77,-2.46),Vector2(2.38,-2.67),Vector2(3.03,-2.21),Vector2(3.18,-1.87),
		Vector2(3.93,-1.59),Vector2(4.37,-.95),Vector2(4.23,-.57)]
const WASH := [Vector2(-24,-13.83),Vector2(-21.27,-8.74),Vector2(-18.3,-5.02),
	Vector2(-16.82,-3.94),Vector2(-16.54,-.9),Vector2(-16.91,2.46),
	Vector2(-16.05,5.7),Vector2(-15.06,8.18),Vector2(-13.63,12.37),Vector2(-12.1,15.31)]
const TRAILS := [
	# A staff driveway and a separate weigh office on the west approach.
	[Vector2(-22.31,-3.),Vector2(-22.27,-4.75),Vector2(-22.72,-5.62),Vector2(-23.85,-5.72)],
	# A locked spur between the bore and the tank filters.
	[Vector2(-12.97,-8.74),Vector2(-13.73,-6.86),Vector2(-14.86,-4.73),
		Vector2(-14.93,-2.21),Vector2(-14.75,-.43)],
	# Repair bay apron and access to the old kilns and mill.
	[Vector2(-8.99,6.36),Vector2(-8.4,7.43),Vector2(-7.68,8.49),Vector2(-6.19,8.93)],
	[Vector2(22.1,3.39),Vector2(21.58,2.26),Vector2(21.64,-1.68),
		Vector2(20.43,-4.05),Vector2(18.33,-4.14)],
	# Service access for the lift pumps.
	[Vector2(1.29,5.44),Vector2(1.98,5.41),Vector2(2.28,4.78),Vector2(2.93,4.53)],
	# A maintenance pull-out over the kiln ridge.
	[Vector2(14.27,-10.69),Vector2(15.08,-11.41),Vector2(16.23,-11.53),Vector2(17.2,-11.32),Vector2(18.12,-10.87)],
]
const MAIN := [
	# Pressure branch to ticket desk. Both ends of the buried sections
	# have access plates. There is no line across the live road surface.
	[Vector2(6.1,5.01),Vector2(6.08,8.16),Vector2(7.26,8.14)],
	# Set both access boxes on dry banks outside the flash channel.
	[Vector2(6.09,11.62),Vector2(6.04,13.27),Vector2(-12.03,13.27)],
	[Vector2(-14.36,13.27),Vector2(-21.09,13.27),Vector2(-21.15,10.06)],
	[Vector2(6.08,5.),Vector2(9.91,4.68)],
	[Vector2(20.31,-.86),Vector2(19.83,1.63),Vector2(18.41,2.86)]
]
# Staff and inspection buildings. The game uses the full rectangular
# footprints of the existing permanent works in addition to these.
const RAILS := [
	[Vector2(-14.34,2.26),Vector2(-9.34,2.38),4],
	[Vector2(-9.14,-4.01),Vector2(-8.96,-.88),3],
	[Vector2(-8.51,9.26),Vector2(-8.93,11.48),2],
	[Vector2(-8.93,11.48),Vector2(-7.43,11.82),2],
	[Vector2(15.96,-4.33),Vector2(15.68,-6.55),2],
	[Vector2(15.68,-6.55),Vector2(18.83,-6.75),3],
]
const HARD := [Rect2(-24.13,-5.03,1.49,1.01),Rect2(-4.06,6.72,1.34,2.53),
	Rect2(-6.55,-6.04,2.72,1.21),Rect2(15.16,-12.03,1.73,.83)]
static var shore := PackedVector2Array()

static func near(p:Vector2,points:Array,space:float)->bool:
	for i in range(1,points.size()):
		if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,points[i-1],points[i]))<space*space:return true
	return false

# Survey to the closed arm, including hinges on the edge of the track.
static func gate_line(i:int)->Vector2:
	var road:Array=TRAILS[i]
	var d:Vector2=road[1].direction_to(road[2])
	var at:Vector2=road[1] if i!=2 else road[1].lerp(road[2],.29)
	if i==0:at.x+=.39
	if i==1:at+=d*.18
	if i==2:at.x-=.29
	if i==3:at.x-=.316
	if i==4:at+=d*.27
	return at

static func reserve(p:Vector2, lake:Vector2)->String:
	if shore.is_empty():
		for v:Vector2 in BANK:shore.append(v*SHORE_SCALE)
	var rel := p-lake
	if absf(rel.x)<7. and absf(rel.y)<4.4:
		if Geometry2D.is_point_in_polygon(rel,shore):return "Reservoir"
		for i in shore.size():
			if rel.distance_squared_to(Geometry2D.get_closest_point_to_segment(rel,shore[i-1],shore[i]))<1.21:return "Reservoir bank"
	if absf(p.x)+absf(p.y)<4.95:return "Keep the crossing in sight"
	if near(p,WASH,1.16):return "Flash flood channel"
	for path in TRAILS:
		if near(p,path,1.2):return "Crew access"
	for i in 5:
		var axis:Vector2=TRAILS[i][1].direction_to(TRAILS[i][2]).orthogonal()
		var arm:=gate_line(i)
		if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,arm-axis*.61,arm+axis*.61))<.81*.81:return "Gate clearance"
	for path in MAIN:
		if near(p,path,.9):return "Keep the main clear"
	for rail in RAILS:
		if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,rail[0],rail[1]))<.81:return "Crew fence"
	for pad:Rect2 in HARD:
		if pad.grow(.8).has_point(p):return "Works apron"
	return ""

# All of the working site is folded into the existing static terrain mesh.
func paint(ground):
	var m=ground.Map
	for path in TRAILS:
		_ribbon(path,.52,Color("b89671"),Color("a67c55"))
	_ribbon(WASH,.57,Color("886247"),Color("6c513f"))
	# Screened wash stones pile up along the west cut.
	for p:Vector2 in [Vector2(-3.4,7.4),Vector2(-5.27,-5.46)]:
		for i in 24:
			var width:=wear.randf_range(.084,.47)
			var q:=p+Vector2(_j(.44),_j(.83)).rotated(1.5 if p.x < -4. else -.16)
			ground._rock(q,width,width*wear.randf_range(.57,1.79))
	# The western road continues through a second canyon gap into town.
	for k in 8:
		var point:=_p(m.DEPOT,.026)-X*k
		var next:=point-X
		line(point,next,2.28,Color("5a4c40"))
		line(point+Y*.007,next+Y*.007,1.84,Color("423d38"))
		line(point+Y*.012,point+Y*.012-X*.54,.043,BRASS)
	for i in CHECKS.size():_scale(CHECKS[i],BRASS if i==0 else Color("73a69a"))
	_kerb(m)
	# Weigh clerk. Two panes, one sliding shutter and a faded zinc roof.
	var hut:=Vector3(-23.42,0,-4.5)
	block(hut+Y*.46,Vector3(1.31,1.02,.84),.049,TIMBER)
	for k in 9:
		var at:=hut+X*(k-4)*.141+Z*.42+Y*.28
		box(at,Vector3(.136,.633,.06),PINE.darkened(_j(.154)))
	box(hut+Y*.747+Z*.43,Vector3(1.16,.344,.049),TAR)
	for k in 2:
		box(hut+Y*.748+Z*.463+X*(k-.5)*.517,Vector3(.459,.289,.047),PATINA)
	beam(hut-X*.56+Y*.522+Z*.533,hut+X*.56+Y*.522+Z*.533,.149,.049,ZINC)
	roof(hut-Z*.52+Y*1.154,Z*1.083-Y*.179,1.496,[ZINC,PATINA,CAST,RUST])
	# Marked pedestrian access and half-open service gates.
	for i in [0,1,2,3,4]:
		var road:Array=TRAILS[i]
		var d:Vector3=_p(road[1]).direction_to(_p(road[2]))
		_gate(_p(gate_line(i)),d)
	for rail in RAILS:fence(_p(rail[0]),_p(rail[1]),rail[2])
	# A parked meter van shows the width of the off-road lay-by.
	_van(Vector3(16.17,0,-11.56))
	_power(m)
	box(hut+X*.64+Y*.4,Vector3(.161,.289,.224),PATINA)
	pipe(hut+X*.687+Y*.39,hut+X*.687-Y*.046,.032,TAR,5)
	for color:Color in colors:ground.b.colors.append(color.srgb_to_linear())
	ground.b.verts.append_array(verts)
	ground.b.normals.append_array(normals)

static func _p(v:Vector2,y:=0.)->Vector3:
	return Vector3(v.x,y,v.y)

func _gate(at:Vector3,d:Vector3):
	var n:=d.cross(Y)
	for side in [-1.,1.]:
		var foot:Vector3=at+n*.525*side
		block(foot+Y*.038,Vector3(.201,.147,.194),.032,CAST)
		pipe(foot-Y*.041,foot+Y*.641,.048,RUST,7)
		pipe(foot+Y*.51,foot+Y*.619,.053,LINEN,7)
	var pivot:=at-n*.525+Y*.439
	for i in 7:
		var t:=pivot+n*.14*i
		beam(t,t+n*.144,.086,.122,RUST if i%2 else LINEN)
	box(pivot,Vector3(.169,.208,.15),CAST)

func _van(at:Vector3):
	block(at+Y*.232,Vector3(1.472,.293,.635),.088,ENAMEL)
	block(at-X*.257+Y*.492,Vector3(.528,.252,.583),.071,TAR)
	block(at-X*.259+Y*.632,Vector3(.586,.069,.622),.055,LINEN)
	box(at+X*.388+Y*.391,Vector3(.569,.113,.455),CAST)
	for s in [-1.,1.]:
		box(at+X*.327+Y*.419+Z*s*.29,Vector3(.776,.131,.058),PATINA)
		for x in [-.474,.499]:
			var hub:Vector3=at+X*x+Y*.139+Z*.337*s
			pipe(hub-Z*.057,hub+Z*.057,.164,TAR,9)
			pipe(hub-Z*.062,hub+Z*.062,.096,ZINC,8)

# Full-length scales, recessed into the weigh lanes. The white stop bars
# mark the ends of the load cells. The approaches carry on beyond them.
const CHECKS:=[Vector3(-24.12,.022,-2.138),Vector3(8.47,.022,10.11),Vector3(-21.12,.022,8.512)]
const BED:=3.03
const TRACK:=1.784

func _scale(at:Vector3,paint:Color):
	block(at,Vector3(BED,.027,TRACK),.042,TAR)
	var step:=BED/12.
	for j in 12:
		var q:=at+X*((j-5.5)*step)+Y*.017
		box(q,Vector3(step-.013,.006,TRACK-.103),CAST.lightened(_j(.089)))
		for side:float in [-1.,1.]:
			var wheel:=q+Z*.373*side+Y*.004
			line(wheel-X*.116,wheel+X*.116,.146,ZINC.darkened(.32+.07*sin(1.86*j)))
			var edge:=q+Z*.786*side+Y*.004
			line(edge-X*.087,edge+X*.086,.059,paint)
	for side:float in [-1.,1.]:
		var rail:=at+Z*(TRACK*.5-.044)*side+Y*.019
		beam(rail-X*1.508,rail+X*1.508,.048,.009,ZINC)
		var heel:=at+X*side*(BED*.5-.018)+Y*.022
		var toe:=heel+X*side*.359-Y*.015
		var n:=Z*(TRACK*.498)
		quad(heel-n,toe-n,toe+n,heel+n,CAST)
		line(heel-n+Y*.002,heel+n+Y*.002,.052,LINEN)
		for z:float in [-.692,.678]:
			var bolt:=heel+Z*z+X*side*.079
			pipe(bolt-Y*.004,bolt+Y*.002,.024,TAR,6)

# A raised back edge on the south shoulder makes the gravel limit visible
# behind the checkpoint. The verge and the masonry use one survey line.
const KERB:=1.247
static func stop_lip(p:Vector2)->float:
	if p.y< -3. or p.y> -1.:return 0.
	return 1.-smoothstep(1.242,2.29,absf(p.x+21.5))

func _kerb(m):
	for j in range(1,m.road.size()):
		var q:Vector2=m.road[j]
		if stop_lip(q)<.91:continue
		var a:=_p(m.road[j-1])
		var b:=_p(q)
		var face:=a.direction_to(b).cross(Y)
		a+=face*KERB
		b+=face*KERB
		beam(a.lerp(b,.019),b.lerp(a,.033),.086,.118,TIMBER if j%4 else CAST)
		if j%3:line(a.lerp(b,.1)+Y*.061,b.lerp(a,.047)+Y*.061,.047,LINEN.darkened(.24))

# A pressure main already has a buried sleeve at the wash and at the
# depot. Lash the heavy armoured feeder to the dry side of that same run.
# At the penstock the two final risers carry one short, high crossing.
const RISERS:=[14,13,8,7]
const HEAD:=2.967
const SAG:=.194
const TRAY:=13.491

func _power(m):
	var tips:=[]
	for post in RISERS:
		var site:Array=m.SCENERY[post]
		var foot:=_p(site[1])
		var axis:=X.rotated(Y,site[3])
		var outward:=axis.cross(Y)
		var riser:=foot+outward*.172
		pipe(riser-Y*.104,riser+Y*2.55,.051,PATINA)
		var box_at:=riser+Y*.654+outward*.071
		block(box_at,Vector3(.477,.49,.262),.041,CAST,site[3])
		beam(box_at+outward*.142-axis*.149,box_at+outward*.142+axis*.149,.032,.071,BRASS)
		var top:=foot+Y*HEAD+outward*.024
		var pair:=[]
		for side:float in [-1.,1.]:
			var insulator:=top+axis*.564*side
			pair.append(insulator)
			var shoe:=riser+Y*2.513+axis*.066*side
			pipe(insulator,shoe,.023,TAR,6)
			pipe(shoe-axis*.077,shoe+axis*.074,.057,CAST,6)
		tips.append(pair)
		if foot.z<10.:continue
		var join:=Vector3(foot.x,.25,TRAY)
		# The connection ducks below the trunk, emerging at both joints.
		pipe(join-Y*.301,join,.045,PATINA,7)
		pipe(riser+Y*.317,riser+Y*.403,.081,ZINC,7)
	for i in 2:
		lead(tips[2][i],tips[3][i],SAG,.021)
	for run in [Vector2(-27.18,MAIN[2][0].x),Vector2(MAIN[1][-1].x,4.52)]:
		var first:=Vector3(run.x,.25,TRAY)
		var last:=Vector3(run.y,.25,TRAY)
		pipe(first,last,.046,CAST,7)
		for end:Vector3 in [first,last]:
			pipe(end-Y*.306,end,.049,PATINA,7)
			pipe(end-X*.06,end+X*.042,.072,ZINC,7)
		var clamps:=ceili(first.distance_to(last)/1.48)
		for i in clamps:
			var q:=first.lerp(last,(i+.47)/clamps)
			if q.x< -21.09:pipe(q-Y*.331,q,.041,ZINC,6)
			else:beam(q-Z*.223-Y*.078,q-Y*.052,.062,.052,ZINC)
			pipe(q-X*.039,q+X*.039,.069,BRASS if i%4==1 else ZINC,7)
	# Final drops at the kiosk, the workshop and the pump switchboard
	# come up from below, clear of the landing strip and service track.
	for at:Vector3 in [Vector3(-21.16,1.31,4.38),Vector3(-6.43,1.18,11.37),Vector3(4.84,1.21,5.15)]:
		pipe(Vector3(at.x,-.08,at.z),at,.046,CAST,6)
		block(at-Y*.079,Vector3(.204,.274,.183),.036,PATINA)
		beam(at+Z*.096-X*.068,at+Z*.096+X*.068,.018,.058,BRASS)

func _ribbon(track:Array,w:float,base:Color,ink:Color):
	var prev: Array=[]
	var step:=0
	for j in track.size()-1:
		var count:=ceili(track[j].distance_to(track[j+1])/.22)
		for i in count:
			var t:=i/float(count)
			var p:Vector2=track[j].cubic_interpolate(track[j+1],track[maxi(0,j-1)],track[mini(track.size()-1,j+2)],t)
			var n:=_p(track[j].direction_to(track[j+1])).cross(Y)
			var row: Array=[]
			for h in [-1.12,-.65,0.,.63,1.12]:
				row.append(_p(p,-.052 if absf(h)>1 else -.004)+n*(h*w+_j(.063)))
			if prev:
				for k in 4:
					quad(prev[k],row[k],row[k+1],prev[k+1],base.lerp(ink,wear.randf_range(.26,.59)))
				# Two narrow wheel paths on the sun-bleached service lane.
				# Interrupt them at worn patches instead of painting twin rails.
				if track!=WASH:
					for k in [1,3]:
						if wear.randf()<.21:continue
						var shift:=n*(.044*sin(.44*step+k))
						line(prev[k]+Y*.009+shift,row[k]+Y*.009+shift,wear.randf_range(.034,.067),Color("745238"))
			prev=row
			step+=1
