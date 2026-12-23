extends RefCounted
## A drawing in the portrait renderer. No registration in the crew library.
const MeshKit=preload("res://src/quarry_mesh.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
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

static func propose(post:Node3D):
	for key in ["Plinth","Head","Fittings"]:
		if post.has_node(key):post.get_node(key).hide()
	var model:=Node3D.new()
	post.add_child(model)
	model.rotation.y=post.get_node("Plinth").rotation.y
	var b:=MeshKit.new()
	# A low concrete thrust block, through-bolted to the mounting shoes.
	var c:=Vector3(.04,0,-.035)
	for i in [-1,0,1]:
		b.block(c+X*.315*i+Y*.107,Vector3(.31,.131,.9),.029,Color("91826b").darkened(.04*(1+i)))
	for sign_x:float in [-1.,1.]:
		var shoe:=c+X*.285*sign_x+Y*.19
		b.block(shoe,Vector3(.106,.074,.83),.012,IRON)
		for sign_z:float in [-1.,1.]:
			var foot:=shoe+Z*.326*sign_z
			b.pipe(foot,foot+Y*.065,.032,BRASS,6)
			b.beam(foot, c+Y*.44+X*sign_x*.13+Z*sign_z*.095,.05,.068,SHADE)
	b.pipe(c+Y*.18,c+Y*.265,.318,SHADE,28)
	flange(b,c+Y*.25,Y,.319)
	b.pipe(c+Y*.245,c+Y*.8,.206,CAST,28,.177)
	# Rising service main, elbow, valve and short flanged intake.
	var intake:=c+Y*.477
	var bend:=intake-X*.64
	b.pipe(bend-Y*.405,bend-Y*.105,.133,CAST,22)
	b.pipe(bend-Y*.403,bend-Y*.345,.17,IRON,20)
	b.pipe(bend-Y*.127,bend+X*.097,.143,CAST,20)
	b.pipe(bend+X*.054,intake,.138,CAST,22)
	flange(b,intake-X*.29,X,.187)
	var spindle:=intake-X*.49
	b.pipe(spindle,spindle+Y*.219,.064,IRON,14)
	b.pipe(spindle+Y*.215,spindle+Y*.329,.022,BRASS,10)
	var wheel:=spindle+Y*.323
	b.pipe(wheel-Y*.025,wheel+Y*.025,.045,IRON,12)
	for i in 24:
		var d:=X.rotated(Y,TAU*i/24.)*.157
		b.pipe(wheel+d,wheel+d.rotated(Y,TAU/24.),.017,Color("944834"),8)
		if i%6==0:b.pipe(wheel,wheel+d,.012,RUST,8)
	# Sight glass at the operator's elbow, with scale and pointer.
	var gauge:=c+Y*.567+Z*.244
	b.pipe(gauge-Z*.112,gauge,.057,BRASS,12)
	b.pipe(gauge-Z*.02,gauge+Z*.051,.101,IRON,22)
	b.pipe(gauge+Z*.05,gauge+Z*.056,.085,Color("ddcfaa"),22)
	for i in 9:
		var tick:=X.rotated(Z,4.02-i*.616)
		b.pipe(gauge+Z*.057+tick*.049,gauge+Z*.057+tick*.073,.004,IRON,5)
	b.pipe(gauge+Z*.06,gauge+Z*.06+Vector3(.044,.041,0),.006,RUST,6)
	# Swivelling cast elbow and trunnion. One long, stepped monitor tip.
	flange(b,c+Y*.738,Y,.255)
	b.pipe(c+Y*.75,c+Y*.927,.149,SHADE,24)
	b.pipe(c+Y*.784,c+Y*.86,.156,ENAMEL,24)
	var axis:=Vector3(1,.27,.105).normalized()
	var joint:=c+Y*1.083
	b.pipe(c+Y*.904,joint-X*.033,.138,CAST,22)
	b.pipe(joint-X*.122,joint+axis*.334,.142,CAST,22)
	b.pipe(joint-Z*.177,joint+Z*.177,.139,SHADE,24)
	for i in [-1.,1.]:
		b.pipe(joint+Z*.17*i,joint+Z*.20*i,.112,IRON,22)
		b.pipe(joint+Z*.20*i,joint+Z*.213*i,.055,BRASS,8)
	flange(b,joint+axis*.298,axis,.178)
	b.pipe(joint+axis*.32,joint+axis*.882,.129,ENAMEL,28,.067)
	for at:float in [.36,.43,.812,.879]:
		var r:=.148-at*.079
		b.pipe(joint+axis*(at-.016),joint+axis*(at+.016),r+.014,BRASS if at<.4 else IRON,24)
	b.pipe(joint+axis*.89,joint+axis*.995,.068,EDGE,22)
	b.pipe(joint+axis*.994,joint+axis*.998,.051,Color("151c1c"),22)
	for i in 6:
		var lug:=Y.rotated(axis,TAU*i/6)*.137
		b.beam(joint+axis*.343+lug,joint+axis*.417+lug,.033,.035,BRASS)
	# Steel tiller returns to the hand on the existing walkboard.
	b.pipe(joint+Z*.141,joint-X*.259+Z*.223,.022,IRON,10)
	b.pipe(joint-X*.259+Z*.223,Vector3(-.245,.563,.58),.021,IRON,10)
	b.pipe(Vector3(-.245,.563,.58),Vector3(-.077,.563,.58),.014,Color("40362e"),10)
	model.add_child(b.finish("Monitor"))
	preload("res://src/district_finish.gd").dress(model,"standpipe","",true)
