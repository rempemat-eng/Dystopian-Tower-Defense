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
var tools:=[]
var pivot:Node3D
var jib:Node3D
var slide:Node3D
var wheel:Node3D
var saw:bool
var extension:MeshInstance3D
var revision:int

func _init(job:String,level:int,branch:int):
	revision=level
	saw=job=="blade"
	name="StoneSaw" if saw else "Gallery"
	var b:=Batch.new()
	if saw:_saw(b,branch)
	else:_gallery(b,branch)
	Hands.piece(self,b,job+"Yard"+str(level)+str(branch))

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
	pivot=_new(self,Y*.325)
	var bed:=Batch.new()
	bed.block(Vector3(.01,.054,0),Vector3(1.032,.124,.956),.042,UNION)
	for k in [-1.,1.]:
		bed.beam(Vector3(.341,.104,.181*k),Vector3(0,.602,.181*k),.109,.105,FERRO)
		bed.beam(Vector3(-.343,.105,.181*k),Vector3(0,.602,.181*k),.103,.113,FERRO)
		bed.pipe(Vector3(.11,.107,.415*k),Vector3(.11,.523,.415*k),.017,SIGNAL)
	bed.pipe(Vector3(0,.58,-.242),Vector3(0,.58,.242),.104,BRICK,14)
	bed.block(Vector3(-.147,.157,.363),Vector3(.314,.134,.23),.032,OIL)
	bed.block(Vector3(-.1,.224,-.391),Vector3(.66,.284,.256),.049,BRICK)
	for i in 6:bed.block(Vector3(-.321+.069*i,.274,-.526),Vector3(.038,.139,.013),.003,OIL)
	Hands.piece(pivot,bed,"Turntable")
	var hand:=Hands.new()
	pivot.add_child(hand)
	hand.task="blade"
	hand.person(hand,Vector3(-.145,.073,.379))
	people.append(hand)
	jib=_new(pivot,Y*.58)
	var arm:=Batch.new()
	arm.block(Vector3(-.452,.024,0),Vector3(.433,.329,.485),.049,OIL)
	for n in 4:arm.block(Vector3(-.571+n*.079,.025,.244),Vector3(.042,.291,.017),.004,PLATE)
	arm.beam(-X*.289,X*.72,.161,.176,SIGNAL)
	arm.pipe(Y*.113,X*.531+Y*.11,.053,FERRO)
	arm.pipe(Vector3(.059,.11,0),Vector3(-.168,.186,0),.031,OIL)
	Hands.piece(jib,arm,"Ballast")
	var shaft:=Batch.new()
	shaft.beam(Vector3.ZERO,X,.102,.122,FERRO)
	shaft.beam(Y*.067,Y*.067+X,.028,.043,PLATE)
	extension=Hands.piece(jib,shaft,"SawSlide")
	slide=_new(jib,X*.92)
	var guard:=Batch.new()
	guard.pipe(-Z*.222,Z*.222,.099,OIL,12)
	var long_bar:=side==1
	var twins:=2 if side==0 else 1
	if long_bar:
		guard.block(X*.154,Vector3(.996,.317,.14),.065,BOOT_INK)
		guard.block(X*.154,Vector3(.951,.207,.167),.051,SIGNAL)
		for i in 13:guard.block(Vector3(-.259+i*.069,-.169,0),Vector3(.036,.043,.129),.006,PLATE)
	else:
		for i in 9:
			var angle:float=.24+i*.311
			var centre:=Vector3(cos(angle),sin(angle),0.)*.384
			guard.beam(centre,Vector3(cos(angle+.314),sin(angle+.314),0.)*.384,.093,.359 if twins==2 else .149,BRICK if i<6 else SIGNAL)
	Hands.piece(slide,guard,"Guard"+str(side))
	wheel=_new(slide,X*.508 if long_bar else Vector3.ZERO)
	var disc:=Batch.new()
	for k in twins:
		var p:=Z*(.103 if k else -.103) if twins==2 else Vector3.ZERO
		var radius:=.164 if long_bar else .355
		disc.pipe(p-Z*.031,p+Z*.031,radius,PLATE,32)
		disc.pipe(p-Z*.048,p+Z*.048,radius*.657,FERRO,24)
		disc.pipe(p-Z*.067,p+Z*.067,radius*.257,SIGNAL,12)
		for i in 24:
			var ray:=Vector3(cos(TAU*i/24),sin(TAU*i/24),0)
			var tangent:=Vector3(-ray.y,ray.x,0)
			disc.beam(p+ray*(radius-.023),p+ray*(radius+.021)+tangent*.031,.047,.041,CHALK)
			if i%4==0:disc.pipe(p+ray*radius*.44-Z*.058,p+ray*radius*.44+Z*.058,.029,OIL)
	Hands.piece(wheel,disc,"Disc"+str(side))
	jib.rotation.z=.328

const BOOT_INK=Color("24262a")
func _gallery(b,side:int):
	var n:int=Watch.terms("nest",revision,side).hands
	var steep:=side==1
	for i in 4:
		var phi:=TAU*i/4.+.7854
		var p:=Vector3(cos(phi)*.742,0,sin(phi)*.742)
		b.block(p+Y*.058,Vector3(.246,.144,.252),.017,FERRO)
		b.beam(p,p+Y*.703,.144,.152,WOOD)
		var neighbour:=p.rotated(Y,PI*.5)
		b.beam(p+Y*.152,neighbour+Y*.61,.074,.075,PINE)
		b.beam(p+Y*.604,neighbour+Y*.604,.103,.109,WOOD)
	for k in 10:
		b.block(Vector3(.156*k-.705,.662,0.),Vector3(.15,.093,1.574-.018*abs(k-4)),.012,WOOD if k%3 else PINE)
	for i in 4:
		var a:=TAU*i*.25
		for j in 5:
			if j in [1,2] and i==2:continue
			for h in 2:
				var p:Vector3=Vector3(.731,.786+h*.092,-.607+j*.293+.035*h).rotated(Y,a)
				b.block(p,Vector3(.177,.127,.295),.046,[PLATE,Color("826d4d"),Color("b49970")][(i+h+j)%3],a+.043*sin(j*8.2))
	for x in [-1.,1.]:b.beam(Vector3(-.902,0,.14+x*.134),Vector3(-.686,.866,.14+x*.134),.038,.041,PLATE)
	for i in 6:
		var p:=Vector3(-.869+.036*i,.094+.134*i,.14)
		b.pipe(p-Z*.154,p+Z*.154,.022,PINE)
	b.block(Vector3(0,.815,0),Vector3(.466,.204,.391),.031,UNION)
	for h in [-1.,1.]:b.block(Vector3(.137*h,.934,0),Vector3(.037,.023,.39),.004,FERRO)
	if steep:
		for x in [-1.,1.]:
			b.beam(Vector3(.599*x,.71,-.663),Vector3(.599*x,1.533,-.663),.051,.056,OIL)
		for i in 10:b.block(Vector3(-.577+.128*i,1.549,-.654),Vector3(.122,.033,.471),.011,UNION if i%2 else Color("356465"))
		if revision==3:
			b.block(Vector3(0,1.439,-.458),Vector3(1.259,.17,.044),.019,BRICK)
			for i in 5:b.block(Vector3(.094*i-.181,1.44,-.427),Vector3(.046,.106,.026),.007,CHALK)
	if n==5:
		b.pipe(Y*.913,Y*1.674,.024,OIL)
		b.pipe(Y*1.648,Y*1.703,.122,BRICK,10)
		b.pipe(Y*1.7,Y*1.813,.185,BRASS_INK,12,.055)
	for k in n:
		var stand:=_new(self,Watch.seat(k,n))
		stand.rotation.y=-TAU*k/n-.236
		heads.append(stand)
		var hand:=Hands.new()
		stand.add_child(hand)
		hand.task="nest"
		hand.person(hand,-X*.076)
		people.append(hand)
		var stool:=Batch.new()
		stool.pipe(Vector3.ZERO,Y*.152,.047,FERRO)
		stool.block(Y*.159,Vector3(.229,.083,.184),.017,OIL)
		stool.beam(X*.131,X*.19+Y*.356,.037,.042,FERRO)
		Hands.piece(stand,stool,"GallerySeat")
		var tool:=_new(stand,Y*.397)
		tools.append(tool)
		var kit:=Batch.new()
		kit.block(Vector3(.142,0,0),Vector3(.283,.092,.094),.013,OIL)
		kit.pipe(X*.255,X*(.504 if steep else .428),.028 if steep else .017,FERRO)
		kit.block(Vector3(.182,-.068,.058),Vector3(.086,.097,.061),.009,UNION)
		if steep:kit.block(Vector3(.222,-.038,-.008),Vector3(.04,.181,.278),.017,FERRO)
		Hands.piece(tool,kit,"Rail"+str(steep))
		var hot:=Batch.new()
		hot.pipe(Vector3.ZERO,X*.165,.054,Color("ffdb81"),7,.006)
		var flare:=Hands.piece(tool,hot,"Flash")
		flare.position=X*(.504 if steep else .428)
		flare.hide()
		flashes.append(flare)

const BRASS_INK=Color("c88e42")
func act(t:Dictionary,dt:float,now:float):
	if saw:
		pivot.rotation.y=-t.angle
		var span:float=t.get("wind_span",t.wind)
		var wind:=clampf(1.-t.get("drop",0.)/span,0.,1.) if t.lock>=0 else 0.
		var lift:=1.-smoothstep(.017,.353,maxf(0.,maxf(.31,1./t.rate-span)-t.cooldown)) if t.cooldown>0. else 0.
		var strike:=maxf(lift,smoothstep(.55,.99,wind))
		var slide_out:=maxf(lift,smoothstep(0.,.66,wind))
		jib.rotation.z=.328+.098*sin(wind*PI)-.414*strike
		slide.position.x=lerpf(.92,maxf(.94,t.get("throw",.92)-(.473 if t.branch==1 else 0.)),slide_out)
		extension.scale.x=slide.position.x
		wheel.rotation.z-=dt*(23.*wind+18.*lift)
		people[0].pose(strike,wind,sin(now*1.8))
		return
	var chairs:Array=t.get("chairs",[])
	for i in mini(heads.size(),chairs.size()):
		var hand:Dictionary=chairs[i]
		var cycle:=clampf(hand.pulse*t.rate,0.,1.)
		var kick:=smoothstep(.64,.991,cycle)
		var load:=sin(cycle*PI)
		var target:float=-hand.yaw
		heads[i].rotation.y=target if kick>.7 else lerp_angle(heads[i].rotation.y,target,1.-exp(-dt*21.))
		people[i].pose(kick,load,sin(now*3.+i))
		flashes[i].visible=cycle>.874
		tools[i].position.x=-.058*kick
		tools[i].rotation.z=.124*kick-.115*load
