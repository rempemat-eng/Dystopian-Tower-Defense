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
	var length:=1.13 if branch==0 else .936
	b.pipe(joint+AXIS*.302,joint+AXIS*(length-.09),.119,ENAMEL,28,.064)
	for t:float in [0.,.145,.894,1.]:
		var a:=joint+AXIS*lerpf(.327,length-.09,t)
		b.pipe(a-AXIS*.016,a+AXIS*.016,lerpf(.134,.079,t),BRASS if t==0 else IRON,24)
	for i in 6:
		var lug:=Z.rotated(AXIS,TAU*i/6)*.122
		b.beam(joint+AXIS*.32+lug,joint+AXIS*.38+lug,.029,.033,BRASS)
	if branch==0:
		var lock:=joint+AXIS*.731
		b.pipe(lock,lock+AXIS*.088,.111,IRON,18)
		b.pipe(lock+AXIS*.018,lock+AXIS*.062,.115,BRASS,18)
	if branch==1:
		# A fan shoe spreads the one outlet into a flat wash.
		var mouth:=joint+AXIS*length
		b.beam(mouth-AXIS*.117,mouth+AXIS*.08,.298,.112,IRON)
		for s:float in [-1.,1.]:
			b.beam(mouth+Z*.139*s-AXIS*.14,mouth+Z*.139*s+AXIS*.085,.028,.136,ENAMEL)
		b.beam(mouth+AXIS*.081,mouth+AXIS*.087,.242,.045,Color("161d1b"))
	else:
		b.pipe(joint+AXIS*(length-.1),joint+AXIS*length,.064,EDGE,22)
		b.pipe(joint+AXIS*length,joint+AXIS*(length+.003),.049,Color("151c1c"),22)

static func _auxiliaries(b,stage:int,branch:int):
	if stage<2:return
	# Test manifold with two live gauges, below the sweep of the nozzle.
	var tee:=Vector3(.568,.332,.116)
	b.beam(C+X*.23+Y*.107,tee-Y*.225,.195,.079,IRON)
	b.pipe(tee-Y*.23,tee,.054,SHADE)
	b.beam(tee-X*.17,tee+X*.17,.111,.075,IRON)
	# Two isolated ports. The inner one takes pressure below the valve,
	# the outer one reads the delivery side above it.
	var supply:=tee-X*.121
	var delivery:=tee+X*.121
	b.pipe(C+Y*.305,supply,.055,CAST,14)
	b.pipe(C+Y*.44,delivery-Z*.161,.031,BRASS,10)
	b.pipe(delivery-Z*.161,delivery,.031,BRASS,10)
	for side:float in [-1.,1.]:
		var end:=tee+X*.121*side
		var dial:=end+Y*(.188+.038*side)
		b.pipe(end-Y*.033,end+Y*.063,.047,BRASS,8)
		b.pipe(end,dial,.029,IRON,10)
		b.pipe(end+Y*.049,end+Y*.081,.044,BRASS,8)
		b.pipe(dial-Z*.041,dial+Z*.031,.107,IRON,18)
		b.pipe(dial+Z*.023,dial+Z*.041,.098,BRASS,18)
		b.pipe(dial+Z*.041,dial+Z*.046,.084,Color("ddcfaa"),18)
		for i in 9:
			var tick:=X.rotated(Z,4.02-i*.616)
			b.pipe(dial+Z*.047+tick*.05,dial+Z*.047+tick*.072,.004,IRON,5)
		b.pipe(dial+Z*.051,dial+Z*.051+X.rotated(Z,.97+side*.56)*.066,.006,RUST,6)
	if stage<3:return
	# Finned charge pump on the service side. The cantilever keys into
	# the thrust block, with the pulley outside for maintenance.
	var motor:=Vector3(-.635,.319,.281)
	for side:float in [-1.,1.]:
		var foot:=motor+Z*.118*side-Y*.205
		b.beam(foot-X*.171,foot+X*.381,.102,.074,IRON)
		b.block(foot,Vector3(.28,.107,.097),.012,SHADE)
	b.pipe(motor-Z*.153,motor+Z*.151,.165,CAST,20)
	b.pipe(motor-Z*.29,motor-Z*.095,.081,SHADE,16)
	for j in 5:
		var rib:=motor-Z*.091+Z*.047*j
		b.pipe(rib,rib+Z*.017,.18,STEEL,18)
	var hub:=motor+Z*.194
	b.pipe(motor+Z*.106,hub+Z*.06,.052,BRASS,10)
	for j in 20:
		var ray:=X.rotated(Z,TAU*j/20)*.171
		b.pipe(hub+ray,hub+ray.rotated(Z,TAU/20.),.022,IRON,8)
		if j%4==0:b.beam(hub,hub+ray,.036,.027,BRASS)
	b.pipe(motor+X*.114,Vector3(-.37,.245,.281),.051,IRON,10)
	b.pipe(Vector3(-.37,.245,.281),C+Y*.33-X*.15,.051,CAST,10)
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
			b.pipe(elbow,Vector3(outlet.x,.341,-.036),.049,RUBBER,12)
			b.pipe(Vector3(outlet.x,.341,-.036),Vector3(outlet.x,.341,.09),.057,BRASS,12)
	else:
		# Washdown recirculates through a cleanable bronze intake basket.
		var basket:=Vector3(.456,.35,-.397)
		b.beam(basket-X*.41-Y*.22,basket+X*.165-Y*.22,.222,.088,SHADE)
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
