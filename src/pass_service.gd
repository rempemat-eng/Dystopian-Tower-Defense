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
	_scale(Vector3(-24.12,.054,-2.2),BRASS)
	_scale(Vector3(8.47,.054,10.15),Color("73a69a"))
	_scale(_p(m.DEPOT,.056)+X*.83,Color("73a69a"))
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
	# Three spans feed the yard and cross the meter above trailer height.
	# A lower line dives under the weigh lane to the gate's fused cabinet.
	var ends := PackedVector3Array([Vector3(-28.,3.06,13.37)])
	var spans := PackedVector3Array([Z*.56])
	for index in [14,13,8,7]:
		ends.append(_p(m.SCENERY[index][1],2.965))
		spans.append(X.rotated(Y,m.SCENERY[index][3])*.564)
	for i in range(1,ends.size()):
		for side in [-1.,1.]:
			lead(ends[i-1]+spans[i-1]*side,ends[i]+spans[i]*side,.31 if i==4 else .665)
	lead(ends[2],Vector3(-6.43,1.18,11.37),.081)
	lead(ends[4],Vector3(4.84,1.21,5.15),.082)
	lead(ends[1],Vector3(-21.16,1.31,4.38),.28)
	var cable:=Vector3(-21.16,1.31,4.38)
	pipe(cable,cable-Y*1.363,.039,CAST,5)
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

func _scale(at:Vector3,paint:Color):
	block(at,Vector3(2.13,.034,1.48),.067,TAR)
	for j in 8:
		var x:=(j-3.5)*.26
		box(at+X*x+Y*.019,Vector3(.251,.014,1.413),CAST.lightened(_j(.098)))
		for side in [-1.,1.]:
			box(at+X*x+Y*.031+Z*.661*side,Vector3(.194,.014,.063),paint)
	for side in [-1.,1.]:
		beam(at+X*side*1.05-Z*.703+Y*.027,at+X*side*1.05+Z*.703+Y*.027,.062,.031,LINEN)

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
