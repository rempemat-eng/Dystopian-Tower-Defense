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
var revision:int

func _init(job:String,level:int,branch:int):
	revision=level
	saw=job=="blade"
	name="StoneSaw" if saw else "Gallery"
	var b:=Batch.new()
	preload("res://src/union_mark.gd").foundation(b,job,level)
	if saw:_saw(b,branch)
	else:_gallery(b,branch)
	Hands.piece(self,b,job+"Yard"+str(level)+str(branch))
	preload("res://src/district_finish.gd").dress(self,job,"",true)

func _new(parent:Node3D,pos:Vector3)->Node3D:
	var n:=Node3D.new()
	parent.add_child(n)
	n.position=pos
	return n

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
	Hands.piece(pivot,bed,"Turntable")
	var hand:=Hands.new()
	pivot.add_child(hand)
	hand.task="blade"
	hand.person(hand,Vector3(-.176,.113,.591))
	people.append(hand)
	jib=_new(pivot,Y*.58)
	var arm:=Batch.new()
	arm.block(Vector3(-.452,.024,0),Vector3(.433,.329,.485),.049,OIL)
	for n in 4:arm.block(Vector3(-.571+n*.079,.025,.244),Vector3(.042,.291,.017),.004,PLATE)
	arm.beam(-X*.289,X*.72,.161,.176,Color("61a546"))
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
		guard.block(X*.154,Vector3(.996,.317,.14),.065,BOOT_INK)
		guard.block(X*.154,Vector3(.951,.207,.167),.051,SIGNAL)
		for i in 18:
			var tooth:=Batch.new()
			tooth.block(Vector3.ZERO,Vector3(.061,.047,.179),.007,CHALK if i%5==0 else PLATE)
			chain.append(Hands.piece(slide,tooth,"CutLink"+str(i%5)))
	else:
		for i in 9:
			var angle:float=.24+i*.301
			var centre:=Vector3(cos(angle),sin(angle),0.)*reach
			var rim:=Vector3(cos(angle+.301),sin(angle+.301),0.)*reach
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
	wheel=_new(slide,X*.508 if long_bar else Vector3.ZERO)
	var disc:=Batch.new()
	for k in twins:
		var p:=Z*(.197 if k else -.197) if twins==2 else Vector3.ZERO
		var radius:=.164 if long_bar else reach-.029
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
		b.beam(p+Y*.574,neighbour+Y*.574,.144,.122,Color("d44536"))
	for k in 10:
		b.block(Vector3(.156*k-.705,.662,0.),Vector3(.15,.093,1.574-.018*abs(k-4)),.012,WOOD if k%3 else PINE)
	for i in 4:
		var a:=TAU*i*.25
		for j in 5:
			if j in [1,2] and i==2:continue
			for h in 2:
				var p:Vector3=Vector3(.731,.786+h*.092,-.607+j*.293+.035*h).rotated(Y,a)
				var yaw:=a+.057*sin(j*8.2+i)
				var v:=Z.rotated(Y,yaw)
				var normal:=X.rotated(Y,yaw)
				var canvas:Color=[PLATE,Color("826d4d"),Color("b49970")][(i+h+j)%3]
				b.pipe(p-v*.147,p+v*.142,.084,canvas,9,.076)
				b.pipe(p+v*.139,p+v*.167,.059,canvas.darkened(.28),8,.022)
				b.beam(p+normal*.081-v*.135,p+normal*.073+v*.125,.011,.016,canvas.lightened(.26))
				for k in 3:
					var fold:=p+normal*.058+Y*.052+v*(.089*k-.109)
					b.beam(fold,fold+normal*.017-Y*.025+v*.027,.008,.012,canvas.darkened(.24))
	for x in [-1.,1.]:b.beam(Vector3(-.902,0,.14+x*.134),Vector3(-.686,.866,.14+x*.134),.038,.041,PLATE)
	for i in 6:
		var p:=Vector3(-.869+.036*i,.094+.134*i,.14)
		b.pipe(p-Z*.154,p+Z*.154,.022,PINE)
	# Two strapped supply trays with an open top. Clear the seat sweeps.
	for i in 2:
		var lid:=Vector3(.013*i,.765+.113*i,0)
		b.block(lid,Vector3(.381,.109,.273),.013,WOOD if i==0 else UNION)
		for k in [-1.,1.]:
			var rail:Vector3=lid+X*.135*k
			b.block(rail,Vector3(.024,.12,.292),.004,PLATE)
			b.beam(rail+Y*.049-Z*.146,rail+Y*.049+Z*.146,.015,.022,FERRO)
		b.block(lid+Z*.138,Vector3(.083,.031,.018),.004,BRASS_INK)
		if i==1:
			# A folded canvas feed comes over the lip of the crate.
			for j in 9:
				var at:=lid+Vector3(-.09,.061-maxi(j-4,0)*.031,.033+.024*mini(j,5))
				b.beam(at-X*.036,at+X*.041,.016,.022,BRASS_INK if j%2 else PLATE)
	var can:=Vector3(-.592,.477,.557)
	b.pipe(can-Y*.133,can+Y*.086,.069,UNION,12)
	b.pipe(can+Y*.086,can+Y*.119,.043,PLATE,9)
	b.pipe(can+Y*.121,can+Y*.128,.049,CHALK,9)
	b.beam(can-Y*.119,can+X*.162-Y*.119,.052,.083,PLATE)
	for k in [-.451,.377]:
		b.beam(Vector3(k,.551,.526),Vector3(k,.539,.72),.045,.057,FERRO)
	b.pipe(Vector3(-.58,.571,.693),Vector3(.485,.571,.693),.031,FERRO,12)
	for i in 9:
		var spent:=Vector3(.231*cos(i*2.45),.718,.201*sin(i*2.451))
		b.pipe(spent,spent+X.rotated(Y,i*3.21)*.021,.004,BRASS_INK,6)
	if steep:
		for x in [-1.,1.]:
			b.beam(Vector3(.599*x,.71,-.663),Vector3(.599*x,1.533,-.663),.051,.056,OIL)
		for i in 10:b.block(Vector3(-.577+.128*i,1.549,-.654),Vector3(.122,.033,.471),.011,UNION if i%2 else Color("356465"))
		if revision==3:
			b.block(Vector3(0,1.439,-.458),Vector3(1.259,.17,.044),.019,BRICK)
			for i in 5:b.block(Vector3(.094*i-.181,1.44,-.427),Vector3(.046,.106,.026),.007,CHALK)
	if steep and revision>1:
		# Extra station for the relief hand, outside the three swivels.
		b.block(Vector3(.293,.742,-.94),Vector3(.54,.063,.324),.008,PINE)
		for d in [-.141,.264]:
			b.beam(Vector3(d,.633,-.56),Vector3(d,.657,-.974),.044,.071,WOOD)
		helper=Hands.new()
		add_child(helper)
		helper.task="nest"
		helper.uniform=5
		helper.person(helper,Vector3(.306,.777,-.975),false,false)
		helper.worker.rotation.y=-.33
	for k in n:
		var stand:=_new(self,Watch.seat(k,n))
		stand.rotation.y=-TAU*k/n-.236
		heads.append(stand)
		var hand:=Hands.new()
		stand.add_child(hand)
		hand.task="nest"
		hand.uniform=k
		hand.person(hand,Vector3.ZERO,false,false)
		people.append(hand)
		var tool:=_new(stand,Y*.435+Z*.167)
		tools.append(tool)
		var kit:=Batch.new()
		var span:=.465 if steep else .361
		kit.beam(Vector3(.018,.022,-.002),Vector3(.101,0.,0.),.042,.031,Color("715036"))
		kit.block(Vector3(.184,0,0),Vector3(.214,.052,.038),.007,OIL)
		for j in 2:
			var front:=X*(.14+.126*j)
			kit.block(front-Y*.025-Z*.004,Vector3(.03,.022,.034),.004,Color("77573f"))
		kit.pipe(X*.278,X*span,.022 if steep else .015,FERRO)
		kit.pipe(X*(span-.046),X*span,.025,PLATE)
		kit.block(Vector3(.125,.026,0),Vector3(.092,.017,.037),.005,WOOD)
		Hands.piece(tool,kit,"CarryRail"+str(steep))
		var pack:=Batch.new()
		if revision==1:pack.block(-Y*.044,Vector3(.047,.083,.021),.005,PLATE)
		elif revision==2 or not steep:pack.pipe(-Y*.037-Z*.019,-Y*.037+Z*.035,.047,UNION,12)
		else:
			for j in 8:
				var link:=Z*(.013*j)-Y*(.002*j*j)
				pack.pipe(link,link+X*.054,.009,BRASS_INK,7)
		var belt:=Hands.piece(tool,pack,"Feed"+str(revision)+str(steep))
		belt.position=X*.218
		feeds.append(belt)
		var hot:=Batch.new()
		hot.pipe(Vector3.ZERO,X*.165,.054,Color("ffdb81"),7,.006)
		var flare:=Hands.piece(tool,hot,"Flash")
		flare.position=X*(.504 if steep else .428)
		flare.hide()
		flashes.append(flare)

const BRASS_INK=Color("c88e42")
func act(t:Dictionary,dt:float,now:float):
	Hands.training(self,t)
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
		var reach:=maxf(park,t.get("throw",park)-(.508 if t.branch==1 else 0.))
		slide.position.x=lerpf(park,reach/maxf(.7,cos(jib.rotation.z)),slide_out)
		for stage in sleeves.size():
			sleeves[stage].position.x=lerpf(.697,slide.position.x,stage*.25)
		wheel.rotation.z-=dt*(23.*wind+18.*lift+.58)
		for i in chain.size():
			var f:=fposmod(float(i)/chain.size()-wheel.rotation.z*.094,1.)
			var angle:=TAU*f
			var direction:=Vector3(cos(angle),sin(angle),0.)
			var across:=direction.x
			chain[i].position=Vector3(.154+.48*across,.164*direction.y/maxf(.42,absf(direction.y)),0.)
			chain[i].rotation.z=atan2(.164*direction.x,-.48*direction.y)
		people[0].pose(strike,wind,sin(now*1.8))
		if shots>=0 and t.shots>shots:
			touched=now
			var cut:Vector3=pivot.transform*jib.transform*slide.transform*wheel.position
			cut.y-=.153 if t.branch==1 else .391 if t.branch==0 else .339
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
	for i in mini(heads.size(),chairs.size()):
		var hand:Dictionary=chairs[i]
		var cycle:=clampf(hand.pulse*t.rate,0.,1.)
		var kick:=smoothstep(.59,.956,cycle)*(.78+.22*cos((1.-cycle)*TAU*5.))
		var load:=sin(cycle*PI)
		var target:float=-hand.yaw+(.101*sin(now*1.58+i) if hand.get("lock",-1)<0 and cycle==0. else 0.)
		heads[i].rotation.y=target if kick>.7 else lerp_angle(heads[i].rotation.y,target,1.-exp(-dt*21.))
		people[i].pose(kick,load,sin(now*3.+i))
		flashes[i].visible=cycle>.926 or (.766<cycle and cycle<.838)
		feeds[i].position.y=-.046*load
		tools[i].position.x=-.036*kick
		tools[i].rotation.z=.11*kick-.068*load
