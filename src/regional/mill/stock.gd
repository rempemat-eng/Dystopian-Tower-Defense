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
	var side:=1. if is_zero_approx(z) else signf(z)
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
	if is_zero_approx(z):part.scale.z=.68

static func dray(b:B,body:Node3D,canvas:Color):
	# A sprung wagon bow over a single steer wheel. The wet canvas
	# falls between the hoops, leaving the driver clear of the arc.
	for side:float in [-1.,1.]:
		b.block(Vector3(-.33,.47,.342*side),Vector3(1.03,.26,.046),.016,RUST)
	b.block(Vector3(-.305,.361,0),Vector3(1.043,.115,.732),.043,EDGE)
	for z in [-.177,.177]:
		b.pipe(Vector3(-.4,.437,z),Vector3(-.4,.846,z),.159,MAIN,13)
		for y in [.504,.76]:b.pipe(Vector3(-.4,y,z),Vector3(-.4,y+.033,z),.166,IRON)
	for i in 8:
		var x:=-.848+.125*i
		var u:=.026*(i%2)
		var v:=.026*((i+1)%2)
		for side:float in [-1.,1.]:
			var last:=Vector3(x,.59,.38*side)
			var next:=last+X*.125
			for k in 7:
				var a:=k*PI/12.
				var point:=Vector3(x,.876+(.368-u)*sin(a),(.38-u)*cos(a)*side)
				var edge:=Vector3(x+.125,.876+(.368-v)*sin(a),(.38-v)*cos(a)*side)
				b.quad(last,next,edge,point,LAC if i in [2,3] and k in [3,4] else canvas.darkened(.025*(i%3)+.09*(6-k)/6.))
				if i%2==0:
					b.beam(last,point,.031,.033,DULL)
					if k==0:b.pipe(last,last-Y*.183,.017,IRON)
				if i==7:b.pipe(next,edge,.019,IRON)
				if i in [0,7] and k>0:
					var cap:=X*.125 if i==7 else Vector3.ZERO
					b.triangle(last+cap,point+cap,Vector3(x,.876,0.)+cap,canvas.darkened(.18))
				last=point
				next=edge
	var flap:=B.new()
	flap.block(Vector3(0,-.119,0),Vector3(.041,.254,.539),.013,canvas.darkened(.15))
	paint(flap,"Canvas",body,Vector3(-.849,.763,0))
	for z in [-.286,.286]:
		b.pipe(Vector3(-.861,.834,z),Vector3(-.878,.568,z),.015,DULL,6)

	# Draw the loose end over the cab if no porter logged the load.
	# Leave the driver's slit open below the canvas brow.
	var shroud:=B.new()
	for side:float in [-1.,1.]:
		var peak:=Vector3(.15,1.224,0.)
		var shoulder:=Vector3(.155,.897,.376*side)
		var brow:=Vector3(.697,.957,.368*side)
		var tip:=Vector3(.694,.989,0.)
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
	var pigment:Color=[LAC,Color("665a48"),Color("62716b")][id%3]
	if large:
		# Salvaged street roller with the press riding on its bogie.
		for x:float in [-.876,-.227]:
			b.pipe(Vector3(x,.285,-.46),Vector3(x,.285,.46),.066,TAR)
			for z:float in [-.46,.46]:tyre(body,x,z,.264,pigment)
		var drum:=B.new()
		drum.pipe(-Z*.46,Z*.46,.302,EDGE,24)
		for j in 20:
			var rib:=(Y*.3).rotated(Z,j*TAU/20)
			drum.beam(rib-Z*.46,rib+Z*.46,.026,.017,ASH if j%5==0 else IRON)
		var hub:=Vector3(.924,.323,0)
		for side:float in [-1.,1.]:
			var face:=Z*.454*side
			drum.pipe(face,face+Z*.026*side,.287,RUST,24)
			drum.pipe(face,face+Z*.038*side,.209,TAR,20)
			for j in 6:drum.beam(face+Z*.041*side,face+Z*.041*side+X.rotated(Z,j*PI/3.)*.19,.039,.024,BRASS)
			var at:=hub+Z*.53*side
			b.pipe(at-Z*.064,at+Z*.064,.091,ASH)
			b.beam(at,at+Vector3(-.59,.211,0),.088,.127,IRON)
			b.beam(at,at+Vector3(-.223,.409,0),.06,.07,BRASS)
		paint(drum,"Compactor",body,hub).set_meta("wheel",.302)
		b.block(Vector3(.651,.724,0),Vector3(.864,.145,1.084),.053,Color("986435"))
		b.block(Vector3(.621,.876,0),Vector3(.587,.199,.704),.034,BRASS)
		b.block(Vector3(.61,1.098,0),Vector3(.54,.293,.663),.034,Color("21302e"))
		b.block(Vector3(.632,1.276,0),Vector3(.733,.086,.81),.021,DULL)
		for side:float in [-1.,1.]:
			var lip:=Vector3(.968,1.272,.358*side)
			b.beam(lip,lip-X*.054-Y*.348,.035,.046,BRASS)
			b.beam(lip,lip-X*.624,.048,.049,BRASS)
			b.pipe(lip-Y*.441,lip-Y*.441+X*.065,.052,CREAM)
			var rail:=Vector3(1.032,.992,.51*side)
			b.beam(rail,rail-X*.636,.032,.039,ASH)
			for i in 3:b.pipe(rail-X*.31*i,rail-X*.31*i-Y*.209,.016,IRON)
		b.beam(Vector3(.914,.927,0.),Vector3(.932,1.257,0.),.039,.043,BRASS)
	else:
		var axle:=Vector3(-.449,.283,0)
		b.pipe(axle-Z*.446,axle+Z*.446,.062,IRON)
		for side:float in [-1.,1.]:
			tyre(body,axle.x,.448*side,.262,pigment)
			var fork:=Vector3(.67,.229,.092*side)
			b.pipe(fork,fork+Vector3(-.071,.369,0),.031,BRASS)
			b.beam(Vector3(.109,.367,.226*side),fork+Vector3(-.085,.292,0),.061,.058,MAIN)
			b.block(Vector3(.413,.255,.14*side),Vector3(.323,.049,.127),.011,IRON)
		tyre(body,.67,0.,.208,DULL)
		b.block(Vector3(.279,.335,0),Vector3(.446,.166,.326),.038,MAIN)
		b.pipe(Vector3(.592,.537,0),Vector3(.717,.537,0),.076,DARK)
		b.pipe(Vector3(.717,.537,0),Vector3(.729,.537,0),.063,CREAM)
		var seat:=Vector3(.331,.414,.022)
		b.pipe(seat,seat+Vector3(.063,.222,0),.079,LAC,9,.11)
		b.pipe(seat+Vector3(.07,.211,0),seat+Vector3(.102,.349,0),.083,TAR)
		b.pipe(seat+Vector3(.091,.312,0),seat+Vector3(.098,.391,0),.103,BRASS,12,.063)
		b.block(seat+Vector3(.172,.289,0),Vector3(.032,.045,.122),.01,ASH)
		for side:float in [-1.,1.]:
			var bar:=Vector3(.603,.598,.163*side)
			b.pipe(seat+Vector3(.025,.039,side*.077),Vector3(.47,.277,side*.14),.046,TAR)
			var elbow:=seat+Vector3(.094,.104,side*.127)
			b.pipe(seat+Vector3(.043,.203,.083*side),elbow,.039,LAC)
			b.pipe(elbow,bar,.032,EDGE)
		b.pipe(Vector3(.603,.598,-.194),Vector3(.603,.598,.194),.023,IRON)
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
