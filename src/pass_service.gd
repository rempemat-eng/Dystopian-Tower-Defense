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
	# A service spur between the bore and the tank filters.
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
	# have isolation valves. There is no line across the live road surface.
	[Vector2(6.1,5.01),Vector2(6.08,8.16),Vector2(7.26,8.14)],
	# Set both access boxes on dry banks outside the flash channel.
	[Vector2(6.09,11.88),Vector2(6.04,13.27),Vector2(-12.03,13.27)],
	[Vector2(-14.36,13.27),Vector2(-21.09,13.27),Vector2(-21.15,10.31)],
	[Vector2(6.08,5.),Vector2(9.91,4.68)],
	[Vector2(20.31,-.86),Vector2(19.83,1.63),Vector2(18.41,2.86)]
]
const DEPOT_TEE:=Vector2(-21.09,6.67)
# Matched isolation valves where the pressure main dives below each road.
const ROAD_SLEEVES:=[[MAIN[0][1],MAIN[1][0]],[DEPOT_TEE,MAIN[2][-1]]]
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
const YARD_RETURN := [Vector2(-9.01,9.78),Vector2(-9.1,12.075),Vector2(-7.43,12.1)]
const HARD := [Rect2(-24.13,-5.03,1.49,1.01),Rect2(-4.06,6.72,1.34,2.53),
	Rect2(-6.55,-6.04,2.72,1.21),Rect2(15.16,-12.03,1.73,.83)]
# The Glider runout starts inside the airfield's existing reserve.
const MAT:=Rect2(-26.75,9.92,3.497,1.24)
static var shore := PackedVector2Array()

static func near(p:Vector2,points:Array,space:float)->bool:
	for i in range(1,points.size()):
		if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,points[i-1],points[i]))<space*space:return true
	return false

static func reserve(p:Vector2, lake:Vector2, prior_runout:=false)->String:
	if shore.is_empty():
		for v:Vector2 in BANK:shore.append(v*SHORE_SCALE)
	var rel := p-lake
	if absf(rel.x)<7. and absf(rel.y)<4.4:
		if Geometry2D.is_point_in_polygon(rel,shore):return "Reservoir"
		for i in shore.size():
			if rel.distance_squared_to(Geometry2D.get_closest_point_to_segment(rel,shore[i-1],shore[i]))<1.21:return "Reservoir bank"
	if absf(p.x)+absf(p.y)<4.95:return "Keep the crossing in sight"
	if not prior_runout and MAT.grow(.92).has_point(p):return "Glider strip"
	if near(p,WASH,1.16):return "Flash flood channel"
	for path in TRAILS:
		if near(p,path,1.2):return "Crew access"
	for path in MAIN:
		if near(p,path,.9):return "Keep the main clear"
	if p.distance_squared_to(DEPOT_TEE)<.81:return "Keep the main clear"
	for rail in RAILS:
		if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,rail[0],rail[1]))<.81:return "Crew fence"
	for pad:Rect2 in HARD:
		if pad.grow(.8).has_point(p):return "Works apron"
	return ""

# All of the working site is folded into the existing static terrain mesh.
func paint(ground):
	fixed_upright=ground.b.fixed_upright
	var m=ground.Map
	for path in TRAILS:
		_ribbon(path,.58,Color("967c65"),Color("735b48"))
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
	_scale(WEIGHBRIDGES[0])
	_kerb(m)
	_weigh_office()
	# Keep service paths open. Only the workshop and boiler yard need fencing.
	_grate_access(m.SCENERY[12][1])
	# Set the mesh fence outside the bay's skirt and awning. The
	# survey line is retained for existing shifts and their yard reserve.
	for i in range(1,RAILS.size()):
		var rail:Array=RAILS[i]
		if i==2 or i==3:
			fence(_p(YARD_RETURN[i-2]),_p(YARD_RETURN[i-1]),rail[2])
		else:fence(_p(rail[0]),_p(rail[1]),rail[2])
	# Face the return across the back of the pump skid. The mesh panel
	# down its side otherwise projects edge-on as a lone pole at Standard.
	var foot:=_p(RAILS[1][0])
	var jamb:Vector3=_posts[foot]
	var far:=foot-X*1.37
	pipe(far-Y*.06,far+Y*.942,.046,CAST,8)
	for h in [.38,.88]:
		beam(far+Y*h,foot.lerp(jamb,h/.95),.059,.067,PATINA)
	beam(far+Y*.372,foot.lerp(jamb,.925),.039,.044,ZINC)
	_power(m)
	# A parked meter van shows the width of the off-road lay-by.
	_van(METER_BAY)
	_landing(m)
	# Finish the remote scales last so their wheel rub doesn't reseed
	# the existing fence and yard wear.
	_scale(WEIGHBRIDGES[1])
	_scale(WEIGHBRIDGES[2])
	for color:Color in colors:ground.b.colors.append(color.srgb_to_linear())
	ground.b.verts.append_array(verts)
	ground.b.normals.append_array(normals)

# The first fence keeps its full placement reserve, but opens onto the
# grated pump aisle. Both jambs are fixed upright so wear cannot narrow it.
func _grate_access(site:Vector2):
	var start:=_p(RAILS[0][0])
	var end:=_p(RAILS[0][1])
	for s:float in [-1.,1.]:
		var foot:=start.lerp(end,(site.x+s*.51-start.x)/(end.x-start.x))
		var head:=foot+Y*.955
		_posts[foot]=head
		pipe(foot-Y*.089,head,.048,PATINA,8)
		pipe(head-Y*.196,head-Y*.063,.052,BRASS,8)
		pipe(head-Y*.037,head+Y*.008,.055,ZINC,8)
		if s<0.:fence(start,foot,2)
		else:fence(foot,end,2)

static func _p(v:Vector2,y:=0.)->Vector3:
	return Vector3(v.x,y,v.y)

# The steel chevrons at the end of the Glider run mark a landing, not
# a roadside sign. Carry the hardpack up to the actual stopping deck.
func _landing(m):
	var end:=_p(m.sky.back())
	var along:=end.direction_to(_p(m.sky[-4]))
	var side:=along.cross(Y)
	var toe:=end+along*1.67
	var threshold:=toe+along*MAT.size.x
	var previous:Array=[]
	for i in 25:
		var axis:=toe.lerp(threshold,i/24.)
		var row:=[]
		for offset:float in [-.842,-.573,.574,.833]:
			var lip:=absf(offset)>.63
			row.append(axis+side*(offset+_j(.088 if lip else .022))+Y*(-.057 if lip else .002))
		if previous:
			for j in 3:
				var tint:=Color("635447") if j==1 else Color("896a4e")
				quad(previous[j],row[j],row[j+1],previous[j+1],tint.darkened(_j(.058)))
		previous=row
	# A bevel at the shoe, two worn margins and piano keys at touchdown.
	quad(toe-side*.58+Y*.068,toe+along*.33-side*.58,toe+along*.33+side*.58,toe+side*.58+Y*.068,CAST)
	for sign_:float in [-1.,1.]:
		var rail:=side*.493*sign_+Y*.009
		line(toe+along*.313+rail,threshold+rail,.041,LINEN.darkened(.187))
		for i in 2:
			var key:=threshold+side*(.082+i*.159)*sign_+Y*.009
			line(key,key-along*.473,.107,LINEN.darkened(.14))
	# A Glider in plan, nose pointing to the chevrons, just beyond the ramp.
	var wing:=toe+along*1.261+Y*.011
	for s:float in [-1.,1.]:
		var tip:=wing+along*.216+side*.412*s
		quad(wing-along*.079,tip,tip+along*.055,wing+along*.102,LINEN)
	line(wing-along*.142,wing+along*.408,.067,LINEN)
	line(wing+along*.37-side*.138,wing+along*.37+side*.138,.084,LINEN)
	for i in 2:
		var skid:=toe+along*(1.906+i*.568)+Y*.011
		line(skid,skid+along*.354,.045,LINEN.darkened(.22))

const METER_BAY:=Vector3(16.036,0,-11.982)
func _van(at:Vector3):
	const Pool=preload("res://src/yard_trucks.gd")
	# A two-ended gravel apron. The van faces the downhill exit. Keep both
	# mouths under the asphalt and grade the inner edge into the hillside.
	var left:=Vector3(13.28,0.,-10.263)
	var right:=Vector3(18.857,0.,-10.668)
	var previous:Array=[]
	for i in 33:
		var t:=i/32.
		var u:=2.*t-1.
		var centre:=left.lerp(right,t)
		centre.z=lerpf(at.z,centre.z,u*u*absf(u))
		var row:=[]
		for offset:float in [-.761,-.462,.477,.737]:
			var lip:=absf(offset)>.58
			row.append(centre+Z*(offset+_j(.065 if lip else .019))+Y*(-.052 if lip else .013))
		if previous:
			for j in 3:
				var tint:=Color("635042") if j==1 else Color("7b6047")
				quad(previous[j],row[j],row[j+1],previous[j+1],tint.darkened(_j(.074)))
			if absf(u)>.34:
				for sign_:float in [-1.,1.]:
					var a:Vector3=previous[1].lerp(previous[2],.5+.251*sign_)+Y*.009
					var b:Vector3=row[1].lerp(row[2],.5+.251*sign_)+Y*.009
					line(a,b,.074+_j(.013),CAST)
		previous=row
	at+=Y*.013
	block(at-Y*.026,Vector3(1.927,.064,.938),.086,CAST)
	for side:float in [-1.,1.]:
		var limit:=at+X*.82*side+Y*.009
		line(limit-Z*.416,limit+Z*.362,.037,LINEN)
	park(at+Y*.008,PI+.013,Pool.METER)

# Three flush scales: the ticket window, south road and depot approach.
# The latter two report to the same office, without roadside controls.
const BED:=3.03
const TRACK:=1.784
const WEIGHBRIDGES:=[
	Rect2(-25.995,-3.03,BED+.72,TRACK),
	Rect2(6.595,9.218,BED+.72,TRACK),
	Rect2(-22.995,7.62,BED+.72,TRACK)
]
const CONCRETE:=Color("524d46")
const Shop=preload("res://src/yard_steel.gd")

func _scale(footprint:Rect2):
	# A moving slab inside a flush concrete collar. Leave narrow dark
	# expansion joints between the bearing ends and the approach aprons.
	var deck:=_p(footprint.get_center(),.0455)
	block(deck-Y*.029,Vector3(BED+.72,.058,TRACK),.042,CONCRETE)
	var length:=X*BED*.5
	var width:=Z*(TRACK*.5-.11)
	line(deck-length+Y*.001,deck+length+Y*.001,TRACK-.15,TAR)
	line(deck-length+X*.038+Y*.002,deck+length-X*.038+Y*.002,TRACK-.22,Color("45423f"))
	for s:float in [-1.,1.]:
		var margin:=deck+width*s+Y*.003
		line(margin-length+X*.038,margin+length-X*.038,.028,Color("595550"))
		var end:=deck+length*s+Y*.003
		for side:float in [-1.,1.]:
			var cell:=end-X*.14*s+Z*.632*side
			line(cell-X*.085,cell+X*.085,.118,CAST)
			for dx:float in [-.05,.05]:
				var stud:=cell+X*dx+Y*.001
				line(stud-X*.012,stud+X*.012,.029,ZINC)
		# Wheel rub belongs to the slab, away from the inspection covers.
		var wheel:=deck+Z*.386*s+Y*.003
		for i in 9:
			var at:=wheel+X*((i-4)*.31)+Z*_j(.016)
			line(at-X*.155,at+X*.155,.148,Color("3b3835").darkened(_j(.053)))

func _weigh_office():
	var hut:=_p(HARD[0].get_center())
	# Ticket window, sill and meter cabinet served by a buried signal cable.
	block(hut+Y*.642,Vector3(1.31,1.38,.84),.049,TIMBER)
	for k in 9:
		var at:=hut+X*(k-4)*.141+Z*.42+Y*.36
		box(at,Vector3(.136,.797,.06),PINE.darkened(_j(.154)))
	box(hut+Y*.965+Z*.43,Vector3(1.16,.449,.049),TAR)
	for k in 2:
		box(hut+Y*.969+Z*.463+X*(k-.5)*.517,Vector3(.459,.354,.047),PATINA)
	beam(hut-X*.56+Y*.713+Z*.533,hut+X*.56+Y*.713+Z*.533,.149,.049,ZINC)
	roof(hut-Z*.52+Y*1.549,Z*1.083-Y*.179,1.496,[ZINC,PATINA,CAST,RUST])
	box(hut+X*.64+Y*.4,Vector3(.161,.289,.224),PATINA)
	pipe(hut+X*.687+Y*.39,hut+X*.687-Y*.046,.032,TAR,5)
	# The folded enamel fascia sits on two angle irons above the window.
	var board:=hut+Y*1.456+Z*.649
	for side:float in [-1.,1.]:
		var foot:=hut+X*.559*side
		beam(foot+Y*1.207+Z*.392,foot+Y*1.33+Z*.666,.06,.046,CAST)
	var up:=(Y-Z*.347).normalized()
	var face:=X.cross(up)
	Shop._panel(self,board,X*.693,up*.176,.052,ZINC)
	Shop._panel(self,board+face*.007,X*.67,up*.157,.009,Color("293f3d"))
	Shop._stamp(self,board+face*.014,X*.507,up*.113,"WEIGH")
	for side:float in [-1.,1.]:
		Shop._disk(self,board+face*.014+X*.593*side,face,.021,BRASS)
	# Mechanical needle recessed below the ticket window.
	var dial:=hut-X*.286+Z*.462+Y*.394
	Shop._turn(self,dial,Z,[[-.049,.209],[.018,.21],[.037,.171]],[CAST,ZINC,LINEN],20)
	for k in range(-4,5):
		var radial:=Y.rotated(Z,k*.432)
		Shop._strut(self,dial+Z*.041+radial*.119,dial+Z*.041+radial*.159,.012,TAR)
	Shop._strut(self,dial+Z*.05,dial+Z*.05+Y.rotated(Z,1.728)*.133,.017,RUST)
	Shop._disk(self,dial+Z*.063,Z,.026,CAST)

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

# Armoured cable follows the back of the pipe rack. All branches reach
# the cabinet from below. A second duct crosses the road to the lift pumps.
const RISERS:=[14,13,8,7]
const TRAY:=13.576
const BRANCH:=Vector2(-6.365,-5.736)
const DUCT:=-.421
const TERMINALS:=[Vector3(-21.026,.916,5.552),Vector3(-6.43,.95,11.866),Vector3(5.299,.922,5.336)]

func _power(m):
	var feet:Array[Vector3]=[]
	for index in RISERS:
		var foot:=_p(m.SCENERY[index][1],DUCT)
		feet.append(foot)
		pipe(foot,Vector3(foot.x,.231,foot.z),.067,PATINA,8)
		if foot.z>10.:
			var join:=Vector3(foot.x,DUCT,TRAY)
			pipe(join,foot,.061,CAST,8)
			if index!=RISERS[2]:
				pipe(join,join+Y*(.25-DUCT),.049,PATINA,7)
	# Only the insulated duct crosses the live lane. Do not duplicate the
	# service poles at opposite ends or drape a lead through a returning load.
	pipe(feet[2],feet[3],.068,CAST,8)
	pipe(Vector3(MAIN[2][0].x,DUCT,TRAY),Vector3(MAIN[1][-1].x,DUCT,TRAY),.061,CAST,8)
	# A second short sleeve drops below the southbound yard take-off.
	pipe(Vector3(BRANCH.x,DUCT,TRAY),Vector3(BRANCH.y,DUCT,TRAY),.061,CAST,8)
	for run in [Vector2(-27.18,MAIN[2][0].x),Vector2(MAIN[1][-1].x,BRANCH.x),Vector2(BRANCH.y,feet[2].x)]:
		var first:=Vector3(run.x,.25,TRAY)
		var last:=Vector3(run.y,.25,TRAY)
		pipe(first,last,.046,CAST,7)
		for end:Vector3 in [first,last]:
			pipe(Vector3(end.x,DUCT,end.z),end,.049,PATINA,7)
			pipe(end-X*.06,end+X*.042,.072,ZINC,7)
		var clamps:=ceili(first.distance_to(last)/1.48)
		for i in clamps:
			var q:=first.lerp(last,(i+.47)/clamps)
			if q.x< -21.09:pipe(q-Y*.331,q,.041,ZINC,6)
			else:beam(q-Z*.292-Y*.078,q-Y*.052,.062,.052,ZINC)
			pipe(q-X*.039,q+X*.039,.069,BRASS if i%4==1 else ZINC,7)
	# Separate service tails for the depot, workshop and pump starter.
	for i in TERMINALS.size():
		var at:Vector3=TERMINALS[i]
		var takeoff:=Vector3(at.x,DUCT,at.z)
		pipe(feet[[0,1,3][i]],takeoff,.048,CAST,7)
		pipe(takeoff,at,.046,CAST,7)
		if i<2:
			block(at-Y*.079,Vector3(.204,.274,.183),.036,PATINA)
			beam(at+Z*.096-X*.068,at+Z*.096+X*.068,.018,.058,BRASS)
	_witness(feet[2],feet[3],BRASS)
	for pair in ROAD_SLEEVES:
		_witness(_p(pair[0]),_p(pair[1]),PATINA)

# A narrow repaved seam and a pair of recessed, colour-keyed castings
# show the route of a buried line without looking like another road trap.
func _witness(a:Vector3,end:Vector3,paint:Color):
	a.y=.043
	end.y=.043
	var dir:=a.direction_to(end)
	var lateral:=dir.cross(Y)
	beam(a-Y*.066,end-Y*.066,.231,.117,Color("483f37"))
	line(a-Y*.006,end-Y*.006,.159,Color("564e44"))
	for sign_z:float in [-1.,1.]:
		var foot:Vector3=(a if sign_z>0. else end)+dir*sign_z*.48
		block(foot+Y*.013,Vector3(.39,.118,.282),.046,CAST)
		var cap:=foot+Y*.076
		line(cap-dir*.103,cap+dir*.103,.316,ZINC)
		line(cap+Y*.005-dir*.063,cap+Y*.005+dir*.063,.231,paint)
		for s:float in [-1.,1.]:
			var bolt:=cap+lateral*.135*s
			pipe(bolt,bolt+Y*.018,.021,CAST,6)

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
						line(prev[k]+Y*.009+shift,row[k]+Y*.009+shift,wear.randf_range(.034,.067),Color("b29371"))
			prev=row
			step+=1
