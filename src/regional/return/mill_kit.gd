extends RefCounted
## Rag mill, second shift. The picker is an old opener above a weigh cage.
## Its feed teeth and the wagon's strapped jackets come off as complete parts.
const B = preload("res://src/fieldworks.gd")
const Mill = preload("res://src/regional/mill/stock.gd")
const Yard = preload("res://src/yard_steel.gd")
const X = Vector3.RIGHT
const Y = Vector3.UP
const Z = Vector3.BACK
const MAIN = Mill.MAIN
const IRON = Mill.IRON
const DARK = Mill.DARK
const LAC = Mill.LAC
const EDGE = Mill.EDGE
const BRASS = Mill.BRASS
const ASH = Mill.ASH
const CREAM = Mill.CREAM
const BARK = Color("795643")
const CUT = Color("8d998f")
const FELT = Color("738898")
const CORD = Color("cba76d")
const OIL = Color("322d2b")
const GLASS = Color("283639")
const RED = Color("a44534")
const CENTRE = Vector3(.327,1.054,0)
const UPPER = Vector3(.282,1.618,0)
static var _patterns: Dictionary[String,PackedScene] = {}


static func model(key: String, level: int, branch: int) -> Node3D:
	# Store resource references and rest transforms, never an orphaned
	# prototype. Moving or repainting a joint cannot change the next issue.
	var pattern := "carrier" if key == "carrier" else "picker%d%d" % [level, branch if level > 1 else -1]
	if _patterns.has(pattern):return _patterns[pattern].instantiate() as Node3D
	var body := Node3D.new()
	var b := B.new()
	body.name = "Carrier" if key == "carrier" else "Picker"
	if key == "carrier":
		_wagon(b,body)
		_jacket(body,-1.)
		_jacket(body,1.)
		Mill.paint(b,"Wagon",body,Vector3.ZERO)
		preload("res://src/haul_trim.gd").fit(body,"carrier")
	else:
		_stage(b)
		_opener(b,body)
		var heavy := level == 3
		if level > 1 and branch == 0:
			_comb(b,body,heavy)
		_scales(b,body,level > 1 and branch == 1,heavy and branch == 1)
		Mill.paint(b,"Platform",body,Vector3.ZERO)
	for n in body.get_children():
		if n.has_meta("wheel"):n.name = "Axle%d" % n.get_index()
		n.owner = body
	var stock := PackedScene.new()
	if stock.pack(body) == OK:_patterns[pattern] = stock
	return body


static func _stage(b: B) -> void:
	# Bolted sleepers level the old platform. The operator climbs up from
	# the near corner, away from both feed trays and their belt drive.
	for z: float in [-.421,.421]:
		b.beam(Vector3(-.68,.433,z),Vector3(.694,.433,z),.11,.116,Mill.DULL)
		for x: float in [-.518,.523]:
			var p := Vector3(x,0,z)
			b.block(p+Y*.108,Vector3(.236,.216,.233),.035,ASH)
			b.block(p+Y*.225,Vector3(.208,.037,.201),.013,IRON)
			b.beam(p+Y*.204,p+Y*.473,.122,.115,BARK)
			b.beam(p+Y*.217,p+Y*.432-X*x*.69,.058,.044,EDGE)
			b.pipe(p+Y*.215+X*.074,p+Y*.263+X*.074,.014,DARK,6)
	for i in 8:
		var z := -.467+i*.133
		b.block(Vector3(0.,.512,z),Vector3(1.394,.081,.127),.011,B.PINE.darkened((i%3)*.064))
		for x: float in [-.61,.607]:
			b.pipe(Vector3(x,.55,z),Vector3(x,.559,z),.013,IRON,6)
	for x: float in [-.506,-.131]:
		b.beam(Vector3(x,.021,.768),Vector3(x,.546,.481),.054,.058,BARK)
		b.pipe(Vector3(x,.328,.602),Vector3(x,.969,.521),.021,EDGE)
	for i in 3:
		b.block(Vector3(-.317,.144+.154*i,.716-.084*i),Vector3(.414,.048,.13),.019,Mill.REDWOOD)
	b.block(Vector3(.24,.531,.539),Vector3(.678,.23,.042),.012,MAIN)
	Yard._stamp(b,Vector3(.239,.53,.563),X*.139,Y*.069,"R 06")
	for x: float in [-.045,.524]:
		b.pipe(Vector3(x,.532,.549),Vector3(x,.532,.571),.019,BRASS,8)
	# One weathered switch and a sheathed run to the motor below the roll.
	b.block(Vector3(.569,.732,.452),Vector3(.172,.26,.095),.018,MAIN)
	b.block(Vector3(.569,.744,.507),Vector3(.104,.164,.022),.009,OIL)
	b.pipe(Vector3(.569,.754,.514),Vector3(.544,.799,.562),.023,BRASS)
	b.lead(Vector3(.59,.684,.418),Vector3(.462,.68,.165),.063,.015)


static func _roller(body: Node3D, at: Vector3, second: bool) -> void:
	var roll := B.new()
	var r := .177 if second else .218
	roll.pipe(-Z*.347,Z*.347,r-.018,Mill.DULL,22)
	for band in 5:
		var z := -.32+band*.13
		roll.pipe(Z*z,Z*(z+.116),r,EDGE if band%2 else CUT,22)
		# Short staggered comb blocks, with a polished leading lip.
		for i in 9:
			var d := X.rotated(Z,TAU/9.*(i+.45*(band%2)))
			var lip := d.cross(Z)*(.021 if second else -.021)
			var first := d*(r-.008)+Z*(z+.024)
			roll.beam(first,first+d*.055+lip,.063,.032,ASH if i%4 else BRASS)
	for side: float in [-1.,1.]:
		roll.pipe(Z*side*.335,Z*side*.369,r+.019,MAIN,22)
		roll.pipe(Z*side*.346,Z*side*.525,.042,DARK,12)
		roll.pipe(Z*side*.464,Z*side*.499,.115 if second else .139,BRASS,15)
		for i in 5:
			var q := Z*side*.498+X.rotated(Z,TAU*i/5.)*.079
			roll.pipe(q,q+Z*side*.014,.016,DARK,6)
	Mill.paint(roll,"Second" if second else "Drum",body,at)


static func _opener(b: B, body: Node3D) -> void:
	_roller(body,CENTRE,false)
	for side: float in [-1.,1.]:
		var seat := CENTRE+Z*side*.405
		for x: float in [-.172,.21]:
			b.beam(seat-Y*.512+X*x,seat,.083,.09,MAIN)
		b.pipe(seat-Z*.034,seat+Z*.034,.101,IRON,14)
		var lip := Vector3(.768,1.079,.353*side)
		b.beam(seat+X*.193-Y*.101,lip,.055,.069,EDGE)
		b.beam(seat+X*.165-Y*.35,lip-X*.048,.038,.052,IRON)
	# Tin chute lip, three scraped runs and a repair on the feed side.
	b.beam(Vector3(.596,.961,0),Vector3(.768,1.039,0),.674,.036,CUT)
	b.beam(Vector3(.765,1.045,-.365),Vector3(.765,1.045,.365),.044,.042,BRASS)
	for z: float in [-.191,-.036,.21]:
		b.beam(Vector3(.636,1.003,z),Vector3(.724,1.041,z),.037,.008,ASH)
	# Finned motor, two drive sheaves and a guard on the outboard side.
	var motor := Vector3(.396,.648,0)
	b.pipe(motor-Z*.25,motor+Z*.177,.107,MAIN,13)
	b.block(motor-Y*.092,Vector3(.273,.075,.348),.01,IRON)
	for i in 6:
		var ring := motor-Z*(.061*i-.11)
		b.pipe(ring,ring+Z*.024,.126,MAIN.lightened(.092),13)
	b.pipe(motor-Z*.25,motor-Z*.507,.028,IRON)
	b.pipe(motor-Z*.456,motor-Z*.505,.078,BRASS,12)
	b.beam(motor-Z*.487,CENTRE-Z*.49,.123,.062,Mill.REDWOOD)


static func _comb(b: B, body: Node3D, heavy: bool) -> void:
	_roller(body,UPPER,true)
	for side: float in [-1.,1.]:
		var seat := UPPER+Z*.403*side
		for x: float in [-.112,.112]:
			b.beam(CENTRE+Z*.403*side+X*x-Y*.119,seat+X*x+Y*.456,.046,.045,MAIN)
		b.block(seat,Vector3(.243,.159,.086),.019,IRON)
		b.block(seat+Y*.434,Vector3(.309,.058,.126),.014,MAIN)
		b.pipe(seat+Y*.067,seat+Y*.508,.023,CUT,10)
		var previous := seat+Y*.071+X*.049
		for i in range(1,39):
			var next := seat+Y*(.071+i*.0089)+X.rotated(Y,i*.804)*.049
			b.pipe(previous,next,.013,BRASS,6)
			previous = next
	b.beam(Vector3(.282,2.052,-.435),Vector3(.282,2.052,.435),.085,.083,MAIN)
	if not heavy:return
	# Double feed has its own high intake and a pair of split chutes. The
	# red return roller is an idler inside the upper flared mouth.
	for side: float in [-1.,1.]:
		b.beam(UPPER+Z*.4*side,Vector3(.72,1.756,.352*side),.048,.106,MAIN)
		b.beam(Vector3(.395,1.273,.392*side),Vector3(.709,1.693,.352*side),.054,.046,IRON)
	b.beam(Vector3(.524,1.603,0),Vector3(.732,1.714,0),.668,.034,ASH)
	b.pipe(Vector3(.672,1.758,-.395),Vector3(.672,1.758,.395),.053,LAC,14)
	for z: float in [-.192,.193]:
		b.beam(Vector3(.563,1.618,z),Vector3(.724,1.753,z),.041,.09,BRASS)
	b.block(Vector3(.277,2.048,0),Vector3(.218,.207,.69),.034,Mill.REDWOOD)
	Yard._stamp(b,Vector3(.278,2.154,0),Z*.148,X*.067,"02")
	# Upper guard stands clear of the compression springs. Its worn
	# rim remains visible above the paired feed mouths from either bank.
	for side: float in [-1.,1.]:
		b.beam(Vector3(.696,1.741,.333*side),Vector3(.564,2.224,.288*side),.054,.041,IRON)
		b.beam(Vector3(.563,2.22,.29*side),Vector3(.376,2.084,.296*side),.048,.046,MAIN)
	b.beam(Vector3(.507,2.157,0),Vector3(.68,2.332,0),.623,.044,MAIN)
	b.pipe(Vector3(.678,2.334,-.357),Vector3(.678,2.334,.357),.032,BRASS,11)
	for z: float in [-.176,.048,.109]:
		b.beam(Vector3(.567,2.252,z),Vector3(.642,2.329,z+.011),.025,.009,ASH)


static func _scales(b: B, body: Node3D, tall: bool, press: bool) -> void:
	# The slatted basket hangs just clear of its stops. Through the gaps
	# the pressed load reads as a bound block instead of three loose rags.
	for side: float in [-1.,1.]:
		var p := Vector3(-.341,.685,.32*side)
		b.block(p-Y*.089,Vector3(.396,.086,.079),.008,EDGE)
		b.beam(p-X*.271,p+X*.269,.052,.06,IRON)
		for x: float in [-.257,-.084,.094,.251]:
			b.beam(p+X*(x*.74),p+X*x+Y*.482,.03,.044,EDGE)
		b.beam(p+Y*.464-X*.291,p+Y*.464+X*.284,.055,.056,MAIN)
		for x: float in [-.24,.24]:
			if side>0:b.beam(p+X*x+Y*.46,p+X*x+Y*.46-Z*.64,.032,.029,BARK)
			b.pipe(p+X*x+Y*.484,p+Y*.786,.012,Mill.TAR,6)
		b.beam(p-X*.281-Y*.161,p-X*.281+Y*.937,.058,.057,MAIN)
		b.beam(p-X*.28+Y*.846,p+X*.313+Y*.882,.067,.08,BARK)
		b.block(p-X*.306+Y*.786,Vector3(.154,.151,.112),.011,BRASS)
		b.pipe(p+Y*.754,p+Y*.895,.023,CUT)
		b.pipe(p+Y*.861-Z*.039*side,p+Y*.861+Z*.058*side,.027,IRON)
	b.block(Vector3(-.346,.69,0),Vector3(.455,.047,.637),.018,EDGE)
	b.beam(Vector3(-.621,1.552,-.353),Vector3(-.621,1.552,.353),.072,.077,IRON)
	b.beam(Vector3(-.152,1.56,-.345),Vector3(-.152,1.56,.345),.048,.047,IRON)
	if press:
		b.block(Vector3(-.34,.994,0),Vector3(.402,.544,.578),.048,Mill.CANVAS)
		for i in 7:
			var face := Vector3(-.34,.782+.069*i,.289)
			b.beam(face-X*.181,face+X*.18+Y*.009,.008,.016,EDGE if i%2 else BARK)
		for z: float in [.161,-.163]:
			b.block(Vector3(-.34,.992,z),Vector3(.413,.56,.034),.009,OIL)
	else:
		for i in 4:
			var rag := Vector3(-.336+.031*sin(3.4*i),.789+.122*i,.017*cos(i))
			var dye: Color = [Mill.CANVAS, ASH, FELT, CORD][i]
			b.block(rag,Vector3(.397,.146,.508),.049,dye,sin(float(i))*.122)
			b.beam(rag-X*.196+Y*.021+Z*.233,rag+X*.159+Y*.06+Z*.272,.045,.039,dye.darkened(.19))
	if not tall:return
	# Tall gear is braced to the rear sill. The moving pointer on the
	# front face pivots about Z independently of the printed scale.
	for z: float in [-.387,.387]:
		b.beam(Vector3(-.607,.55,z),Vector3(-.607,2.198,z),.073,.074,Mill.REDWOOD)
		b.beam(Vector3(-.606,1.711,z),Vector3(-.144,2.105,z),.055,.066,IRON)
		b.beam(Vector3(-.666,2.109,z),Vector3(-.018,2.109,z),.086,.098,BRASS)
		b.pipe(Vector3(-.331,1.551,z),Vector3(-.331,2.114,z),.021,DARK)
		b.block(Vector3(-.523,1.324,z),Vector3(.113,.372,.051),.015,MAIN)
		for n in 5:
			var p := Vector3(-.55,1.197+.063*n,z+signf(z)*.029)
			b.beam(p,p+X*(.044 if n%2 else .081),.009,.014,CREAM)
	for x: float in [-.574,-.103]:
		b.beam(Vector3(x,2.147,-.412),Vector3(x,2.147,.414),.083,.078,IRON)
	var face := Vector3(-.341,1.83,.468)
	b.pipe(face-Z*.199,face,.207,MAIN,23)
	b.pipe(face,face+Z*.012,.173,CREAM,23)
	for i in 11:
		var d := X.rotated(Z,-.315+.377*i)
		b.beam(face+d*.121+Z*.014,face+d*.163+Z*.014,.008,.016,LAC if i<2 else IRON)
	var finger := B.new()
	finger.pipe(-Z*.015,Z*.023,.03,DARK,12)
	finger.beam(-X*.036+Y*.025,X*.105+Y*.093,.016,.018,LAC)
	Mill.paint(finger,"Hoist",body,face+Z*.031)
	if not press:
		b.pipe(Vector3(-.345,2.105,-.24),Vector3(-.345,2.105,.24),.093,MAIN,14)
		for z: float in [-.25,.259]:
			b.pipe(Vector3(-.345,2.105,z-.023),Vector3(-.345,2.105,z+.023),.127,BRASS,16)
		return
	b.block(Vector3(-.345,2.118,0),Vector3(.511,.199,.673),.044,LAC)
	b.pipe(Vector3(-.345,1.657,0),Vector3(-.345,2.368,0),.118,MAIN,16)
	b.pipe(Vector3(-.345,2.337,0),Vector3(-.345,2.41,0),.144,IRON,16)
	b.pipe(Vector3(-.345,1.304,0),Vector3(-.345,1.694,0),.067,CUT,12)
	b.block(Vector3(-.345,1.319,0),Vector3(.421,.069,.542),.019,LAC)
	Yard._stamp(b,Vector3(-.343,2.12,.343),X*.163,Y*.054,"06")


static func _wagon(b: B, body: Node3D) -> void:
	# Stub bonnet, close-coupled cab and tandem bogie below the drop bed.
	for z: float in [-.251,.251]:
		b.beam(Vector3(-1.159,.354,z),Vector3(1.154,.354,z),.114,.153,Mill.DULL)
	for x: float in [-.855,-.307,.782]:
		b.pipe(Vector3(x,.248,-.446),Vector3(x,.248,.446),.067,OIL,10)
		for z: float in [-.441,.441]:
			Mill.tyre(body,x,z,.227,RED if x>0. else EDGE)
			b.pipe(Vector3(x-.195,.305,z*.729),Vector3(x+.177,.305,z*.729),.031,IRON)
	for x: float in [-1.115,-.591,.244]:
		b.beam(Vector3(x,.457,-.406),Vector3(x,.457,.406),.078,.088,BARK)
	b.block(Vector3(-.427,.516,0),Vector3(1.51,.037,.827),.027,Mill.DULL)
	for i in 6:
		b.block(Vector3(-.428,.539,-.342+.136*i),Vector3(1.506,.033,.125),.01,B.PINE.darkened(.04*(i%4)))
	b.block(Vector3(-1.172,.38,0),Vector3(.102,.102,.969),.016,EDGE)
	for side: float in [-1.,1.]:
		var lamp := Vector3(-1.222,.39,.368*side)
		b.block(lamp,Vector3(.006,.044,.117),.002,LAC)
		b.block(Vector3(-.585,.515,.497*side),Vector3(1.144,.036,.158),.017,IRON)
		b.block(Vector3(-1.129,.355,.459*side),Vector3(.041,.273,.181),.018,DARK)
		# Fold-down bunks support each roll, while the centre rack
		# stays on the cart after both felt jackets have been tipped.
		for x: float in [-.945,.073]:
			b.beam(Vector3(x,.552,.147*side),Vector3(x,1.187,.147*side),.062,.057,MAIN)
			b.beam(Vector3(x,.536,.043*side),Vector3(x,.677,.151*side),.052,.047,IRON)
			b.beam(Vector3(x,.544,.139*side),Vector3(x,.544,.422*side),.11,.073,LAC)
		b.beam(Vector3(-1.038,1.161,.132*side),Vector3(.183,1.161,.132*side),.081,.078,BARK)
	for x: float in [-.943,.073]:
		b.pipe(Vector3(x,1.191,-.176),Vector3(x,1.191,.176),.039,IRON,9)
	# Tied centre baggage survives unloading on the narrow mill roads.
	b.block(Vector3(-.431,.687,0),Vector3(.808,.263,.199),.032,Mill.CANVAS)
	for x: float in [-.631,-.229]:
		b.block(Vector3(x,.69,0),Vector3(.036,.274,.209),.01,BARK)
	_cab(b)


static func _cab(b: B) -> void:
	for z: float in [-.248,.248]:
		b.beam(Vector3(.417,.473,z),Vector3(.946,.473,z),.107,.133,OIL)
	b.block(Vector3(.685,.674,0),Vector3(.724,.324,.837),.084,RED)
	b.block(Vector3(1.032,.667,0),Vector3(.282,.301,.656),.045,Mill.LAC)
	b.block(Vector3(.66,.946,0),Vector3(.626,.274,.746),.047,GLASS)
	b.block(Vector3(.653,1.098,0),Vector3(.711,.061,.861),.064,ASH)
	b.block(Vector3(.622,1.135,0),Vector3(.397,.028,.493),.018,EDGE)
	b.beam(Vector3(1.157,.427,-.491),Vector3(1.157,.427,.491),.115,.103,Mill.DULL)
	for i in 7:
		b.block(Vector3(1.173,.55+i*.034,0),Vector3(.029,.02,.343),.009,DARK)
	for side: float in [-1.,1.]:
		var z: float = side*.399
		var lamp := Vector3(1.16,.665,.264*side)
		b.pipe(lamp-X*.041,lamp+X*.042,.066,DARK,12)
		b.pipe(lamp+X*.042,lamp+X*.054,.046,CREAM,12)
		b.block(Vector3(.786,.527,.467*side),Vector3(.578,.063,.185),.035,Mill.LAC)
		b.block(Vector3(.572,.705,z),Vector3(.371,.222,.063),.019,Mill.LAC)
		b.block(Vector3(.618,.697,z+side*.032),Vector3(.249,.187,.012),.005,RED.darkened(.121))
		b.pipe(Vector3(.438,.751,z*1.09),Vector3(.515,.751,z*1.09),.014,ASH)
		for i in 3:
			var p := Vector3(.534+.063*i,.622,z+side*.04)
			b.beam(p,p+Y*.121+X*.044,.019,.014,CREAM)
		for x: float in [.373,.766,.937]:
			b.beam(Vector3(x,.795,z*.916),Vector3(x-.019,1.078,z*.965),.046,.048,RED)
		# Mesh visor shades the driver's slit without hiding the red nose.
		b.beam(Vector3(.955,1.076,z),Vector3(1.077,1.044,z),.035,.039,BARK)
		b.beam(Vector3(.83,.837,z),Vector3(.844,1.051,z),.026,.024,IRON)
		b.beam(Vector3(.823,1.011,z),Vector3(.905,.986,.496*side),.019,.024,DARK)
		b.block(Vector3(.909,.967,.499*side),Vector3(.039,.115,.063),.011,EDGE)
		b.beam(Vector3(.331,.346,z),Vector3(.487,.346,z),.103,.047,IRON)
		b.beam(Vector3(.403,.35,z),Vector3(.412,.523,z),.038,.04,EDGE)
	b.beam(Vector3(.984,.788,0),Vector3(.964,1.097,0),.041,.043,RED)
	b.beam(Vector3(1.028,1.063,-.406),Vector3(1.028,1.063,.406),.135,.031,BARK)
	for i in 3:
		b.beam(Vector3(.981,.911+i*.045,-.361),Vector3(.981,.911+i*.045,.361),.011,.013,IRON)
	var intake := Vector3(.242,.511,-.31)
	b.pipe(intake,intake+Y*.684,.042,IRON,11)
	b.pipe(intake+Y*.656,intake+Y*.734,.075,DARK,10)
	b.pipe(intake+Y*.732,intake+Y*.751,.082,ASH,10)
	for h: float in [.187,.526]:
		b.pipe(intake+Y*h,intake+X*.183+Y*h,.022,IRON)


static func _arc(angle: float, side: float) -> Vector3:
	return Vector3(0.,sin(angle),side*cos(angle))


static func _skin(b: B, a: Vector3, u: Vector3, v: Vector3, c: Vector3, ink: Color, side: float) -> void:
	if side > 0.:b.quad(a,u,v,c,ink)
	else:b.quad(c,v,u,a,ink)


static func _jacket(body: Node3D, side: float) -> void:
	# These are nested half-rolls, flat back against the spine and open
	# ends showing the windings. Their buckles leave with the felt.
	var b := B.new()
	var r := .332
	var left := -X*.651
	var right := X*.64
	var bands := [-.461,.552]
	var ink := FELT if side > 0. else FELT.darkened(.11)
	var edges: Array[Color] = [OIL,CUT,Mill.DULL,ASH,FELT,Mill.DULL,ASH,FELT.darkened(.16)]
	for i in 18:
		var angle := PI*(i/18. - .5)
		var u := _arc(angle,side)
		var v := _arc(angle+PI/18.,side)
		var tint := ink.darkened(.023*(i%3)+.08*maxf(0.,-u.y))
		_skin(b,left+u*r,left+v*r,right+v*r,right+u*r,tint,side)
		# Exposed end grain, core and wear lip. Keep the stripes broad
		# enough to read as folds at play zoom without a subpixel grille.
		for end_: Vector3 in [left,right]:
			for k in edges.size():
				var hi := r*(k+1)/edges.size()
				var lo := r*k/edges.size()
				var facing := side*signf(end_.x)
				if k == 0:
					if facing > 0.:b.triangle(end_,end_+u*hi,end_+v*hi,edges[k])
					else:b.triangle(end_,end_+v*hi,end_+u*hi,edges[k])
				else:
					_skin(b,end_+u*lo,end_+u*hi,end_+v*hi,end_+v*lo,edges[k],facing)
		for x: float in bands:
			var q := X*x
			_skin(b,q+u*.343-X*.046,q+v*.343-X*.046,q+v*.343+X*.046,q+u*.343+X*.046,Mill.DULL,side)
			_skin(b,q+u*.347-X*.022,q+v*.347-X*.022,q+v*.347+X*.022,q+u*.347+X*.022,CORD,side)
		if i in [10,11,12,13]:
			_skin(b,u*.336-X*.306,v*.336-X*.306,v*.336+X*.232,u*.336+X*.221,
				ink.lightened(.148) if i != 12 else CUT,side)
	_skin(b,left-Y*r,right-Y*r,right+Y*r,left+Y*r,ink.darkened(.34),side)
	for x: float in bands:
		b.beam(X*x-Y*.342,X*x+Y*.342,.039,.081,IRON)
		var closure := Vector3(x,.006,side*.354)
		b.block(closure,Vector3(.129,.104,.024),.01,BRASS)
		b.block(closure+Z*side*.014,Vector3(.083,.049,.012),.005,DARK)
		b.pipe(closure-X*.039+Z*side*.018,closure+X*.039+Z*side*.018,.013,CUT,7)
		b.beam(X*x-Y*.338-Z*side*.051,X*x-Y*.338+Z*side*.05,.07,.035,EDGE)
	for i in 3:
		var d := X*(.085*i-.161)
		b.beam(d+_arc(.365,side)*.341,d+X*.054+_arc(.624,side)*.341,.03,.025,CREAM)
	var at := Vector3(-.484,.915,.196*side)
	var roll := Mill.paint(b,"WrapLeft" if side < 0 else "WrapRight",body,at)
	roll.set_meta("seat",at)
