extends RefCounted
## The arches carry one iron main. A gravity tank supplies two street
## cocks. Each cock is swept back behind the vehicle's swept path.
const B=preload("res://src/fieldworks.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const SHALE:=Color("51484b")
const MARL:=Color("998579")
const LIME:=Color("bea98e")
const IRON:=Color("403c3d")
const RUST:=Color("824932")
const COPPER:=Color("657c70")
const EDGE:=Color("956c51")
const BRASS:=Color("b48b4b")
const COAL:=Color("312c32")
const WATER:=Color("619795")
const GRIT:=Color("74655e")
const GAUGE:=Vector3(.04,.88,3.647)
const H:=2.26

static func gallery(b:B):
	# Stone corbels carry the maintenance way. The pier foundations
	# extend behind the skyline, so neither pipe nor path ends in view.
	var top:=Vector3(.04,2.53,-21.)
	var end:=Vector3(.04,2.53,-.329)
	var span:=(end.z-top.z)/9.
	for i in 10:
		var head:=top+Z*span*i
		var foot:=head-Y*2.53
		if i==9:break
		b.block(foot+Y*.208,Vector3(1.38,.61,.91),.083,GRIT)
		b.block(head-Y*1.35,Vector3(.94,2.236,.61),.037,MARL.darkened(.048*(i%3)))
		for h in 3:
			var lift:=head-Y*(.46+h*.63)
			b.block(lift,Vector3(.982,.071,.636),.025,GRIT)
		b.block(head-Y*.296,Vector3(1.32,.18,.889),.06,LIME)
		b.block(head-Y*.068+Z*span*.5,Vector3(1.42,.25,span-.003),.018,MARL)
		for s:float in [-1.,1.]:
			var rail:=head+X*s*.65
			b.box(rail+Z*span*.5,Vector3(.139,.239,span),GRIT)
			b.beam(rail+Y*.052,rail+Y*.707,.047,.061,IRON)
			b.beam(rail+Y*.697,rail+Y*.697+Z*span,.041,.033,EDGE)
			var bracket:=rail-X*.27*s
			b.beam(bracket-Y*.958+Z*.189,bracket-Y*.129+Z*1.04,.124,.164,GRIT)
			if i>0:b.beam(bracket-Y*.958-Z*.189,bracket-Y*.129-Z*1.04,.124,.164,GRIT)
		b.box(head+Y*.113,Vector3(.944,.207,.307),IRON)
		var joint:=head+Y*.41
		b.pipe(joint,joint+Z*span,.342,COPPER.darkened(.046*(i%3)),16)
		b.pipe(joint-Z*.067,joint+Z*.072,.4,IRON,18)
		b.pipe(joint-Z*.03,joint+Z*.03,.406,BRASS if i==7 else EDGE,18)

	b.pipe(end+Y*.41,end+Y*.41+Z*.563,.341,COPPER,16)
	b.pipe(end+Y*.41,end+Y*.41+Z*.103,.381,EDGE,16)

static func wheel(b:B,hub:Vector3,r:float):
	b.pipe(hub-Y*.07,hub+Y*.11,.066,BRASS,8)
	for i in 16:
		var side:=X.rotated(Y,TAU*i/16.)
		var next:=X.rotated(Y,TAU*(i+1)/16.)
		b.pipe(hub+side*r,hub+next*r,.032,RUST if i%5 else EDGE,6)
		if i%4==0:b.beam(hub,hub+side*r,.036,.028,EDGE)

static func tank(b:B):
	var c:=Vector3(.04,0,1.78)
	b.pipe(c-Y*.061,c+Y*.172,2.318,GRIT,40)
	b.pipe(c+Y*.172,c+Y*.239,2.234,LIME,40)
	for i in 8:
		var leg:=c+X.rotated(Y,PI*(i+.5)/4)*1.593
		var other:=c+X.rotated(Y,PI*(i+1.5)/4)*1.593
		b.block(leg+Y*.292,Vector3(.286,.243,.302),.04,IRON)
		b.beam(leg+Y*.403,leg+Y*.863,.154,.182,MARL)
		b.beam(leg+Y*.39,other+Y*.854,.074,.066,IRON)
	var floor_:PackedVector3Array=b.ring(c.x,.753,c.z,1.834,1.834,36)
	var upper:PackedVector3Array=b.ring(c.x,3.477,c.z,1.834,1.834,36)
	for j in 36:
		var end:=(j+1)%36
		var paint:=COPPER.darkened(.093+.116*cos(j*4.6))
		var axis:=c.direction_to(floor_[j]-Y*.753)
		var right:=floor_[j].direction_to(floor_[end])
		b.quad(floor_[j],floor_[end],upper[end],upper[j],paint if j not in [12,20,32] else EDGE)
		b.beam(floor_[j],upper[j],.028,.022,paint.darkened(.14))
		if j%4==3:
			var q:=upper[j]+axis*.007+right*.076-Y*.154
			b.triangle(q,q+right*.054,q-Y*(.358+.207*cos(j*1.12)),RUST)
		for run in [1.03,2.32]:
			var bolt:Vector3=floor_[j]+Y*run+axis*.016+right*.04
			b.pipe(bolt,bolt+axis*.019,.022,EDGE,6)
	for h in [.742,.876,1.92,3.16,3.423]:
		b.pipe(c+Y*(h-.031),c+Y*(h+.03),1.868,IRON,36)
		b.pipe(c+Y*(h+.018),c+Y*(h+.048),1.871,EDGE,36)
	# Riveted zinc roof and vent cap.
	var lid:PackedVector3Array=b.ring(c.x,3.478,c.z,1.934,1.934,36)
	var peak:=c+Y*4.174
	for j in 36:
		var end:=(j+1)%36
		b.triangle(lid[j],lid[end],peak,Color("596762").darkened(.088*sin(j*1.21)))
		if not j%2:b.beam(lid[j],peak,.038,.027,EDGE)
	b.pipe(c+Y*3.464,c+Y*3.496,1.939,IRON,36)
	b.pipe(peak-Y*.125,peak+Y*.258,.283,IRON,20)
	b.pipe(peak+Y*.243,peak+Y*.386,.363,COPPER,20,.116)
	for j in 12:
		var rib:=peak+X.rotated(Y,TAU*j/12.)*.283
		b.beam(rib+Y*.072,rib+Y*.219,.05,.025,LIME)
	# Tethered service ladder, with a turnover on the roof.
	var axis:=Vector3(.73,0.,.684).normalized()
	var side:=axis.cross(Y)
	var ladder:=c+axis*2.014
	for s:float in [-1.,1.]:
		var p:=ladder+side*s*.246
		b.pipe(p+Y*.232,p+Y*3.83,.031,IRON)
		b.pipe(p+Y*3.83,p+Y*3.716-axis*.451,.031,EDGE)
		b.pipe(p+Y*3.716-axis*.451,p+Y*3.54-axis*.451,.031,EDGE)
		for h in [.76,1.91,3.189]:b.pipe(p+Y*h,p+Y*h-axis*.234,.024,IRON)
	for j in 11:
		var p:=ladder+Y*(.41+j*.293)
		b.pipe(p-side*.248,p+side*.248,.024,MARL)
	b.box(GAUGE+Y*H*.5,Vector3(.437,H+.14,.141),COAL)
	for j in 21:
		var tick:=GAUGE+Z*.08+Y*(j*H/20.)
		b.box(tick+X*.125,Vector3(.167 if j%5==0 else .078,.032,.022),LIME if j>4 else RUST)
	for s:float in [-1.,1.]:b.beam(GAUGE+X*.227*s,GAUGE+X*.227*s+Y*H,.033,.113,BRASS)

static func gauge()->MeshInstance3D:
	var b:=B.new()
	b.box(Y*H*.5,Vector3(.167,H,.041),Color("89c1b2"))
	var fill:=b.finish("TownReserve")
	fill.position=GAUGE-X*.098+Z*.086
	return fill

static func recess(b:B,p:Vector3):
	b.pipe(p-Y*.062,p+Y*.034,.195,SHALE,14)
	b.pipe(p+Y*.034,p+Y*.042,.178,BRASS,14)
	b.pipe(p+Y*.042,p+Y*.046,.131,COAL,14)

# The kerb sockets stay down until the pump's yoke hoists them. This
# leaves the outside shoulder for motorbikes between connections.
static func cylinder()->MeshInstance3D:
	var b:=B.new()
	b.pipe(-Y*.638,-Y*.16,.107,COPPER,12)
	b.pipe(-Y*.21,-Y*.073,.123,IRON,12)
	b.pipe(-Y*.104,-Y*.017,.094,BRASS,12)
	for s:float in [-1.,1.]:
		var c:Vector3=-Y*.171+X*.098*s
		b.pipe(c-Z*.036,c+Z*.038,.031,EDGE)
	return b.finish("RisingHoseSocket")

static func standpipe(b:B,side:float):
	var c:=Vector3(side*1.62,0.,6.839)
	b.block(c,Vector3(1.27,.203,1.082),.088,GRIT)
	b.block(c+Y*.116,Vector3(1.172,.074,1.006),.079,LIME)
	b.pipe(c+Y*.133,c+Y*1.39,.214,COPPER,19,.171)
	for v in [.185,.647,1.243]:
		b.pipe(c+Y*v,c+Y*(v+.089),.233 if v>.22 else .296,IRON,18)
		b.pipe(c+Y*v,c+Y*(v+.031),.243 if v>.22 else .309,EDGE,18)
	# Return elbow and hand wheels. Fill hoses are stowed inside
	# the perimeter of the stone foundation, outside both turnouts.
	var spout:=c+Y*1.061
	b.pipe(spout-X*side*.296,spout+X*side*.416,.118,BRASS,12)
	b.pipe(spout+X*side*.416,spout+X*side*.416-Y*.234,.116,COPPER,12)
	b.pipe(spout+X*side*.416-Y*.228,spout+X*side*.416-Y*.293,.128,BRASS,12)
	b.pipe(c+Y*1.357,c+Y*1.682,.059,IRON)
	wheel(b,c+Y*1.601,.312)
	for i in 5:
		var at:=c-X*.375*side+Y*(.171+i*.069)
		for j in 12:
			var a:=at+Vector3(.145*cos(j*TAU/12.),.0,.343*sin(j*TAU/12.))
			var q:=at+Vector3(.145*cos((j+1)*TAU/12.),.0,.343*sin((j+1)*TAU/12.))
			b.pipe(a,q,.036,COAL if i%2 else SHALE,5)
	# Water main runs within the square to the dispensing stands.
	var knee:=Vector3(.04,.427,6.839)
	b.supply(knee,c+Y*.427,.166,-.036,COPPER)

static func stopcock(b:B)->MeshInstance3D:
	var at:=Vector3(.04,.427,5.113)
	b.supply(Vector3(.04,.427,3.294),at,.183,-.038,COPPER)
	b.supply(at,Vector3(.04,.427,6.839),.183,-.038,COPPER)
	b.pipe(at-Y*.147,at+Y*.207,.257,IRON,16)
	b.pipe(at+Y*.207,at+Y*.247,.285,EDGE,16)
	b.pipe(at+Y*.242,at+Y*.482,.076,BRASS,12)
	var turning:=B.new()
	wheel(turning,Vector3.ZERO,.427)
	turning.pipe(X*.428,X*.428+Y*.145,.039,BRASS)
	var handle:=turning.finish("MainStopcock")
	handle.position=at+Y*.461
	return handle
