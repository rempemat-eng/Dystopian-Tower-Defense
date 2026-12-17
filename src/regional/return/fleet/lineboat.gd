extends "res://src/regional/return/fleet/road_kit.gd"
## Yard launch and floating drum cart at the ferry. The pintle and bridle
## stay on their own hulls, so the wire tightens and slackens with the wash.
const TITLE:="Line boat"
const KIND:="vehicle"
const PEER:="tender"
const RULE:="Tows a loaded cart into the same slip. Line gang can cut the tow."
const POST:="none"
const STOP:="dock"
const WIDTH:=7.6
const STILL:=3.
const HULL:=Color("304549")
const OCHRE:=Color("b65225")
const BLUE:=Color("355167")
const FOAM:=Color("abc8b8")
var tug:Node3D
var float_cart:Node3D
var bridle:Node3D
var froth:Array[Node3D]=[]
const HOOK:=Vector3(-1.13,.391,0)
const BOW:=Vector3(.67,.273,0)

func travel(t:float)->float:return 1.26*(t-3.)

func _plating(b:B):
	var previous:PackedVector3Array
	for station in [[-1.18,.392,.292],[-.96,.495,.324],[.14,.515,.329],[.56,.485,.37],[.95,.353,.44],[1.27,.054,.503]]:
		var x:float=station[0]
		var r:float=station[1]
		var h:float=station[2]
		var ring:=PackedVector3Array()
		for point in [[-.84,-.11],[-1.,.11],[-1.,h],[-1.03,h+.052],[-.91,h+.061],[0.,h-.016],[.91,h+.061],[1.03,h+.052],[1.,h],[1.,.11],[.84,-.11]]:
			ring.append(Vector3(x,point[1],point[0]*r))
		if not previous.is_empty():
			for k in 10:
				var col:Color=[OX,HULL,BONE,TAR,DIRT,DIRT,TAR,BONE,HULL,OX][k]
				b.quad(previous[k],previous[k+1],ring[k+1],ring[k],col)
			for s:int in [1,8]:
				b.beam(ring[s],ring[s+1],.018,.018,ASH)
		else:b.cap(ring,HULL)
		previous=ring
	b.cap(previous,IRON)

func _bridge(b:B):
	# Open wheelhouse and spring bow rail. The shade extends over the
	# helmsman and the lamp is bolted through the brow.
	b.block(Vector3(.22,.495,0),Vector3(.963,.347,.784),.085,OCHRE)
	for s:float in SIDES:
		var foot:=Z*.364*s
		for x:float in [-.178,.606]:
			b.beam(foot+X*x+Y*.644,foot+X*(x+.03)+Y*1.053,.044,.04,BONE)
		b.beam(foot+X*.198+Y*.65,foot+X*.214+Y*1.053,.015,.025,ASH)
		b.beam(foot-X*.243+Y*.696,foot+X*.668+Y*.696,.041,.051,TAR)
		tally(b,Vector3(.362,.485,.396*s),s,1.24)
		hose(b,[Vector3(.61,.44,.45*s),Vector3(.61,.666,.45*s),Vector3(.974,.731,.32*s),Vector3(1.21,.766,0)],.016,TIN)
		b.pipe(Vector3(.973,.441,.317*s),Vector3(.973,.731,.317*s),.018,HULL)
		# Spent truck tyres are the rubbing strakes. Wire passes around
		# the tyre at twelve o'clock and into the two gunwale eyes.
		for i in 3:
			var c:=Vector3(-.76+i*.649,.249,(.54 if i else .493)*s)
			var tyre:=Vector3.ZERO
			for j in 17:
				var p:=c+Y.rotated(Z,TAU*j/16.)*.13
				if j:b.pipe(tyre,p,.041,TAR,9)
				tyre=p
			for j:float in SIDES:
				b.pipe(c+Vector3(.052*j,.122,0),c+Vector3(.176*j,.114,-.085*s),.012,HEMP,7)
		for i in 4:
			var p:=Vector3(.621+i*.102,.428+i*.019,(.418-i*.028)*s)
			b.pipe(p-Z*.004*s,p+Z*.012*s,.01,FUEL,7)
	# Twin soot stacks and recoil bitts flank the rear tow winch.
	for s:float in SIDES:
		exhaust(b,Vector3(-.393,.33,.32*s),.875)
		b.pipe(Vector3(-1.03,.26,.303*s),Vector3(-1.03,.428,.303*s),.047,IRON)
		b.pipe(Vector3(-1.03,.41,.303*s),Vector3(-1.03,.44,.303*s),.063,ASH)
	b.block(Vector3(.24,1.04,0),Vector3(1.09,.057,.937),.064,TAR)
	b.block(Vector3(.24,1.072,0),Vector3(1.04,.036,.912),.056,HEMP)
	lamp(b,Vector3(.735,1.127,0),X,.077)
	b.block(Vector3(.038,1.119,0.),Vector3(.115,.072,.118),.021,IRON)
	for s:float in SIDES:
		b.pipe(Vector3(.68,1.10,.423*s),Vector3(.68,1.117,.423*s),.019,TIN,7)
		b.beam(Vector3(-.267,1.10,.39*s),Vector3(.714,1.10,.39*s),.042,.025,BLUE)
	b.pipe(Vector3(.034,1.07,0),Vector3(.034,1.536,0),.017,ASH)
	b.pipe(Vector3(.034,1.459,-.184),Vector3(.034,1.459,.184),.015,HULL)
	for s:float in SIDES:
		lamp(b,Vector3(.04,1.463,.173*s),X,.029,OX if s>0 else OCEAN)
	hose(b,[Vector3(-.256,1.04,.353),Vector3(-.07,1.193,.187),Vector3(.035,1.455,.145)],.007,TAR)
	for i in 5:
		var c:=Vector3(.167*i-.106,1.092,0)
		b.beam(c-Z*.415,c+Z*.415,.015,.014,BONE)
	# Drum, winch frame and fairlead.
	b.pipe(Vector3(-.78,.459,-.241),Vector3(-.78,.459,.241),.115,TAR,16)
	for i in 10:
		var c:=Vector3(-.78,.459,-.14+i*.031)
		b.pipe(c-Z*.012,c+Z*.012,.121,HEMP,16)
	for s:float in SIDES:
		b.beam(Vector3(-.78,.308,.218*s),Vector3(-.78,.50,.218*s),.065,.157,BLUE)
		b.pipe(Vector3(-.78,.459,.152*s),Vector3(-.78,.459,.181*s),.152,OX,16)
		b.beam(HOOK-Y*.11+Z*.074*s,HOOK+Y*.051+Z*.074*s,.052,.037,ASH)
	b.pipe(HOOK-Z*.079+Y*.045,HOOK+Z*.079+Y*.045,.016,IRON,10)
	b.pipe(Vector3(-.783,.338,0),HOOK,.02,HEMP,8)

func _cart():
	var b:=B.new()
	for side:float in SIDES:
		var c:=Vector3(0,.09,.286*side)
		b.pipe(c-X*.64,c+X*.555,.135,BLUE,16)
		b.pipe(c+X*.555,c+X*.694+Y*.053,.135,BONE,16,.063)
		for i in 3:
			var a:=c+X*(i-1)*.454
			b.pipe(a-X*.028,a+X*.028,.14,IRON,16)
		b.pipe(c+X*.5+Y*.11,BOW,.023,TIN)
		b.pipe(BOW-X*.064,BOW+X*.034,.035,IRON)
	for i in 7:
		var c:=Vector3(-.52+i*.17,.236,0)
		b.beam(c-Z*.39,c+Z*.39,.162,.056,HEMP if i==2 else DIRT)
	for i in 3:
		for side:float in SIDES:
			var c:=Vector3(-.375+i*.354,.268,.179*side)
			var col:=OCHRE if i==1 else BLUE if side>0 else OCEAN
			b.pipe(c,c+Y*.438,.155,col,20)
			for j:float in [.015,.154,.307,.427]:
				b.pipe(c+Y*j,c+Y*(j+.016),.159,TAR if j<.4 else ASH,20)
			b.pipe(c+Y*.433+X*.088,c+Y*.453+X*.088,.029,IRON,10)
			tally(b,c+Y*.229+Z*.159*side,side,.81)
		var x:float=-.42+i*.354
		for s:float in SIDES:
			b.beam(Vector3(x,.251,s*.367),Vector3(x,.714,s*.31),.027,.025,HEMP)
		b.beam(Vector3(x,.714,-.31),Vector3(x,.714,.31),.027,.025,HEMP)
	assemble(b,"Diesel",Vector3.ZERO,float_cart)

func _init(_branch:int=-1):
	tug=mount("Tug",X*.976)
	float_cart=mount("Drums",-X*1.59)
	var b:=B.new()
	_plating(b)
	_bridge(b)
	assemble(b,"RubbingStrake",Vector3.ZERO,tug)
	driver(Vector3(.313,.662,.185),OCHRE,HEMP,"rain")
	$Driver.reparent(tug,false)
	head.reparent(tug,false)
	_cart()
	b=B.new()
	var last:=Vector3.ZERO
	for i in 14:
		var f:float=(i+1)/14.
		var c:=X*f-Y*.075*sin(f*PI)
		b.pipe(last,c,.018,HEMP,8)
		last=c
	bridle=assemble(b,"Bridle")
	Enamel.dress(self,"lineboat","dock")
	# Wake streaks run out from each chine and die behind the prop.
	for i in 39:
		b=B.new()
		var wash:=FOAM.darkened(.28+.062*(i%4))
		b.triangle(-X*.14,Z*.021,X*.088,wash)
		b.triangle(-X*.065+Z*.026,X*.045,X*.123+Z*.049,wash.darkened(.13))
		var wake:=assemble(b,"Wash")
		wake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		froth.append(wake)
	pose(0.,Vector3.ZERO)

func pose(t:float,_target:Vector3):
	tug.position.y=.014*sin(2.93*t)
	tug.rotation=Vector3(.058*sin(3.19*t),.023*cos(1.57*t),.022*cos(3.*t))
	float_cart.position=Vector3(-1.594+.03*sin(3.17*t),.023*sin(3.73*t),.136*cos(2.*t))
	float_cart.rotation=Vector3(.074*cos(3.19*t),.043*sin(t*2.),.023*sin(2.91*t))
	var pin:Vector3=tug.transform*HOOK
	var draw:Vector3=float_cart.transform*BOW
	var d:=draw-pin
	bridle.transform=Transform3D(Basis(d,Vector3.UP*(1.+.21*sin(3.2*t)),d.normalized().cross(Y)),pin)
	for i in froth.size():
		var f:=fposmod(t*(.61+(i%4)*.017)+i*.463,1.)
		var side:=1. if i%2==0 else -1.
		var wake:=froth[i]
		wake.position=Vector3(2.17-3.7*f,.021+.011*sin(i+t*3.),side*(.22+.48*smoothstep(0.,.24,f)+.61*f+.06*sin(18.*f+i)))
		wake.scale=Vector3(.26+sin(f*PI)*1.9,.6,sin(f*PI)*1.34+.01)
		wake.rotation.y=side*(.14+.49*(1.-smoothstep(0.,.25,f)))
	tell(t,.14,"tide")
	tell(t,1.83,"tow")
	tell(t,3.64,"tide")
	roll(t,travel(t))
