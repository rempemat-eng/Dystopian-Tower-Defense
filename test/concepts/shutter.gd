extends "res://test/concepts/road_kit.gd"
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
const WINE:=Color("763b38")
const DYE:=Color("605f63")
const LINEN:=Color("c5aa78")
var lift:Node3D
var wings:Array[Node3D]=[]

func _init(_branch:int=-1):
	var b:=B.new()
	frame(b,1.03,.383,.274,WINE)
	wheel(b,.699,.193,.358,ASH)
	wheel(b,-.679,.233,.351,OX)
	cab(b,Vector3(.67,.414,0),WINE,LINEN,false,true)
	exhaust(b,Vector3(.26,.403,.285),.629)
	for side:float in SIDES:
		var a:=Z*side*.393
		var h:=a+Y*.457
		b.beam(h+X*.464,h+X*.928,.16,.03,OX)
		b.beam(h+X*.462,h+X*.384-Y*.174,.16,.029,ASH)
		b.beam(h-X*.946+Y*.053,h-X*.407+Y*.053,.213,.029,IRON)
		b.beam(h-X*.405+Y*.059,h-X*.264-Y*.114,.213,.026,ASH)
		for x:float in [-.815,.051]:
			var foot:=Vector3(x,.352,-.404)
			if side<0:
				b.pipe(foot,foot+Y*.559,.058,IRON,12)
				b.pipe(foot+Y*.524,foot+Y*.572,.067,BRASS,12)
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
	# Cliffside service guard and a hinged mesh visor ahead of the windscreen.
	for z:float in SIDES:
		b.beam(Vector3(1.042,.271,.258*z),Vector3(1.021,.568,.258*z),.037,.034,ASH)
	b.beam(Vector3(1.02,.568,-.332),Vector3(1.02,.568,.332),.03,.032,TAR)
	# Insulating skirts roll up the rear rails inside the sliding shutters.
	b.block(Vector3(-.381,.698,-.342),Vector3(1.152,.612,.039),.01,DYE)
	for j in 7:
		var at:=Vector3(-.381,.438+j*.069,-.312)
		b.beam(at-X*.55,at+X*.55,.016,.016,ASH)
	assemble(b,"ColdCases")
	lift=mount("Lift",Vector3(-.382,.475,-.399))
	b=B.new()
	for side:float in SIDES:
		var at:=X*side*.431
		b.pipe(at-Y*.163,at+Y*.377,.032,TIN,12)
		b.beam(at+Y*.293,at+Y*.452+Z*.092,.056,.049,TAR)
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
	var impact:=Vector3(-.22+.052*sin(round_id*2.73),1.396+.079*sin(round_id*3.92),-.475)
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
	roll(t,travel(t))
