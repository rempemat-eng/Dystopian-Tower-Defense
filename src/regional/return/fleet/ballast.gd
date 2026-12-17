extends "res://src/regional/return/fleet/boss_frame.gd"
## A dock tractor carrying a cut-down ferry bow. The lighters behind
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

const KEEL=Color("8d3929")
const RAIL=Color("706964")
const SALT=Color("bcad8e")
const SOOT=Color("211f20")
const BULWARK=Color("344859")
var sprung:Node3D

func _init(branch:int=-1):
	super(branch)
	# The scene can put each cart on the return slip separately, so the
	# tractor's running gear must travel (and disappear) with its hull.
	body=part_at(self,Vector3.ZERO,"Ferry")
	sprung=part_at(body,Vector3.ZERO,"Bridge")
	var bed=B.new()
	frame(bed,-.247,2.15,.521,1.08,KEEL)
	axles(body,bed,[.093,.673,1.784],.252,.492,IRON,.519)
	bed.beam(Vector3(-.17,.444,0),Vector3(-.338,.307,0.),.143,.084,IRON)
	bed.pipe(Vector3(-.276,.266,0.),Vector3(-.276,.362,0.),.06,IRON,11)
	mount(body,bed,"AftHitch")
	var b=B.new()
	b.block(Vector3(.93,.695,0),Vector3(2.288,.272,1.178),.157,DARK)
	for s:float in SIDES:
		_belting(b,s)
		_icebreaker(b,s)
		_fluke(b,s)
	_bridge(b)
	_capstan(b)
	mount(sprung,b,"BallastHull")
	for i in 2:_trailer(i)
	pose(0.,Vector3.ZERO)

# A section of ferry bulwark on angle brackets at each bogie. Staggered
# splices and a strip of scuffed bottom paint below the salvaged plate.
func _belting(b,s:float):
	var out:=s*Z
	for x:float in [-.106,.39,.992,1.493,1.979]:
		var root:=Vector3(x,.597,s*.537)
		b.beam(root,root+Y*.279+out*.141,.075,.061,LEAD)
	b.beam(Vector3(-.218,.552,.638*s),Vector3(2.074,.552,.638*s),.091,.184,KEEL)
	var joints:=[-.23,.336,.974,1.485,2.045]
	for j in 4:
		var x:float=joints[j]
		var n:float=joints[j+1]
		var left:=Vector3(x,.609,.682*s)
		var right:=Vector3(n,.609,.682*s)
		var lift:=Vector3(-.079,.271,.046*s)
		var a:=left+lift
		var d:=right+lift
		var c:Color=[NAVY,Color("475d67"),BULWARK,Color("4e5559")][j]
		b.quad(left,right,d,a,c)
		b.quad(a,d,d-out*.176,a-out*.176,LEAD)
		b.beam(a,d,.055,.045,EDGE if j!=2 else RUST)
		b.beam(left,right,.041,.042,RAIL)
		b.beam(left,a,.048,.033,IRON)
		bolts(b,a+X*.057-Y*.04,d-X*.052-Y*.04,out,5,.011)
		if j==1:
			for k in 3:
				var base:=left+X*(.161+.109*k)+out*.011+Y*.03
				b.beam(base,base+lift*(.673+.048*k)+X*.136,.014,.053,CHALK)
		elif j==0 or j==3:
			var bracket:=a+X*.257
			b.pipe(bracket-Y*.284-out*.047,bracket+Y*.029,.033,RUST,9)
	b.beam(Vector3(2.045,.609,s*.682),Vector3(1.966,.88,s*.728),.055,.064,IRON)
	# Short access steps through the gap between bogies.
	for x:float in [1.036,1.37]:
		b.beam(Vector3(x,.846,.743*s),Vector3(x,.188,.747*s),.037,.036,IRON)
		b.beam(Vector3(x,.628,.74*s),Vector3(x,.628,.59*s),.035,.032,RUST)
	for i in 5:
		b.pipe(Vector3(1.027,.205+i*.145,.749*s),Vector3(1.377,.205+i*.145,.749*s),.015,EDGE,8)

# Folded plough welded to a pair of buffer beams. The pointed chisel
# shoes are replaceable; use a broad stem, not a torpedo-shaped bow.
func _icebreaker(b,s:float):
	var heel:=Vector3(2.394,.181,0.)
	var wing:=Vector3(-.249,.019,.765*s)
	var rise:=Vector3(-.192,.542,0.)
	var cheek:=wing+rise+Vector3(-.058,.106,-.064*s)
	b.quad(heel,heel+wing,heel+cheek,heel+rise,BULWARK)
	b.quad(heel+rise,heel+cheek,Vector3(1.789,.872,s*.632),Vector3(1.789,.853,0.),IRON)
	b.beam(heel+wing,heel+cheek,.088,.09,RUST)
	b.beam(heel,heel+wing,.066,.107,KEEL)
	b.beam(heel+rise,heel+cheek,.064,.069,SALT)
	b.beam(Vector3(1.639,.419,.333*s),heel+wing*.4+rise*.4,.111,.114,IRON)
	for j in 4:
		var u:float=(j+.44)*.24
		var foot:=heel+wing*u
		var cap:=heel+rise.lerp(cheek,u)
		b.beam(foot,cap,.058,.069,LEAD if j==1 else IRON)
		b.beam(foot+Y*.032,foot+Vector3(.123,-.082,0),.126,.072,LEAD)
		b.beam(foot+Vector3(.116,-.063,0),foot+Vector3(.145,-.081,0),.126,.042,EDGE)
		b.pipe(foot+X*.021+Y*.02,foot+X*.055+Y*.02,.017,RUBBER,7)
	var lamp:=Vector3(2.014,.93,s*.452)
	panel(b,lamp-X*.048-Y*.039,Vector3(.132,.181,.226),DARK)
	for d:float in SIDES:marker(b,lamp+Z*.054*d,X,.039)
	b.beam(lamp-X*.086+Y*.062,lamp+X*.08+Y*.062,.257,.031,LEAD)
	if s<0.:
		b.beam(heel-X*.014,heel+rise,.117,.11,IRON)
		b.beam(heel+X*.039,heel+rise+X*.039,.053,.04,EDGE)

# Grapnels lashed flat over the two sponsons with their flukes forward.
func _fluke(b,s:float):
	var eye:=Vector3(1.248,.953,s*.587)
	var jaw:=eye+Vector3(.507,.051,0.)
	b.beam(eye-Y*.074,eye,.089,.077,RUST)
	b.beam(jaw-Y*.125,jaw,.094,.082,IRON)
	b.pipe(eye,jaw,.034,IRON,10)
	b.pipe(eye-Z*.043,eye+Z*.043,.058,EDGE,11)
	var lip:=jaw+Vector3(.179,.045,.014*s)
	b.pipe(jaw,lip,.046,RAIL,9)
	b.pipe(lip,lip+Vector3(.147,.104,0),.052,EDGE,6,.005)
	var spur:=jaw-X*.069+Y*.121
	b.pipe(jaw,spur,.039,IRON,8)
	b.pipe(spur,spur+Vector3(.118,.085,0),.039,EDGE,6,.005)
	var cleat:=eye-X*.364
	b.pipe(cleat-Y*.092,cleat+Y*.024,.035,RAIL,8)
	b.pipe(cleat+Y*.024,cleat+Y*.046,.057,IRON,10)
	for j in 12:
		var knot:=eye-X*(j*.033)-Y*(.032*sin(PI*j/11.))
		var axis:=Z if j%2 else Y
		b.pipe(knot-axis*.017,knot+axis*.017,.023,EDGE if j%2 else IRON,7)

func _bridge(b):
	var base:=Vector3(1.139,1.014,0.)
	b.block(base,Vector3(.946,.425,.917),.057,BULWARK)
	windows(b,Vector3(1.12,1.211,0.),.916,.898,.236,IRON,.128)
	b.block(Vector3(1.073,1.486,0.),Vector3(1.128,.061,1.076),.089,LEAD)
	panel(b,Vector3(1.058,1.532,0.),Vector3(.996,.041,.944),KEEL)
	# Swivelling deck gun, driver under the visor, bow rifleman
	# behind the raised clutch coaming.
	hand_at(sprung,Vector3(1.177,1.544,.12))
	b.block(Vector3(1.881,.959,-.05),Vector3(.608,.284,.637),.046,NAVY)
	hand_at(sprung,Vector3(2.012,1.092,-.061))
	for s:float in SIDES:
		var z:=s*Z
		var door:=base+z*.466
		panel(b,door,Vector3(.806,.333,.029),NAVY)
		bolts(b,door-X*.354-Y*.131+z*.015,door+X*.355-Y*.131+z*.015,z,7)
		tally(b,door+X*.193-Y*.088+z*.016,s,.171)
		for i in 5:
			var louvre:=door-X*.33+Y*(.097-.039*i)+z*.024
			b.beam(louvre,louvre+X*.208,.027,.02,EDGE if i==0 else IRON)
		b.beam(door-X*.401+Y*.32,door+X*.382+Y*.32,.041,.033,IRON)
		b.beam(door-X*.511+Y*.446,door+X*.501+Y*.446,.136,.046,BULWARK)
		var exhaust:=Vector3(.378,.807,s*.371)
		stack(b,exhaust,1.021 if s<0 else .936,s,RAIL)
		stack(b,exhaust-X*.161,.761,s,DARK)
		b.beam(exhaust+Y*.553-X*.2,exhaust+Y*.553+X*.254,.068,.056,IRON)
		b.beam(exhaust+Y*.811-X*.043,exhaust+Y*.811+X*.042,.091,.088,SOOT)
		flex(b,[exhaust+X*.263+Y*.192,exhaust+X*.147+Y*.193,exhaust+Y*.091],.036,KEEL)
	# Marine sweep antenna on a short welded frame. Keep its sweep
	# clear of the gunner even as the wheelhouse rolls.
	var mast:=Vector3(.706,1.914,-.309)
	b.pipe(mast-Y*.394,mast,.027,IRON,10)
	b.beam(mast-Y*.142,mast-X*.123-Y*.39,.027,.031,EDGE)
	var arm=B.new()
	arm.block(Vector3.ZERO,Vector3(.422,.064,.086),.014,RAIL)
	arm.pipe(-Y*.055,Y*.054,.058,IRON,10)
	for s:float in SIDES:
		arm.block(X*.181*s,Vector3(.051,.067,.09),.008,SALT)
	radar=mount(sprung,arm,"Radar",mast)

func _capstan(b):
	var reel:=Vector3(.014,.952,0.)
	for d:float in SIDES:
		var drum:=reel+Z*d*.237
		b.beam(drum-Y*.213,drum,.106,.074,IRON)
		b.pipe(drum-Z*.026,drum+Z*.026,.19,KEEL,17)
		marker(b,Vector3(-.221,.659,d*.42),-X,.033)
	for k in 14:
		var at:=reel+Z*(-.209+.03*k)
		b.pipe(at,at+Z*.03,.147,GOLD.darkened(.14*(k%2)),16)
	flex(b,[reel-X*.127-Y*.056,reel-X*.21-Y*.19,reel-X*.244-Y*.474,reel-X*.302-Y*.609],.022,LEAD)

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
	sprung.rotation.z=.008*sin(t*4.1)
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
