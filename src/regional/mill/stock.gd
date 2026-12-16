extends RefCounted
## Varnished canvas covers a wash-water cart. The fitter rides a felt balloon.
## The mill press retains its two iron rolls.
const B=preload("res://src/fieldworks.gd")
const YARD=preload("res://src/yard_steel.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const TAR=Color("282424")
const EDGE=Color("736659")
const ASH=Color("aca090")
const CREAM=Color("e5d6b9")
const MAIN=Color("396762")
const BRASS=Color("b48246")
const IRON=Color("524646")
const LAC=Color("963d29")
const RUST=Color("713e2a")
const DULL=Color("423b35")
const CANVAS=Color("b09564")
const DARK=Color("222123")

static func paint(b:B,tag:String,host:Node3D,at:Vector3)->MeshInstance3D:
	var target:=b.finish(tag)
	target.position=at
	host.add_child(target)
	return target

static func tyre(body:Node3D,x:float,z:float,r:float,hub:Color):
	var wheel:=B.new()
	var side:=signf(z)
	wheel.pipe(-Z*.088,Z*.088,r,TAR,16)
	wheel.pipe(Z*side*.087,Z*side*.101,r*.71,Color("322d2b"),14)
	wheel.pipe(Z*side*.101,Z*side*.112,r*.48,hub,12)
	wheel.pipe(Z*side*.111,Z*side*.121,r*.22,EDGE,8)
	for i in 14:
		var d:=Vector3(cos(TAU*i/14),sin(TAU*i/14),0)
		wheel.beam(d*r-Z*.078,d*(r*.97)+Z*.079,.025,.044,Color("34312e"))
	wheel.pipe(Z*side*.112+Y*r*.3,Z*side*.12+Y*r*.3,.011,CREAM,6)
	var part:=paint(wheel,"Axle",body,Vector3(x,r+.021,z))
	part.set_meta("wheel",r)

static func dray(b:B,body:Node3D,canvas:Color):
	# Double slopes over a central rope ridge, with loose folded edges.
	for side in [-1.,1.]:
		b.block(Vector3(-.3,.41,side*.342),Vector3(.99,.19,.051),.016,RUST)
		for i in 3:
			var post:=Vector3(-.725+i*.413,.46,side*.359)
			b.pipe(post,post+Y*.373,.017,EDGE)
	b.block(Vector3(-.305,.361,0),Vector3(1.043,.115,.732),.043,EDGE)
	for z in [-.177,.177]:
		b.pipe(Vector3(-.4,.437,z),Vector3(-.4,.846,z),.159,MAIN,13)
		for y in [.504,.76]:b.pipe(Vector3(-.4,y,z),Vector3(-.4,y+.033,z),.166,IRON)
	for i in 6:
		var u:=-.854+.173*i
		var fold:=canvas.darkened(.072 if i in [0,4] else .021)
		for side:float in [-1.,1.]:
			var low:=Vector3(u,.538,side*.375)
			var edge:=Vector3(u,.861,side*.337)
			var ridge:=Vector3(u,.968,0.)
			b.quad(low,edge,edge+X*.174,low+X*.174,fold.darkened(.24))
			b.quad(edge,ridge,ridge+X*.174,edge+X*.174,fold)
			if i in [1,4]:
				b.beam(low-Y*.111,edge+Z*.012*side,.041,.021,DULL)
				b.beam(edge+Z*.012*side,ridge+Y*.011,.042,.022,IRON)
			if i==3:b.pipe(edge+Y*.02,edge-X*.096-Y*.169,.007,CREAM,5)
	for z in [-.285,.285]:b.pipe(Vector3(-.822,.409,z),Vector3(-.827,.845,z),.025,EDGE)
	# Patch lies on the slope of the tarp, clear of its ridge.
	var patch:=Vector3(-.47,.952,.075)
	var drop:=Z*.173-Y*.055
	b.quad(patch,patch+X*.214,patch+X*.214+drop,patch+drop,LAC)
	b.pipe(Vector3(-.845,.937,0),Vector3(.231,.937,0),.039,DULL)
	var flap:=B.new()
	flap.block(Vector3(0,-.119,0),Vector3(.041,.254,.539),.013,canvas.darkened(.15))
	paint(flap,"Canvas",body,Vector3(-.866,.753,0))
	for z in [-.286,.286]:
		b.pipe(Vector3(-.861,.834,z),Vector3(-.878,.568,z),.015,DULL,6)

	# Draw the loose end over the cab if no porter logged the load.
	# Leave the driver's slit open below the canvas brow.
	var shroud:=B.new()
	for side:float in [-1.,1.]:
		var peak:=Vector3(.15,.984,0.)
		var shoulder:=Vector3(.155,.884,.376*side)
		var brow:=Vector3(.722,.866,.368*side)
		var tip:=Vector3(.704,.893,0.)
		shroud.quad(peak,shoulder,brow,tip,canvas.lightened(.21))
		shroud.quad(shoulder,brow,brow-Y*.258-X*.094,shoulder-Y*.371,canvas)
		shroud.beam(shoulder+Z*.008*side,brow+Z*.008*side,.035,.025,DULL)
		shroud.pipe(brow,brow-Y*.291-X*.097,.013,DULL,6)
		shroud.beam(peak.lerp(tip,.66)+Y*.009,shoulder.lerp(brow,.66)+Y*.009,.051,.016,IRON)
	paint(shroud,"Wrap",body,Vector3.ZERO).visible=false

static func press(b:B,body:Node3D):
	b.block(Vector3(-.336,.47,0),Vector3(1.836,.226,1.06),.063,RUST)
	for side:float in [-1.,1.]:
		for x:float in [-.962,.212]:
			b.block(Vector3(x,.976,.48*side),Vector3(.172,.936,.178),.025,IRON)
			b.beam(Vector3(x,.576,.48*side),Vector3(x+.26,.842,.48*side),.091,.081,BRASS)
		b.beam(Vector3(-1.08,1.407,.476*side),Vector3(.344,1.407,.476*side),.103,.115,IRON)
	for i in 2:
		var drum:=B.new()
		drum.pipe(-Z*.468,Z*.468,.294,ASH if i else CANVAS,19)
		for side:float in [-1.,1.]:
			drum.pipe(.448*Z*side,.497*Z*side,.32,DULL,19)
			drum.pipe(.503*Z*side,.579*Z*side,.096,BRASS,13)
			for j in 6:
				drum.beam(.534*Z*side,.508*Z*side+(X*.245).rotated(Z,j*TAU/6.),.034,.024,EDGE)
		paint(drum,"Front" if i else "Rear",body,Vector3(i*.678-.767,.937,0))
	# A pair of indexed aprons unrolls from the crosshead. The bar
	# nearest the ground retracts first when that layer is stripped.
	for side:float in [-1.,1.]:
		var rail:=Y*1.426+Z*.606*side
		b.pipe(rail-X*1.08,rail+X*.326,.079,DULL,12)
		for lug in [-.962,.212]:
			b.beam(rail+X*lug,rail+X*lug-Z*.163*side,.077,.104,IRON)
	for i in 4:
		var felt:=B.new()
		for side:float in [-1.,1.]:
			var origin:=-X*.372+Z*.606*side
			felt.block(origin,Vector3(1.294,.18,.031),.013,CANVAS.darkened(.055*(3-i)))
			for x in [-.495,.495]:
				felt.block(origin+X*x+Z*.023*side,Vector3(.056,.18,.014),.003,IRON)
			if i==0:felt.block(origin+Y*.071+Z*.024*side,Vector3(1.277,.034,.015),.005,LAC)
		paint(felt,"Felt%d"%i,body,Vector3(0,1.391,0)).visible=false
	# Scuffed lifting beam, four padeyes and the Board tally.
	b.beam(Vector3(-.97,1.414,-.57),Vector3(-.97,1.414,.57),.12,.108,IRON)
	for x:float in [-.97,.215]:
		for side:float in [-1.,1.]:
			var at:=Vector3(x,1.446,.471*side)
			b.pipe(at,at+Y*.084,.041,BRASS,8)
	for i in 3:
		var edge:=Vector3(-1.014,1.472,-.22+i*.156)
		b.line(edge,edge+X*.093+Z*.057,.053,CREAM)
	b.block(Vector3(.263,1.204,0),Vector3(.106,.418,.877),.016,IRON)
	b.pipe(Vector3(.269,1.426,-.527),Vector3(.269,1.426,.527),.057,RUST,12)

static func convoy(key:String,id:int)->Node3D:
	if key=="service":return preload("res://src/regional/mill/patch.gd").make()
	var body:=Node3D.new()
	var b:=B.new()
	var large:=key=="press"
	var r:=.264 if large else .195
	var tread:=.46 if large else .346
	var pigment:Color=[LAC,Color("665a48"),Color("62716b")][id%3]
	b.block(Vector3(-.031,.293 if not large else .426,0),Vector3(2.29 if large else 1.56,.139,tread*1.64),.033,TAR)
	var length:=.839 if large else .526
	for x in [length,-length]:
		var radius:float=.258 if not large and x<0. else r
		b.pipe(Vector3(x,radius+.021,-tread),Vector3(x,radius+.021,tread),.06,TAR)
		for z in [-tread,tread]:tyre(body,x,z,radius,pigment)
	if large:
		for z in [-tread,tread]:tyre(body,-.245,z,r,EDGE)
	if large:
		# A foundry tractor with the cab above the first roller. The
		# projecting nose is a blunt horizontal billet, never a bonnet.
		b.block(Vector3(.794,.625,0),Vector3(.873,.411,.968),.071,Color("936335"))
		b.block(Vector3(.864,.962,0),Vector3(.639,.326,.906),.049,Color("202526"))
		b.block(Vector3(.814,1.137,0),Vector3(.91,.097,1.073),.027,DULL)
		b.block(Vector3(1.239,.627,0),Vector3(.04,.279,.887),.012,IRON)
		for j in 9:
			var low:=Vector3(1.264,.514,.069*(j-4))
			b.beam(low,low+Y*.23,.019,.022,TAR)
		for side in [-1.,1.]:
			var lip:Vector3=Vector3(1.248,1.154,.466*side)
			b.beam(lip,lip-X*.052-Y*.354,.046,.048,BRASS)
			b.beam(lip,lip-X*.928,.046,.053,BRASS)
			b.pipe(lip-Y*.513,lip-Y*.513+X*.068,.058,CREAM)
			b.block(Vector3(.776,.594,.49*side),Vector3(.637,.316,.053),.016,RUST)
			b.pipe(Vector3(.562,.708,.523*side),Vector3(.765,.708,.523*side),.027,ASH)
		b.beam(Vector3(1.213,.816,0.),Vector3(1.258,1.147,0),.046,.051,IRON)
	else:
		# A cut-back wagon with an open driving well. The folds draw
		# over its low hoops when the blinds shut.
		b.block(Vector3(.477,.377,0),Vector3(.614,.224,.634),.047,MAIN)
		b.block(Vector3(.656,.49,0),Vector3(.347,.23,.486),.054,Color("59716b"))
		for j in 5:
			b.beam(Vector3(.828,.409+j*.038,-.165),Vector3(.828,.409+j*.038,.165),.023,.019,DARK)
		var seat:=Vector3(.331,.414,.022)
		b.pipe(seat,seat+Vector3(.063,.222,0),.079,LAC,9,.11)
		b.pipe(seat+Vector3(.07,.211,0),seat+Vector3(.102,.349,0),.083,TAR)
		b.pipe(seat+Vector3(.091,.312,0),seat+Vector3(.098,.391,0),.103,BRASS,12,.063)
		b.block(seat+Vector3(.172,.289,0),Vector3(.032,.045,.122),.01,ASH)
		for side:float in [-1.,1.]:
			var bar:=Vector3(.61,.598,.269*side)
			b.beam(bar,bar-Y*.184,.046,.038,IRON)
			b.beam(bar,bar-X*.396-Y*.133,.037,.042,RUST)
			b.pipe(bar+Vector3(.183,-.092,0),bar+Vector3(.229,-.092,0),.043,CREAM)
			var elbow:=seat+Vector3(.094,.104,side*.127)
			b.pipe(seat+Vector3(.043,.203,.083*side),elbow,.039,LAC)
			b.pipe(elbow,bar-Z*.194*side,.032,EDGE)
		b.pipe(Vector3(.61,.598,-.27),Vector3(.61,.598,.27),.023,IRON)
		b.block(Vector3(.859,.312,0),Vector3(.09,.103,.789),.015,EDGE)
	if key=="dray":dray(b,body,CANVAS if id%2 else Color("997556"))
	if key=="press":press(b,body)
	paint(b,"Cab",body,Vector3.ZERO)
	preload("res://src/haul_trim.gd").fit(body,key)
	return body

static func station(level:int,branch:int)->Node3D:
	var body:=Node3D.new()
	var b:=B.new()
	for x:float in [-.52,.52]:
		for z:float in [-.436,.436]:
			var foot:=X*x+Z*z
			b.block(foot+Y*.103,Vector3(.312,.237,.312),.042,ASH)
			b.beam(foot,foot+Y*2.383,.091,.081,IRON)
			b.beam(foot+Y*.24,foot+Y*.95-X*x*1.78,.058,.053,BRASS)
	for j in 8:b.block(Vector3(0,.755,-.489+j*.142),Vector3(1.405,.083,.135),.009,EDGE.lightened(j%3*.059))
	for i in 4:b.beam(Vector3(-.671,.2*i+.127,.684-.059*i),Vector3(-.217,.2*i+.127,.684-.059*i),.044,.047,ASH)
	for x:float in [-.653,-.229]:b.beam(Vector3(x,0,.725),Vector3(x,.801,.495),.055,.065,IRON)
	b.block(Vector3(.275,.81,.548),Vector3(.335,.182,.063),.017,MAIN)
	YARD._stamp(b,Vector3(.275,.81,.586),X*.105,Y*.056,"B 6")
	var tin:=[Color("757772"),MAIN,Color("536761"),Color("594e41")]
	b.roof(Y*2.547-Z*.217,Vector3(0,-.21,.391),1.44,tin)
	b.roof(Y*2.547-Z*.217,Vector3(0,-.21,-.48),1.44,tin,false)
	for side:float in [-1.,1.]:
		b.beam(X*.521*side+Z*.437+Y*2.37,X*.521*side-Z*.532+Y*2.37,.094,.081,REDWOOD)
	var bell:=B.new()
	bell.pipe(-Y*.118,-Y*.39,.109,BRASS,17,.239)
	bell.pipe(-Y*.383,-Y*.475,.254,BRASS,17,.314)
	bell.pipe(-Y*.475,-Y*.495,.326,Color("caa65b"),17)
	bell.pipe(-Y*.464,-Y*.588,.052,TAR,12)
	bell.pipe(Vector3.ZERO,-Y*.156,.067,DULL)
	b.pipe(Vector3(-.56,2.197,.369),Vector3(.561,2.197,.369),.066,IRON)
	paint(bell,"Bell",body,Vector3(0,2.197,.369))
	b.pipe(Vector3(.252,2.12,.373),Vector3(.426,.963,.353),.017,CREAM,6)
	for side:float in [-1.,1.]:
		b.beam(Vector3(.524*side,1.24,-.423),Vector3(.524*side,1.24,.441),.053,.063,REDWOOD)
	if level>1:
		var day:=branch==0
		var paint_:=CANVAS if day else LAC
		b.block(Vector3(-.39,1.29,-.358),Vector3(.204,.948,.146),.018,paint_)
		b.pipe(Vector3(-.583,1.9,-.358),Vector3(-.583,2.914,-.358),.035,DULL)
		b.block(Vector3(-.352,2.804,-.359),Vector3(.485,.18,.034),.009,paint_)
		if level==3:
			b.block(Vector3(.43,1.04,-.21),Vector3(.478,.47,.421),.035,paint_)
			if day:
				for i in 2:b.pipe(Vector3(.29,.975+i*.137,-.089),Vector3(.29,.975+i*.137,.104),.071,ASH,10)
			else:
				b.pipe(Vector3(.56,2.056,.437),Vector3(.56,2.84,.437),.041,IRON)
				b.pipe(Vector3(.56,2.79,.437),Vector3(.56,2.984,.437),.102,LAC,12)
				b.pipe(Vector3(.56,2.974,.437),Vector3(.56,3.024,.437),.113,CREAM,12)
	# Timber handrail, counterweight, and the porter's inspection slip.
	b.beam(Vector3(-.52,1.23,-.436),Vector3(.52,1.23,-.436),.07,.053,REDWOOD)
	b.pipe(Vector3(-.634,1.02,.388),Vector3(-.634,1.97,.388),.021,BRASS,9)
	for j in 5:
		b.beam(Vector3(-.634,1.16+j*.126,.388),Vector3(-.475,1.16+j*.126,.388),.025,.024,IRON)
	b.pipe(Vector3(.19,.961,.353),Vector3(.555,.961,.353),.039,REDWOOD)
	b.block(Vector3(.061,.961,.334),Vector3(.166,.091,.109),.012,CANVAS)
	paint(b,"Steps",body,Vector3.ZERO)
	return body
const REDWOOD=Color("8e553b")
