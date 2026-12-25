extends RefCounted
## A drawing in the portrait renderer. No registration in the crew library.
const MeshKit=preload("res://src/quarry_mesh.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const Hands=preload("res://src/shift_hands.gd")
const C=Vector3(.04,0,-.035)
const BEARING=.576
const HUB=.754
const TRUNNION=.124
const AXIS=Vector3(.9486833,.3162278,0)
const RUBBER=Color("302e2c")
const STEEL=Color("777567")
const CAST=Color("456565")
const SHADE=Color("31423f")
const IRON=Color("464344")
const EDGE=Color("a89e88")
const BRASS=Color("b18a52")
const RUST=Color("814127")
const ENAMEL=Color("c37c3c")

static func flange(b,center:Vector3,axis:Vector3,radius:float):
	var d:=axis.normalized()
	b.pipe(center-d*.027,center+d*.027,radius,IRON,24)
	b.pipe(center,center+d*.019,radius+.005,EDGE,24)
	var radial:=d.cross(X if absf(d.x)<.8 else Y).normalized()
	for i in 10:
		var stud:=center+radial.rotated(d,TAU*i/10.)*radius*.85
		b.pipe(stud-d*.039,stud+d*.043,.015,BRASS if i%3 else RUST,6)

static func propose(host:Node,level:int,stage:int,branch:int)->Node3D:
	var post:=Node3D.new()
	host.add_child(post)
	post.rotation.y=preload("res://src/depots.gd").SETTING
	# Keep the actual operator, two levers, quadrant, walkboard and shield.
	# The retired head, tower and refit furniture never enter this study.
	Hands.attend(post,"standpipe",1,-1)
	var sill:=post.get_node("Watch").get_child(0)
	if level!=1:
		sill.get_meta(&"shield_face").free()
		Hands.badge(sill,"standpipe",level)
		Hands.training(sill,{})
	var fixed:=MeshKit.new()
	_inlet(fixed)
	_auxiliaries(fixed,stage,branch)
	var moving:=MeshKit.new()
	_monitor(moving,branch)
	var head:=moving.finish("Swivel")
	head.position=C+Y*BEARING
	var shell:=Node3D.new()
	shell.name="Pattern"
	post.add_child(shell)
	shell.add_child(fixed.finish("ThrustBlock"))
	shell.add_child(head)
	preload("res://src/district_finish.gd").dress(shell,"standpipe","",true)
	return post

static func turn(post:Node3D,yaw:float,t:float,now:float):
	post.get_node("Pattern/Swivel").rotation.y=yaw
	post.get_node("Watch").work({"cooldown":1.-t,"rate":1.},now)

static func _inlet(b):
	# A low concrete thrust block, through-bolted to the mounting shoes.
	var c:=C
	for i in [-1,0,1]:
		b.block(c+X*.315*i+Y*.086,Vector3(.31,.172,.9),.029,Color("91826b").darkened(.04*(1+i)))
	for sign_x:float in [-1.,1.]:
		var shoe:=c+X*.285*sign_x+Y*.19
		b.block(shoe,Vector3(.106,.074,.83),.012,IRON)
		for sign_z:float in [-1.,1.]:
			var foot:=shoe+Z*.326*sign_z
			b.pipe(foot,foot+Y*.065,.032,BRASS,6)
			b.beam(foot, c+Y*.44+X*sign_x*.13+Z*sign_z*.095,.05,.068,SHADE)
	b.pipe(c+Y*.18,c+Y*.265,.318,SHADE,28)
	flange(b,c+Y*.25,Y,.319)
	b.pipe(c+Y*.245,c+Y*.546,.206,CAST,28,.177)
	# Rising service main, elbow, valve and short flanged intake.
	var intake:=c+Y*.366
	var bend:=intake-X*.64
	b.pipe(bend-Y*.31,bend-Y*.105,.133,CAST,22)
	b.pipe(bend-Y*.308,bend-Y*.257,.17,IRON,20)
	b.pipe(bend-Y*.127,bend+X*.097,.143,CAST,20)
	b.pipe(bend+X*.054,intake,.138,CAST,22)
	flange(b,intake-X*.29,X,.187)
	var spindle:=intake-X*.49
	b.pipe(spindle,spindle+Y*.17,.064,IRON,14)
	b.pipe(spindle+Y*.16,spindle+Y*.247,.022,BRASS,10)
	var wheel:=spindle+Y*.241
	b.pipe(wheel-Y*.025,wheel+Y*.025,.045,IRON,12)
	for i in 24:
		var d:=X.rotated(Y,TAU*i/24.)*.157
		b.pipe(wheel+d,wheel+d.rotated(Y,TAU/24.),.017,Color("944834"),8)
		if i%6==0:b.pipe(wheel,wheel+d,.012,RUST,8)
	# Sight glass at the operator's elbow, with scale and pointer.
	var gauge:=c+Y*.401+Z*.244
	b.pipe(gauge-Z*.112,gauge,.057,BRASS,12)
	b.pipe(gauge-Z*.02,gauge+Z*.051,.101,IRON,22)
	b.pipe(gauge+Z*.05,gauge+Z*.056,.085,Color("ddcfaa"),22)
	for i in 9:
		var tick:=X.rotated(Z,4.02-i*.616)
		b.pipe(gauge+Z*.057+tick*.049,gauge+Z*.057+tick*.073,.004,IRON,5)
	b.pipe(gauge+Z*.06,gauge+Z*.06+Vector3(.044,.041,0),.006,RUST,6)
	# Pilot-operated slew. Two fixed hydraulic leads terminate under the
	# lever pivots. A direct tiller would pull the hand off the walkboard.
	flange(b,C+Y*.514,Y,.239)
	# Running clearance above the stationary race, below the rotating collar.
	b.pipe(C+Y*.533,C+Y*(BEARING-.001),.203,SHADE,24)
	var drive:=Vector3(-.158,.409,.13)
	b.block(drive,Vector3(.158,.175,.172),.024,IRON)
	for side:float in [-1.,1.]:
		var heel:=Vector3(-.161+.066*side,.208,.563)
		var port:=drive+X*.045*side+Z*.075
		b.pipe(port-Z*.02,port+Z*.041,.028,BRASS,8)
		var turn:=heel-Z*.108-Y*.028
		b.pipe(port+Z*.037,turn,.016,RUBBER,10)
		b.pipe(turn,heel,.016,RUBBER,10)
		b.pipe(heel-Z*.03,heel+Z*.028,.025,BRASS,8)

static func _monitor(b,branch:int):
	# Everything above the machined face of the swivel turns as one.
	b.pipe(Vector3.ZERO,Y*.077,.185,IRON,24)
	b.pipe(Y*.032,Y*.058,.188,ENAMEL,24)
	var joint:=Y*(HUB-BEARING)
	b.pipe(Y*.064,joint,.131,CAST,22)
	b.pipe(joint-X*.122,joint+AXIS*.285,.131,CAST,22)
	b.pipe(joint-Z*.15,joint+Z*.15,TRUNNION,SHADE,24)
	for s:float in [-1.,1.]:
		b.pipe(joint+Z*.143*s,joint+Z*.171*s,.095,IRON,22)
		b.pipe(joint+Z*.171*s,joint+Z*.183*s,.05,BRASS,8)
	flange(b,joint+AXIS*.273,AXIS,.146)
	var end:=1.49 if branch==0 else .686 if branch==1 else .846
	b.pipe(joint+AXIS*.302,joint+AXIS*end,.119,ENAMEL,28,.085 if branch==1 else .064)
	for t:float in [0.,.145,.894,1.]:
		var a:=joint+AXIS*lerpf(.327,end,t)
		b.pipe(a-AXIS*.016,a+AXIS*.016,lerpf(.134,.097 if branch==1 else .079,t),BRASS if t==0 else IRON,24)
	for i in 6:
		var lug:=Z.rotated(AXIS,TAU*i/6)*.122
		b.beam(joint+AXIS*.32+lug,joint+AXIS*.38+lug,.029,.033,BRASS)
	if branch==0:_stays(b,joint)
	if branch==1:
		_fan(b,joint+AXIS*end)
	else:
		var nose:=joint+AXIS*end
		b.pipe(nose-AXIS*.01,nose+AXIS*.09,.064,EDGE,22)
		b.pipe(nose+AXIS*.09,nose+AXIS*.093,.049,Color("151c1c"),22)

static func _stays(b,joint:Vector3):
	# Both tension rods turn with the head. A pin at each side of
	# the trunnion takes the load from the split collar near the tip.
	var lock:=joint+AXIS*1.242
	b.pipe(lock-AXIS*.058,lock+AXIS*.058,.102,IRON,22)
	b.pipe(lock-AXIS*.031,lock+AXIS*.031,.108,BRASS,22)
	for s:float in [-1.,1.]:
		var eye:=joint+Z*.228*s+AXIS*.08
		var lug:=lock+Z*.128*s-Y*.038
		b.beam(joint+Z*.105*s,eye,.077,.064,SHADE)
		b.beam(lock+Z*.058*s,lug,.061,.05,IRON)
		var yoke:=joint+Z*.245*s+AXIS*.547-Y*.076
		b.beam(joint+Z*.078*s+AXIS*.547,yoke,.038,.034,IRON)
		b.pipe(eye,yoke,.029,EDGE,10)
		b.pipe(yoke,lug,.029,EDGE,10)
		b.pipe(yoke.lerp(lug,.3),yoke.lerp(lug,.61),.041,SHADE,12)
		for pin:Vector3 in [eye,yoke,lug]:
			b.pipe(pin-Z*.046,pin+Z*.046,.042,IRON,10)
			b.pipe(pin+Z*s*.045,pin+Z*s*.055,.026,BRASS,6)

static func _fan(b,neck:Vector3):
	# A single flared wash shoe. A recessed slot between two folded lips
	# runs the full width, with short webs holding the opening apart.
	var up:=Z.cross(AXIS)
	var tip:=neck+AXIS*.416
	var wide:=.497
	for s:float in [-1.,1.]:
		var a:=neck+up*.065*s
		var d:=tip+up*.047*s
		var rim:=PackedVector3Array([a-Z*.073,a+Z*.073,d+Z*wide,d-Z*wide])
		if s>0:rim.reverse()
		b.cap(rim,ENAMEL if s>0 else RUST)
		b.beam(d-Z*wide,d+Z*wide,.037,.042,EDGE)
		var cheek:=neck+Z*.072*s
		var corner:=tip+Z*wide*s
		b.quad(cheek+up*.064*s,corner+up*.046*s,corner-up*.046*s,cheek-up*.064*s,IRON)
		b.pipe(cheek,corner,.028,SHADE,8)
		for fraction:float in [.36,.78]:
			var fin:=tip+Z*(wide*fraction*s)
			b.pipe(neck+Z*.052*s+up*.061,fin+up*.051,.015,BRASS,9)
			b.beam(fin-up*.047,fin+up*.047,.018,.031,IRON)
			b.pipe(fin+up*.063,fin+up*.075,.019,BRASS,6)
	b.beam(tip-AXIS*.038,tip-AXIS*.007,wide*2.,.092,Color("191d19"))

static func _auxiliaries(b,stage:int,branch:int):
	if stage<2:return
	# A guarded gauge manifold on an outrigger. The fascia faces the
	# operator. Its two test points sample either side of the valve.
	var tee:=Vector3(.833,.328,-.193)
	for side:float in [-1.,1.]:
		var rail:=tee-Y*.22+Z*.115*side
		b.beam(rail-X*.49,rail+X*.196,.077,.093,IRON)
		b.beam(rail-X*.174,tee+X*.079+Z*.115*side,.041,.043,SHADE)
	b.pipe(tee-Y*.22,tee,.077,SHADE,14)
	b.block(tee-Y*.026,Vector3(.522,.107,.27),.025,IRON)
	b.block(tee-Y*.002,Vector3(.53,.028,.274),.006,STEEL)
	var supply:=tee-X*.139
	var delivery:=tee+X*.139
	b.pipe(C+Y*.305,supply,.055,CAST,14)
	b.pipe(C+Y*.44,delivery-Z*.111,.031,BRASS,10)
	b.pipe(delivery-Z*.111,delivery,.031,BRASS,10)
	for side:float in [-1.,1.]:
		var tap:=tee+X*.139*side
		var dial:=tap+Y*.161
		b.pipe(tap-Y*.033,tap+Y*.063,.047,BRASS,8)
		b.pipe(tap,dial,.029,IRON,10)
		b.pipe(tap+Y*.049,tap+Y*.081,.044,BRASS,8)
		b.pipe(dial-Z*.069,dial+Z*.062,.128,SHADE,22)
		b.pipe(dial+Z*.049,dial+Z*.075,.117,BRASS,22)
		b.pipe(dial+Z*.075,dial+Z*.081,.098,Color("ddcfaa"),22)
		for i in 9:
			var tick:=X.rotated(Z,4.02-i*.616)
			b.pipe(dial+Z*.082+tick*.065,dial+Z*.082+tick*.088,.004,IRON,5)
		b.pipe(dial+Z*.086,dial+Z*.086+X.rotated(Z,.97+side*.56)*.079,.007,RUST,6)
		var lug:=tee+X*.286*side
		b.beam(lug-X*.044*side,lug+Y*.289,.045,.036,IRON)
		b.beam(lug+Y*.289,lug-X*.052*side+Y*.336,.048,.036,IRON)
	b.beam(tee+Y*.336-X*.245,tee+Y*.336+X*.245,.047,.041,STEEL)
	if stage<3:return
	_booster(b)
	if stage<6:return
	if branch==0:
		# A surge accumulator on two saddles returns through a second hose.
		var tank:=Vector3(-.081,.398,-.53)
		for s:float in [-1.,1.]:
			var saddle:=tank+X*s*.255
			b.beam(saddle-Y*.276-Z*.14,saddle-Y*.276+Z*.354,.137,.087,IRON)
			b.block(saddle-Y*.213,Vector3(.108,.16,.32),.02,SHADE)
			var cap:=tank+X*s*.402
			b.pipe(cap,cap+X*s*.077,.201,CAST,22,.136)
			b.pipe(cap+X*s*.077,cap+X*s*.11,.072,BRASS,12)
			b.pipe(saddle-X*.027,saddle+X*.027,.211,IRON,22)
			b.pipe(saddle,saddle+X*.011,.214,EDGE,22)
		b.pipe(tank-X*.402,tank+X*.402,.201,CAST,24)
		for s:float in [-1.,1.]:
			var outlet:=tank+X*.507*s
			var elbow:=outlet+X*.09*s+Z*.107
			b.pipe(outlet,elbow,.048,RUBBER,12)
			# The return meets the delivery pipe. The other end joins
			# the inlet elbow, just below the shut-off wheel.
			var port:Vector3=C-X*.64+Y*.366 if s<0 else (C+Y*.305).lerp(supply,.66)
			var coupling:=port.lerp(elbow,.45)
			b.pipe(elbow,coupling,.049,RUBBER,12)
			b.pipe(coupling,port,.057,BRASS,12)
	else:
		# Washdown recirculates through a cleanable bronze intake basket.
		var basket:=Vector3(.404,.35,-.538)
		b.beam(basket-X*.41-Y*.22,basket+X*.165-Y*.22,.31,.088,SHADE)
		b.pipe(basket-Y*.194,basket+Y*.229,.14,IRON,18,.17)
		for i in 12:
			var v:=X.rotated(Y,TAU*i/12)
			b.beam(basket-Y*.184+v*.143,basket+Y*.211+v*.176,.017,.018,EDGE)
		for j in 4:
			var band:=basket+Y*(j*.13-.174)
			b.pipe(band,band+Y*.021,.155+j*.008,BRASS,18)
		b.pipe(basket+Y*.218,basket+Y*.264,.184,CAST,20,.132)
		b.pipe(basket+Y*.264,basket+Y*.298,.037,BRASS,6)
		b.pipe(basket+Z*.101,tee,.058,CAST,14)
		b.pipe(basket-X*.121,C+Y*.313,.069,CAST,12)

static func _booster(b):
	# Outboard charge pump on two deep channels. A flanged suction
	# elbow at the back joins the riser, with the flywheel accessible.
	var pump:=Vector3(-.841,.352,.212)
	for side:float in [-1.,1.]:
		var foot:=pump+Z*.146*side-Y*.255
		b.beam(foot-X*.21,foot+X*.57,.109,.113,IRON)
		b.block(foot+Y*.069,Vector3(.348,.103,.112),.012,SHADE)
		for i:float in [-1.,1.]:
			var bolt:=foot+X*.15*i
			b.pipe(bolt+Y*.105,bolt+Y*.143,.023,BRASS,6)
	b.pipe(pump-Z*.205,pump+Z*.171,.209,CAST,22)
	var inlet:=pump-Z*.282
	b.pipe(inlet,pump-Z*.17,.095,SHADE,16)
	var bend:=C-X*.64+Y*.366
	b.pipe(inlet,bend,.091,CAST,18)
	flange(b,inlet.lerp(bend,.39),bend-inlet,.11)
	for j in 6:
		var rib:=pump-Z*.152+Z*.052*j
		b.pipe(rib,rib+Z*.017,.221,STEEL,22)
	var hub:=pump+Z*.235
	b.pipe(pump+Z*.156,hub+Z*.049,.063,IRON,14)
	b.pipe(hub+Z*.045,hub+Z*.061,.037,BRASS,6)
	for j in 24:
		var ray:=X.rotated(Z,TAU*j/24)*.209
		b.pipe(hub+ray,hub+ray.rotated(Z,TAU/24),.024,IRON,9)
		if j%4==0:b.beam(hub,hub+ray,.04,.029,BRASS)
	var outlet:=Vector3(-.369,.309,.286)
	var discharge:=pump+X*.189
	b.pipe(discharge,outlet,.055,CAST,14)
	flange(b,discharge.lerp(outlet,.45),outlet-discharge,.073)
	b.pipe(outlet,C+Y*.33-X*.15,.051,CAST,13)
