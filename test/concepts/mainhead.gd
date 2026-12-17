extends "res://test/concepts/boss_frame.gd"
## The final draw train. A salvage derrick supports the intake, two
## high-lift pumps share a flywheel, the third carriage is a water tender.
const TITLE:="Head of line"
const KIND:="vehicle"
const PEER:="draw"
const RULE:="Shoot off the reservoir, then the pump. Each severed coupling exposes the next section."
const WIDTH:=11.7
const STOP:="deadwater"
const POST:="repeater"
const TARGET:=Vector3(-1.,0.,-2.58)
const BRASS=Color("ac7841")
const BLACKENED=Color("493d31")
const RED=Color("8e4630")
const SHALE=Color("546866")
const OAT=Color("b7a16d")
var trailers:=[]
var bodies:=[]
var axle_ids:=[]
var locks:=[]
var blowout:=[]
var wheel:Node3D

func _init(branch:int=-1):
	super(branch)
	for j in 3:
		var host:=part_at(self,X*(1-j)*2.293,["Intake","Pump","Reservoir"][j])
		trailers.append(host)
		var b=B.new()
		frame(b,-.994,.975,.533,.947,IRON)
		axle_ids.append(wheels.size())
		axles(host,b,[-.683,-.079,.665],.257,.506,[BRASS,SHALE,RED][j],.52)
		for s:float in SIDES:
			var sill:=Vector3(0.,.61,.552*s)
			panel(b,sill,Vector3(1.94,.098,.042),OAT)
			bolts(b,sill-X*.92+Z*.021*s,sill+X*.92+Z*.021*s,Z*s,12)
			b.beam(sill-X*.916,sill+X*.916,.062,.025,DARK)
			for k in [-.823,-.321,.253,.781]:
				b.beam(sill+X*k,sill+X*k-Y*.13-Z*s*.07,.036,.027,IRON)
		if j<2:
			panel(b,Vector3(-1.029,.403,0.),Vector3(.325,.086,.23),IRON)
			b.pipe(Vector3(-.93,.68,0),Vector3(-1.111,.68,0),.091,DARK,13)
		if j:_coupling(host,b)
		var rig:=part_at(host,Vector3.ZERO,"Upper")
		bodies.append(rig)
		mount(host,b,"Undercarriage")
		match j:
			0:_intake(rig)
			1:_mill(rig)
			2:_tank(rig)
	pose(0.,TARGET)

func _coupling(host:Node3D,b):
	for s:float in SIDES:
		b.beam(Vector3(.873,.417,.388*s),Vector3(1.13,.39,.01*s),.087,.065,IRON)
	b.pipe(Vector3(1.127,.302,0),Vector3(1.127,.482,0),.049,EDGE,11)
	b.pipe(Vector3(.856,.68,0),Vector3(1.111,.68,0),.096,SHALE,14)
	var c=B.new()
	var p:=Vector3(1.146,.68,0.)
	c.pipe(-X*.066,X*.066,.129,RED,16)
	c.pipe(-X*.02,X*.02,.15,OAT,14)
	for s:float in SIDES:
		c.pipe(Z*.116*s,Z*.151*s,.059,IRON,11)
		c.pipe(Z*.151*s,Z*.166*s,.036,CHALK,7)
	locks.append(mount(host,c,"BurstCollar",p))
	var stain=B.new()
	for i in 19:
		var dir:=Vector3(.19*cos(i*.58),.42+.23*sin(i*1.37),.38*sin(i*.95))
		stain.pipe(dir*.25,dir,.015,Color("c7d5c9") if i%4 else BRASS,6,.004)
	blowout.append(mount(host,stain,"WaterHammer",p))

func _intake(host:Node3D):
	var b=B.new()
	# Offset driver's position frees the starboard jib. The suction
	# strainer hangs on two chains from the nose of that jib.
	panel(b,Vector3(.172,.801,-.157),Vector3(.981,.44,.671),RED)
	# Cut-down shutters keep the hose away from the engine vents.
	# Both door skins meet their hinge pins and sit inside the jib.
	for side:float in SIDES:
		var door:=Vector3(.154,.823,-.157+side*.342)
		panel(b,door,Vector3(.757,.364,.026),RED.darkened(.22))
		panel(b,door+Z*side*.017,Vector3(.678,.304,.018),SHALE if side>0 else BLACKENED)
		for i in 6:
			var vent:=door+X*(.015+.044*i)+Z*.034*side
			b.beam(vent-Y*.081,vent+Y*.075-X*.032,.026,.018,IRON)
		for y:float in [-.11,.11]:
			var latch:=door+Y*y-X*.352+Z*side*.015
			b.pipe(latch-Y*.044,latch+Y*.043,.021,EDGE,8)
			bolts(b,latch+X*.062+Z*side*.01,latch+X*.231+Z*side*.01,Z*side,4)
		var bar:=door+X*.297+Y*.065+Z*side*.033
		b.pipe(bar-Y*.042,bar+Y*.046,.013,BRASS,8)
	windows(b,Vector3(.162,1.023,-.157),.645,.941,.31,SHALE,.098)
	panel(b,Vector3(.111,1.376,-.16),Vector3(.95,.06,.797),OAT)
	hand_at(host,Vector3(.044,1.428,-.227),true)
	for s:float in SIDES:
		var bumper:=Vector3(1.145,.221,0.)
		var end:=Vector3(.847,.274,s*.62)
		b.beam(bumper,end,.084,.139,IRON)
		b.beam(bumper+Y*.084,end+Y*.084,.06,.048,CHALK)
		for i in 4:
			var corner:=bumper.lerp(end,i/4.)
			b.beam(corner+X*.051-Y*.081,corner-X*.19+Y*.313,.059,.064,BRASS)
		b.beam(end,end-X*.176+Y*.196-Z*s*.22,.067,.088,IRON)
		marker(b,Vector3(.946,.612,.42*s),X,.042)
	for j in 2:stack(b,Vector3(-.574,.565,-.238+j*.236),1.051+j*.144,1.,BRASS)
	panel(b,Vector3(-.669,.765,0.),Vector3(.522,.37,.885),BLACKENED)
	panel(b,Vector3(-.68,.856,.451),Vector3(.394,.137,.031),RED)
	tally(b,Vector3(-.67,.79,.462),1.,.113)
	var pivot:=Vector3(-.427,.992,.368)
	b.pipe(pivot-Y*.444,pivot,.139,SHALE,17)
	var crown:=Vector3(.374,1.888,.368)
	var tip:=Vector3(.986,1.706,.368)
	for s:float in SIDES:
		var v:=Z*s*.057
		b.beam(pivot+v,crown+v,.039,.095,BRASS)
		b.beam(crown+v,tip+v,.045,.083,BRASS)
		b.pipe(pivot.lerp(crown,.54)+v,tip+v,.014,IRON,9)
	for pin in [pivot,crown,tip]:b.pipe(pin-Z*.1,pin+Z*.1,.073,IRON,12)
	var hub:=Vector3(.871,1.023,.396)
	for s:float in SIDES:b.pipe(tip+Z*.077*s,hub+Z*.081*s+Y*.121,.012,DARK)
	flex(b,[Vector3(-.762,.689,.361),Vector3(-.39,.714,.456),Vector3(.49,.755,.465),hub],.089,SHALE)
	b.pipe(hub-Y*.148,hub+Y*.146,.139,IRON,15)
	for i in 6:
		var top:=hub+Y*(i*.047-.12)
		b.pipe(top,top+Y*.021,.151,EDGE if i%4 else RED,16)
	mount(host,b,"PipeDerrick")

func _mill(host:Node3D):
	var b=B.new()
	panel(b,Vector3(.0,.639,0.),Vector3(1.858,.129,1.036),BLACKENED)
	for j in 2:
		var base:=Vector3(-.556+j*1.114,.717,-.133)
		b.pipe(base,base+Y*.741,.29,SHALE,19,.27)
		for h in [.0,.087,.528,.688]:
			b.pipe(base+Y*h,base+Y*(h+.055),.31,RED if h==.528 else IRON,19)
		b.pipe(base+Y*.743,base+Y*.914,.191,BRASS,16,.118)
		for k in 9:
			var at:=base+Z.rotated(Y,k*TAU/9.)*.297
			b.pipe(at+Y*.084,at+Y*.746,.018,EDGE,7)
			b.pipe(at+Y*.732,at+Y*.762,.033,IRON,6)
		flex(b,[base+Y*.31+Z*.225,base+Y*.31+Z*.509,base+Y*.021+Z*.509],.089,RED)
		handwheel(b,base+Y*.315+Z*.644,Z,.114,BRASS)
		flex(b,[base+Y*.808,base+Y*.953,Vector3(.0,1.67,-.133)],.081,SHALE)
		b.pipe(base+Y*.924,base+Y*.982,.108,EDGE,16)
	b.pipe(Vector3(.0,1.083,-.213),Vector3(.0,1.083,.534),.097,IRON,16)
	for s:float in SIDES:
		b.beam(Vector3(0.,1.102,.216),Vector3(.271*s,.669,.246),.135,.09,IRON)
		b.pipe(Vector3(-.822,.666,s*.487),Vector3(-.822,.97,s*.487),.025,EDGE,8)
	# The drive turns behind a fixed flanged splash guard. Tie its
	# ends to the pump casings outside the path of the spokes.
	var shaft:=Vector3(0.,1.107,.506)
	for i in 14:
		var ray:=X.rotated(Z,.27+(PI-.54)*i/14.)
		var next:=X.rotated(Z,.27+(PI-.54)*(i+1)/14.)
		var a:=shaft+ray*.476
		var d:=shaft+next*.476
		b.quad(a-Z*.083,d-Z*.083,d+Z*.083,a+Z*.083,IRON)
		b.pipe(a-Z*.077,d-Z*.077,.014,IRON,8)
		b.pipe(a+Z*.08,d+Z*.08,.014,OAT,9)
		if i%3==1:b.pipe(a+Z*.079,a+Z*.093,.017,BRASS,7)
	for side:float in SIDES:
		var hinge:=shaft+Vector3(side*.459,.126,-.068)
		b.beam(hinge,Vector3(.538*side,1.27,.11),.051,.065,IRON)
	var rotor:=B.new()
	for i in 28:
		var ray:=X.rotated(Z,i*TAU/28.)
		var end:=X.rotated(Z,(i+1)*TAU/28.)
		rotor.pipe(ray*.393,end*.393,.046,BRASS if i%5 else EDGE,8)
		if i%4==0:rotor.beam(ray*.074,ray*.386,.043,.064,RED)
	rotor.pipe(-Z*.042,Z*.068,.115,DARK,18)
	rotor.pipe(Z*.067,Z*.079,.082,EDGE,11)
	wheel=mount(host,rotor,"Flywheel",shaft)
	mount(host,b,"TwinCylinders")

func _tank(host:Node3D):
	var b=B.new()
	var p:=Vector3(0.,1.127,.0)
	for s:float in SIDES:
		panel(b,Vector3(.57*s,.703,0.),Vector3(.31,.223,.944),IRON)
		var at:=p+X*s*.761
		b.pipe(at,at+X*s*.157,.489,SHALE,24,.339)
		b.pipe(at+X*s*.164,at+X*s*.184,.216,IRON,16)
		tally(b,p+Z*s*.499-X*.02-Y*.108,s,.221)
	b.pipe(p-X*.778,p+X*.778,.495,SHALE,28)
	for h:float in [-.745,-.432,.365,.753]:
		var at:=p+X*h
		b.pipe(at,at+X*.046,.524,EDGE if h<0. else BRASS,28)
		b.pipe(at+X*.046,at+X*.063,.521,IRON,28)
	for x:float in [-.55,.118,.525]:
		var vent:=p+X*x+Y*.449
		b.pipe(vent,vent+Y*.148,.12,RED,15)
		b.pipe(vent+Y*.147,vent+Y*.17,.141,IRON,16)
	for d:float in SIDES:
		var rail:=p+Y*.486+Z*.171*d
		b.pipe(rail-X*.696+Y*.211,rail+X*.683+Y*.211,.017,IRON,7)
		for k in [-.673,.038,.668]:b.pipe(rail+X*k-Y*.041,rail+X*k+Y*.211,.014,EDGE,8)
		for x:float in [-.297,-.117]:
			var l:=p+X*x
			flex(b,[l-Y*.51+Z*.517*d,l+Y*.027+Z*.565*d,l+Y*.43+Z*.382*d,l+Y*.484+Z*.181*d],.015,EDGE)
		for k in 10:
			var h:float= -.461+.091*k
			var at:=p+Y*h+Z*d*(.568-(absf(h)*.106 if h<0. else .406*h))
			b.pipe(at-X*.297,at-X*.117,.012,BRASS)
		marker(b,Vector3(-.958,.537,.363*d),-X,.041)
	mount(host,b,"Storage")

func pose(t:float,target:Vector3):
	roll(t-3.,t)
	for i in 3:bodies[i].rotation.z=.005*sin(t*8.15-i*.71)
	wheel.rotation.z=t*4.76
	for j in 2:
		var cut:=4.02-j*2.27
		var dt:=maxf(0.,t-cut)
		var lag:=.5*(dt-(1.-exp(-3.3*dt))/3.3)
		trailers[j+1].position.x= -2.293*j-lag
		locks[j].visible=t<cut
		blowout[j].visible=dt>0. and dt<.315
		blowout[j].scale=Vector3.ONE*clampf(.24+dt*3.,.15,1.16)
		if j==0:wheel.rotation.z-=lag*3.9
		var aim:Vector3=trailers[j+1].transform*locks[j].position
		tracer(cut-.2,t,target,aim)
		for w in range(axle_ids[j+1],axle_ids[j+1]+6):wheels[w][0].rotation.z= -(t-3.-lag)/wheels[w][1]
		sound_once("break"+str(j),cut,t,"plate")
