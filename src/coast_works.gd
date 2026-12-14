extends Node3D
## The intake, louvred motor hall, sluice and harbour light are separate
## silhouettes. Steelwork and spill light are baked into the deck batches.
const Batch:=preload("res://src/fieldworks.gd")
const Signs:=preload("res://src/soft_ground.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const INK:=Color("1a292e")
const BLACK:=Color("1e2422")
const STEEL:=Color("586d6c")
const BLUE:=Color("374f5b")
const TEAL:=Color("386e65")
const RED:=Color("a0583c")
const OXIDE:=Color("774232")
const HARD:=Color("a2ab94")
const CREAM:=Color("d4cba9")
const AMBER:=Color("dba143")
const BULB:=Color("efcf8a")
const MINT:=Color("7cd2bd")
var b:Batch
var glow:Batch
var impellers:Array[Node3D]=[]
var lamps:Array[Node3D]=[]
var drums:Array[Node3D]=[]
var sluice:Node3D

func build(surface:Batch,lighting:Batch,anchors:Dictionary):
	b=surface
	glow=lighting
	_intake(anchors.intake)
	_hall(anchors.hall)
	_gate(anchors.gate)
	_beacon(anchors.beacon)
	_feed(anchors.manifold,anchors.outfall)
	_lock(anchors.penstock)
	_accumulator(anchors.tanks)
	# The cable follows the quay, tucked behind the open valve gallery.
	var taps:=b.feed([Vector3(-25.791,0,-4.355),Vector3(-25.922,0,.346),Vector3(-25.526,0,5.396)])
	b.lead(taps[-1],Vector3(-23.723,1.312,3.598),.437)
	b.fence(Vector3(-25.376,-.046,-.309),Vector3(-21.149,-.063,-.243),4)
	b.lead(anchors.gate+Y*2.717-X*1.182,anchors.gate+Y*2.681+X*1.145,.411)
	b.supply(Vector3(8.557,.286,-5.019),Vector3(6.181,.314,-5.076),.133,.0)
	b.fence(Vector3(18.39,-.067,-5.178),Vector3(23.691,-.086,-5.111),4)
	_harbour_lamp(Vector3(-8.45,0,-13.88))
	_harbour_lamp(Vector3(21.39,0,13.86))
	_depot(anchors.depot)
	b=null
	glow=null

func _wall(p:Vector3,w:float,d:float):
	b.block(p,Vector3(w+.29,.199,d+.29),.263,INK)
	b.block(p+Y*.147,Vector3(w,.151,d),.14,STEEL)
	for s in [-1.,1.]:
		var corner:Vector3=p+X*s*(w*.5-.208)+Y*.238+Z*(d*.5-.134)
		for j in 3:
			var at:Vector3=corner-X*s*.215*j
			b.line(at-Z*.097,at+Z*.097-X*.081,.106,AMBER)

func _ladder(p:Vector3,rungs:int):
	var h:=(rungs+1)*.207
	for s in [-1.,1.]:
		var at:Vector3=p+X*.176*s
		b.pipe(at,at+Y*h,.035,AMBER,5)
	for i in rungs:
		var q:=p+Y*.207*(i+1)
		b.beam(q-X*.187,q+X*.187,.061,.041,HARD)

func _light(p:Vector3):
	b.block(p,Vector3(.356,.23,.294),.048,INK)
	glow.box(p+Z*.151,Vector3(.254,.146,.038),BULB)
	glow.pool(p+Z*.203,Vector2(.572,.59),Color(AMBER,.417))
	var low:=Vector3(p.x,.024,p.z+.51)
	glow.pool(low,Vector2(.87,1.21),Color(AMBER,.316))
	for j in 7:
		var at:=low+Z*j*.127-X*.241*cos(j*4.4)+Y*.003*j
		glow.line(at,at+X*(.22+.106*sin(j*1.98)),.058,Color(BULB,.27))

func _pipe(a:Vector3,z:Vector3,r:float,c:Color):
	var axis:=a.direction_to(z)
	b.pipe(a,z,r,c)
	var lengths:=ceili(a.distance_to(z)/1.59)
	for i in lengths:
		var p:=a.lerp(z,(i+.21+b.wear.randf_range(-.173,.183))/lengths)
		b.pipe(p-axis*.056,p+axis*.071,r*1.16,INK)
		b.pipe(p-axis*.049,p+axis*.013,r*1.191,HARD if i%3!=2 else RED)
		if i==lengths-1:
			var repair:=p+axis*.16
			b.pipe(repair,repair+axis*.174,r*1.041,TEAL)

func _impeller(p:Vector3,r:float):
	var axis:=Signs.FACE
	var up:=Signs.RISE
	b.pipe(p-axis*.397,p,r,BLACK,16)
	b.pipe(p,p+axis*.08,r*.95,RED,16)
	b.pipe(p+axis*.079,p+axis*.156,r*.861,INK,16)
	for j in 10:
		var angle:=TAU*j/10.
		var q:=p+(X*cos(angle)+up*sin(angle))*r*.916
		b.pipe(q+axis*.076,q+axis*.135,r*.042,HARD,5)
	var fly:=Batch.new()
	for j in 6:
		var blade:=X.rotated(Z,TAU*j/6.)
		var turn:=blade.rotated(Z,.364)
		fly.quad(blade*.142,blade*.78,turn*.728,turn*.23+Z*.12,TEAL)
		fly.triangle(blade*.147+Z*.092,blade*.811,blade.rotated(Z,-.186)*.769,HARD)
	fly.pipe(Vector3.ZERO,Z*.231,.206,AMBER,8,.169)
	fly.pipe(Z*.232,Z*.274,.107,INK)
	for i in fly.verts.size(): fly.verts[i]*=r
	var rotor:=fly.finish("Impeller")
	add_child(rotor)
	rotor.position=p+axis*.194
	impellers.append(rotor)

func _intake(p:Vector3):
	_wall(p,3.029,3.675)
	b.block(p-Z*.529+Y*.84,Vector3(2.71,1.48,2.19),.221,OXIDE)
	for s in [-1.,1.]:
		var post:Vector3=p+X*1.191*s
		b.block(post+Y*.983+Z*.411,Vector3(.349,1.817,1.989),.112,STEEL)
		_pipe(post-Z*3.757+Y*.806,post-Z*.482+Y*.806,.213,RED)
		b.pipe(post-Z*3.764+Y*.917,post-Z*3.764-Y*.861,.212,RED)
		b.block(post-Z*3.76+Y*.779,Vector3(.55,.437,.488),.102,OXIDE)
		_light(post+Y*1.871+Z*1.261)
	_impeller(p+Z*.163+Y*1.549,1.244)
	# Intake bars sit ahead of the rotor opening.
	for i in 10:
		var q:=p+X*.199*(i-4.5)+Z*1.324
		b.beam(q-Z*.74+Y*.674,q+Y*.235,.061,.089,INK)
	b.beam(p+Z*1.29+Y*.274-X*1.24,p+Z*1.29+Y*.274+X*1.24,.154,.123,RED)
	_ladder(p-X*1.154+Z*1.441+Y*.19,7)

func _hall(p:Vector3):
	_wall(p,4.113,3.473)
	b.block(p+Y*.919,Vector3(3.784,1.448,2.701),.17,OXIDE)
	for i in 3:
		var at:=p+X*(i-1)*1.169
		b.block(at+Y*1.422,Vector3(1.123,1.254,2.762),.082,RED)
		var front:=at+Z*1.409
		b.box(front+Y*.947,Vector3(.921,1.31,.133),INK)
		for j in 5:
			var vent:=front+Y*(.478+j*.142)+Z*.103
			b.beam(vent-X*.359,vent+X*.359,.086,.067,STEEL)
		glow.box(front+Y*1.37+Z*.088,Vector3(.756,.246,.06),Color(AMBER,.79))
		for k in 3:
			b.box(front+Y*1.374+Z*.144+X*.173*(k-1),Vector3(.041,.28,.037),BLACK)
		var high:=at+Y*2.46-Z*.964
		var low:=at+Y*1.97+Z*1.54
		b.beam(high,low,1.157,.112,INK)
		var stock:Array=[[TEAL,TEAL,STEEL],[OXIDE,TEAL,TEAL],[STEEL,HARD,TEAL]][i]
		b.roof(high+Y*.116,low-high,1.169,stock)
		b.roof(high+Y*.129,-Z*.563-Y*.371,1.169,[OXIDE,STEEL,STEEL],false)
		# Roof hatches and a weathered strip on the windward seam.
		var hatch:=high.lerp(low,.417)+Y*.172
		b.block(hatch,Vector3(.67,.155,.826),.073,INK)
		for k in 4:
			var louvre:=hatch+Y*.086+Z*(k-1.5)*.18
			b.beam(louvre-X*.253,louvre+X*.253,.087,.051,STEEL)
		var ridge:=high+Z*.072
		b.box(ridge-Y*.274,Vector3(1.091,.407,.234),INK)
		glow.box(ridge-Y*.247+Z*.149,Vector3(.915,.189,.055),Color(BULB,.834))
	for s in [-1.,1.]:
		var a:Vector3=p+X*1.85*s+Z*1.272+Y*1.67
		_light(a)
		var vent:Vector3=p+X*1.544*s-Z*1.217
		b.pipe(vent+Y*1.63,vent+Y*2.914,.193,STEEL)
		b.pipe(vent+Y*2.681,vent+Y*2.791,.215,CREAM)
		b.pipe(vent+Y*2.898,vent+Y*3.001,.262,INK)
	_ladder(p+X*1.715+Z*1.498+Y*.174,9)
	# Main compression manifold and paired elbows enter through the west.
	for s in [-1.,1.]:
		var at:Vector3=p-X*1.689-Z*.523+Z*.253*s+Y*.732
		var bend:=at-X*.578
		_pipe(at,bend,.192,RED)
		_pipe(bend,bend-Z*1.556,.193,OXIDE)
		b.pipe(bend-Y*.149,bend+Y*.152,.233,OXIDE)

func _gate(p:Vector3):
	_wall(p,3.304,2.328)
	for side in [-1.,1.]:
		var foot:Vector3=p+X*1.21*side
		b.block(foot+Y*1.387,Vector3(.557,2.467,1.599),.154,STEEL)
		b.block(foot+Y*2.426,Vector3(.691,.552,1.713),.084,RED)
		b.beam(foot+Z*.697+Y*.216,foot+Z*.697+Y*2.53,.207,.142,INK)
		_light(foot+Y*2.594+Z*.861)
		b.pipe(foot-Z*.46+Y*2.797,foot+Z*.449+Y*2.797,.238,INK)
		b.pipe(foot+Z*.422+Y*2.797,foot+Z*.47+Y*2.797,.198,AMBER)
		var wheel:=Batch.new()
		for i in 3:
			var d:=X.rotated(Z,i*PI/3.)*.198
			wheel.beam(-d,d,.053,.061,INK)
		var winding:=wheel.finish("WindingGear")
		add_child(winding)
		winding.position=foot+Z*.497+Y*2.797
		drums.append(winding)
	b.box(p+Y*2.428,Vector3(2.538,.271,.741),RED)
	b.box(p+Y*2.668,Vector3(2.571,.115,.813),INK)
	for j in 9:
		var top:=p+Y*2.732+X*(j-4)*.247
		b.beam(top-Z*.299,top+Z*.299,.141,.057,STEEL)
	b.block(p+Y*.237,Vector3(2.033,.106,2.183),.067,BLACK)
	for j in 9:
		var a:=p+X*(j-4)*.206+Y*.311
		b.beam(a-Z*1.034,a+Z*1.09,.097,.093,TEAL)
	var door:=Batch.new()
	door.block(Vector3.ZERO,Vector3(1.913,1.648,.343),.073,TEAL)
	for i in 5:
		door.box(Y*.273*(i-2)+Z*.194,Vector3(1.923,.102,.094),INK)
	for s in [-1.,1.]:
		door.beam(-Y*.626+X*s*.842+Z*.241,Y*.63+Z*.241,.122,.163,HARD)
		door.box(X*s*.843+Y*.814,Vector3(.049,1.282,.056),INK)
	for i in 8:
		var q:=X*(i-3.5)*.227-Y*.745+Z*.237
		door.beam(q-X*.058-Y*.073,q+X*.058+Y*.073,.097,.086,AMBER)
	sluice=door.finish("FloodGate")
	add_child(sluice)
	sluice.position=p+Z*.307
	_ladder(p-X*1.231+Z*.83+Y*.179,10)

func _projector(p:Vector3,length:float):
	var pivot:=Node3D.new()
	pivot.position=p
	add_child(pivot)
	lamps.append(pivot)
	var housing:=Batch.new()
	housing.pipe(-X*.358,X*.239,.237,RED,10,.322)
	housing.pipe(X*.231,X*.397,.351,INK,10)
	housing.pipe(-X*.236-Z*.281,-X*.236+Z*.281,.149,STEEL,8)
	pivot.add_child(housing.finish("Housing"))
	var light:=Batch.new()
	light.pipe(X*.397,X*.429,.286,BULB,10)
	light.pool(X*.432+Y*.052,Vector2(.75,.56),Color(BULB,.369))
	var foot:=Vector3(length,-p.y+.061,0)
	for s in [-1.,1.]:
		var tip:Vector3=X*.428+Z*s*.231
		var edge:Vector3=foot+Z*s*(.38+.176*length)
		light.quad(X*.423,tip,edge,foot,Color(BULB,.184))
		for j in [-5,-4,-3]:
			light.colors[j]=Color(BULB,.027)
	light.pool(foot,Vector2(1.066+length*.111,1.016),Color(BULB,.412))
	pivot.add_child(light.finish("Sweep",true))

func _beacon(p:Vector3):
	_wall(p,2.971,2.716)
	var foot:=p+X*.158
	b.block(p-X*.73+Y*.61,Vector3(1.41,.898,1.655),.132,OXIDE)
	b.block(p-X*.731+Y*1.046,Vector3(1.61,.163,1.738),.102,INK)
	for row in [[.17,.579,.979,.874,INK],[.56,1.082,.865,.774,RED],[1.07,1.546,.786,.718,CREAM],
			[1.54,2.081,.719,.636,RED],[2.069,2.35,.657,.614,CREAM],[2.31,2.492,.858,.872,INK]]:
		b.pipe(foot+Y*row[0],foot+Y*row[1],row[2],row[4],12,row[3])
	for j in 12:
		var a:=foot+X.rotated(Y,j*TAU/12.)*.789+Y*2.434
		var z:=foot+X.rotated(Y,(j+1)*TAU/12.)*.789+Y*2.791
		b.pipe(a,a+Y*.362,.033,INK,5)
		b.beam(a+Y*.355,z,.061,.052,AMBER)
	b.pipe(foot+Y*2.428,foot+Y*2.871,.291,STEEL)
	_projector(foot+Y*3.016,4.573)
	_ladder(p-X*.756+Z*.911+Y*.213,5)
	_light(p+X*.965+Z*.811+Y*.759)

func _depot(p:Vector3):
	_wall(p,3.11,2.84)
	var body:=p+X*.429
	b.block(body+Y*.594,Vector3(2.217,.922,2.215),.271,INK)
	b.pipe(body+Y*.754,body+Y*2.221,1.081,BLUE,16)
	for h in [.88,1.19,1.912,2.19]:
		var ring:Vector3=body+Y*h
		b.pipe(ring,ring+Y*.121,1.106,INK,16)
		b.pipe(ring+Y*.073,ring+Y*.127,1.119,HARD,16)
	b.pipe(body+Y*2.307,body+Y*2.519,1.142,TEAL,16,.654)
	b.pipe(body+Y*2.52,body+Y*2.631,.497,INK,12)
	b.pipe(body+Y*2.614,body+Y*2.744,.404,BLUE,12)
	for i in 10:
		var d:=X.rotated(Y,TAU*i/10.)
		b.beam(body+d*1.088+Y*2.37,body+d*.588+Y*2.581,.068,.072,INK)
	b.pipe(body+Y*2.744,body+Y*2.788,.163,HARD)
	for s in [-1.,1.]:
		var elbow:Vector3=body-X*1.183+Z*.47*s+Y*1.514
		b.pipe(elbow-Y*1.288,elbow+Y*.157,.163,BLUE)
		b.pipe(elbow,elbow+X*.459,.177,BLUE)
		b.pipe(elbow-Y*.43,elbow-Y*.282,.193,CREAM)
	var rise:=Signs.RISE
	var face:=Signs.FACE
	var q:=body+Y*1.502+Z*1.391
	b.pipe(q-face*.222,q+face*.081,.71,INK,12)
	b.pipe(q+face*.078,q+face*.124,.61,BLUE,12)
	var center:=q+face*.211-rise*.116
	glow.triangle(center-X*.293,center+X*.293,center+rise*.621,MINT)
	for i in 8:
		var a:=PI*i/8.
		var u:=PI*(i+1)/8.
		glow.triangle(center,center+(X*cos(a)-rise*sin(a))*.293,center+(X*cos(u)-rise*sin(u))*.293,MINT)
	_ladder(body+X*.878+Z*.979+Y*.226,10)
	_light(p-X*1.345+Z*.961+Y*1.14)

func advance(time:float):
	for fan in impellers:
		fan.basis=Basis(X,Signs.RISE,Signs.FACE)*Basis(Z,-time*1.672)
	for i in lamps.size():
		lamps[i].rotation.y=-(.732+i*1.25+time*(.578+.144*i))
	sluice.position.y=1.24+.179*sin(time*.382)
	for i in drums.size():
		drums[i].rotation.z=sin(time*.382)*(.77 if i else -.77)

func _harbour_lamp(p:Vector3):
	b.block(p+Y*.152,Vector3(.696,.398,.738),.119,INK)
	b.pipe(p+Y*.259,p+Y*1.658,.167,OXIDE,8,.111)
	for j in 3:
		var q:=p+Y*(.476+j*.372)
		b.pipe(q,q+Y*.122,.162,CREAM)
	b.pipe(p+Y*1.504,p+Y*1.61,.216,INK)
	_projector(p+Y*1.846,3.668)

# The long western feed is an old, bolted casting. Amber valve handwheels
# sit above the shutoffs where the two shore lines meet the street main.
func _feed(p:Vector3,outfall:Vector3):
	_wall(p,5.21,4.48)
	for i in 3:
		var valve:=p+X*(i-1)*1.42+Y*.77
		var low:=valve+Z*1.49
		var high:=valve-Z*1.68
		_pipe(high,low,.274,RED if i==1 else OXIDE)
		b.pipe(low-Y*.81,low+Y*.063,.307,STEEL)
		b.pipe(high-Y*.822,high+Y*.081,.311,STEEL)
		b.pipe(valve-Y*.103,valve+Y*.475,.324,BLACK)
		b.pipe(valve+Y*.461,valve+Y*.864,.138,HARD)
		var wheel:=valve+Y*.874
		var rim:=b.ring(wheel.x,wheel.y,wheel.z,.496,.496,12)
		for j in 12:
			b.beam(rim[j],rim[(j+1)%12],.081,.092,AMBER)
			if j%3==0:b.beam(rim[j],wheel,.078,.094,RED)
		b.pipe(wheel-Y*.093,wheel+Y*.073,.153,INK)
		var end:=outfall+X*(i-1)*1.71+Z*(.22*i-.636)
		var elbow:=end+Y*(1.11-.14*i)
		var shore:=elbow+Z*6.28
		_pipe(shore,elbow,.375,OXIDE)
		_pipe(elbow+Y*.12,end+Y*.417,.369,STEEL)
		b.pipe(end+Y*.285,end+Y*.47,.492,BLACK)
		b.pipe(shore-Y*2.18,shore+Y*.147,.377,STEEL)
		b.pipe(shore+Y*.115,shore+Y*.234,.409,RED)
		for j in 3:
			var brace:=end+Z*(2.36+j*.73)
			b.block(brace+Y*.283,Vector3(.743,.71,.262),.063,INK)
	_pipe(p-X*2.467-Z*1.68+Y*.716,p+X*2.438-Z*1.68+Y*.716,.338,STEEL)

# Twin chain hoists lift the debris screen on the north quay.
func _lock(p:Vector3):
	for i in [-1.,1.]:
		var foot:Vector3=p+X*3.48*i
		var high:=foot+Y*2.829
		for side in [-1.,1.]:
			var toe:Vector3=foot+Z*1.892*side
			b.block(toe+Y*.176,Vector3(.965,.373,.83),.135,INK)
			b.beam(toe+Y*.291,high,.288,.315,RED)
			b.beam(toe.lerp(high,.45),high-Y*.431,.092,.112,HARD)
		b.block(high,Vector3(.762,.82,1.067),.093,OXIDE)
		_light(high+Y*.441+Z*.256)
	b.beam(p-X*3.98+Y*2.94,p+X*3.98+Y*2.94,.531,.542,INK)
	for i in 21:
		var a:=p+X*(i-10)*.342
		b.beam(a-Z*.767+Y*.094,a+Y*1.321,.132,.15,STEEL)
		if i%2==0:b.box(a+Z*.288+Y*2.964,Vector3(.346,.224,.064),AMBER)
	b.beam(p-X*3.29+Y*1.306,p+X*3.29+Y*1.306,.355,.326,RED)
	for i in [-1.,1.]:
		var drum:Vector3=p+X*1.765*i+Y*3.297
		b.pipe(drum-X*.591,drum+X*.59,.326,TEAL)
		for j in [-1.,1.]:
			var ring:Vector3=drum+X*.475*j
			b.pipe(ring-X*.045,ring+X*.045,.393,OXIDE)
			b.beam(ring,ring-Y*1.936,.058,.072,BLACK)

func _accumulator(p:Vector3):
	_wall(p,3.329,4.734)
	for i in [-1.,1.]:
		var foot:Vector3=p+Z*1.15*i
		var cap:Vector3=foot+Y*(1.502-.334*i)
		b.pipe(foot,cap,1.093,TEAL,14)
		# Brackish water creeps under the top band and eats the enamel.
		for j in range(-3,4):
			var radial:=Z.rotated(Y,j*TAU/14.)
			var tangent:=radial.cross(Y)
			var start:=cap+radial*1.074-Y*.028
			var tip:=start-Y*(.24+.62*absf(sin(j*2.34+foot.x)))
			b.triangle(start-tangent*.085,start+tangent*.064,tip,RED)
			b.triangle(start+tangent*.071,start+tangent*.104,tip+tangent*.083,OXIDE)
		b.pipe(cap,cap+Y*.189,1.103,HARD,14,.852)
		b.pipe(cap+Y*.18,cap+Y*.245,.847,STEEL,14)
		for amount in [.11,.591,.974]:
			var ring:=foot.lerp(cap,amount)
			b.pipe(ring,ring+Y*.085,1.119,INK,14)
		var crown:=cap+Y*.413
		b.pipe(cap,crown,.251,OXIDE)
		_pipe(crown,crown-X*1.463,.114,RED)
		_pipe(crown-X*1.463,foot-X*1.463,.117,RED)
		_ladder(foot+Z*1.069+Y*.065,6 if i<0 else 5)
