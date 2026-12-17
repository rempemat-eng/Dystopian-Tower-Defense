extends "res://src/regional/return/fleet/road_kit.gd"
## Raised insulated screen on a narrow medicine tender. Outer leaves run
## on two different rails, with overlap even at the end of travel.
const TITLE:="Shutter lorry"
const KIND:="vehicle"
const PEER:="dray"
const RULE:="The parked lorry screens one clinic door until a crew moves it."
const STILL:=3.
const STOP:="salt"
const POST:="repeater"
const TARGET:=Vector3(-1.49,0.,-2.38)
const VOLLEY:=[2.67,2.92,3.17,3.42,3.67]
var flight:MeshInstance3D
var flash:MeshInstance3D
var sparks:Array[MeshInstance3D]=[]
const WINE:=Color("693338")
const DYE:=Color("605f63")
const LINEN:=Color("b69971")
const SLATE:=Color("43434a")
const SALT:=Color("bdb59d")
var lift:Node3D
var wings:Array[Node3D]=[]

# A broken pair of loading-dock buffers makes a near-vertical battering
# face. The shoe rails take the load directly into the frame, below the
# driver's sight slit. The outer ends keep the shutter tracks protected.
func _breaker(b:B):
	for s:float in SIDES:
		var out:=Z*s
		var p:=Vector3(1.176,.298,.254*s)
		b.beam(p-X*.223,p+X*.035,.091,.109,TAR)
		b.beam(p-X*.181+Y*.162,p+X*.019-Y*.118,.043,.056,ASH)
		b.block(p,Vector3(.139,.27,.164),.031,SLATE)
		b.block(p+X*.071,Vector3(.049,.244,.151),.009,OX)
		for dy:float in [-.08,.08]:
			var stud:=p+Y*dy+X*.093
			b.pipe(stud,stud+X*.013,.021,SALT,7)
		for i in 3:
			var a:=Vector3(1.204-.049*i,.156+.094*i,0.)
			var edge:=a+out*.491-X*.105
			b.beam(a,edge,.067,.097,[SLATE,WINE,IRON][i])
			b.beam(a+X*.035-Y*.038,edge+X*.035-Y*.038,.012,.024,TIN if i==0 else ASH)
		var corner:=Vector3(1.103,.129,.482*s)
		b.beam(corner,corner-X*.116+Y*.364,.041,.058,TAR)
		b.beam(corner+Y*.072,corner-X*.064+Y*.287,.047,.019,OX)
		# Narrow row of mismatched plates. No armour across the wheel.
		var p1:=Vector3(-.678,.49,.478*s)
		b.beam(p1-X*.27,p1+X*.267,.044,.128,TAR)
		b.beam(p1-X*.247,p1+X*.204,.058,.089,SLATE)
		for i in 6:
			var pin:=p1+X*(i-2.5)*.079+out*.024
			b.pipe(pin,pin+out*.014,.01,SALT,7)
		for x:float in [-.917,-.448]:
			b.beam(Vector3(x,.364,.335*s),Vector3(x,.47,.483*s),.052,.047,IRON)
		var cheek:=Vector3(.662,.548,.377*s)
		b.beam(cheek-X*.273-Y*.032,cheek+X*.285,.046,.173,SLATE)
		b.beam(cheek-X*.272+Y*.044,cheek+X*.235+Y*.076,.056,.023,ASH)
		b.beam(cheek-X*.219+Y*.026+out*.022,cheek+X*.146+Y*.033+out*.022,.018,.05,WINE)
		tally(b,cheek+out*.036,s,.98)
		for dx:float in [-.229,.202]:
			var pin:=cheek+X*dx-Y*.032+out*.022
			b.pipe(pin,pin+out*.015,.017,BONE,8)
		# The top bar bolts to the window pillars. Edge flanges take
		# knocks on caved-in approaches, with an opening for the driver.
		b.beam(Vector3(1.088,.357,.407*s),Vector3(.936,.873,.365*s),.038,.051,IRON)
		b.beam(Vector3(.926,.872,.34*s),Vector3(.425,.884,.34*s),.041,.047,WINE)
		b.beam(Vector3(.403,.594,.338*s),Vector3(.425,.884,.34*s),.035,.035,ASH)
	for j in 8:
		var x:=.434+.063*j
		b.beam(Vector3(x,.936,-.314),Vector3(x,.936,.316),.051,.026,SLATE if j%3 else WINE)
	for dz:float in [-.302,.302]:
		b.beam(Vector3(.399,.953,dz),Vector3(.939,.953,dz),.033,.039,SALT)
	b.beam(Vector3(.927,.823,-.369),Vector3(.927,.823,.369),.093,.109,SLATE)
	b.beam(Vector3(.972,.86,-.372),Vector3(.972,.86,.372),.019,.021,ASH)
	b.beam(Vector3(.997,.642,-.36),Vector3(.997,.642,.36),.065,.092,WINE)
	for i in 5:
		var pin:=Vector3(.972,.831,-.27+.134*i)
		b.pipe(pin,pin+X*.012,.012,SALT,6)
	# A shotgunner rides the loading step, clear of the guided leaves
	# on the opposite side. The fold-out step hangs from two hangers.
	var step:=Vector3(-.20,.352,.541)
	for dx:float in [-.104,.105]:
		var foot:=step+X*dx
		b.beam(foot-Z*.197,foot,.043,.05,IRON)
		b.beam(foot-Z*.21-Y*.08,foot-Z*.021,.042,.033,ASH)
	var rider:=preload("res://src/haul_trim.gd").new()
	rider._outrider(Vector3.ZERO,Color("efce93"),Color("532f2d"))
	hand=assemble(rider.lookout,"StepGuard",step)

func _init(_branch:int=-1):
	var b:=B.new()
	frame(b,1.03,.383,.274,WINE)
	wheel(b,.699,.193,.358,ASH)
	wheel(b,-.679,.233,.351,OX)
	cab(b,Vector3(.67,.414,0),WINE,LINEN,false,false)
	_breaker(b)
	exhaust(b,Vector3(.26,.403,.285),.739)
	b.pipe(Vector3(.26,1.018,.285),Vector3(.26,1.145,.285),.045,TAR,11)
	b.pipe(Vector3(.26,1.142,.285),Vector3(.142,1.216,.285),.041,Color("2d2928"),11)
	b.pipe(Vector3(.143,1.215,.285),Vector3(.138,1.219,.285),.034,Color("121516"),11)
	b.beam(Vector3(.286,.877,.285),Vector3(.4,.873,.285),.036,.043,ASH)
	for side:float in SIDES:
		var a:=Z*side*.393
		var h:=a+Y*.457
		b.beam(h+X*.464,h+X*.928,.16,.03,OX)
		b.beam(h+X*.462,h+X*.384-Y*.174,.16,.029,ASH)
		b.beam(h-X*.946+Y*.053,h-X*.407+Y*.053,.213,.029,IRON)
		b.beam(h-X*.405+Y*.059,h-X*.264-Y*.114,.213,.026,ASH)
		for x:float in [-.976,.212]:
			var foot:=Vector3(x,.352,-.495)
			if side<0:
				b.beam(foot+Z*.244,foot,.114,.082,IRON)
				b.pipe(foot,foot+Y*.559,.044,IRON,12)
				b.pipe(foot+Y*.524,foot+Y*.572,.053,BRASS,12)
				b.beam(foot+Z*.245,foot+Y*.374,.039,.029,ASH)
	# Band a pair of insulated cases to the floor beside the lifting rams.
	for i in 2:
		var p:=Vector3(-.704+i*.58,.59,.066)
		b.block(p-Y*.109,Vector3(.569,.21,.541),.044,DIRT)
		b.block(p,Vector3(.537,.245,.52),.033,DYE if i==1 else Color("476065"))
		b.block(p+Y*.135,Vector3(.549,.05,.538),.036,ASH)
		for x:float in SIDES:
			var belt:=p+X*.17*x
			b.beam(belt+Z*.265-Y*.183,belt+Z*.265+Y*.166,.039,.025,TAR)
			b.beam(belt+Z*.265+Y*.166,belt-Z*.268+Y*.166,.036,.022,TAR)
			b.block(belt+Z*.288,Vector3(.06,.052,.018),.005,FUEL)
		b.beam(p+Z*.274-X*.08,p+Z*.274+X*.08,.021,.025,LINEN)
		# The lidded cases have carry loops and galvanised corner plates.
		for x:float in SIDES:
			for z:float in SIDES:
				var tab:=p+Vector3(.25*x,.158,.23*z)
				b.block(tab,Vector3(.046,.024,.074),.005,ASH)
				b.pipe(tab,tab+Y*.018,.009,TIN,6)
			var hook:=p+Vector3(.248*x,.056,.269)
			b.beam(hook,hook-Y*.167,.03,.018,ASH)
		for z:float in SIDES:
			var plate:=p+Vector3(0.,.163,.203*z)
			b.beam(plate-X*.158,plate+X*.161,.012,.009,SLATE)
	# Cliffside service guard and a hinged mesh visor ahead of the windscreen.
	for z:float in SIDES:
		b.beam(Vector3(1.042,.271,.258*z),Vector3(1.021,.568,.258*z),.037,.034,ASH)
	b.beam(Vector3(1.02,.568,-.332),Vector3(1.02,.568,.332),.03,.032,TAR)
	# Insulating skirts roll up the rear rails inside the sliding shutters.
	b.block(Vector3(-.381,.698,-.265),Vector3(1.152,.612,.039),.01,DYE)
	for j in 7:
		var at:=Vector3(-.381,.438+j*.069,-.24)
		b.beam(at-X*.55,at+X*.55,.016,.016,ASH)
	assemble(b,"ColdCases")
	lift=mount("Lift",Vector3(-.382,.475,-.495))
	b=B.new()
	for side:float in SIDES:
		# Rollers guide the leaves in front of and behind each
		# piston. Only the centre frame bolts to the pistons.
		var at:=X*side*.594
		b.pipe(at-Y*.163,at+Y*.377,.032,TIN,12)
		b.beam(at+Y*.32,X*side*.481+Y*.32-Z*.039,.041,.043,TAR)
		for dy:float in [.083,.55]:
			b.pipe(X*side*.488+Y*dy-Z*.069,X*side*.488+Y*dy+Z*.037,.038,ASH,10)
	for j in range(-1,2):
		var tray:=B.new()
		var w:=.523 if j==0 else .437
		var paint:=LINEN if j==0 else Color("797d75") if j==-1 else DYE
		tray.block(Y*.327,Vector3(w*2.,.63,.038),.009,IRON)
		for n in 8:
			var slat:=Y*(.067+n*.075)
			tray.block(slat,Vector3(w*2.-.038,.068,.069),.009,paint.darkened(.024*(n%4)))
			tray.beam(slat+Y*.027-X*(w-.029)+Z*.038,slat+Y*.027+X*(w-.029)+Z*.038,.011,.011,ASH)
		for s:float in SIDES:
			var post:=X*s*(w-.049)+Z*.041
			tray.beam(post,post+Y*.655,.046,.052,OX)
			for n in 4:
				var p:=post+Y*(.085+n*.163)+Z*.024
				tray.pipe(p,p+Z*.012,.014,TIN,7)
			tray.beam(Y*(.329+s*.33)-X*w,Y*(.329+s*.33)+X*w,.091,.04,TAR)
		if j==0:
			tray.block(Y*.332+Z*.055,Vector3(.267,.242,.023),.015,WINE)
			tally(tray,Y*.31+Z*.075,1.,1.19)
		else:
			tray.beam(-X*(w-.05)+Y*.065+Z*.075,X*(w-.05)+Y*.591+Z*.075,.024,.054,ASH)
		wings.append(assemble(tray,"Curtain",Z*(j*.116-.039),lift))
	assemble(b,"Pistons",Vector3.ZERO,lift)
	Enamel.dress(self,"dray","salt")
	pose(0.,Vector3.ZERO)

# The comparison plate and driving model never carry the study effects.
# Kit supplies the current Ratchet muzzle in lorry space. Clip the tracer
# at the first shutter rail facing the gun, with no line through the cases.
func _volley(t:float,muzzle:Vector3):
	if not flash:
		var b:=B.new()
		b.pipe(Vector3.ZERO,-Z,.017,Color("ffdca2"),8,.004)
		flight=b.finish("Shot",true)
		add_child(flight)
		b=B.new()
		b.pipe(Vector3.ZERO,-Z*.184,.056,Color("ffbd69"),9,.002)
		flash=b.finish("Muzzle",true)
		add_child(flash)
		for i in 8:
			b=B.new()
			b.pipe(Vector3.ZERO,-Z*.095,.013,Color("ffb35f") if i%2 else Color("ffeab6"),6,.002)
			var spark:=b.finish("Rivet",true)
			sparks.append(spark)
			add_child(spark)
	var round_id:=-1
	for i in VOLLEY.size():
		var shot:float=VOLLEY[i]
		tell(t,shot,"repeater")
		tell(t,shot+.111,"plate")
		if t>=shot:round_id=i
	var u:float=t-VOLLEY[maxi(round_id,0)]
	var impact:=Vector3(-.22+.052*sin(round_id*2.73),1.396+.079*sin(round_id*3.92),-.569)
	var direction:=muzzle.direction_to(impact)
	var axis:=Basis.looking_at(direction,Y)
	flight.visible=u>=0. and u<.111
	flash.visible=u>=0. and u<.085
	if flash.visible:flash.transform=Transform3D(axis,muzzle)
	if flight.visible:
		var tip:=clampf(u/.111+.12,0.,1.)
		var tail:=maxf(0.,tip-.39)
		flight.position=muzzle.lerp(impact,tail)
		flight.basis=axis.scaled_local(Vector3(1.,1.,(tip-tail)*muzzle.distance_to(impact)))
	var age:=u-.111
	for i in sparks.size():
		var bit:=sparks[i]
		bit.visible=age>=0. and age<.134
		if not bit.visible:continue
		var v:=Vector3(2.26*sin(i*4.13),1.65+i*.221,-.67-.152*i)
		bit.position=impact+v*age-Y*age*age*8.
		bit.basis=Basis.looking_at(v-Y*age*16.,Y).scaled_local(Vector3.ONE*(1.-age/.16))

func pose(t:float,target:Vector3):
	var raised:=smoothstep(1.13,1.92,t)*(1.-smoothstep(4.31,4.87,t))
	var screen:=smoothstep(1.88,2.63,t)*(1.-smoothstep(3.92,4.37,t))
	lift.position.y=.49+.489*raised
	for k in 3:wings[k].position.x=(k-1)*.847*screen
	if get_meta("action",false):_volley(t,target)
	tell(t,1.12,"winch")
	tell(t,2.62,"plate")
	tell(t,3.97,"tow")
	tell(t,4.78,"drop")
	hand.rotation.z=.012*sin(7.4*t)-.042*smoothstep(.2,1.,t)*(1.-smoothstep(1.,1.43,t))
	roll(t,travel(t))
