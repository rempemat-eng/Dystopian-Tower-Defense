extends "res://test/concepts/road_kit.gd"
## Stripped former hose wagon. Two winding drums share a cast distributor.
## Slide arms carry the hose ends onto the opposite standposts and latch.
const TITLE:="Manifold truck"
const KIND:="vehicle"
const PEER:="hauler"
const RULE:="While both taps are coupled, the next leak takes one extra water. Tow hook interrupts."
const STOP:="deadwater"
const STILL:=3.
const POST:="none"
const PATINA:=Color("37564c")
const REPAIR:=Color("995132")
const CHAR:=Color("292523")
const STAIN:=Color("603d27")
const LEAD:=Color("535458")
var taps:Node3D
var dials:Array[Node3D]=[]
var reels:Array[Node3D]=[]
var collars:Array[Node3D]=[]
var runs:Array[Array]=[]
var light:Node3D

# Battered pipe guards from a grader. Split the blade on the centre
# gusset, letting rubble pass outwards instead of packing the radiator.
func _scoop(b:B):
	for s:float in SIDES:
		var side:=Z*s
		var heel:=Vector3(1.446,.124,0.)
		var end:=heel+side*.51-X*.208
		var crown:=Vector3(1.365,.492,0.)
		b.beam(heel,end,.072,.075,ASH)
		b.beam(heel+Y*.023+X*.042,end+Y*.023+X*.042,.026,.038,TIN)
		b.beam(crown,crown+side*.5-X*.208,.053,.06,PATINA)
		for i in 5:
			var base:=heel.lerp(end,.086+i*.205)
			var top:=base+Y*.349-X*.083
			b.beam(base,top,.11,.039,[IRON,STAIN,REPAIR,IRON,PATINA][i])
			b.beam(base+X*.027,top+X*.028,.023,.032,TAR)
			b.beam(base+X*.046,base+X*.094-Y*.058,.066,.038,IRON)
			b.beam(base+X*.091-Y*.056,base+X*.12-Y*.06,.06,.027,ASH)
			for d:float in [.112,.898]:
				var pin:=base.lerp(top,d)+X*.039
				b.pipe(pin,pin+X*.015,.012,TIN,6)
		b.beam(end+Y*.05-X*.012,Vector3(1.17,.335,.396*s),.054,.043,ASH)
		var rail:=Vector3(1.35,.402,.216*s)
		b.beam(rail,rail-X*.13-Y*.135,.089,.066,IRON)
		b.beam(rail-X*.109-Y*.146,rail-X*.153+Y*.177,.042,.034,STAIN)
		# Armoured fender cheek, with a broken strip of chalk flaking
		# away at the last weld. Keep the steering tyres free.
		var panel:=Vector3(.959,.464,.453*s)
		b.beam(panel-X*.216,panel+X*.229,.043,.114,PATINA)
		b.beam(panel-X*.213+side*.019,panel+X*.144+side*.019,.017,.023,BONE)
		for i in 4:
			var p:=panel+X*(i*.125-.18)+side*.022+Y*.032
			b.pipe(p,p+side*.014,.009,ASH,6)
		# A vintage recovery boom has contributed a folded backplate
		# along the two rear axles. Couplers slide above it.
		var plate:=Vector3(-.684,.532,.504*s)
		for i in 3:
			var p:=plate+X*(i-1)*.366-Y*(.008*i)
			b.beam(p-X*.182,p+X*.176,.026,.123,[REPAIR,STAIN,IRON][i])
			b.beam(p-X*.179+Y*.044,p+X*.161+Y*.044,.038,.017,ASH)
			for d:float in SIDES:
				var rivet:=p+X*d*.143+side*.011
				b.pipe(rivet,rivet+side*.013,.013,TIN,7)
		# Low steps carry a kick plate and the salvage team's tally.
		var door:=Vector3(.455,.532,.387*s)
		b.beam(door-X*.251-Y*.048,door+X*.191,.034,.175,IRON)
		b.beam(door-X*.198+side*.024,door+X*.173+side*.024,.021,.14,PATINA)
		b.beam(door-X*.211-Y*.081,door+X*.136-Y*.061,.054,.03,OX)
		tally(b,door+side*.038,s,1.17)
		for r:float in SIDES:
			var hinge:=door+X*(r*.16)-Y*.018
			b.beam(hinge-Z*.055*s,hinge+Z*.048*s,.034,.088,ASH)
	# A cut pump rod braces the apex. Two split hoops instead of spikes.
	b.beam(Vector3(1.502,.094,0.),Vector3(1.415,.494,0.),.073,.068,OX)
	b.beam(Vector3(1.538,.102,0.),Vector3(1.45,.487,0.),.047,.012,ASH)

func _escort(b:B):
	# The hatch is offset away from the driver's head, its rotating
	# guard rides over the cab. Leave a clear arc above both hose runs.
	var p:=Vector3(.51,.952,-.069)
	b.pipe(p-Y*.049,p+Y*.016,.189,IRON,18)
	var escort:=preload("res://src/haul_trim.gd").new()
	escort._watch(Vector3.ZERO,1.,false)
	hand=assemble(escort.lookout,"PumpGuard",p)
	for side:float in SIDES:
		var sill:=Vector3(.511,.913,.323*side)
		b.beam(sill-X*.263,sill+X*.263,.048,.045,ASH)
		b.beam(sill-X*.263,sill-X*.187-Y*.288,.04,.052,IRON)
		var point:=Vector3(.655,.891,.336*side)
		b.beam(point,point+X*.22-Y*.19,.039,.062,IRON)
		b.beam(point-X*.069+Y*.014,point+X*.123-Y*.053,.027,.026,PATINA)
		# Long-pipe intake on each flank, fed into the exposed blower.
		var feed:=Vector3(.99,.613,.247*side)
		hose(b,[feed,feed-X*.096+Y*.023,feed-X*.136+Y*.114,Vector3(.949,.764,.218*side),Vector3(1.053,.747,.144*side)],.036,ASH)
		for j in 3:
			var ferrule:=feed+X*(.024*j)
			b.pipe(ferrule,ferrule+X*.011,.041,IRON if j==1 else BRASS,10)
		b.pipe(feed+X*.058,feed+X*.114,.038,STAIN,12,.027)
		b.pipe(feed+X*.108,feed+X*.114-Y*.071-Z*.054*side,.026,IRON,10)
	# Welded slit visor on a raked cab. Windshield and driver show
	# between its lower rail and the slanted deflector.
	b.beam(Vector3(.709,.851,-.357),Vector3(.709,.851,.357),.103,.066,IRON)
	b.beam(Vector3(.756,.857,-.345),Vector3(.756,.857,.345),.019,.019,BONE)
	for j in 7:
		var pin:=Vector3(.77,.845,.089*(j-3))
		b.pipe(pin-X*.022,pin,.01,TIN,7)

func _front(b:B):
	frame(b,1.262,.41,.292,PATINA)
	_scoop(b)
	_escort(b)
	for x:float in [-.953,-.409]:
		wheel(b,x,.246,.362,OX)
	wheel(b,.946,.194,.367,PATINA)
	cab(b,Vector3(.495,.423,0.),PATINA,PATINA,true,false)
	b.block(Vector3(1.005,.559,0),Vector3(.525,.286,.456),.056,REPAIR)
	b.block(Vector3(1.27,.563,0.),Vector3(.042,.28,.394),.019,ASH)
	for i in 10:
		var at:=Vector3(1.298,.564,(i-4.5)*.033)
		b.beam(at-Y*.116,at+Y*.116,.013,.029,TAR)
	b.block(Vector3(1.107,.734,0.),Vector3(.189,.101,.254),.023,IRON)
	for i in 3:
		var p:=Vector3(1.193,.749,(i-1)*.073)
		b.pipe(p,p+X*.049,.034,ASH,12)
		b.pipe(p+X*.049,p+X*.052,.023,TAR,12)
	for side:float in SIDES:
		var c:=Vector3(.937,.437,side*.354)
		b.beam(c-X*.207,c+X*.228,.209,.042,PATINA)
		b.beam(c+X*.228,c+X*.29-Y*.093,.211,.034,ASH)
		b.beam(c-X*.211,c-X*.282-Y*.147,.21,.04,OX)
		# The old fender lamps would sit behind the grader blade.
		# Give each a raised bracket bolted to the engine cheek.
		var bracket:=c+X*.193+Y*.14
		b.beam(c+X*.168+Y*.028,bracket,.062,.041,IRON)
		b.beam(bracket,bracket-Z*.144*side,.08,.033,ASH)
		b.block(bracket+Y*.042,Vector3(.128,.104,.126),.017,IRON)
		lamp(b,bracket+X*.068+Y*.043,X,.051)
		b.beam(bracket+Y*.104-X*.065,bracket+Y*.104+X*.087,.147,.019,PATINA)
		b.beam(Vector3(-1.241,.549,.414*side),Vector3(-.121,.549,.414*side),.187,.05,REPAIR)
		b.beam(Vector3(.139,.348,.431*side),Vector3(.698,.348,.431*side),.122,.028,ASH)
		b.beam(Vector3(.192,.31,.478*side),Vector3(.625,.31,.478*side),.049,.064,TAR)
		for j in 5:
			var a:=Vector3(.881+j*.057,.491,.232*side)
			b.beam(a,a+Y*.14-X*.035,.017,.024,TAR)
		b.beam(Vector3(1.286,.302,.28*side),Vector3(1.367,.482,.236*side),.043,.047,ASH)
	b.beam(Vector3(1.367,.482,-.28),Vector3(1.367,.482,.28),.037,.043,TAR)
	for s:float in SIDES:
		var bend:=Vector3(.118,.386,.29*s)
		var height:=.835 if s<0 else .719
		exhaust(b,bend,height)
		b.beam(bend+Y*.481,bend+Y*.481+X*.136,.032,.046,ASH)
		var collar:=bend+Y*height
		var stack:=collar-X*.115+Y*.072
		b.pipe(collar-Y*.081,collar,.044,CHAR,11)
		b.pipe(collar,stack,.045,CHAR,12)
		b.pipe(stack,stack-X*.012+Y*.009,.046,IRON,11)
		b.pipe(stack-X*.011+Y*.008,stack-X*.015+Y*.011,.037,Color("161515"),11)
	b.pipe(Vector3(.3,.92,.223),Vector3(.3,1.049,.223),.042,IRON,10)
	var shade:=B.new()
	lamp(shade,Vector3.ZERO,X,.049,BRASS)
	light=assemble(shade,"Beacon",Vector3(.3,1.062,.223))

func _tap(b:B,p:Vector3,s:float):
	b.block(p-Y*.544,Vector3(.539,.112,.408),.065,ASH)
	b.pipe(p-Y*.504,p-Y*.068,.133,OCEAN,17,.115)
	for n:float in [-.477,-.176]:
		b.pipe(p+Y*n,p+Y*(n+.047),.165,IRON,16)
		for i in 9:
			var pin:=p+Y*n+X.rotated(Y,TAU*i/9.)*.144
			b.pipe(pin,pin+Y*.067,.011,TIN,6)
	b.pipe(p-Y*.1-Z*.127*s,p-Y*.1+Z*.127*s,.075,BRASS)
	b.pipe(p-Y*.1+Z*.11*s,p-Y*.1+Z*.219*s,.032,ASH)
	var axle:=p-Y*.1+Z*.211*s
	for i in 16:
		var a:=Y.rotated(Z,TAU*i/16)
		var c:=Y.rotated(Z,TAU*(i+1)/16)
		b.pipe(axle+a*.11,axle+c*.11,.014,OX)
		if i%4==0:b.pipe(axle,axle+a*.112,.009,REPAIR,6)
	b.pipe(p-Y*.091,p-Y*.016,.128,ASH,16)
	b.pipe(p-Y*.014,p,.098,TAR,14)
	for c:float in SIDES:
		b.pipe(p+X*.127*c-Y*.051,p+X*.127*c,.024,BRASS,9)

func _supply(b:B,p:Vector3,s:float):
	var drum:=B.new()
	drum.pipe(-X*.139,X*.139,.211,TAR,24)
	for i in 7:
		var c:=X*(i-3)*.039
		drum.pipe(c-X*.017,c+X*.017,.237,LEAD,24)
	for side:float in SIDES:
		var c:=X*.151*side
		drum.pipe(c-X*.014,c+X*.014,.269,REPAIR,24)
		drum.pipe(c+X*.015*side,c+X*.022*side,.23,TAR,22)
		for i in 6:
			var a:=Y.rotated(X,TAU*i/6)
			drum.beam(c+X*.03*side,c+X*.03*side+a*.247,.03,.029,ASH)
		drum.pipe(c,c+X*.071*side,.058,BRASS,16)
		for d:float in SIDES:
			var foot:=p+X*side*.219+Z*.154*d-Y*.323
			b.beam(foot,p+X*side*.19,.054,.047,IRON)
	reels.append(assemble(drum,"Drum",p))
	var cross:=B.new()
	cross.block(Y*.194,Vector3(.119,.09,.246),.019,ASH)
	cross.beam(Y*.075-Z*.14*s,Y*.175-Z*.14*s,.04,.04,IRON)
	cross.pipe(Y*.117,Y*.212,.072,IRON,14)
	cross.pipe(Y*.028,Y*.123,.127,OCEAN,16)
	cross.pipe(Y*.007,Y*.051,.148,BRASS,16)
	for d:float in SIDES:
		cross.beam(Vector3(d*.14,-.016,0.),Vector3(d*.102,.105,0.),.035,.028,IRON)
	collars.append(assemble(cross,"QuickCoupler"))
	var links:Array=[]
	var piston:=B.new()
	piston.pipe(-Y*.5,Y*.5,.019,TIN,9)
	for i in 14:
		var line:=B.new()
		if i<10:
			line.pipe(-Z*.53,Z*.53,.045,TAR,12)
			if i in [1,8]:line.pipe(-Z*.19,Z*.18,.05,ASH,12)
		else:line.block(Vector3.ZERO,Vector3(.073-.01*(i-10),.072,.367-.014*(i-10)),.012,[LEAD,IRON,ASH,TIN][i-10])
		links.append(assemble(line,"Hose" if i<10 else "Reach"))
	links.append(assemble(piston,"Cylinder"))
	runs.append(links)
	var meter:=B.new()
	var c:=Vector3(0,.156,0.)
	var ring:=c+Z*.079*s
	meter.pipe(c,c+Z*.067*s,.094,IRON,16)
	meter.pipe(c+Z*.067*s,ring,.08,BONE,16)
	meter.beam(ring+Z*.005*s,ring+Z*.006*s+Vector3(.033,.057,0.),.013,.012,TAR)
	meter.pipe(Vector3.ZERO,c,.024,BRASS,10)
	dials.append(assemble(meter,"Meter",Vector3(-.125,.649,.23*s)))

func _init(_branch:int=-1):
	taps=mount("Standposts",Vector3.ZERO)
	var b:=B.new()
	_front(b)
	b.block(Vector3(-.607,.479,0.),Vector3(1.206,.162,.692),.045,LEAD)
	b.pipe(Vector3(-1.139,.686,0.),Vector3(.06,.686,0.),.085,OCEAN,16)
	for s:float in SIDES:
		var x:float=-.613-.308*s
		var h:=B.new()
		_tap(h,Vector3(x,.604,1.417*s),s)
		assemble(h,"Standpipe",Vector3.ZERO,taps)
		var p:=Vector3(x,.89,0.)
		b.pipe(p-Y*.188,p-Y*.188+Z*.323*s,.064,BRASS,12)
		b.pipe(p-Y*.188+Z*.298*s,p-Y*.188+Z*.395*s,.088,IRON,13)
		b.block(Vector3(x,.56,.314*s),Vector3(.199,.197,.127),.013,PATINA)
		_supply(b,p,s)
	assemble(b,"CrossMain")
	Enamel.dress(self,"hauler","deadwater")
	pose(0.,Vector3.ZERO)

func pose(t:float,_target:Vector3):
	taps.position.x=-travel(t)
	for j in 2:
		var s:float=SIDES[j]
		var clock:=t-j*.224
		var x:float=-.613-.308*s
		var slide:=smoothstep(1.19,1.944,clock)*(1.-smoothstep(3.771,4.544,clock))
		var lock:=smoothstep(1.944,2.144,clock)*(1.-smoothstep(3.53,3.773,clock))
		var end:=Vector3(x,.767-.164*lock,s*(.621+.796*slide))
		collars[j].position=end
		reels[j].rotation.x=slide*4.*s
		var start:=Vector3(x,.997,.206*s)
		var last:=start
		for i in 10:
			var f:float=(i+1)*.1
			var next:=start.lerp(end+Y*.141,f)+Y*(.138+.132*slide)*sin(PI*f)
			var direction:=last.direction_to(next)
			var tube:Node3D=runs[j][i]
			tube.transform=Transform3D(Basis(X,direction.cross(X),next-last),(next+last)*.5)
			last=next
		for i in 4:
			var sleeve:Node3D=runs[j][10+i]
			sleeve.position=Vector3(x,.686,s*(.448+i*(.034+.252*slide)))
		var press:Node3D=runs[j][14]
		press.position=end-Z*.14*s
		press.position.y=(end.y+.168+.686)*.5
		press.scale.y=end.y+.168-.686
		dials[j].rotation.z=-s*lock*.76
	light.rotation.y=t*6.4
	hand.rotation.y=.28*sin(t*1.69)-.091*cos(t*2.63)
	hand.rotation.z=.014*cos(t*8.11)
	tell(t,1.14,"tow")
	tell(t,2.13,"plate")
	tell(t,2.35,"pump")
	tell(t,3.63,"drop")
	tell(t,4.12,"winch")
	roll(t,travel(t))
