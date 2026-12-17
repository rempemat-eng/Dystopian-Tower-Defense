extends "res://test/concepts/boss_frame.gd"
## A dock tractor between reclaimed buoyancy cans. The lighters behind
## are independent brake sleds, each with four wheels and a sliding hitch pin.
const TITLE:="Ballast king"
const KIND:="vehicle"
const PEER:="tug"
const RULE:="A heavy cart breaks away at each slip. Keep guns on the return road to stop both."
const STOP:="coast"
const POST:="none"
const WIDTH:=9.25
const STILL:=.3
const NAVY=Color("364958")
const TANK=Color("38665e")
const LEAD=Color("767064")
const RUST=Color("a55131")
var carts:Array=[]
var lockbars:Array=[]
var body:Node3D
var radar:Node3D
var ribs:Array=[]

func _init(branch:int=-1):
	super(branch)
	body=part_at(self,Vector3.ZERO,"Ferry")
	var b=B.new()
	frame(b,-.247,2.29,.461,.795,NAVY)
	axles(self,b,[.128,.696,1.856],.219,.413,RUST)
	# The car ferry's old twin ballast cans are lashed to deck outriggers.
	for s:float in SIDES:
		var p:=Vector3(0.,.708,.566*s)
		for x:float in [.134,1.19,1.94]:
			b.beam(p+Vector3(x,-.203,-s*.284),p+Vector3(x,-.203,s*.179),.081,.066,IRON)
		b.pipe(p-X*.248,p+X*2.107,.182,TANK,18)
		b.pipe(p-X*.345,p-X*.248,.119,LEAD,18,.181)
		b.pipe(p+X*2.107,p+X*2.453,.18,CLAY,18,.051)
		for x:float in [-.229,.135,.671,1.217,1.945,2.079]:
			var at:=p+X*x
			b.pipe(at-X*.024,at+X*.024,.194,EDGE if x<.15 else NAVY,17)
			b.pipe(at+Y*.182,at+Y*.22,.033,IRON,9)
		for x:float in [.377,1.52]:
			var q:=p+X*x
			for k in 13:
				var a:=X.rotated(Z,k*TAU/13.)*.107
				var d:=X.rotated(Z,(k+1)*TAU/13.)*.107
				b.pipe(q+a+Z*s*.189,q+d+Z*s*.189,.039,RUBBER,8)
			b.pipe(q+Y*.092+Z*s*.193,q+Y*.36-Z*s*.208,.011,GOLD)
		var fence:=p-Z*s*.208+Y*.36
		for x:float in [-.17,.31,.83,1.39,1.905]:
			b.pipe(fence+X*x-Y*.608,fence+X*x,.019,IRON,8)
		b.pipe(fence-X*.17,fence+X*1.91,.018,EDGE,9)
		b.pipe(fence-X*.17-Y*.093,fence+X*1.91-Y*.093,.011,IRON,8)
		var nose:=Vector3(2.506,.275,0.)
		var aft:=Vector3(-.375,.039,s*.42)
		var top:=Vector3(-.168,.47,0.)
		b.quad(nose,nose+aft,nose+aft+top,nose+top,NAVY)
		b.beam(nose,nose+aft,.076,.086,CLAY)
		b.beam(nose+top,nose+top+aft,.054,.043,EDGE)
		marker(b,nose+top+aft*.57,X,.041)
		b.beam(nose+top*.64,nose+top*.64+aft,.029,.037,CHALK)
		stack(b,Vector3(.51,.495,.253*s),.841,s,CLAY)
	# Raised wheelhouse on a battered clutch housing.
	panel(b,Vector3(1.255,.843,0.),Vector3(.785,.675,.658),NAVY)
	for s:float in SIDES:
		var wall:=Vector3(1.245,1.063,.342*s)
		panel(b,wall,Vector3(.701,.211,.022),RUST)
		tally(b,wall-Y*.065+Z*s*.012,s)
		bolts(b,wall-X*.28+Y*.076+Z*s*.013,wall+X*.28+Y*.076+Z*s*.013,Z*s,6)
		b.pipe(Vector3(.952,.753,s*.318),Vector3(.952,1.163,s*.369),.024,EDGE,10)
		for k in 5:
			var ledge:=Vector3(1.386,.85+k*.039,s*.36)
			b.beam(ledge,ledge+X*.172,.018,.022,IRON)
	windows(b,Vector3(1.246,1.171,0.),.716,.751,.205,NAVY,-.06)
	panel(b,Vector3(1.281,1.408,0.),Vector3(.871,.054,.833),CHALK)
	hand_at(body,Vector3(1.385,1.444,.123),true)
	b.pipe(Vector3(.941,1.405,-.26),Vector3(.941,1.818,-.26),.025,IRON,10)
	var arm=B.new()
	arm.block(Vector3.ZERO,Vector3(.484,.057,.087),.013,CHALK)
	arm.pipe(-Y*.05,Y*.047,.059,IRON,10)
	radar=mount(body,arm,"Radar",Vector3(.941,1.817,-.26))
	# Cork drums and hawser winch sit on the aft deck.
	for d:float in SIDES:
		var drum:=Vector3(.117,.793,d*.238)
		b.beam(drum-Y*.297,drum,.149,.06,NAVY)
		b.pipe(drum-Z*.027,drum+Z*.027,.186,CLAY,17)
	for k in 14:
		var at:=Vector3(.117,.793,-.21+.031*k)
		b.pipe(at,at+Z*.031,.141,GOLD.darkened(.1*(k%2)),18)
	b.beam(Vector3(-.25,.372,0),Vector3(-.418,.296,0.),.105,.079,IRON)
	mount(body,b,"BallastHull")
	for i in 2:_trailer(i)
	pose(0.,Vector3.ZERO)

func _trailer(i:int):
	var rig:=part_at(self,Vector3(-.862-i*1.178,0.,0.),"LandingCart")
	carts.append(rig)
	var b=B.new()
	frame(b,-.457,.418,.341,.639,IRON)
	var start:=wheels.size()
	axles(rig,b,[-.275,.227],.176,.353,LEAD,.343)
	ribs.append(start)
	var c:=CLAY if i==0 else NAVY
	panel(b,Vector3(.0,.52,0.),Vector3(.819,.273,.626),c)
	for s:float in SIDES:
		var k:=Vector3(-.021,.677,.15*s)
		b.pipe(k-X*.38,k+X*.39,.145,TANK if i==0 else GOLD,16)
		for x:float in [-.353,-.101,.214,.363]:
			b.pipe(k+X*x,k+X*(x+.028),.156,IRON if x<.28 else EDGE,17)
		b.beam(k-Y*.198+Z*s*.168-X*.314,k-Y*.198+Z*s*.168+X*.33,.026,.038,EDGE)
		b.beam(Vector3(.361,.314,.281*s),Vector3(.619,.312,0.),.056,.055,IRON)
		var glint:=k-Y*.139+Z*s*.182
		tally(b,glint-X*.23,s,.083)
		marker(b,Vector3(-.451,.507,.21*s),-X,.023)
		b.pipe(k+X*.25+Y*.1,k+X*.25+Y*.176,.036,EDGE,10)
	b.beam(Vector3(-.4,.313,0),Vector3(-.58,.313,0),.086,.052,IRON)
	var catch_=B.new()
	catch_.pipe(-Y*.055,Y*.082,.018,EDGE,8)
	catch_.pipe(Y*.08,Y*.106,.033,RUST,9)
	lockbars.append(mount(rig,catch_,"Pin",Vector3(.586,.313,0.)))
	mount(rig,b,"DrumSled")

func pose(t:float,_target:Vector3):
	roll(t-3.,t)
	body.rotation.z=.008*sin(t*4.1)
	radar.rotation.y=t*2.7
	for i in 2:
		var when:=3.69 if i==0 else 1.56
		var dt:=maxf(0.,t-when)
		# Running out freely, still on the road. A second cart brakes
		# later, at the next slip. Spin follows its own remaining speed.
		var lag:=.45*(dt-(1.-exp(-3.8*dt))/3.8)
		carts[i].position.x= -.862-i*1.178-lag
		lockbars[i].position.y=.313+.106*smoothstep(when-.23,when,t)-.106*smoothstep(when+.67,when+.92,t)
		for j in range(ribs[i],ribs[i]+4):wheels[j][0].rotation.z= -(t-3.-lag)/wheels[j][1]
		sound_once("cart"+str(i),when,t,"drop")
