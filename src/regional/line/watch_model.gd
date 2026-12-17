extends Node3D
## Shared by placement, live duty and the field register. Local units are
## road metres. Work cycles use only the dispatch clock, including pause.
const Hands=preload("res://src/shift_hands.gd")
const Watch=preload("res://src/regional/line/extra_watch.gd")
const Batch=preload("res://src/quarry_mesh.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const OIL=Color("2c2b2a")
const FERRO=Color("50453b")
const PLATE=Color("977f62")
const WOOD=Color("805031")
const PINE=Color("a0754b")
const UNION=Color("236165")
const SIGNAL=Color("c67b2d")
const CHALK=Color("dbcdac")
const BRICK=Color("8c3723")
const Rank=preload("res://src/regional/line/nest_aim.gd")
var rail:Node3D
var traverse:=0.
var last_seating:=[]
var aligned:=false
var stations:Array[int]=[]
var cycles:Array[int]=[]
var braces:Array[float]=[]
var heads:=[]
var people:=[]
var flashes:=[]
var sparks:Array[Node3D]=[]
var shots:=-1
var touched:=-INF
var tools:=[]
var feeds:=[]
var helper:Node3D
var pivot:Node3D
var jib:Node3D
var slide:Node3D
var wheel:Node3D
var saw:bool
var sleeves:Array[Node3D]=[]
var chain:Array[Node3D]=[]
var drive:Node3D
const BAR:=.874
const PITCH_RADIUS:=.194
const PERIMETER:=2.*BAR+TAU*PITCH_RADIUS
var revision:int
var castings:=preload("res://src/regional/line/repeated_castings.gd").new()

func _init(job:String,level:int,branch:int):
	revision=level
	saw=job=="blade"
	name="StoneSaw" if saw else "Gallery"
	var b:=Batch.new()
	preload("res://src/union_mark.gd").foundation(b,job,level)
	if saw:_saw(b,branch)
	else:_gallery(b,branch)
	if not saw:preload("res://src/regional/line/refit_shapes.gd").mount(b,job,level,branch)
	Hands.piece(self,b,job+"Yard"+str(level)+str(branch))
	Hands.badge(self,job,level)
	preload("res://src/district_finish.gd").dress(self,job,"",true)

func _new(parent:Node3D,pos:Vector3)->Node3D:
	var n:=Node3D.new()
	parent.add_child(n)
	n.position=pos
	return n

# Resolve the actual hand's recoiling gun, relative to the post's ground mark.
func muzzle(fx:Dictionary)->Vector3:
	var i:int=station(fx.get("seat",0))
	if i<0 or i>=tools.size():return Vector3.INF
	var posed:Transform3D=heads[i].transform*tools[i].transform
	return transform*(posed*(flashes[i].position+X*.004))-Vector3(fx.x,0.,fx.z)

func station(index:int)->int:
	return stations[index] if index>=0 and index<stations.size() else index

func _saw(b,side:int):
	# A swing table on two quarry sleepers. The counterweight clears
	# the operator, who rides on the near side of the rotating carriage.
	for i in [-1.,1.]:
		b.block(Z*.377*i+Y*.071,Vector3(1.49,.166,.276),.039,WOOD)
		for j in [-1.,1.]:
			var foot:Vector3=Vector3(.609*j,.16,.38*i)
			b.block(foot,Vector3(.221,.045,.257),.012,OIL)
			b.pipe(foot,foot+Y*.077,.055,PLATE,6)
	b.pipe(Y*.137,Y*.263,.558,FERRO,16)
	b.pipe(Y*.26,Y*.326,.481,SIGNAL,20)
	for i in 22:
		var edge:=X.rotated(Y,TAU*i/22)
		var pin:=edge*.512+Y*.26
		b.pipe(pin,pin+Y*.023,.022,PLATE,6)
		if i%3==0:b.pipe(edge*.561+Y*.15,edge*.561+Y*.224,.012,BRICK,7)
	pivot=_new(self,Y*.325)
	var bed:=Batch.new()
	bed.block(Vector3(.01,.054,0),Vector3(1.032,.124,.956),.042,UNION)
	for k in [-1.,1.]:
		bed.beam(Vector3(.341,.104,.181*k),Vector3(0,.602,.181*k),.109,.105,FERRO)
		bed.beam(Vector3(-.343,.105,.181*k),Vector3(0,.602,.181*k),.103,.113,FERRO)
		bed.pipe(Vector3(.11,.107,.415*k),Vector3(.11,.523,.415*k),.017,SIGNAL)
	bed.pipe(Vector3(0,.58,-.242),Vector3(0,.58,.242),.104,BRICK,14)
	bed.block(Vector3(-.118,.081,.546),Vector3(.584,.062,.414),.016,PLATE)
	bed.pipe(Vector3(-.176,.112,.591),Vector3(-.176,.191,.591),.031,OIL)
	bed.block(Vector3(-.176,.2,.591),Vector3(.136,.032,.143),.011,BOOT_INK)
	for x in [-.322,.088]:
		bed.beam(Vector3(x,.044,.436),Vector3(x,.062,.747),.038,.049,FERRO)
	bed.block(Vector3(-.1,.224,-.391),Vector3(.66,.284,.256),.049,BRICK)
	for i in 6:bed.block(Vector3(-.321+.069*i,.274,-.526),Vector3(.038,.139,.013),.003,OIL)
	var can:=Vector3(.343,.254,-.342)
	bed.block(can,Vector3(.193,.294,.196),.027,Color("995133"))
	bed.pipe(can+Y*.147,can+Y*.181,.036,OIL)
	for x in [-.072,.072]:
		bed.beam(can+X*x+Y*.107,can+X*x+Y*.199,.019,.023,PLATE)
	bed.pipe(can+Y*.199-X*.072,can+Y*.199+X*.072,.013,PLATE)
	bed.beam(can+Z*.101-Y*.087-X*.065,can+Z*.101+Y*.083+X*.065,.017,.014,FERRO)
	bed.pipe(can-X*.077+Y*.105,Vector3(.188,.212,-.427),.014,OIL)
	bed.pipe(Vector3(.11,.398,.415),Vector3(.088,.397,.282),.024,OIL)
	preload("res://src/regional/line/refit_shapes.gd").mount(bed,"blade",revision,side)
	Hands.piece(pivot,bed,"Turntable"+str(side))
	var hand:=Hands.new()
	pivot.add_child(hand)
	hand.task="blade"
	hand.person(hand,Vector3(-.176,.113,.591))
	people.append(hand)
	jib=_new(pivot,Y*.58)
	var arm:=Batch.new()
	arm.block(Vector3(-.452,.024,0),Vector3(.433,.329,.485),.049,OIL)
	for n in 4:arm.block(Vector3(-.571+n*.079,.025,.244),Vector3(.042,.291,.017),.004,PLATE)
	arm.beam(-X*.289,X*.72,.161,.176,Color("566244"))
	arm.pipe(Y*.113,X*.531+Y*.11,.053,FERRO)
	arm.pipe(Vector3(.059,.11,0),Vector3(-.168,.186,0),.031,OIL)
	# Laminated counterweight behind the bearing, cover latches and drive.
	for i in 4:
		var slab:=Vector3(-.712-.046*i,.035,0.)
		arm.block(slab,Vector3(.043,.374,.446),.012,FERRO if i%2 else PLATE)
	for k in [-1.,1.]:
		var hub:=Vector3(-.457,.041,.264*k)
		arm.pipe(hub-Z*.023*k,hub+Z*.033*k,.129,BRICK,18)
		arm.pipe(hub+Z*.033*k,hub+Z*.054*k,.061,PLATE,9)
		for i in 7:
			var bolt:=hub+X.rotated(Z,TAU*i/7.)*.099
			arm.pipe(bolt,bolt+Z*.046*k,.014,CHALK,6)
		for h in [-1.,1.]:
			var foot:Vector3=hub+Y*.127*h
			arm.beam(foot,Vector3(.321,.014+.073*h,.263*k),.037,.03,BOOT_INK)
		var shaft_end:=Vector3(.321,.014,.263*k)
		arm.pipe(shaft_end,shaft_end-Z*.211*k,.081,FERRO,12)
		arm.pipe(shaft_end,shaft_end+Z*.022*k,.042,SIGNAL,8)
		for i in 7:
			var stud:=Vector3(.066+i*.087,.035,.088*k)
			arm.pipe(stud,stud+Z*.013*k,.013,PLATE,6)
			arm.beam(stud-Y*.061,stud-Y*.061+X*(.019+.021*sin(i)),.009,.013,WOOD)
	arm.pipe(Vector3(-.86,-.086,-.156),Vector3(-.567,-.086,-.156),.03,OIL)
	Hands.piece(jib,arm,"Ballast")
	# Rigid nested slides maintain overlap even at full reach. Each
	# mouth carries a roller. No stretching paint or disappearing rod.
	for stage in 5:
		var stock:=Batch.new()
		var size:=.276-stage*.039
		var half:=size*.5
		stock.block(-X*.387,Vector3(.794,size,size),.014,FERRO if stage%2 else SIGNAL)
		stock.block(-X*.058,Vector3(.099,size+.052,size+.043),.011,OIL)
		for k in [-1.,1.]:
			var boss:Vector3=Z*k*(half+.02)-X*.06
			stock.pipe(boss,boss+Z*k*.039,.054,PLATE,12)
			stock.pipe(boss+Z*k*.04,boss+Z*k*.052,.019,BRICK,8)
			var rail:Vector3=Z*k*(half+.003)
			stock.beam(rail-X*.681,rail-X*.121,.028,.018,CHALK)
		stock.pipe(Y*(half+.028)-X*.75,Y*(half+.028)-X*.11,.026,PLATE,9)
		sleeves.append(Hands.piece(jib,stock,"SleeveRail"+str(stage)))
	slide=_new(jib,X*.92)
	var guard:=Batch.new()
	guard.pipe(-Z*.222,Z*.222,.099,OIL,12)
	var long_bar:=side==1
	var twins:=2 if side==0 else 1
	var reach:=.451 if twins==2 else .384
	if long_bar:
		# Slim centre web, two bare hubs and a cropped guard over the heel.
		guard.block(X*BAR*.5,Vector3(BAR,.242,.065),.021,Color("918471"))
		for side_z:float in [-1.,1.]:
			guard.block(X*BAR*.5+Z*.033*side_z,Vector3(BAR*.699,.145,.009),.004,Color("575448"))
			guard.block(X*BAR*.5+Z*.039*side_z,Vector3(BAR*.525,.032,.008),.002,CHALK)
			for j in 3:
				var pin:=X*(.312+.122*j)-Y*.039+Z*.046*side_z
				guard.pipe(pin,pin+Z*side_z*.012,.012,OIL,6)
		guard.block(Vector3(.033,.239,0),Vector3(.398,.064,.266),.017,SIGNAL)
		guard.beam(Vector3(-.178,.23,.0),Vector3(-.268,.077,.0),.068,.261,FERRO)
		for s:float in [-1.,1.]:
			guard.beam(Z*s*.12,Z*s*.12+Y*.227,.044,.027,FERRO)
		var stock:=Batch.new()
		stock.pipe(-Z*.103,Z*.103,.155,FERRO,24)
		for i in 15:
			var spoke:=X.rotated(Z,TAU*i/15.)
			stock.beam(spoke*.147,spoke*.183,.036,.136,PLATE)
			if i%3==0:stock.pipe(spoke*.102-Z*.113,spoke*.102+Z*.113,.016,CHALK,7)
		drive=Hands.piece(slide,stock,"Drive")
		for i in 40:
			var tooth:=Batch.new()
			tooth.block(Vector3.ZERO,Vector3(.077,.026,.125),.003,FERRO)
			tooth.block(Y*.021,Vector3(.04,.027,.134),.004,CHALK if i%5==0 else PLATE)
			tooth.pipe(-Z*.066,Z*.066,.008,CHALK,6)
			chain.append(Hands.piece(slide,tooth,"CutLink"+str(i%5)))
		_chain_pose(.0)
	else:
		for i in 9:
			var angle:float=.544+i*.234
			var centre:=Vector3(cos(angle),sin(angle),0.)*reach
			var rim:=Vector3(cos(angle+.234),sin(angle+.234),0.)*reach
			var width:=Z*(.295 if twins==2 else .079)
			var sheet:Color=(SIGNAL if i%3 else FERRO) if twins==2 else (BRICK if i<6 else SIGNAL)
			guard.quad(centre-width,centre+width,rim+width,rim-width,sheet)
			for k:float in [-1.,1.]:
				guard.quad(centre+width*k,rim+width*k,rim*.8+width*k,centre*.8+width*k,sheet.darkened(.12))
				guard.pipe(centre+width*k,rim+width*k,.012,PLATE,7)
			for k in [-1.,1.]:
				var lip:Vector3=centre+Z*k*(.295 if twins==2 else .079)
				guard.pipe(lip-Z*.012*k,lip+Z*.014*k,.021,CHALK,6)
				if i in [1,7]:guard.beam(lip,Z*k*(.279 if twins==2 else .078),.043,.044,FERRO)
	if twins==2:
		guard.pipe(-Z*.338,Z*.338,.078,BRICK,14)
		guard.beam(Z*.318,Z*.318-X*.502+Y*.082,.087,.071,SIGNAL)
		guard.beam(Z*.318-X*.502+Y*.082,X*-.469,.077,.06,FERRO)
	Hands.piece(slide,guard,"Guard"+str(side))
	wheel=_new(slide,X*BAR if long_bar else Vector3.ZERO)
	var disc:=Batch.new()
	for k in twins:
		var p:=Z*(.197 if k else -.197) if twins==2 else Vector3.ZERO
		var radius:=.157 if long_bar else reach-.029
		disc.pipe(p-Z*.031,p+Z*.031,radius,PLATE,32)
		disc.pipe(p-Z*.048,p+Z*.048,radius*.657,FERRO,24)
		disc.pipe(p-Z*.067,p+Z*.067,radius*.257,SIGNAL,12)
		for j in [0.,.44]:
			for side_z in [-1.,1.]:
				var ray:=X.rotated(Z,j)
				disc.beam(p+ray*radius*.32+Z*.057*side_z,p+ray*radius*.96+Z*.057*side_z,.034,.014,CHALK if j==0 else BRICK)
		for i in 24:
			var ray:=Vector3(cos(TAU*i/24),sin(TAU*i/24),0)
			var tangent:=Vector3(-ray.y,ray.x,0)
			disc.beam(p+ray*(radius-.023),p+ray*(radius+.021)+tangent*.031,.047,.041,CHALK)
			if i%4==0:disc.pipe(p+ray*radius*.44-Z*.058,p+ray*radius*.44+Z*.058,.029,OIL)
	Hands.piece(wheel,disc,"Disc"+str(side))
	# Bright filings originate on the lower tooth only after a confirmed
	# contact. Parent them to the yard so they cannot rise with the jib.
	for i in 9:
		var flash:=Batch.new()
		flash.pipe(Vector3.ZERO,X,.013,Color("ffde83") if i%3 else Color("fc9644"),6,.002)
		var chip:=Hands.piece(self,flash,"CutFiling"+str(i%3))
		chip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		chip.hide()
		sparks.append(chip)
	jib.rotation.z=.328
	if twins==2:
		slide.position.x=1.225
	for i in sleeves.size():sleeves[i].position.x=lerpf(.697,slide.position.x,i*.25)
	for i in chain.size():chain[i].position=Vector3(-.251+.05*i,-.164,0.)

const BOOT_INK=Color("24262a")
func _gallery(b,side:int):
	var n:int=Watch.terms("nest",revision,side).hands
	var steep:=side==1
	for i in 4:
		var phi:=TAU*i/4.+.7854
		var p:=Vector3(cos(phi)*.742,0,sin(phi)*.742)
		b.block(p+Y*.058,Vector3(.246,.144,.252),.017,FERRO)
		b.beam(p,p+Y*.703,.144,.152,BRICK)
		var neighbour:=p.rotated(Y,PI*.5)
		b.beam(p+Y*.152,neighbour+Y*.61,.074,.075,PINE)
		b.beam(p+Y*.574,neighbour+Y*.574,.144,.122,Color("893e2c"))
	for k in 10:
		b.block(Vector3(.156*k-.705,.662,0.),Vector3(.15,.093,1.574-.018*abs(k-4)),.012,WOOD if k%3 else PINE)
	for i in 4:
		var a:=TAU*i*.25
		for j in 5:
			if j in [1,2,3] and i==2:continue
			for h in 2:
				var p:Vector3=Vector3(.749 if n==5 else .731,.786+h*.092,-.607+j*.293+.035*h).rotated(Y,a)
				var yaw:=a+.057*sin(j*8.2+i)
				var v:=Z.rotated(Y,yaw)
				var normal:=X.rotated(Y,yaw)
				var canvas:Color=[Color("62513d"),Color("584935"),Color("735d41")][(i+h+j)%3]
				if h==0:canvas=canvas.darkened(.22)
				b.pipe(p-v*.147,p+v*.142,.084,canvas,9,.076)
				b.pipe(p+v*.139,p+v*.167,.059,canvas.darkened(.28),8,.022)
				b.beam(p+normal*.081-v*.135,p+normal*.073+v*.125,.011,.016,canvas.lightened(.084))
				for k in 3:
					var fold:=p+normal*.058+Y*.052+v*(.089*k-.109)
					b.beam(fold,fold+normal*.017-Y*.025+v*.027,.008,.012,canvas.darkened(.24))
				var stain:=p+normal*.076-Y*.025+v*(.045*sin(i*3+j))
				b.beam(stain-v*.066,stain+v*.058+Y*.007,.012,.019,canvas.darkened(.34))
	b.block(Vector3(-.786,.674,.14),Vector3(.181,.068,.41),.014,FERRO)
	for x in [-1.,1.]:b.beam(Vector3(-.902,0,.14+x*.134),Vector3(-.686,.866,.14+x*.134),.038,.041,PLATE)
	for i in 6:
		var p:=Vector3(-.869+.036*i,.094+.134*i,.14)
		b.pipe(p-Z*.154,p+Z*.154,.022,PINE)
	# Enclosed magazine sits on a low crossbrace below the firing
	# floor. Its handle and locking straps face the loader's station.
	for sx:float in [-1.,1.]:
		var pole:=Vector3(.31*sx,.309,.41)
		b.beam(pole,pole-Z*.813,.07,.073,FERRO)
		var end:=pole-Z*.86
		b.beam(end,end+X*.209*sx,.066,.073,FERRO)
		b.beam(pole,pole+X*.209*sx,.066,.073,FERRO)
	var tray:=Vector3(0,.435,0)
	b.block(tray,Vector3(.735,.186,.649),.014,Color("37514b"))
	for buckle:float in [-1.,1.]:
		b.block(tray+X*.252*buckle,Vector3(.042,.205,.664),.008,FERRO)
	b.beam(tray-Z*.345-X*.092,tray-Z*.345+X*.092,.049,.037,BRASS_INK)
	var can:=Vector3(-.592,.477,.557)
	b.pipe(can-Y*.133,can+Y*.086,.069,UNION,12)
	b.pipe(can+Y*.086,can+Y*.119,.043,PLATE,9)
	b.pipe(can+Y*.121,can+Y*.128,.049,CHALK,9)
	b.beam(can-Y*.119,can+X*.162-Y*.119,.052,.083,PLATE)
	for k in [-.451,.377]:
		b.beam(Vector3(k,.551,.526),Vector3(k,.539,.72),.045,.057,FERRO)
	b.pipe(Vector3(-.58,.571,.693),Vector3(.485,.571,.693),.031,FERRO,12)
	# The old tank hatch is a level firing step INSIDE the parapet.
	# Four hardwood sleepers stand on the original joists. Trimmers
	# carry the roller track between them, right under the boots.
	var top:=Rank.WALK
	for sx:float in [-1.,1.]:
		for sz:float in [-1.,1.]:
			var base:=Vector3(.332*sx,.708,.332*sz)
			b.block(base+Y*.057,Vector3(.18,.117,.19),.008,WOOD)
			b.block(base+Y*.016,Vector3(.198,.029,.21),.006,FERRO)
			b.beam(base+Y*.014,base-X*.196*sx+Y*.11,.059,.071,PINE)
			b.pipe(base+Y*.061,base+Y*.061+X*.105*sx,.016,OIL,7)
		var tip:=Vector3(.332*sx,.827,.493)
		b.beam(tip,tip-Z*.986,.127,.065,WOOD)
	# Ladder meets the opening on the left. A short sill covers the
	# last step up without intruding on the moving rim.
	b.block(Vector3(-.719,.808,.14),Vector3(.142,.077,.4),.011,WOOD)
	b.beam(Vector3(-.788,.849,-.064),Vector3(-.788,.849,.344),.024,.021,FERRO)
	b.pipe(Y*.848,Y*(top-.078),.57,FERRO,36)
	b.pipe(Y*(top-.078),Y*(top-.062),.623,OIL,36)
	for j in 16:
		var pin:=X.rotated(Y,TAU*j/16.)*.601
		b.pipe(pin+Y*(top-.063),pin+Y*(top-.049),.012,PLATE,6)
	rail=_new(self,Y*top)
	var walk:=Batch.new()
	walk.pipe(-Y*.062,-Y*.042,.585,FERRO,36)
	walk.pipe(-Y*.042,-Y*.017,.607,Color("574434"),36)
	# Short scarred planks span a full circular deck. Its bronze rim
	# and dogged joints show where the step slews in its surround.
	for row in 11:
		var z:float=.107*(row-5)
		var run:=sqrt(.586*.586-pow(absf(z)+.044,2.))
		var a:=Vector3(-run,-.013,z)
		var c:=Vector3(run,-.013,z)
		var colour:Color=[Color("785336"),Color("644832"),Color("815c41")][row%3]
		walk.beam(a,c,.104,.023,colour)
		for end:Vector3 in [a,c]:
			var pin:=end-X*signf(end.x)*.03
			walk.pipe(pin+Y*.011,pin+Y*.012,.009,OIL,6)
	for j in 32:
		var a:=X.rotated(Y,TAU*j/32.)*.597-Y*.026
		var c:=X.rotated(Y,TAU*(j+1)/32.)*.597-Y*.026
		walk.beam(a,c,.034,.042,FERRO if j%5 else Color("825a36"))
	for k in n:
		var seat:=Watch.seat(k,n)-Y*top
		walk.pipe(seat-Y*.011,seat-Y*.005,.151,FERRO,16)
		walk.pipe(seat-Y*.005,seat-Y*.001,.129,PLATE,16)
	Hands.piece(rail,walk,"Turntable"+str(n))
	if steep and revision>1:
		# Supply bench below the gun line. The shelter covers only this
		# lower bench so aiming aft never sends a shot through a roof.
		b.block(Vector3(.116,.164,-1.047),Vector3(.628,.089,.442),.008,PINE)
		for d in [-.138,.366]:
			b.beam(Vector3(d,.55,-.56),Vector3(d,.123,-1.149),.053,.068,WOOD)
			b.beam(Vector3(d,.192,-1.241),Vector3(d,.766,-1.241),.033,.043,FERRO)
		var bench:=Vector3(-.039,.246,-1.063)
		b.block(bench,Vector3(.11,.097,.232),.013,WOOD)
		helper=Hands.new()
		add_child(helper)
		helper.task="nest"
		helper.uniform=5
		helper.person(helper,Vector3(.029,.211,-1.087))
	for k in n:
		var stand:=_new(self,Watch.seat(k,n))
		stand.rotation.y=0.
		heads.append(stand)
		stations.append(k)
		cycles.append(-1)
		braces.append(Rank.SHOULDER.z)
		var hand:=Hands.new()
		stand.add_child(hand)
		hand.task="nest"
		hand.uniform=k
		hand.person(hand,Vector3.ZERO,false,false)
		people.append(hand)
		var tool:=_new(stand,Rank.SHOULDER)
		hand.carried_lmg=tool
		hand.pose(0.,0.,0.)
		tools.append(tool)
		var kit:=Batch.new()
		var span:=Watch.silhouette(steep)
		# Recessed wrist under the rear of the receiver. The stock rests
		# high while the trigger hand and cuff wrap under the grip.
		kit.beam(Vector3(.018,.022,-.002),Vector3(.139,.008,0.),.033,.026,Color("715036"))
		kit.block(Vector3(.204,.005,0),Vector3(.174,.042,.038),.007,OIL)
		for j in 2:
			var front:=X*(.132+.151*j)
			kit.block(front-Y*.023+Z*.002,Vector3(.018,.024,.019),.004,Color("77573f"))
		kit.pipe(X*.278,X*span,.022 if steep else .015,FERRO)
		kit.pipe(X*(span-.032),X*span,.021,FERRO)
		kit.pipe(X*span,X*(span+.004),.015,OIL,10)
		for sign_z:float in [-1.,1.]:
			var panel:=Z*sign_z*.019
			kit.block(panel+X*.163,Vector3(.092,.029,.007),.003,Color("615343"))
			for m in [.132,.151,.194]:
				var rivet:Vector3=panel+X*m
				kit.pipe(rivet,rivet+Z*.005*sign_z,.003,PLATE,7)
			var hinge:=panel+X*.263
			kit.beam(hinge,hinge+Vector3(-.065,-.011,.005*sign_z),.005,.005,FERRO)
			kit.pipe(hinge,hinge+Z*.004*sign_z,.005,PLATE,6)
		kit.block(Vector3(.042,.025,.0),Vector3(.073,.039,.033),.006,WOOD)
		kit.beam(X*.127,X*.127-Y*.032,.018,.016,WOOD)
		kit.block(Vector3(.178,.034,0),Vector3(.056,.014,.019),.004,FERRO)
		# A light broken edge on the upper silhouette survives the Play lens.
		kit.beam(Vector3(.122,.027,.018),Vector3(.281,.027,.018),.006,.007,CHALK)
		kit.beam(Vector3(.011,-.008,0),Vector3(.026,.041,0),.027,.041,FERRO)
		kit.beam(X*.055+Y*.016,X*.079+Y*.001,.017,.024,WOOD)
		kit.block(Vector3(.204,.009,.024),Vector3(.063,.016,.004),.002,OIL)
		kit.pipe(X*.155,X*.155+Z*.039,.005,PLATE,7)
		kit.block(X*.147+Z*.041,Vector3(.024,.011,.009),.003,FERRO)
		kit.pipe(X*.279,X*(span-.046),.022,Color("776e60"),12)
		for j in 7:
			var detail:=X*(.286+j*(span-.349)/6.)
			kit.pipe(detail+Y*.012+Z*.015,detail+Y*.014+Z*.019,.006,OIL,6)
			kit.pipe(detail+Y*.019,detail+Y*.023,.005,OIL,6)
		for a in [.114,span-.06]:
			var loop:Vector3=X*a
			kit.beam(loop,loop+Y*.046,.01,.009,FERRO)
			kit.beam(loop+Y*.046-Z*.01,loop+Y*.046+Z*.01,.006,.006,PLATE)
		var prev_loop:=Vector3(.058,.009,.022)
		for j in range(1,13):
			var u:=j/12.
			var sweep:=Vector3(.058+.24*u,.009-.044*sin(PI*u),.022+.064*sin(PI*u))
			kit.beam(prev_loop,sweep,.008,.005,Color("8e6544"))
			prev_loop=sweep
		for sign_z:float in [-1.,1.]:
			var end:=Vector3(.374,-.015,sign_z*.019)
			kit.beam(Vector3(.294,-.012,sign_z*.017),end,.007,.007,FERRO)
			kit.block(end,Vector3(.017,.008,.011),.003,OIL)
		if steep:
			kit.beam(X*.158+Y*.031,X*.176+Y*.061,.009,.009,FERRO)
			kit.beam(X*.236+Y*.03,X*.228+Y*.061,.009,.009,FERRO)
			kit.beam(X*.173+Y*.061,X*.233+Y*.061,.014,.014,WOOD)
		kit.block(Vector3(.125,.026,0),Vector3(.092,.017,.037),.005,WOOD)
		Hands.piece(tool,kit,"CarryRail"+str(steep))
		var pack:=Batch.new()
		if revision==1:
			var previous:=Y*.014
			for j in range(1,6):
				var curve:=Vector3(.0019*j*j,.015+.017*j,.0)
				pack.beam(previous,curve,.038,.021,FERRO)
				pack.beam(previous+Z*.011,curve+Z*.011,.005,.003,PLATE)
				previous=curve
			pack.block(previous,Vector3(.039,.009,.023),.003,PLATE)
		elif revision==2 or not steep:
			pack.pipe(Y*.019,Y*.061,.063,FERRO,20)
			pack.pipe(Y*.047,Y*.054,.065,PLATE,20)
			pack.pipe(Y*.061,Y*.067,.058,Color("795235"),20)
			pack.pipe(Y*.067,Y*.076,.014,PLATE,10)
			for k_ in 9:
				var spoke:=X.rotated(Y,k_*TAU/9.)
				pack.beam(spoke*.022+Y*.066,spoke*.052+Y*.066,.005,.006,FERRO)
		else:
			pack.block(Vector3(.014,-.081,.058),Vector3(.083,.077,.056),.006,Color("60583d"))
			pack.block(Vector3(.014,-.042,.058),Vector3(.085,.011,.058),.002,WOOD)
			var prev:=Vector3.ZERO
			for j in 8:
				var link:=Z*(.01*j)-Y*(.00081*j*j)
				if j:pack.beam(prev,link,.028,.007,FERRO)
				pack.pipe(link-X*.013,link+X*.024,.004,BRASS_INK,7)
				prev=link
		var belt:=Hands.piece(tool,pack,"Feed"+str(revision)+str(steep))
		belt.position=X*.218
		feeds.append(belt)
		var hot:=Batch.new()
		hot.pipe(Vector3.ZERO,X*.165,.054,Color("ffdb81"),7,.006)
		var flare:=Hands.piece(tool,hot,"Flash")
		flare.position=X*span
		flare.hide()
		flashes.append(flare)

# Parameterise by distance on two tangents and two half-circles.
# Initial placement matters for portraits which never run act().
func _chain_pose(phase:float):
	drive.rotation.z=phase
	var half:=PI*PITCH_RADIUS
	for i in chain.size():
		var d:=fposmod(i*PERIMETER/chain.size()-phase*PITCH_RADIUS,PERIMETER)
		var a:=.0
		var x:=.0
		if d<BAR:x=d
		elif d<BAR+half:
			a=-(d-BAR)/PITCH_RADIUS
			x=BAR
		elif d<2.*BAR+half:
			a=-PI
			x=2.*BAR+half-d
		else:a=-PI-(d-2.*BAR-half)/PITCH_RADIUS
		chain[i].position=X*x+Y.rotated(Z,a)*PITCH_RADIUS
		chain[i].rotation.z=a

const BRASS_INK=Color("c88e42")
func act(t:Dictionary,dt:float,now:float):
	_pose(t,dt,now)
	castings.sync(self,t.get("stage",0))

func _pose(t:Dictionary,dt:float,now:float):
	Hands.training(self,t)
	if t.has("stage"):preload("res://src/field_kit.gd").fit(self,t.type,t.stage,t.branch)
	if saw:
		pivot.rotation.y=-t.angle
		var span:float=t.get("wind_span",t.wind)
		var wind:=clampf(1.-t.get("drop",0.)/span,0.,1.) if t.lock>=0 else 0.
		var lift:=1.-smoothstep(.017,.353,maxf(0.,maxf(.31,1./t.rate-span)-t.cooldown)) if t.cooldown>0. else 0.
		var strike:=maxf(lift,smoothstep(.55,.99,wind))
		var slide_out:=maxf(lift,smoothstep(0.,.66,wind))
		var chain_bar:bool=t.branch==1
		jib.rotation.z=(.506 if chain_bar else .36)+.12*sin(wind*PI)-(.676 if chain_bar else .451)*strike
		var park:=1.225 if t.branch==0 else .92
		var reach:float=maxf(park,t.get("throw",park))
		slide.position.x=lerpf(park,maxf(.771,reach/maxf(.7,cos(jib.rotation.z))-(BAR if chain_bar else .0)),slide_out)
		for stage in sleeves.size():
			sleeves[stage].position.x=lerpf(.697,slide.position.x,stage*.25)
		wheel.rotation.z-=dt*(23.*wind+18.*lift+.58)
		if chain_bar:_chain_pose(wheel.rotation.z)
		people[0].pose(strike,wind,sin(now*1.8))
		if shots>=0 and t.shots>shots:
			touched=now
			var cut:Vector3=pivot.transform*jib.transform*slide.transform*wheel.position
			cut.y-=.206 if t.branch==1 else .391 if t.branch==0 else .339
			for chip in sparks:chip.set_meta("cut",cut)
		shots=t.shots
		for i in sparks.size():
			var chip:=sparks[i]
			var age:=now-touched-.003*(i%4)
			chip.visible=age>=0. and age<.142+i*.011
			if not chip.visible:continue
			var v:=Vector3(1.94,.42+i*.193,0.).rotated(Y,2.398*i)
			var origin:Vector3=chip.get_meta("cut")
			var p:=origin+age*v-Y*(5.8*age*age)
			if p.y<.039:chip.hide();continue
			Hands._span(chip,p,p+(v-Y*11.6*age)*.052*(1.-age*3.5))
		return
	if helper:helper.pose(0.,sin(now*3.5),sin(now*2.))
	var chairs:Array=t.get("chairs",[])
	if chairs.size()!=heads.size():return
	var marks:Array[Vector3]=[]
	for hand:Dictionary in chairs:
		var burst:bool=hand.pulse*t.rate>Rank.BURST and hand.has("released")
		if burst:marks.append(Rank.raised(hand.released,hand.air_release))
		elif hand.has("aim") and hand.get("lock",0)>=0:marks.append(Rank.raised(hand.aim,hand.get("air",false)))
		else:marks.append(Vector3.INF)
	var fresh:=not is_same(chairs,last_seating)
	last_seating=chairs
	var busy:={}
	var releases:=[]
	for k in chairs.size():
		var fired:int=chairs[k].get("fired",0)
		if chairs[k].pulse*t.rate>Rank.BURST:
			if not fresh and fired!=cycles[k]:releases.append(k)
			else:busy[k]=true
		cycles[k]=fired
		if fresh:
			stations[k]=k
			braces[k]=Rank.SHOULDER.z
	var heading:=Vector2.ZERO
	var incoming:Vector3=t.get("incoming",Vector3.INF)
	for mark in marks:
		if mark.is_finite():heading+=Vector2.from_angle(atan2(mark.z,mark.x)*2.)
	if heading==Vector2.ZERO and incoming.is_finite():heading=Vector2.from_angle(atan2(incoming.z,incoming.x)*2.)
	if heading.length_squared()<=.1:
		# Bearings a quarter-turn apart can cancel the double-angle
		# average. Follow their bisector instead of stalling on the turn.
		var front:=Vector2.ZERO
		for mark in marks:
			if mark.is_finite():front+=Vector2(mark.x,mark.z).normalized()
		if front.length_squared()>.1:heading=Vector2.from_angle(2.*front.angle())
	if fresh:aligned=false
	if not aligned and (busy or releases or (fresh and heading!=Vector2.ZERO and not incoming.is_finite())):
		fresh=true
		traverse=Rank.traverse(traverse,marks)
	elif heading.length_squared()>.1:
		var turn:=heading.angle()*.5
		if absf(angle_difference(traverse,turn))>PI*.5:turn+=PI
		traverse=rotate_toward(traverse,turn,dt*2.85)
	if incoming.is_finite() or busy or releases:aligned=true
	if releases:
		cover(marks,releases,busy)
		for k:int in releases:busy[k]=true
	_present(chairs,t.rate,dt,now,fresh,incoming,marks,busy)
	if busy:
		var lit:={}
		for k:int in busy:
			if flashes[stations[k]].visible:lit[k]=true
		if lit:_check_lanes(chairs,t.rate,now,incoming,marks,lit)

func _yaw(i:int)->float:
	var facing:Vector3=heads[i].basis.x
	return atan2(facing.z,facing.x)

func _present(chairs:Array,rate:float,dt:float,now:float,fresh:bool,incoming:Vector3,marks:Array[Vector3],busy:Dictionary):
	rail.rotation.y=-traverse
	for k in chairs.size():
		var i:int=stations[k]
		var hand:Dictionary=chairs[k]
		var cycle:=clampf(hand.pulse*rate,0.,1.)
		var kick:=smoothstep(.59,.956,cycle)*(.78+.22*cos((1.-cycle)*TAU*5.))
		var load:=sin(minf(cycle/Rank.BURST,1.)*PI)
		var seat:=Watch.seat(i,heads.size()).rotated(Y,-traverse)
		heads[i].position=seat
		var scan:=marks[k]
		if not scan.is_finite():
			# Spare hands follow the action instead of looking back at
			# the entry in the middle of a fight.
			scan=incoming
			var nearest:=INF
			for target:Vector3 in marks:
				if not target.is_finite():continue
				var miss:=absf(angle_difference(_yaw(i),Rank.sight(target-seat).x))
				if miss<nearest:
					nearest=miss
					scan=target
		var offset:=braces[i]
		if dt>0. and busy.has(k) and scan.is_finite():
			# Shoulder or tuck the stock to leave an open lane between
			# neighbouring jackets, then keep that hold for the burst.
			var gap:=Rank.aisle(i,traverse,scan,heads.size(),offset)
			if gap<.17:
				for arm:float in [Rank.SHOULDER.z,.092,-.132,-.19,.203]:
					var alternate:=Rank.aisle(i,traverse,scan,heads.size(),arm)
					if alternate<=gap+.016:continue
					gap=alternate
					offset=arm
					if gap>.225:break
			braces[i]=offset
		var aim:=Rank.sight(scan-seat,offset) if scan.is_finite() else Vector2(_yaw(i),0.)
		if not fresh and not busy.has(k):
			aim.x=rotate_toward(_yaw(i),aim.x,dt*9.4)
			aim.y=rotate_toward(tools[i].rotation.z,aim.y,dt*4.2)
			# When two guns sweep past, the off-duty hand lifts the
			# barrel away from the live line instead of crossing it.
			for channel in busy:
				var gun:=Watch.seat(stations[channel],heads.size()).rotated(Y,-traverse)
				var line:=Rank.sight(marks[channel]-gun,braces[stations[channel]])
				var start:=Rank.tip(gun,line,.205,0.,braces[stations[channel]])
				for retry in 4:
					var breech:=Rank.tip(seat,aim,.132,0.,offset)
					var tip:=Rank.tip(seat,aim,.522,0.,offset)
					var gap:=Geometry3D.get_closest_points_between_segments(start,marks[channel],breech,tip)
					if gap[0].distance_squared_to(gap[1])>.007:break
					aim.y=minf(.76,aim.y+.19)
		# Keep an idle barrel clear while turning through an occupied
		# lane. The hand's grip and the shoulder socket rise with it.
		if not busy.has(k):
			var u:=Vector2.from_angle(aim.x)
			for j in heads.size():
				if j==i:continue
				var q:=Watch.seat(j,heads.size()).rotated(Y,-traverse)-seat
				var n:=Vector2(q.x,q.z)
				if n.dot(u)<.12 or n.dot(u)>.71:continue
				if absf(u.cross(n)-offset)<.153:
					aim.y=maxf(.67,aim.y)
		heads[i].basis=Basis(Y,-aim.x).scaled_local(Vector3(1.,1.,signf(offset)))
		flashes[i].visible=cycle>.926 or (.766<cycle and cycle<.838)
		feeds[i].position.y=(.046 if revision<3 or not helper else -.029)*load
		feeds[i].rotation.z=.195*load
		tools[i].transform=Rank.mount(aim.y+.061*load,kick,absf(offset))
		# A tucked weapon still belongs on the outside shoulder. Shift
		# weight at the waist and incline the jacket to keep the stock
		# off the arm. Then re-solve the elbows without moving either boot.
		var lean:=maxf(0.,Rank.SHOULDER.z-absf(offset))
		people[i].coat.position.z=-.59*lean
		people[i].pose(kick,load,sin(now*3.+i))
		if lean>.0:
			people[i].coat.rotation.x-=3.85*lean
			people[i].reach(kick,load)


# A short-handed gallery can keep the exposed side free and fire from
# the outboard gun. Solve for the whole simultaneous burst, so giving
# the first gunner a clear line cannot block the second.
func cover(marks:Array[Vector3],releases:Array,busy:Dictionary):
	var free:=[]
	for k in stations.size():
		if not busy.has(k):free.append(k)
	var costs:=[]
	for k:int in releases:
		var row:=[]
		for candidate:int in free:
			var i:=stations[candidate]
			var foot:=Watch.seat(i,heads.size()).rotated(Y,-traverse)
			var line:=Rank.sight(marks[k]-foot)
			var swing:=absf(angle_difference(_yaw(i),line.x))
			var cost:=swing*swing+(.026 if candidate!=k else 0.)
			var gap:=Rank.aisle(i,traverse,marks[k],heads.size())
			if gap<.205:cost+=25.+(.205-gap)*50.
			var start:=Rank.tip(foot,line,.225,0.)
			cost+=Rank.obstacles(start,marks[k])
			row.append(cost)
		costs.append(row)
	var result:={"cost":INF,"match":[]}
	Rank.cover(costs,result,[],0.)
	var order:=stations.duplicate()
	var taken:={}
	for j in releases.size():
		var from:int=free[result.match[j]]
		order[releases[j]]=stations[from]
		taken[stations[from]]=true
	var displaced:=[]
	for k:int in free:
		if k in releases:continue
		if taken.has(stations[k]):displaced.append(k)
		else:taken[stations[k]]=true
	for k:int in displaced:
		for source:int in free:
			if taken.has(stations[source]):continue
			order[k]=stations[source]
			taken[stations[source]]=true
			break
	stations=order


# Only moving channels need this second check. First discard people
# beyond arm's reach of the shroud, then test their elbow-to-hand
# capsules and the grip and barrel. Mesh tests stay in the review suite.
func _risk(marks:Array[Vector3],busy:Dictionary)->int:
	for channel in busy:
		var i:=stations[channel]
		var pose:Transform3D=heads[i].transform*tools[i].transform
		var a:=pose*(X*.265)
		var b:=marks[channel]
		var ray:=b-a
		var length:=ray.length()
		if length<=.01:continue
		var axis:=ray/length
		if Rank.obstacles(a,b)>0.:return channel
		for j in heads.size():
			if j==i:continue
			var seat:Vector3=heads[j].position
			var mid:=seat+Y*.31-a
			var gap:=axis*clampf(mid.dot(axis),0.,length)-mid
			if gap.length_squared()>.48:continue
			if Vector2(gap.x,gap.z).length_squared()<.0164 and absf(gap.y)<.40:return channel
			var tool:Transform3D=heads[j].transform*tools[j].transform
			if helper and revision==3:
				var box:=tool*Vector3(.232,-.081,.058)-a
				if box.distance_squared_to(axis*clampf(box.dot(axis),0.,length))<.0054:return channel
			var operator_pose:Transform3D=heads[j].transform*people[j].worker.transform*people[j].coat.transform
			# At a tucked stock the jacket and raised elbow can be
			# clear of the straight capsule over the boot plate.
			var coat:=Geometry3D.get_closest_points_between_segments(a,b,operator_pose.origin,operator_pose*Vector3(.03,.285,0.))
			if coat[0].distance_squared_to(coat[1])<.012:return channel
			for arm in people[j].wrists:
				var upper:Transform3D=operator_pose*arm[0].transform
				var elbow:=upper*Vector3(arm[1])
				var upper_gap:=Geometry3D.get_closest_points_between_segments(a,b,upper.origin,elbow)
				if upper_gap[0].distance_squared_to(upper_gap[1])<.0017:return channel
				var sleeve:Transform3D=upper*arm[2].transform
				var first:=sleeve.origin
				var delta:=sleeve.basis.x*.99
				var hit:=Geometry3D.get_closest_points_between_segments(a,b,first,first+delta)
				if hit[0].distance_squared_to(hit[1])<.0011:return channel
			for sample in 7:
				var v:=tool*(X*(.09+.067*sample))-a
				if v.distance_squared_to(axis*clampf(v.dot(axis),0.,length))<.0017:return channel
			for d in 2:
				var joint:=tool*Vector3(.13+.15*d,-.074,0.)-a
				if joint.distance_squared_to(axis*clampf(joint.dot(axis),0.,length))<.0025:return channel
	return -1

# Correct a close crossing with a few degrees of travel if possible.
# Fall back to handing that shot to a clear station. Never change its
# target, cadence or damage, and do not advance animations on a retry.
func _check_lanes(chairs:Array,rate:float,now:float,incoming:Vector3,marks:Array[Vector3],busy:Dictionary):
	var k:=_risk(marks,busy)
	if k<0:return
	# If more than one gun is masked, solve their handovers together.
	var saved:=traverse
	if heads.size()==5:
		# When five hands are converging on one cab the outside pair
		# shoots outboard and the inner three tuck their stocks in.
		var axis:=marks[k].rotated(Y,traverse)
		var flank:=-1. if axis.x<0. else 1.
		var last:=braces.duplicate()
		# Keep the point gun at full shoulder width when the whole
		# rear rank fires past him on both sides.
		for space:float in [.098,.066,.044]:
			for centre:float in [Rank.SHOULDER.z,-Rank.SHOULDER.z,space]:
				braces.assign([-.181*flank,space*flank,centre*flank,-space*flank,.181*flank])
				_present(chairs,rate,0.,now,false,incoming,marks,busy)
				if _risk(marks,busy)<0:return
		braces=last
		_present(chairs,rate,0.,now,false,incoming,marks,busy)
	if _brace(chairs,rate,now,incoming,marks,busy,k):return
	var original:=stations.duplicate()
	if busy.size()>1:
		cover(marks,busy.keys(),{})
		_present(chairs,rate,0.,now,false,incoming,marks,busy)
		k=_risk(marks,busy)
		if k<0:return
	for d:float in [.04,-.04,.083,-.083]:
		traverse=saved+d
		_present(chairs,rate,0.,now,false,incoming,marks,busy)
		if _risk(marks,busy)<0:return
	traverse=saved
	for j in stations.size():
		if j==k:continue
		var before:=stations[k]
		stations[k]=stations[j]
		stations[j]=before
		_present(chairs,rate,0.,now,false,incoming,marks,busy)
		var blocked:=_risk(marks,busy)
		if blocked<0:return
		if heads.size()==3 and _brace(chairs,rate,now,incoming,marks,busy,blocked):return
		for d:float in [-.097,.097]:
			traverse=saved+d
			_present(chairs,rate,0.,now,false,incoming,marks,busy)
			if _risk(marks,busy)<0:return
		traverse=saved
		stations[j]=stations[k]
		stations[k]=before
	stations=original
	_present(chairs,rate,0.,now,false,incoming,marks,busy)
	k=_risk(marks,busy)
	if k<0 or _brace(chairs,rate,now,incoming,marks,busy,k):return
	# When five barrels converge, tuck the rear pair asymmetrically
	# and yaw the walk less than two degrees to open the side aisle.
	if heads.size()!=5:return
	var centre:=marks[k].rotated(Y,traverse)
	var flank:=-1. if centre.x<0. else 1.
	var last:=braces.duplicate()
	for side:float in [-1.,1.]:
		traverse=saved+.03*side
		var left:=.071 if side<0. else .04
		var right:=.04 if side<0. else .071
		braces.assign([-.204*flank,left*flank,-side*Rank.SHOULDER.z*flank,-right*flank,.204*flank])
		_present(chairs,rate,0.,now,false,incoming,marks,busy)
		if _risk(marks,busy)<0:return
	traverse=saved
	braces=last
	_present(chairs,rate,0.,now,false,incoming,marks,busy)

# If an occupied elbow still masks the target, let that pair change
# shoulders in place. At most two hands change before a handover.
func _brace(chairs:Array,rate:float,now:float,incoming:Vector3,marks:Array[Vector3],busy:Dictionary,k:int,depth:=0)->bool:
	var i:=stations[k]
	var prior:=braces[i]
	for arm:float in [.167,.074,-.113,-.19,.21]:
		if is_equal_approx(arm,prior):continue
		braces[i]=arm
		_present(chairs,rate,0.,now,false,incoming,marks,busy)
		var risk:=_risk(marks,busy)
		if risk<0:return true
		if risk!=k and depth<1 and _brace(chairs,rate,now,incoming,marks,busy,risk,depth+1):return true
	braces[i]=prior
	_present(chairs,rate,0.,now,false,incoming,marks,busy)
	return false
