extends RefCounted
## Field alterations for Salvage and Signals. Each station keeps its own
## bearing points. Only the saw's oiling head follows a travelling tool.
const Mount=preload("res://src/field_mount.gd")
const Metal=preload("res://src/quarry_mesh.gd")
const Stock=preload("res://src/regional/line/refit_shapes.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const GUIDE=Color("526648")
const BLUE=Color("436680")
const HEMP=Color("ae8b60")
const EDGE=Color("cbbd96")
const LEAD=Color("4e514c")
const IRON=Stock.IRON
const RUST=Stock.RED
const STEEL=Stock.STEEL
const BRASS=Stock.BRASS
const RUBBER=Stock.RUBBER
const BOTH=[-1.,1.]

static func add(post:Node3D,job:String,stage:int,branch:int):
	var b:=Metal.new()
	var path:=branch if stage>=5 else -1
	var key:=job+str(mini(3,stage))+str(path)
	match job:
		"blade":
			_spares(b,stage)
			if path>=0:
				var head:=Metal.new()
				if path==0:_shield(head,stage==6)
				else:_lubricator(head,stage==6)
				Mount.part(post,post.slide,head,key+"_Head")
		"sorter":_mill(b,stage,path)
		"decant":_measure(b,stage,path)
		"scale":_balance(b,stage,path)
		"capstan":_mooring(b,stage,path)
		"watch":_relay(b,stage,path)
		"condenser":_chiller(b,stage,path)
		_:return
	Mount.part(post,post,b,key)

# A bent pipe gets a compression fitting at each elbow.
static func _run(b,path:Array,r:float,metal:Color):
	for i in range(1,path.size()):
		var a:Vector3=path[i-1]
		var d:Vector3=path[i]-a
		b.pipe(a,path[i],r,metal,10)
		b.pipe(a,a+d.normalized()*(r*1.42),r*1.36,BRASS,9)

static func _spares(b,stage:int):
	# Two forked sleepers reach past the sweep of the rotating service
	# step (0.86 m). Keep the discs and the saddle tank on
	# the outboard face so the step can pass at every bearing.
	for h:float in [.065,.234]:
		var bar:=Vector3(.949,.086,h)
		b.beam(bar-X*.363,bar+X*.074,.115,.105,IRON)
		for s:float in BOTH:
			var lug:=bar+X*s*.063
			b.beam(lug,lug+Y*.176,.041,.042,GUIDE)
	for s:float in BOTH:
		var c:=Vector3(.949+s*.031,.272,.144)
		b.pipe(c-X*.012,c+X*.012,.161,STEEL,24)
		b.pipe(c-X*.017,c+X*.017,.102,LEAD,18)
		b.pipe(c-X*.02,c+X*.02,.066,BRASS,12)
		for j in 18:
			var r:=Z.rotated(X,TAU*j/18.+s*.075)
			b.beam(c+r*.151,c+r.rotated(X,.045)*.176,.036,.026,EDGE)
	b.pipe(Vector3(.879,.272,.144),Vector3(1.026,.272,.144),.024,RUST,8)
	if stage>=3:
		var heel:=Vector3(.932,.116,-.215)
		b.block(heel-Y*.046,Vector3(.167,.109,.211),.024,IRON)
		b.beam(heel-Y*.05,heel-Y*.05-X*.373,.072,.073,STEEL)
		# The narrow tank runs tangent to the service step, between
		# its turning envelope and the outer lip of the crib.
		var vessel:=Vector3(.903,.308,-.313)
		var axis:=Vector3(.313,0.,.903).normalized()
		for side:float in BOTH:
			var band:=vessel+axis*.147*side
			var foot:=band-Y*.206
			b.beam(foot,band,.07,.056,STEEL)
			b.beam(foot-X*.24,foot,.069,.062,STEEL)
			b.pipe(band-axis*.019,band+axis*.019,.087,HEMP,18)
		b.pipe(vessel-axis*.194,vessel+axis*.194,.079,GUIDE,18)
		b.pipe(vessel+Y*.072,vessel+Y*.112,.046,BRASS,10)
		b.pipe(vessel+axis*.193,vessel+axis*.217,.051,STEEL,14)
		var feed:=vessel+axis*.233
		_run(b,[vessel+axis*.214,feed,feed-Y*.16,heel],.017,RUBBER)

static func _shield(b,full:bool):
	# The second cowl brackets the outboard ends of the twin axle.
	# Its skirt stands off the original splash guard even under recoil.
	for s:float in BOTH:
		var root:=Z*.39*s
		var face:=.362 if s>0 else .3385
		b.pipe(Z*face*s,root+Z*.028*s,.067,STEEL,16)
		b.beam(root,root+Y*.471,.071,.046,IRON)
		b.pipe(root+Z*.023*s,root+Z*.038*s,.049,BRASS,8)
		for i in 10:
			var a:=X.rotated(Z,.47+i*.218)
			var c:=a.rotated(Z,.218)
			var near:=Z*.234*s
			var far:=Z*.397*s
			b.quad(a*.509+near,c*.509+near,c*.509+far,a*.509+far,GUIDE if i%4 else LEAD)
			b.quad(a*.509+far,c*.509+far,c*.438+far,a*.438+far,STEEL)
			b.pipe(a*.454+far,c*.454+far,.016,BRASS,7)
			b.pipe(a*.51+near,c*.51+near,.014,LEAD,8)
		_run(b,[root+Y*.451,root+Y*.259-X*.359,root+Y*.24-X*.477],.025,BLUE)
	b.beam(-Z*.392+Y*.5,Z*.392+Y*.5,.13,.044,IRON)

	if full:
		# Through cut • the new hood catches spray thrown by the backs
		# of the discs. One open face drains the swarf away from the cab.
		for s:float in BOTH:
			var low:=Vector3(.183,.46,.291*s)
			var wing:=Vector3(.264,.675,.36*s)
			b.beam(low,wing,.068,.054,LEAD)
			b.beam(wing,wing-X*.344+Y*.054,.061,.044,STEEL)
			b.beam(wing-X*.332+Y*.054,Y*.506+Z*.327*s,.042,.037,IRON)
		var mid:=Vector3(.259,.68,0.)
		b.beam(mid-Z*.377,mid+Z*.377,.087,.072,GUIDE)
		Stock.slats(b,mid-X*.154-Z*.36,mid-X*.154+Z*.36,.306,GUIDE,5)
		for s:float in BOTH:
			b.pipe(mid+Z*.321*s,mid+Z*.321*s+Y*.041,.035,BRASS,8)

static func _lubricator(b,full:bool):
	# Twin sight glasses let the sawyer check flow to both sides of the chain.
	var foot:=Vector3(.016,.272,0.)
	b.block(foot+Y*.033,Vector3(.296,.066,.352),.012,IRON)
	for side:float in BOTH:
		var pot:=foot+Y*.066+Z*.094*side
		b.pipe(pot,pot+Y*.292,.085,BRASS,14)
		b.pipe(pot+Y*.028,pot+Y*.239,.087,Color("a2682e"),14)
		b.pipe(pot+Y*.292,pot+Y*.348,.077,IRON,8)
		b.pipe(pot+Y*.346,pot+Y*.374,.052,EDGE,8)
		var lead:=pot+Y*.024+X*.049
		_run(b,[lead,lead+X*.181,lead+X*.26-Y*.095],.017,STEEL)
	b.beam(foot+Y*.273-Z*.193,foot+Y*.273+Z*.193,.18,.048,LEAD)

	if full:
		# Back stroke • a guarded depth roller ahead of the oiler keeps
		# the returning chain clear of a lifted panel on the second pass.
		var shaft:=Vector3(.662,.385,0.)
		for s:float in BOTH:
			var hub:=shaft+Z*.169*s
			b.beam(foot+Z*.1*s+Y*.167,hub,.041,.073,GUIDE)
			b.beam(foot+Z*.1*s+Y*.042,hub,.047,.043,STEEL)
			b.pipe(hub-Z*.029*s,hub+Z*.069*s,.061,BRASS,12)
			b.pipe(hub+Z*.066*s,hub+Z*.077*s,.037,IRON,6)
		b.pipe(shaft-Z*.148,shaft+Z*.148,.116,LEAD,18)
		for i in 4:
			var ring:=shaft+Z*(.096-i*.068)
			b.pipe(ring,ring+Z*.027,.127,HEMP,18)

static func _mill(b,stage:int,path:int):
	# The lower and upper rolls share a brake shoe. A strip of madder
	# hangs between them, showing the direction that the felt travels.
	var roll:=Vector3(.833,.246,.079)
	for s:float in BOTH:
		var leg:=roll+Z*.238*s
		b.beam(leg-Y*.19,leg+Y*(.378 if stage>=3 else .025),.059,.064,GUIDE)
		b.beam(leg-Y*.158+X*.125,leg-Y*.158-X*.312,.094,.082,IRON)
		b.pipe(leg-Z*.05,leg+Z*.051,.049,BRASS,10)
	b.pipe(roll-Z*.23,roll+Z*.23,.13,Color("724963"),20)
	for d:float in [-.203,-.098,.154,.213]:
		b.pipe(roll+Z*d,roll+Z*(d+.023),.137,HEMP,20)
	if stage>=3:
		for i in 2:
			var axle:=roll+Y*(.231+i*.157)
			b.pipe(axle-Z*.272,axle+Z*.273,.079,STEEL if i==0 else HEMP,16)
			b.pipe(axle+Z*.265,axle+Z*.29,.044,BRASS,12)
		var low:=roll-X*.124
		b.quad(low-Z*.19,low+Z*.19,low+Y*.312+X*.095+Z*.19,low+Y*.312+X*.095-Z*.19,Color("784743"))
	if path==0:
		for s:float in BOTH:
			var rod:=roll+Z*.236*s
			b.pipe(rod+Y*.369,rod+Y*.973,.039,STEEL)
		var platen:=roll+Y*.683
		b.block(platen,Vector3(.257,.091,.58),.016,GUIDE)
		b.pipe(platen+X*.042,platen+X*.042+Y*.291,.075,BRASS,16)
		b.block(platen+Y*.277,Vector3(.168,.102,.596),.012,IRON)
	elif path==1:
		# A covered incline keeps the returned cloth clear of the rollers.
		var lip:=roll+Y*.52
		var nose:=lip+X*.227+Y*.459
		b.beam(lip-X*.072,nose,.52,.048,STEEL)
		for s:float in BOTH:
			var edge:=Z*.248*s
			b.beam(lip+edge-Y*.148,nose+edge+Y*.03,.075,.078,GUIDE)
			b.beam(lip+edge-X*.072,lip+edge-Y*.148,.038,.047,IRON)
		b.pipe(nose-Z*.279,nose+Z*.279,.062,HEMP,12)
		b.beam(nose+X*.034-Z*.127,nose+X*.051-Z*.127-Y*.247,.142,.022,Color("844659"))

static func _measure(b,stage:int,path:int):
	var heel:=Vector3(.825,.146,.142)
	b.block(heel-Y*.07,Vector3(.312,.142,.334),.031,IRON)
	b.beam(heel-X*.281-Y*.062,heel-Y*.062,.13,.09,STEEL)
	Stock.flask(b,heel,.344,.147,Color("68786b"))
	for i in 5:
		var stroke:=heel+Z*.146+Y*(.086+i*.044)
		b.beam(stroke-X*.042,stroke+X*(.053 if i%2 else .016),.012,.011,EDGE)
	if stage>=3:
		var toe:=heel-Z*.312-Y*.077
		b.beam(toe-X*.257,toe+X*.095,.215,.107,GUIDE)
		var top:=toe+Y*.683
		b.pipe(toe,top,.056,BRASS,16)
		b.pipe(toe+Y*.071,top-Y*.158,.086,LEAD,16)
		_run(b,[heel+Y*.42,heel+Y*.527,top],.035,STEEL)
		for i in 5:
			var scale:=toe+Y*(i*.055+.173)+Z*.083
			b.beam(scale-X*.034,scale+X*.036,.021,.016,HEMP)
	if path==0:
		for i in 2:
			var p:=heel+Z*(-.278+i*.145)
			b.pipe(p,p+Y*(.982+i*.181),.059,STEEL,16)
			var cap:=p+Y*(.982+i*.181)
			b.pipe(cap,cap+Y*.081,.079,LEAD,12)
			b.pipe(cap+Y*.08,cap+Y*.125,.089,BRASS,14,.109)
			b.pipe(cap+Y*.124,cap+Y*.127,.081,RUBBER,14)
		b.block(heel-Z*.212+Y*.746,Vector3(.192,.082,.327),.012,GUIDE)
	elif path==1:
		# A forward-facing handwheel opens the outlet below the balance.
		var hub:=heel+Y*.796+Z*.227+X*.144
		b.beam(heel+Y*.334,hub-Z*.089,.108,.109,IRON)
		b.pipe(hub-Z*.114,hub+Z*.082,.066,BRASS,14)
		for j in 18:
			var radial:=Y.rotated(Z,TAU*j/18.)
			b.pipe(hub+radial*.247,hub+radial.rotated(Z,TAU/18.)*.247,.035,GUIDE,8)
			if j%3==0:b.beam(hub,hub+radial*.242,.04,.044,STEEL)
		b.pipe(hub+X*.245,hub+X*.245+Z*.109,.035,HEMP,8)

static func _balance(b,stage:int,path:int):
	# Notched cast standards and a spring balance on the testing foot.
	var seat:=Vector3(.835,.096,.103)
	b.beam(seat-X*.325,seat+X*.124,.47,.117,LEAD)
	for j in 3:
		var w:=seat+Y*(.108+j*.093)
		b.block(w,Vector3(.272-j*.024,.091,.419-j*.041),.046,IRON.lightened(.094*j))
		b.block(w+X*(.138-j*.012),Vector3(.012,.036,.098),.002,BRASS)
	b.pipe(seat+Y*.326,seat+Y*.439,.043,STEEL,10)
	b.pipe(seat+Y*.429,seat+Y*.478,.088,BRASS,10)
	if stage>=3:
		var pole:=seat-Z*.315
		var dial:=pole+Y*.666
		b.beam(seat,pole,.153,.089,GUIDE)
		b.pipe(pole,dial,.054,STEEL,14)
		b.pipe(dial-Z*.09,dial+Z*.058,.193,LEAD,20)
		b.pipe(dial+Z*.057,dial+Z*.073,.184,BRASS,20)
		b.pipe(dial+Z*.073,dial+Z*.077,.151,EDGE,20)
		for j in 9:
			var r:=Y.rotated(Z,-1.84+.46*j)
			var face:=dial+Z*.079
			b.beam(face+r*.105,face+r*.148,.014,.014,IRON)
		b.beam(dial+Z*.09,dial+Z*.09+Vector3(.079,.098,0),.026,.019,RUST)
	if path==0:
		for i in 2:
			var plunger:=seat+Y*.25+Z*(.144-.277*i)
			b.pipe(plunger,plunger+Y*.526,.074,GUIDE,16)
			b.pipe(plunger+Y*.419,plunger+Y*.536,.088,IRON,14)
			b.pipe(plunger+Y*.536,plunger+Y*.809,.059,BRASS,14)
		b.block(seat+Y*1.093,Vector3(.211,.104,.513),.012,STEEL)
	elif path==1:
		var arm:=seat+X*.125+Z*.044
		var end:=arm+Y*1.056+Z*.27
		b.beam(arm,arm+Y*1.056,.056,.058,GUIDE)
		b.beam(arm+Y*1.056,end,.056,.067,IRON)
		b.beam(arm+Y*.747,end-Z*.095,.033,.042,STEEL)
		b.pipe(end-X*.068,end+X*.067,.108,BRASS,14)
		for s:float in BOTH:
			var lead:=end+Z*.081*s
			b.pipe(lead,lead-Y*.466,.021,RUBBER,8)
		b.pipe(end-Y*.466-X*.061,end-Y*.466+X*.063,.095,STEEL,12)

static func _mooring(b,stage:int,path:int):
	# A heavy mooring line lives in a rope tub at the quay edge.
	var foot:=Vector3(.831,.12,.067)
	b.beam(foot-X*.347,foot+X*.151,.355,.148,IRON)
	var peg:=foot+Y*.072
	b.pipe(peg,peg+Y*.29,.057,STEEL,16)
	for j in 6:
		var p:=peg+Y*(j*.039)
		b.pipe(p,p+Y*.036,.139+.015*sin(j),HEMP.darkened(.052*(j%3)),16)
	_run(b,[peg+Y*.222+Z*.091,peg+Z*.161+Y*.157,peg+Z*.173-Y*.022],.019,HEMP)
	if stage>=3:
		var pin:=foot-Z*.242
		b.beam(pin,foot,.225,.129,STEEL)
		for d:float in [-.087,.087]:
			var post:=pin+X*d
			b.pipe(post,post+Y*.554,.067,LEAD,14)
			b.pipe(post+Y*.54,post+Y*.589,.087,BRASS,14)
			for j in 3:
				var wrap:=post+Y*(.331+.031*j)
				b.pipe(wrap,wrap+Y*.029,.074,HEMP,16)
	if path==0:
		var shank:=foot+Z*.043+Y*.313
		b.pipe(shank,shank+Y*.466,.082,GUIDE,14)
		var head:=shank+Y*.452
		b.pipe(head-Z*.281,head+Z*.257,.077,STEEL,14)
		for s:float in BOTH:
			var end:=head+Z*.25*s
			b.pipe(end,end+Z*.061*s,.112,LEAD,14)
		_run(b,[foot-Z*.23+Y*.494,head-Z*.234,head-Z*.165+Y*.081],.033,HEMP)
	elif path==1:
		var hub:=foot+Y*.574
		for s:float in BOTH:
			var trunnion:=hub+Z*.174*s
			b.beam(trunnion-Y*.546,trunnion,.044,.042,GUIDE)
		Stock.roll(b,hub,.183,HEMP)

static func _relay(b,stage:int,path:int):
	var cell:=Vector3(.852,.239,.02)
	for d:float in [-.235,.235]:
		b.beam(cell-X*.37+Z*d-Y*.179,cell+X*.123+Z*d-Y*.179,.105,.09,STEEL)
	for j in 4:
		var p:=cell+Z*(.216-j*.144)
		b.block(p,Vector3(.224,.284,.137),.016,LEAD.lightened(.054*j))
		b.block(p+Y*.138,Vector3(.238,.043,.14),.012,RUBBER)
		for s:float in BOTH:
			var terminal:=p+Y*.159+X*.063*s
			b.pipe(terminal,terminal+Y*.058,.027,BRASS,9)
			if j<3:b.pipe(terminal+Y*.044,terminal+Y*.044-Z*.144,.015,RUST if s<0. else RUBBER,8)
	b.block(cell+X*.109,Vector3(.035,.063,.594),.008,BLUE)
	if stage>=3:
		var step:=cell-Z*.318
		var high:=step+Y*.598
		b.beam(step-Y*.18,high,.069,.076,STEEL)
		for j in 3:
			var loop:=step+Y*(j*.157)
			b.beam(loop-X*.071,loop+X*.089,.04,.032,IRON)
		Stock.lantern(b,high,Z,.132)
		_run(b,[step+Y*.413,step+Y*.313+Z*.097,step+Y*.184+Z*.102-X*.063],.014,RUBBER)
	if path==0:
		var shoe:=cell+Vector3(.083,.241,.113)
		var crown:=shoe+Y*.816
		b.beam(cell+X*.115,shoe,.054,.064,IRON)
		b.pipe(shoe,crown,.038,STEEL)
		Stock.lantern(b,crown,Z,.221)
		for s:float in BOTH:
			var root:=crown+X*.23*s
			b.beam(crown-Y*.28,root,.044,.056,BLUE)
			b.pipe(root,root-X*.052*s,.069,BRASS,9)
		b.beam(crown+Y*.229-Z*.022-X*.203,crown+Y*.229-Z*.022+X*.203,.299,.04,BLUE)
	elif path==1:
		for s:float in BOTH:
			var stay:=cell+X*.137+Z*.223*s
			b.beam(stay,stay+Y*.963,.052,.054,STEEL)
		for i in 5:
			var shade:=cell+X*.133+Y*(.353+i*.14)
			b.beam(shade-Z*.216,shade+Z*.216,.062,.119,BLUE if i%2 else LEAD)
			b.pipe(shade+Z*.226,shade+Z*.293,.036,BRASS,9)

static func _chiller(b,stage:int,path:int):
	# The port side leaves the drive wheel and water glass open to view.
	var base:=Vector3(-.899,.119,.063)
	for s:float in BOTH:
		var plate:=base+Z*.208*s
		b.beam(plate+X*.271,plate-X*.111,.137,.123,LEAD)
		b.pipe(plate,plate+Y*.605,.054,STEEL,10)
		b.beam(plate+Y*.137,plate+Y*.542-X*.132,.041,.049,IRON)
	base+=Z*.039-X*.114
	for j in 6:
		var layer:=base+Y*(.147+j*.076)
		b.pipe(layer-Z*.247,layer+Z*.247,.038,BRASS,9)
		var bend:=layer+Z*(.247 if j%2==0 else -.247)
		b.pipe(bend,bend+Y*.078,.075,BLUE,10)
	if stage>=3:
		var tank:=base+Y*.745
		b.pipe(tank-Z*.272,tank+Z*.296,.212,BLUE,20)
		for d:float in [-.258,.234]:
			var collar:=tank+Z*d
			b.pipe(collar,collar+Z*.058,.227,LEAD,16)
		b.pipe(tank+Z*.296,tank+Z*.378,.156,STEEL,12,.051)
		b.pipe(tank+Z*.378,tank+Z*.432,.065,BRASS,10)
	if path==0:
		for j in 2:
			var tube:=base+Y*.924+Z*(.152-j*.287)
			var neck:=tube+Y*(.467+j*.264)
			b.pipe(tube,neck,.085,STEEL,16)
			b.pipe(tube+Y*.27,tube+Y*.331,.102,BLUE,16)
			b.pipe(neck,neck+Y*.195,.085,LEAD,14,.135)
			b.pipe(neck+Y*.194,neck+Y*.199,.113,RUBBER,14)
	elif path==1:
		for d:float in [-.221,.224]:
			var line:=base+Z*d
			b.pipe(line+Y*.915,line+Y*1.454,.064,LEAD,14)
		for j in 6:
			var fin:=base+Y*(1.016+j*.083)
			b.block(fin,Vector3(.357,.043,.568),.018,STEEL if j%3 else BLUE)
