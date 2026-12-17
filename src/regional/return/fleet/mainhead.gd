extends "res://src/regional/return/fleet/boss_frame.gd"
## The final draw train. A salvage derrick supports the intake, two
## high-lift pumps share a flywheel, the third carriage is a water tender.
const TITLE:="Head of line"
const KIND:="vehicle"
const PEER:="draw"
const RULE:="Shoot off the reservoir, then the pump. Each severed coupling exposes the next section."
const WIDTH:=12.25
const STOP:="deadwater"
const POST:="repeater"
const TARGET:=Vector3(-1.,0.,-2.58)
# Each of the three bogies uses the same salvaged drawbar pitch. Extend
# the bed and wheelbase independently of the driver and his equipment.
const PITCH:=2.724
const BRASS=Color("846045")
const BLACKENED=Color("393435")
const RED=Color("954f38")
const SHALE=Color("555359")
const OAT=Color("99826b")
const TANK=Color("805437")
const MILL=Color("605347")
const SCALE=Color("332f2e")
var trailers:=[]
var bodies:=[]
var axle_ids:=[]
var locks:=[]
var blowout:=[]
var wheel:Node3D
var outrider:Node3D

func _init(branch:int=-1):
	super(branch)
	steel.set_shader_parameter("char_level",.60)
	for j in 3:
		var host:=part_at(self,X*(1-j)*PITCH,["Intake","Pump","Reservoir"][j])
		trailers.append(host)
		var b=B.new()
		frame(b,-1.147,1.127,.626,1.042,IRON)
		axle_ids.append(wheels.size())
		axles(host,b,[-.819,-.119,.793],.299,.549,SCALE,.61)
		_skirts(b,j)
		if j<2:
			panel(b,Vector3(-1.216,.487,0.),Vector3(.388,.106,.23),IRON)
			b.pipe(Vector3(-1.03,.784,0),Vector3(-PITCH*.5,.784,0),.102,DARK,13)
		if j:_coupling(host,b)
		var rig:=part_at(host,Y*.093,"Upper")
		bodies.append(rig)
		mount(host,b,"Undercarriage")
		match j:
			0:_intake(rig)
			1:_mill(rig)
			2:_tank(rig)
	for plume in blowout:plume.visible=false

# Folded boiler plate over the tyre crowns. Each hanging leaf bolts to
# the outrigger above its own axle and stops short of the moving lug nuts.
func _skirts(b,j:int):
	for s:float in SIDES:
		var side:=Z*s
		var lip:=Y*.699+side*.718
		panel(b,lip-side*.125,Vector3(2.264,.084,.287),MILL)
		b.beam(lip-X*1.111,lip+X*1.101,.061,.076,IRON)
		for k in 3:
			var p:Vector3=lip+X*[-.797,-.078,.702][k]
			var a:=p-X*(.33 if k<2 else .39)
			var d:=p+X*(.393 if k>0 else .337)
			var low:=.228+.038*((j+k)%3)
			var tone:Color=[RED,MILL,BLACKENED,TANK,IRON][(j*2+k)%5]
			var outer:=side*.045
			var toe:=a+outer+X*.079-Y*low
			var toe2:=d+outer-X*.028-Y*(low-.034)
			b.quad(a,d,toe2,toe,tone)
			b.beam(toe,toe2,.04,.034,IRON)
			b.beam(a,toe,.042,.037,BLACKENED)
			b.beam(d,toe2,.034,.032,MILL)
			bolts(b,a+X*.05+outer*.56,d-X*.05+outer*.56,side,5,.014)
			for pos:float in [.17,.76]:
				var top:=a.lerp(d,pos)
				b.beam(top+side*.031,top.lerp(toe.lerp(toe2,pos),.91)+side*.024,.047,.029,IRON)
				b.beam(top,top-Y*.111-side*.239,.067,.05,SCALE)
			if k==1 and j!=0:
				tally(b,p-Y*.199+side*.044,s,.151)
		var toe:=Vector3(-1.124,.48,s*.56)
		panel(b,toe-Y*.144,Vector3(.035,.427,.297),RUBBER)
		b.beam(toe,toe+Y*.19,.075,.075,IRON)
		var sill:=Vector3(.325,.222,s*.681)
		b.beam(sill-X*.117,sill+X*.136,.126,.041,IRON)
		for dx:float in [-.109,.113]:
			b.beam(sill+X*dx,sill+X*dx+Y*.278,.037,.042,MILL)

func _coupling(host:Node3D,b):
	for s:float in SIDES:
		b.beam(Vector3(.942,.57,.388*s),Vector3(PITCH*.5,.487,.012*s),.087,.065,IRON)
	b.pipe(Vector3(PITCH*.5,.395,0),Vector3(PITCH*.5,.57,0),.049,EDGE,11)
	b.pipe(Vector3(.918,.784,0),Vector3(PITCH*.5,.784,0),.096,SHALE,14)
	var c=B.new()
	var p:=Vector3(PITCH*.5,.784,0.)
	c.pipe(-X*.066,X*.066,.129,RED,16)
	c.pipe(-X*.027,X*.027,.161,CHALK,14)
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
	panel(b,Vector3(.111,1.376,-.16),Vector3(.95,.06,.797),IRON)
	hand_at(host,Vector3(.157,1.433,-.147),true)
	_plough(b)
	_visor(b)
	# Armoured vertical exhausts sit outside the folded roof hatch.
	for i in 2:
		var heel:=Vector3(-.814+.212*i,.699,-.305)
		stack(b,heel,1.194-i*.183,-1.,MILL)
		var top:=heel+Y*(1.194-i*.183)
		b.pipe(heel,top-Y*.241,.085,IRON,13)
		b.pipe(top-Y*.251,top-Y*.211,.092,TANK,15)
		b.pipe(top-Y*.19,top,.06,DARK,14)
		b.pipe(top,top+Vector3(-.119,.076,-.025),.061,SCALE,14)
		# Toe of the cut exhaust remains dark inside.
		b.pipe(top+Vector3(-.117,.074,-.025),top+Vector3(-.122,.079,-.026),.048,Color("161514"),14)
	panel(b,Vector3(-.669,.765,0.),Vector3(.522,.37,.885),BLACKENED)
	panel(b,Vector3(-.68,.856,.451),Vector3(.394,.137,.031),RED)
	# A battered auxiliary intake and exposed filters break the flat trailer deck.
	var blower:=Vector3(-.695,.966,.181)
	panel(b,blower,Vector3(.447,.194,.341),TANK)
	for k in 5:
		var slat:=blower+Y*.115+X*(.151-k*.075)
		b.beam(slat-Z*.147,slat+Z*.14,.033,.029,IRON)
	for k in 2:
		var entry:=Vector3(-.754+.202*k,.702,-.484)
		b.pipe(entry,entry+Y*.293,.087,IRON,13)
		b.pipe(entry+Y*.261,entry+Y*.293,.094,OAT,13)
		b.pipe(entry+Y*.094,entry+Y*.121,.094,RED,13)
	tally(b,Vector3(-.67,.79,.462),1.,.113)
	var pivot:=Vector3(-.427,.992,.368)
	b.pipe(pivot-Y*.444,pivot,.139,SHALE,17)
	var crown:=Vector3(.374,1.917,.368)
	var tip:=Vector3(1.175,1.701,.368)
	for s:float in SIDES:
		var v:=Z*s*.057
		b.beam(pivot+v,crown+v,.063,.134,TANK)
		b.beam(crown+v,tip+v,.055,.134,RED)
		b.pipe(pivot.lerp(crown,.54)+v,tip+v,.023,IRON,9)
		b.pipe(pivot.lerp(crown,.54)+v,pivot.lerp(crown,.54).lerp(tip,.48)+v,.039,SHALE,11)
		bolts(b,pivot.lerp(crown,.11)+v*1.59,crown.lerp(pivot,.1)+v*1.59,Z*s,7,.014)
	for pin in [pivot,crown,tip]:b.pipe(pin-Z*.1,pin+Z*.1,.073,IRON,12)
	var hub:=Vector3(1.075,1.082,.396)
	for s:float in SIDES:b.pipe(tip+Z*.077*s,hub+Z*.081*s+Y*.121,.012,DARK)
	flex(b,[Vector3(-.762,.689,.361),Vector3(-.39,.714,.456),Vector3(.49,.755,.465),hub],.089,SHALE)
	b.pipe(hub-Y*.148,hub+Y*.146,.139,IRON,15)
	for i in 6:
		var top:=hub+Y*(i*.047-.12)
		b.pipe(top,top+Y*.021,.151,EDGE if i%4 else RED,16)
	# The intake is on the off side, leaving a clear firing sector on the near side.
	mount(host,b,"PipeDerrick")
	host.scale=Vector3(1.,1.,-1.)

func _visor(b):
	for side:float in SIDES:
		var rail:=Vector3(.152,1.108,-.157+side*.365)
		panel(b,rail,Vector3(.916,.114,.041),IRON)
		bolts(b,rail-X*.398+Z*.021*side,rail+X*.415+Z*.021*side,Z*side,8,.012)
		for k in 6:
			var at:=rail+X*(.354-k*.143)
			b.beam(at,at+Y*.23-X*.071+Z*.021*side,.015,.021,SCALE)
		for i in 2:
			var toe:=Vector3(-.355+.931*i,.65,-.158+side*.411)
			b.beam(toe,toe+Y*.707-X*.061,.053,.047,TANK)
	var p:=Vector3(.66,1.053,-.157)
	for i in 3:
		var at:=p+Y*(i*.083)-X*i*.026
		b.beam(at-Z*.324,at+Z*.324,.044,.049,BLACKENED)
	for s:float in SIDES:
		var corner:=Vector3(.914,.929,s*.519)
		marker(b,corner,X,.053)
		b.beam(corner,corner-Y*.349,.127,.08,IRON)
		b.beam(corner,corner-Z*s*.099,.058,.053,MILL)
	# A swept cast housing ties the plough yoke back to the cab.
	panel(b,Vector3(.794,.745,-.108),Vector3(.259,.306,.628),MILL)
	for i in 6:
		var bar:=Vector3(.776,.915,-.367+.096*i)
		b.beam(bar-X*.102,bar+X*.114-Y*.012,.051,.039,IRON if i%3 else TANK)
	# Board marks on the service-side access plate.
	tally(b,Vector3(-.034,.723,-.542),-1.,.196)

func _plough(b):
	# Worn rock teeth under a two-leaf railway snowplough. Tie the heel
	# to both chassis rails. The intake hangs clear above the right leaf.
	var nose:=Vector3(1.634,.128,0.)
	var ridge:=Vector3(1.366,.856,0.)
	for s:float in SIDES:
		var wing:=Vector3(1.184,.115,s*.866)
		var lip:=Vector3(.951,.761,s*.765)
		b.quad(nose,wing,lip,ridge,BLACKENED)
		b.beam(nose,wing,.078,.087,EDGE)
		b.beam(ridge,lip,.09,.079,MILL)
		b.beam(wing,lip,.076,.066,IRON)
		b.beam(wing+Y*.083,Vector3(.948,.567,s*.363),.12,.115,IRON)
		b.beam(ridge.lerp(lip,.42),Vector3(.865,.618,s*.391),.11,.111,SCALE)
		for k in 4:
			var a:=nose.lerp(wing,k*.25+.013)
			var c:=nose.lerp(wing,k*.25+.233)
			var top:=ridge.lerp(lip,k*.25+.013)
			var d:=ridge.lerp(lip,k*.25+.233)
			var unit:=Vector3(.039,.013,.021*s)
			var toe:=a.lerp(c,.5)
			b.quad(a+unit,c+unit,d+unit,top+unit,MILL if k==1 else IRON)
			b.beam(a+unit,top+unit,.048,.051,TANK)
			b.beam(a+unit*1.84,top.lerp(a,.29)+unit*1.84,.018,.024,OAT if k!=2 else IRON)
			b.beam(a+unit,c+unit,.072,.065,OAT)
			b.beam(top+unit*1.5,d+unit*1.5,.059,.066,EDGE if k!=1 else TANK)
			var fang:=d.lerp(c,.04)+unit*1.42
			var tip:=d.lerp(c,.28+.058*((k+1)%3))+unit*1.42
			b.triangle(fang,top.lerp(a,.04)+unit*1.42,tip,CHALK if k%2 else OAT)
			bolts(b,top+unit+X*.024,d+unit+X*.024,X,3,.012)
			b.beam(toe-X*.023+Y*.075,toe+X*.169-Y*.037,.095,.078,IRON)
			b.pipe(toe+X*.156-Y*.033,toe+X*.228-Y*.046,.053,EDGE,5,.009)
			if k in [0,3]:
				var at:=toe.lerp(top.lerp(d,.5),.81)
				b.pipe(at,at+X*.315+Y*.077,.068,IRON,6,.011)
				b.pipe(at,at+X*.079+Y*.02,.075,TANK,8)
	b.beam(nose+X*.057,ridge+X*.054,.098,.103,RED)


func _mill(host:Node3D):
	var b=B.new()
	panel(b,Vector3(.0,.639,0.),Vector3(2.22,.129,1.121),BLACKENED)
	for j in 2:
		var base:=Vector3(-.661+j*1.322,.704,-.133)
		b.pipe(base,base+Y*.741,.29,SHALE,19,.27)
		for h in [.0,.087,.528,.688]:
			b.pipe(base+Y*h,base+Y*(h+.055),.31,RED if h==.528 else IRON,19)
		b.pipe(base+Y*.743,base+Y*.914,.191,BRASS,16,.118)
		for k in 9:
			var at:=base+Z.rotated(Y,k*TAU/9.)*.297
			b.pipe(at+Y*.084,at+Y*.746,.018,EDGE,7)
			b.pipe(at+Y*.732,at+Y*.762,.033,IRON,6)
		flex(b,[base+Y*.31+Z*.225,base+Y*.31+Z*.509,base+Y*.021+Z*.509],.089,RED)
		handwheel(b,base+Y*.315+Z*.644,Z,.114,RED)
		flex(b,[base+Y*.808,base+Y*.953,Vector3(.0,1.67,-.133)],.081,SHALE)
		b.pipe(base+Y*.924,base+Y*.982,.108,EDGE,16)
		var flank:=X*(j*2.-1.)
		var brace:=base+flank*.412+Z*.471
		# Narrow blast deflector beside the pipe relief valve.
		b.beam(brace-Y*.041,brace+Y*.672-Z*.098,.088,.089,TANK)
		b.beam(brace+Y*.536-Z*.08,base+Y*.576+Z*.192,.066,.076,IRON)
		var shield:=brace+Y*.045
		var top:=brace+Y*.591-Z*.065
		b.quad(shield,shield-flank*.23,top-flank*.19,top,RED if j else MILL)
		b.beam(top,top-flank*.19,.035,.044,IRON)
		bolts(b,shield+Z*.025,top+Z*.025,Z,7,.013)
		b.pipe(base+Y*.315+Z*.5,base+Y*.315+Z*.646,.021,IRON,9)
		# Reinforce the high-pressure bend at both pipe saddles.
		for y:float in [.201,.431]:
			var bend:=base+Y*.953-flank*y
			b.pipe(bend,bend-flank*.057,.106,TANK,14)
			b.beam(bend-Z*.081,base-flank*.14+Y*.63-Z*.187,.048,.059,MILL)
		var upright:=base+Y*.162+flank*.269-Z*.356
		b.pipe(upright-Y*.167,upright+Y*.521,.044,MILL,10)
		b.beam(upright+Y*.495,base+Y*.522,.053,.052,IRON)
	# The pump skid is guarded from the outside step at the leading end.
	var sentry:=Trim.new()
	sentry._outrider(Vector3.ZERO,Color("c6af8a"),RED)
	outrider=mount(host,sentry.lookout,"StepGuard",Vector3(.843,.71,.797))
	b.beam(Vector3(.627,.669,.715),Vector3(1.057,.669,.715),.359,.068,SCALE)
	b.beam(Vector3(.672,.672,.759),Vector3(.672,.58,.362),.081,.075,IRON)
	b.beam(Vector3(1.012,.672,.759),Vector3(1.012,.58,.362),.081,.075,IRON)
	b.pipe(Vector3(.0,1.083,-.213),Vector3(.0,1.083,.534),.097,IRON,16)
	for s:float in SIDES:
		b.beam(Vector3(0.,1.102,.216),Vector3(.271*s,.669,.246),.135,.09,IRON)
		b.pipe(Vector3(-.822,.666,s*.487),Vector3(-.822,.97,s*.487),.025,EDGE,8)
		b.beam(Vector3(-.822,.97,s*.487),Vector3(-1.068,.965,s*.323),.027,.027,IRON)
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
		rotor.pipe(ray*.393,end*.393,.046,IRON,8)
		rotor.pipe(ray*.379+Z*.045,end*.379+Z*.045,.012,OAT,6)
		if i%2==0:
			rotor.pipe(ray*.393+Z*.041,ray*.393+Z*.061,.014,MILL,7)
		if i%4==0:
			rotor.beam(ray*.074,end*.386,.073,.097,MILL)
			rotor.beam(ray*.074+Z*.04,end*.386+Z*.04,.018,.026,TANK)
	rotor.pipe(-Z*.042,Z*.068,.115,DARK,18)
	rotor.pipe(Z*.067,Z*.079,.082,RED,11)
	for k in 5:
		var dir:=X.rotated(Z,(k-2)*.26)
		var next:=X.rotated(Z,(k-1)*.26)
		rotor.quad(dir*.193+Z*.044,next*.193+Z*.044,next*.338+Z*.044,dir*.338+Z*.044,BLACKENED)
		rotor.pipe(dir*.277+Z*.044,dir*.277+Z*.068,.014,EDGE,7)
	wheel=mount(host,rotor,"Flywheel",shaft)
	mount(host,b,"TwinCylinders")

func _tank(host:Node3D):
	var b=B.new()
	var p:=Vector3(0.,1.181,.0)
	b.pipe(p-X*.883,p+X*.883,.561,TANK,32)
	for d:float in SIDES:
		var side:=Z*d
		var at:=p+X*d*.866
		b.pipe(at,at+X*d*.194,.551,MILL,24,.395)
		b.pipe(at+X*d*.192,at+X*d*.216,.253,IRON,16)
		panel(b,Vector3(.61*d,.68,0.),Vector3(.347,.199,1.06),IRON)
		# Blast screens leave a break at the ladder and a line of sight to the rear joint.
		for j in 2:
			var a:=p+side*.669-Y*.445+X*(-.952 if j==0 else -.074)
			var end:=a+X*(.536 if j==0 else .998)
			var mid:=Y*.592-side*.066
			var slope:=Y*.849-side*.222
			b.quad(a,end,end+mid,a+mid,BLACKENED if j else SHALE)
			b.quad(a+mid,end+mid,end+slope,a+slope,MILL if j else TANK)
			b.beam(a+slope,end+slope,.045,.049,IRON)
			b.beam(a+mid,end+mid,.049,.052,OAT)
			for k in 3:
				var tie:=a.lerp(end,k*.485+.016)
				b.beam(tie-Y*.13,tie+mid,.053,.062,IRON)
				b.beam(tie+mid,tie+slope,.039,.055,IRON)
				b.beam(tie+mid,tie+mid-side*.12,.036,.058,SCALE)
			bolts(b,a+mid+side*.028,end+mid+side*.028,side,8,.015)
			if j==0:
				# Ribbed pump bypass lockers reinforce the rear leaves.
				for k in 4:
					var rib:=a+X*.067+Y*(.105+.114*k)-side*(k*.012)
					b.beam(rib,rib+X*.398,.056,.038,MILL if k!=3 else TANK)
			if j==1:
				for k in 3:
					var mark:=a+X*(.118+.117*k)+Y*.145
					b.beam(mark,mark+Y*(.311-.017*k)+X*.061-side*.038,.061,.009,CHALK)
				panel(b,end-X*.26+side*.018+Y*.055,Vector3(.417,.202,.05),RED)
		# Ladder wraps the shell. Join each rung to the actual stringer points.
		var track:=[Y*(-.558)+side*.657,Y*.081+side*.667,Y*.459+side*.463,Y*.556+side*.239]
		for x:float in [-.341,-.138]:
			var path:=[]
			for knot in track:path.append(p+knot+X*x)
			flex(b,path,.016,OAT)
		for k in 3:
			var n:int=[6,4,2][k]
			for m in n:
				var step:Vector3=p+track[k].lerp(track[k+1],m/float(n))
				b.pipe(step-X*.341,step-X*.138,.012,MILL,8)
		marker(b,Vector3(-1.139,.553,.365*d),-X,.041)
	for h:float in [-.858,-.457,.26,.814]:
		var at:=p+X*h
		b.pipe(at,at+X*.071,.584,IRON,32)
		b.pipe(at+X*.041,at+X*.064,.593,MILL,32)
	var vent:=p+X*.636+Y*.525
	b.pipe(vent,vent+Y*.122,.152,RED,15)
	b.pipe(vent+Y*.119,vent+Y*.143,.167,IRON,16)
	handwheel(b,vent+Y*.204,Y,.116,OAT)
	b.pipe(vent+Y*.133,vent+Y*.199,.027,IRON,9)
	var seat:=p-X*.531+Y*.628
	panel(b,seat-Y*.059,Vector3(.689,.082,.538),SHALE)
	var guard:=part_at(host,seat,"RearGuard")
	guard.rotation.y=PI
	hand_at(guard,Vector3.ZERO)
	for side:float in SIDES:
		var a:=seat+Z*.259*side-X*.287
		b.beam(a-Y*.184,a+Y*.107,.039,.034,MILL)
		b.quad(a-Y*.092,a+Y*.107,a+Y*.079+X*.324,a+X*.365-Y*.077,IRON)
		b.beam(a+Y*.107,a+Y*.079+X*.324,.037,.022,OAT)
		b.beam(vent-X*.486+Z*.275*side,vent+X*.258+Z*.275*side,.024,.021,SCALE)
		for k:float in [-.486,.258]:
			var foot:=vent+X*k+Z*.275*side
			b.pipe(foot-Y*.079,foot+Y*.193,.018,IRON,9)
			if k<0:b.pipe(foot+Y*.193,foot+Y*.193+X*.744,.014,IRON,8)
	mount(host,b,"Storage")

# A coupling follows the preceding one at fixed pin spacing even round
# a bend. Sampling a separate tangent for each axle would tear off a hitch.
const RoadTrace=preload("res://src/trial_drawbar.gd")
var trace
var grade:=-1

func run(e:Dictionary,map):
	if grade!=e.grade:
		grade=e.grade
		trace=RoadTrace.new(map.route(grade),RoadTrace.BOUNDS,RoadTrace.LENGTH,map.lengths(grade)[0])
	var count:int=3-e.stage
	var front:float=e.distance+count*PITCH*.5
	var pin:Vector2=trace._sample(front)
	var inverse:=transform.affine_inverse()
	var t:float=e.age
	roll(front,t)
	for i in 3:
		var host:Node3D=trailers[i]
		host.visible=i<count
		if not host.visible:continue
		var at:float=trace._preceding(pin,front,PITCH)
		var last:Vector2=trace._sample(at)
		var mid:Vector2=(pin+last)*.5
		var facing:=Basis(Y,-last.angle_to_point(pin))
		host.transform=inverse*Transform3D(facing,Vector3(mid.x,position.y,mid.y))
		bodies[i].rotation.z=.005*sin(t*8.15-i*.71)
		pin=last
		front=at
	wheel.rotation.z=t*4.76
	outrider.rotation.x=.013*sin(t*7.8)
	outrider.rotation.y=.029*sin(t*2.37)
	for j in 2:
		locks[j].visible=true
		var dt:float=t-e.get("split",-1.)
		var spray:Node3D=blowout[j]
		spray.visible=j==count-1 and dt<.31
		if spray.visible:
			if spray.get_parent()!=trailers[j]:spray.reparent(trailers[j],false)
			spray.position=Vector3(-PITCH*.5,.784,0.)
			spray.scale=Vector3.ONE*clampf(.24+dt*3.,.15,1.16)
