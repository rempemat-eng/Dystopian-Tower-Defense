extends Node3D
## The intake, louvred motor hall, sluice and harbour light are separate
## silhouettes. Steelwork and spill light are baked into the deck batches.
const Batch:=preload("res://src/fieldworks.gd")
const Survey:=preload("res://src/road_survey.gd")
const Yard:=preload("res://src/yard_steel.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const INK:=Color("1a292e")
const BLACK:=Color("1e2422")
const STEEL:=Color("586d6c")
const BLUE:=Color("374f5b")
const TEAL:=Color("386e65")
const RED:=Color("a0583c")
const OXIDE:=Color("774232")
const HARD:=Color("a2ab94")
const CREAM:=Color("d4cba9")
const AMBER:=Color("dba143")
const BULB:=Color("efcf8a")
const MINT:=Color("7cd2bd")
var b:Batch
var glow:Batch
var impellers:Array[Node3D]=[]
var lamps:Array[Node3D]=[]
var drums:Array[Node3D]=[]
var sluice:Node3D
var receiver:MeshInstance3D
var aperture:=0.

func receive_order(level:float,dispatched:bool):
	aperture=clampf(level,0.,1.)
	receiver.visible=dispatched

func build(surface:Batch,lighting:Batch,anchors:Dictionary):
	b=surface
	glow=lighting
	_intake(anchors.intake)
	_hall(anchors.hall)
	_gate(anchors.gate)
	_beacon(anchors.beacon)
	_feed(anchors.manifold,anchors.outfall)
	_lock(anchors.penstock)
	_accumulator(anchors.tanks)
	_keeper_feed(anchors.beacon)
	b.fence(Vector3(-25.376,-.046,-.309),Vector3(-21.149,-.063,-.243),4)
	b.lead(anchors.gate+Y*2.601-X*1.182-Z*.77,anchors.gate+Y*2.641+X*1.145-Z*.77,.411)
	_hall_feed(anchors.hall,anchors.intake)
	b.fence(Vector3(17.92,-.067,-6.242),Vector3(20.21,-.086,-6.241),3)
	_harbour_lamp(Vector3(-8.45,0,-16.29))
	_harbour_lamp(Vector3(21.96,0,13.07))
	_depot(anchors.depot)
	b=null
	glow=null

# P04 and the intake share a feed beneath the third service drive.
# The intake tee sits north of the bend, clear of the whole turning apron.
func _hall_feed(hall:Vector3,intake:Vector3):
	var tee:=intake-X*1.191-Z*2.415+Y*.806
	var port:=Vector3(hall.x+1.826,.481,tee.z)
	var left:=port+X*.959
	var right:=tee-X*.621
	var join:=left.lerp(right,.5)
	join.y=-.419
	b.supply(port,left,.133,-.07)
	main(b,right,tee,.133,TEAL)
	for elbow:Vector3 in [left,right]:
		var foot:=Vector3(elbow.x,join.y,elbow.z)
		b.pipe(elbow+Y*.077,foot-Y*.061,.144,TEAL,12)
		b.pipe(foot,join,.133,STEEL,12)
		b.pipe(elbow-Y*.168,elbow-Y*.111,.168,OXIDE,12)
		b.pipe(elbow-Y*.134,elbow-Y*.119,.172,HARD,12)
	# Both ends terminate below separate service caps. Leave the tyre
	# tracks and the entire paved run unbroken between the access pits.
	for elbow:Vector3 in [left,right]:
		var cover:=Vector3(elbow.x,.012,elbow.z)
		b.block(cover-Y*.036,Vector3(.484,.088,.482),.073,INK)
		b.pipe(cover-Y*.014,cover+Y*.033,.194,STEEL,16)
		for j in 6:
			var lug:=cover+X.rotated(Y,j*PI/3.)*.171
			b.pipe(lug+Y*.033,lug+Y*.055,.014,OXIDE,6)

func _keeper_feed(beacon:Vector3):
	# The cable follows the quay, tucked behind the open valve gallery.
	var taps:=b.feed([Vector3(-26.76,0,-4.355),Vector3(-26.85,0,.346),Vector3(-26.68,0,3.238)],-X)
	var kiosk:Vector3=beacon-X*1.306+Z*.674
	b.lead(taps[-1],b.service_eye(kiosk+Y*.965,kiosk+Y*1.486),.174)

# Settled sheet-metal covers on drained concrete, with lifting slots.
func _wall(p:Vector3,w:float,d:float):
	b.block(p,Vector3(w+.21,.199,d+.21),.146,INK)
	b.block(p+Y*.147,Vector3(w,.151,d),.128,STEEL)
	var lip:=p+Y*.229+Z*(d*.5-.184)
	Yard._face(b,lip,X*(w*.5-.16),Z*.126,BLUE)
	for j in 4:
		var slot:=lip+X*(j-1.5)*(w-.64)*.25
		Yard._face(b,slot+Y*.006,X*(w-.73)*.117,Z*.079,INK)
		for k in 7:
			var crossbar:=slot+Y*.011+X*(k-3)*(w-.73)*.032
			Yard._face(b,crossbar,X*.014,Z*.08,STEEL)
	for side in [-1.,1.]:
		var corner:Vector3=lip+X*(w*.5-.189)*side
		for j in 3:
			var at:Vector3=corner-X*side*.166*j+Y*.018
			b.line(at-Z*.097,at+Z*.097-X*.066,.079,AMBER)
		for j in 8:
			var root:=corner-Z*(d-.41)*(j+.22)/8.
			b.triangle(root,root-X*.126,root-Z*(.05+.23*absf(sin(j*21.4))),OXIDE)

func _ladder(p:Vector3,rungs:int,stand:=.233,angle:=0.):
	var first:=b.verts.size()
	var h:=(rungs+1)*.207
	var count:=ceili(h/.136)
	for side in [-1.,1.]:
		var at:Vector3=p+X*.142*side
		Yard._wire(b,[at,at+Y*h,at+Y*(h+.086)-Z*.09,at+Y*(h+.086)-Z*.209],.036,AMBER)
		for j in 3:
			# The top shoe bears on the wall, below the tapered roof.
			var foot:=at+Y*h*(.103+.248*j)
			Yard._strut(b,foot,foot-Z*stand,.046,BLACK)
	for i in count:
		var q:=p+Y*h*(i+.5)/count
		Yard._strut(b,q-X*.139,q+X*.139,.029,HARD)
	# Square the rungs to a curved vessel. Merely moving a straight
	# ladder sideways sinks one stringer through the tank.
	if angle!=0.:
		var turn:=Basis(Y,angle)
		for j in range(first,b.verts.size()):
			b.verts[j]=p+turn*(b.verts[j]-p)
			b.normals[j]=turn*b.normals[j]

# Split-drop enamel plant plates are bolted to the structures.
func _plate(p:Vector3,id:String,w:=.478):
	Yard.plant_plate(b,p,id,BLUE,w*.45)
	for side:float in [-1.,1.]:
		var tab:=p+X*.139*side
		Yard._strut(b,tab-Z*.022,tab-Z*.097,.027,INK)

static func rail(batch:Batch,a:Vector3,z:Vector3):
	var bays:=ceili(a.distance_to(z)/.654)
	for i in bays+1:
		var q:=a.lerp(z,i/float(bays))
		Yard._strut(batch,q,q+Y*.358,.034,INK)
	Yard._strut(batch,a+Y*.358,z+Y*.358,.037,AMBER)
	Yard._strut(batch,a+Y*.166,z+Y*.166,.023,STEEL)

func _light(p:Vector3):
	b.block(p,Vector3(.356,.23,.294),.048,INK)
	glow.box(p+Z*.151,Vector3(.254,.146,.038),BULB)
	glow.pool(p+Z*.203,Vector2(.572,.59),Color(AMBER,.417))
	var low:=Vector3(p.x,.024,p.z+.51)
	glow.pool(low,Vector2(.87,1.21),Color(AMBER,.316))
	for j in 7:
		var at:=low+Z*j*.127-X*.241*cos(j*4.4)+Y*.003*j
		glow.line(at,at+X*(.22+.106*sin(j*1.98)),.058,Color(BULB,.27))

# Bolted split couplers and replacement sleeves follow the pipe axis.
static func main(batch:Batch,a:Vector3,z:Vector3,r:float,c:Color):
	var axis:=a.direction_to(z)
	var up:=Y if absf(axis.y)<.9 else Z
	var span:=a.distance_to(z)
	var n:=12 if r>.23 else 8
	Yard._turn(batch,a,axis,[[0,r],[span,r]],[c],n)
	Yard._disk(batch,a,-axis,r,c,n)
	var lengths:=ceili(span/1.58)
	for i in lengths:
		var p:=a.lerp(z,(i+.31+.085*cos(i*31.4+a.x))/lengths)
		Yard._turn(batch,p,axis,[[-.083,r],[-.069,r*1.19],[-.028,r*1.19],
			[.018,r*1.19],[.062,r*1.19],[.073,r]],[OXIDE,STEEL,INK,HARD,BLACK],n,false)
		if r>.2:
			for j in 6:
				var bolt:=p+up.rotated(axis,j*TAU/6.)*r*1.149
				Yard._strut(batch,bolt-axis*.096,bolt+axis*.091,.041,BLACK)
		if span>1.1:
			var seam:=p+up*(r+.006)
			batch.triangle(seam+axis*.064,seam+axis*.54,seam+axis*.078+up.cross(axis)*.066,OXIDE)
			if i==lengths-1:
				Yard._turn(batch,p,axis,[[.189,r*1.027],[.347,r*1.027]],[TEAL],n,false)

# A pitched sheet rolls back from its leading edge. Sweep increases at
# the tip, camber peaks halfway out. The lip, heel, return and thickness
# are all modelled in shaft coordinates and turn as one with the rotor.
static func _vane(t:float,u:float,angle:float)->Vector3:
	var heel:=.158+.574*t-.023*u*t*t
	var sweep:=angle+.25*t*t+u*(.62-.316*t)
	var lift:=.061-.117*u+.047*t+.036*sin(PI*u)*sin(PI*t)
	return X.rotated(Z,sweep)*heel+Z*lift

static func _blade(fly:Batch,angle:float,coat:Color):
	var cuts:=[0.,.086,.49,.92,1.]
	var sheet:=Z*.017
	for i in 6:
		var t:=i/6.
		for j in 4:
			var start:=_vane(t,cuts[j],angle)
			var end:=_vane(t+1./6.,cuts[j],angle)
			var heel:=_vane(t,cuts[j+1],angle)
			var toe:=_vane(t+1./6.,cuts[j+1],angle)
			var paint:Color=[HARD,coat,coat.darkened(.118),OXIDE][j]
			if i==5 and j>0:paint=paint.lerp(STEEL,.43)
			fly.quad(start,heel,toe,end,paint)
			fly.quad(start-sheet,end-sheet,toe-sheet,heel-sheet,INK)
			if not j:fly.quad(start,end,end-sheet,start-sheet,STEEL)
			if j==3:fly.quad(heel,heel-sheet,toe-sheet,toe,BLACK)
			if i==5:fly.quad(end,toe,toe-sheet,end-sheet,STEEL)
			if j==1 and i in [2,4]:
				var scuff:=Z*.003
				fly.triangle(start+scuff,start.lerp(heel,.285)+scuff,end+scuff,HARD)

func _impeller(p:Vector3,r:float):
	var axis:=Survey.FACE
	var up:=Survey.RISE
	# Recessed iron bell, gasket, face flange and intake throat.
	Yard._turn(b,p,axis,[[-.439,r*.938],[-.077,r*1.024],[.047,r*1.02],[.084,r*.984],
		[.084,r*.96],[.108,r*.957],[.108,r*.874],[.137,r*.868],[.185,r*.842],
		[.195,r*.792],[.175,r*.763],[.096,r*.762]],
		[INK,RED,STEEL,INK,OXIDE,RED,BLACK,TEAL,HARD,STEEL,INK,Color("101817")],48)
	for j in 16:
		var radial:=X.rotated(axis,TAU*j/16.)
		var q:=p+radial*r*.914
		b.pipe(q+axis*.1,q+axis*.122,.042,INK,12)
		b.pipe(q+axis*.122,q+axis*.149,.027,HARD if j%7 else OXIDE,6)
		var wear:=q+axis*.11
		b.triangle(wear,wear+radial*.024,wear+radial.cross(axis)*(.061+.037*sin(j*72.)),OXIDE)
	# A dished guard sits on six feet. Keep the working faces visible
	# through light wire. The centre bearing cap clears the inner hoop.
	for j in 6:
		var radial:=X.rotated(axis,TAU*(j+.43)/6.)
		var foot:=p+axis*.14+radial*.979
		var knee:=p+axis*.382+radial*.843
		var eye:=p+axis*.411+radial*.333
		Yard._wire(b,[foot,knee,eye],.024,STEEL)
	for k in 3:
		var radius:float=[.34,.591,.837][k]
		var height:=.411-(radius-.333)*.029/.51
		var lip:=.012 if not k else .007
		Yard._turn(b,p,axis,[[height-lip,radius],[height,radius+lip],[height+lip,radius],[height,radius-lip],[height-lip,radius]],
			[INK,STEEL,BLACK,INK],48,false)
	var fly:=Batch.new()
	for j in 7:_blade(fly,j*TAU/7.,Color("668982") if j!=3 else Color("9f7655"))
	Yard._turn(fly,Vector3.ZERO,Z,[[-.076,.222],[.115,.221],[.125,.194],[.138,.173],
		[.146,.116],[.174,.106],[.198,.067]],[BLUE,STEEL,RED,OXIDE,INK,HARD,STEEL],24)
	for j in 7:
		var lug:=X.rotated(Z,TAU*(j+.34)/7.)*.146
		fly.pipe(lug+Z*.137,lug+Z*.158,.019,BLACK,6)
		fly.pipe(lug+Z*.154,lug+Z*.168,.011,HARD,6)
	# A worn inspection mark crosses the cap so the shaft motion is
	# legible between the fixed mesh and the blade roots.
	fly.beam(Vector3(.0,.0,.201),Vector3(.054,.0,.201),.025,.009,HARD)
	for i in 3:
		var finger:=X.rotated(axis,TAU*(i+.5)/16.)
		var groove:=p+axis*.104+finger*r*.916
		b.beam(groove-finger*.043,groove+finger*.043,.026,.013,HARD)
	var rotor:=fly.finish("Impeller")
	add_child(rotor)
	rotor.position=p+axis*.235
	impellers.append(rotor)

func _intake(p:Vector3):
	_wall(p,3.029,3.675)
	b.block(p-Z*.529+Y*.84,Vector3(2.71,1.48,1.586),.221,OXIDE)
	for s in [-1.,1.]:
		var post:Vector3=p+X*1.191*s
		b.block(post+Y*.983+Z*.411,Vector3(.349,1.817,1.989),.112,BLUE)
		var cover:=post+Y*1.909+Z*.411
		Yard._rib(b,cover,X*.155,-Z*.961,TEAL,4)
		Yard._rib(b,post+Y*1.052+Z*1.417,X*.147,Y*.729,STEEL,4)
		var frame:=cover-Z*.757
		b.beam(frame-Y*.1,frame+Y*.639,.099,.101,OXIDE)
		Yard._strut(b,frame+Y*.583,cover+Z*.533,.073,HARD)
		Yard._strut(b,frame+Y*.388,frame-X*.531*s+Y*.639,.069,RED)
		main(b,post+Y*1.526-Z*.823,post+Y*1.526-Z*2.884,.067,TEAL)
		Yard._wire(b,[post+Y*1.526-Z*2.884,post+Y*1.469-Z*2.959,post+Y*.91-Z*2.959],.116,STEEL)
		main(b,post-Z*3.757+Y*.806,post-Z*.482+Y*.806,.213,RED)
		b.pipe(post-Z*3.764+Y*.917,post-Z*3.764-Y*.861,.212,RED)
		b.block(post-Z*3.76+Y*.779,Vector3(.55,.437,.488),.102,OXIDE)
		_light(post+Y*1.707+Z*1.287)
	b.beam(p-X*1.39-Z*.346+Y*2.524,p+X*1.391-Z*.346+Y*2.524,.193,.154,RED)
	_plate(p+Y*2.524-Z*.242,"03")
	_impeller(p+Z*.163+Y*1.549,1.168)
	# The lower grate returns to the foot of the housing.
	for i in 10:
		var q:=p+X*.199*(i-4.5)+Z*1.324
		b.beam(q-Z*.74+Y*.674,q+Y*.235,.061,.089,INK)
	b.beam(p+Z*1.29+Y*.274-X*1.24,p+Z*1.29+Y*.274+X*1.24,.154,.123,RED)
	_ladder(p-X*1.184+Z*1.591+Y*.206,7)

func _hall(p:Vector3):
	# P04 faces the viaduct. A low lean-to against the inbound lane
	# keeps even a bike visible over the rear flashing at 29 degrees.
	_wall(p,4.113,3.473)
	var wall_start:=b.verts.size()
	var glass_start:=glow.verts.size()
	b.block(p+Y*.641+Z*.26,Vector3(3.784,.862,2.048),.17,OXIDE)
	for i in 3:
		var at:=p+X*(i-1)*1.169
		b.block(at+Y*1.298+Z*.954,Vector3(1.123,1.164,.847),.082,RED)
		var front:=at+Z*1.409
		b.box(front+Y*.947,Vector3(.921,1.31,.133),INK)
		for j in 5:
			var vent:=front+Y*(.478+j*.142)+Z*.103
			b.beam(vent-X*.359,vent+X*.359,.086,.067,STEEL)
		glow.box(front+Y*1.37+Z*.088,Vector3(.756,.246,.06),Color(AMBER,.79))
		for k in 3:
			b.box(front+Y*1.374+Z*.144+X*.173*(k-1),Vector3(.041,.28,.037),BLACK)
		for side in [-1.,1.]:
			var pier:Vector3=front+X*.498*side+Z*.121
			Yard._strut(b,pier+Y*.26,pier+Y*1.966,.079,HARD)
			Yard._strut(b,pier+Y*.26+Z*.031,pier+Y*1.885+Z*.031,.034,OXIDE)
		for j in 5:
			var shutter:=front+Y*(.451+j*.142)+Z*.155
			Yard._face(b,shutter,X*.366,Y*.012,HARD)
		var high:=at+Y*1.98+Z*.634
		var low:=at+Y*1.868+Z*1.54
		var rear:=at+Y*1.026-Z*.827
		b.beam(high,low,1.157,.112,INK)
		b.beam(high,rear,1.157,.093,STEEL)
		var stock:Array=[[TEAL,TEAL,STEEL],[OXIDE,TEAL,TEAL],[STEEL,HARD,TEAL]][i]
		b.roof(high+Y*.094,low-high,1.169,stock)
		b.roof(high+Y*.092,rear-high,1.169,[OXIDE,STEEL,STEEL],false)
		# Three low vents sit on the sheltered face of the ridge.
		var hatch:=high.lerp(low,.43)+Y*.151
		b.block(hatch,Vector3(.65,.152,.487),.062,INK)
		for k in 3:
			var louvre:=hatch+Y*.086+Z*(k-1)*.127
			b.beam(louvre-X*.253,louvre+X*.253,.064,.051,STEEL)
	for s in [-1.,1.]:
		var a:Vector3=p+X*1.85*s+Z*1.272+Y*1.67
		_light(a)
		var vent:Vector3=p+X*1.544*s+Z*1.282
		Yard._turn(b,vent,Y,[[1.74,.183],[2.089,.183],[2.16,.133],[2.256,.132],[2.328,.132],
			[2.447,.127],[2.489,.167],[2.544,.166],[2.544,.12],[2.412,.12]],
			[INK,OXIDE,RED,CREAM,RED,STEEL,HARD,INK,BLACK],12)
		var side:Vector3=p+X*1.865*s
		Yard._rib(b,side+Y*1.092+Z*.912,Z*(-.448*s),Y*.836,TEAL,7)
		Yard._rib(b,side+Y*.652-Z*.131,Z*(-.604*s),Y*.408,STEEL,9)
		var heel:=side-Z*.735+Y*1.028
		var ridge:=side+Z*.51+Y*1.915
		b.triangle(heel,ridge,side+Z*.51+Y*1.028,TEAL)
		Yard._strut(b,heel,ridge,.055,HARD)
	var lintel:=p+Z*1.614+Y*1.85
	b.beam(lintel-X*1.896,lintel+X*1.896,.137,.217,TEAL)
	Yard._strut(b,lintel-X*1.896+Y*.115,lintel+X*1.896+Y*.115,.059,HARD)
	_plate(lintel+Z*.093,"P04",.63)
	b.lead(lintel-X*1.774,lintel-X*.469,.423,.021)
	_ladder(p+X*1.677+Z*1.718+Y*.238,8)
	# Set the bays into the quay. Keep the plinth, intake manifold
	# and incoming pipe at the same height as the adjacent plant.
	_recess(wall_start,b)
	_recess(glass_start,glow)
	# Main compression manifold and paired elbows enter through the west.
	for s in [-1.,1.]:
		var at:Vector3=p-X*1.689-Z*.218+Z*.253*s+Y*.732
		var bend:=at-X*.435
		main(b,at,bend,.166,RED)
		main(b,bend,bend-Y*.796,.166,OXIDE)
		b.pipe(bend-Y*.149,bend+Y*.152,.191,OXIDE)

static func _recess(start:int,skin:Batch):
	const HEIGHT:=.824
	for i in range(start,skin.verts.size()):
		skin.verts[i].y*=HEIGHT
		var n:=skin.normals[i]
		skin.normals[i]=Vector3(n.x,n.y/HEIGHT,n.z).normalized()

func _gate(p:Vector3):
	_wall(p,3.304,2.328)
	for side in [-1.,1.]:
		var foot:Vector3=p+X*1.21*side
		b.block(foot+Y*1.387,Vector3(.557,2.467,1.599),.154,STEEL)
		b.block(foot+Y*2.426,Vector3(.691,.552,1.713),.084,RED)
		b.beam(foot+Z*.697+Y*.216,foot+Z*.697+Y*2.53,.207,.142,INK)
		_light(foot+Y*2.318+Z*.858+X*.105*side)
		var axis:=foot+Y*2.797
		Yard._turn(b,axis,Z,[[-.618,.253],[-.52,.271],[-.437,.213],[.276,.213],
			[.315,.258],[.416,.258],[.471,.218]],[OXIDE,HARD,INK,OXIDE,STEEL,AMBER],12)
		for j in 8:
			var slot:=axis+Z*(j*.081-.361)
			Yard._turn(b,slot,Z,[[0,.226],[.034,.226]],[STEEL],10,false)
		var casing:=foot+Y*1.263+Z*.825
		Yard._rib(b,casing,X*.211,Y*.966,TEAL,4)
		for border in [-1.,1.]:
			var rim:Vector3=casing+X*.236*border
			Yard._strut(b,rim-Y*.997,rim+Y*1.213,.066,HARD)
		Yard._rib(b,foot+X*.283*side+Y*1.266,Z*(-.648*side),Y*.981,STEEL)
		for j in 4:
			var band:Vector3=foot+Y*(.427+j*.54)+X*.311*side
			Yard._strut(b,band-Z*.688,band+Z*.686,.072,INK)
		b.pipe(axis+Z*.422,axis+Z*1.233,.073,STEEL,10)
		var wheel:=Batch.new()
		for i in 3:
			var d:=X.rotated(Z,i*PI/3.)*.198
			wheel.beam(-d,d,.053,.061,INK)
		Yard._turn(wheel,Vector3.ZERO,Z,[[.0,.087],[.042,.083],[.063,.062]],[OXIDE,HARD],8)
		var winding:=wheel.finish("WindingGear")
		add_child(winding)
		winding.position=foot+Z*1.196+Y*2.797
		drums.append(winding)
	b.box(p+Y*2.428,Vector3(2.538,.271,.741),RED)
	b.box(p+Y*2.668,Vector3(2.571,.115,.813),INK)
	for j in 9:
		var top:=p+Y*2.732+X*(j-4)*.247
		b.beam(top-Z*.299,top+Z*.299,.141,.057,STEEL)
	# The gate operator acknowledges a surge with the same amber mast
	# as the tug. The drums follow measured water at the outfalls.
	var foot:=p+Y*2.745-X*.64
	b.pipe(foot,foot+Y*.811,.04,STEEL,7)
	b.beam(foot+Y*.48-X*.213,foot+Y*.48+X*.213,.035,.035,INK)
	b.pipe(foot+Y*.677,foot+Y*.827,.118,OXIDE,8)
	var lamp:=Batch.new()
	lamp.pipe(foot+Y*.715,foot+Y*.804,.127,BULB,8)
	receiver=lamp.finish("DispatchReceived",true)
	add_child(receiver)
	receiver.hide()
	var deck:=p+Y*2.744
	rail(b,deck-X*.879-Z*.356,deck+X*.879-Z*.356)
	b.beam(deck-X*1.01+Z*.478,deck+X*1.01+Z*.478,.124,.422,INK)
	for j in 8:
		var brace:=deck+X*(j-4)*.242+Z*.563
		Yard._strut(b,brace-Y*.169,brace+X*.242+Y*.17,.062,RED)
	_plate(deck+Z*.611,"07",.428)
	b.block(p+Y*.237,Vector3(2.033,.106,2.183),.067,BLACK)
	for j in 9:
		var a:=p+X*(j-4)*.206+Y*.311
		b.beam(a-Z*1.034,a+Z*1.09,.097,.093,TEAL)
	var door:=Batch.new()
	door.block(Vector3.ZERO,Vector3(1.913,1.648,.343),.073,BLUE)
	Yard._rib(door,Z*.174,X*.902,Y*.758,TEAL,18)
	for j in 15:
		var rust:=X*(.865-.121*j)+Y*.689+Z*.204
		door.triangle(rust-X*.029,rust+X*.049,rust-Y*(.11+.91*absf(sin(j*2.))),OXIDE)
	for i in 5:
		door.box(Y*.273*(i-2)+Z*.194,Vector3(1.923,.102,.094),INK)
	for s in [-1.,1.]:
		door.beam(-Y*.626+X*s*.842+Z*.241,Y*.63+Z*.241,.122,.163,HARD)
		door.box(X*s*.843+Y*.706,Vector3(.049,.487,.056),INK)
	for i in 8:
		var q:=X*(i-3.5)*.227-Y*.745+Z*.237
		door.beam(q-X*.058-Y*.073,q+X*.058+Y*.073,.097,.086,AMBER)
	sluice=door.finish("FloodGate")
	add_child(sluice)
	# Slim slide rails sit between the two towers. Keep the leaf inside
	# the opening even at maximum lift and at the bottom of the swell.
	sluice.scale=Vector3(.848,.792,1.)
	sluice.position=p+Z*.307
	for s:float in [-1.,1.]:
		var guide:=p+X*.883*s+Z*.307
		b.beam(guide+Y*.253,guide+Y*2.313,.097,.334,INK)
	_ladder(p-X*1.231+Z*1.064+Y*.202,11)

func _projector(p:Vector3,length:float):
	var pivot:=Node3D.new()
	pivot.position=p
	add_child(pivot)
	lamps.append(pivot)
	var housing:=Batch.new()
	Yard._turn(housing,Vector3.ZERO,X,[[-.412,.121],[-.354,.227],[-.229,.247],[-.169,.278],
		[.17,.316],[.231,.367],[.297,.369],[.391,.355],[.399,.289]],
		[INK,OXIDE,HARD,RED,INK,STEEL,INK,HARD],14)
	Yard._disk(housing,-X*.412,-X,.121,BLUE)
	housing.pipe(-X*.09-Z*.353,-X*.09+Z*.353,.112,STEEL,8)
	for side in [-1.,1.]:
		var ear:Vector3=-X*.09+Z*.323*side
		Yard._wire(housing,[ear,ear-Y*.332,-Y*.33-X*.09],.092,INK)
		Yard._disk(housing,ear+Z*.034*side,Z*side,.068,AMBER)
	for i in 5:
		var a:=(Y*cos(i*.339-.678)+Z*sin(i*.339-.678))
		var d:=(Y*cos((i+1)*.339-.678)+Z*sin((i+1)*.339-.678))
		housing.quad(a*.361+X*.351,d*.361+X*.351,d*.369+X*.586,a*.369+X*.586,TEAL)
	pivot.add_child(housing.finish("Housing"))
	var light:=Batch.new()
	light.pipe(X*.397,X*.429,.286,BULB,10)
	light.pool(X*.432+Y*.052,Vector2(.75,.56),Color(BULB,.369))
	# A harbour light sweeps both water and land. Feather the cone into
	# the air instead of painting a floating pool at a fixed ground height.
	var head:=X*.428
	var foot:=Vector3(length,-p.y,0)
	for s in [-1.,1.]:
		var tip:Vector3=head+Z*s*.231
		var edge:Vector3=foot+Z*s*(.38+.176*length)
		for j in 4:
			var a:=.25*j
			var z:=a+.25
			light.quad(head.lerp(foot,a),tip.lerp(edge,a),tip.lerp(edge,z),head.lerp(foot,z),Color(BULB,0.))
			# Batch.quad is ABC CDA. Match both copies of the centre seam.
			light.colors[-6]=Color(BULB,.239*(1.-a))
			light.colors[-1]=light.colors[-6]
			light.colors[-2]=Color(BULB,.239*(1.-z))
	pivot.add_child(light.finish("Sweep",true))

func _beacon(p:Vector3):
	_wall(p,2.971,2.716)
	var foot:=p+X*.511
	# The lantern sits on a riveted octagonal pile above the keeper's cabin.
	var cabin:=p-X*.879
	b.block(cabin+Y*.61,Vector3(1.104,.898,1.655),.082,OXIDE)
	Yard._rib(b,cabin+Y*.669+Z*.834,X*.48,Y*.404,STEEL,10)
	var roof:=cabin+Y*1.204-Z*.824
	b.roof(roof,Z*1.794-Y*.14,1.246,[TEAL,STEEL,TEAL])
	Yard._turn(b,foot,Y,[[.201,.807],[.449,.804],[.497,.673],[.884,.633],[1.413,.562],
		[1.946,.489],[2.121,.458],[2.232,.611],[2.339,.823],[2.433,.826]],
		[BLACK,OXIDE,TEAL,CREAM,RED,CREAM,INK,OXIDE,INK,STEEL],16)
	for j in 16:
		var radial:=X.rotated(Y,j*TAU/16.)
		var next:=X.rotated(Y,(j+1)*TAU/16.)
		var a:=foot+radial*.782+Y*2.436
		var z:=foot+next*.782+Y*2.436
		Yard._strut(b,a,a+Y*.329,.029,INK)
		if j not in [11,12]:
			Yard._strut(b,a+Y*.32,z+Y*.32,.037,AMBER)
			Yard._strut(b,a+Y*.145,z+Y*.145,.023,HARD)
		if j%2==0:
			Yard._strut(b,a-Y*.09,foot+radial*.502+Y*1.703,.064,BLUE)
			var rivet:=foot+radial*.684+Y*.447
			Yard._strut(b,rivet,rivet-radial*.229+Y*1.702,.039,OXIDE)
		var stain:=foot+radial*.576+Y*1.396
		b.triangle(stain,stain+radial.cross(Y)*.051,stain-Y*.46+radial*.061,OXIDE)
	Yard._turn(b,foot,Y,[[2.408,.372],[2.507,.377],[2.571,.184],[2.844,.184]],[TEAL,BLACK,HARD])
	_projector(foot+Y*3.016,4.573)
	_ladder(foot+Z*.932+Y*.213,10,.467)
	_light(cabin+Z*.841+Y*.83)

# Enamel-lined pressure vessels. The rolling seam, leaks and weld repairs
# follow individual courses of the shell. Cleats fasten the laid roof sheets.
func _vessel(foot:Vector3,h:float,coat:Color):
	Yard._turn(b,foot,Y,[[.174,1.108],[.334,1.111],[.412,1.057],[h,1.057],[h+.047,1.096],
		[h+.133,1.094],[h+.313,.676],[h+.337,.392],[h+.406,.385]],
		[INK,STEEL,coat,BLACK,HARD,TEAL,STEEL,BLACK,BLUE],24)
	for j in 24:
		var d:=Z.rotated(Y,TAU*(j+.5)/24.)
		var t:=d.cross(Y)
		var head:=foot+d*1.052+Y*h
		var length:=(.185+.668*absf(sin(j*1.952+foot.x)))*(h-.416)
		if j%3==1:
			Yard._face(b,head-Y*.5*(h-.413),t*.131,Y*.492*(h-.413),coat.lightened(.092))
		var spot:=head+d*.006+t*.079
		b.triangle(spot-t*.045,spot+t*.025,spot-Y*length,OXIDE)
		b.triangle(spot-t*.065,spot-t*.043,spot-Y*length*.532-t*.045,RED)
		if j%3==0:
			Yard._strut(b,head+Y*.123,head-d*.582+Y*.341,.042,INK)
			Yard._disk(b,head+Y*.098+d*.039,d,.028,BLACK,5)
		if j%6==3:
			Yard._strut(b,head,head-Y*(h-.412),.038,STEEL)
	for k in 2:
		var ring:=foot+Y*lerpf(.422,h,(k+.68)*.493)
		Yard._turn(b,ring,Y,[[0,1.071],[.048,1.072],[.066,1.079]],[INK,STEEL],24,false)
	var hatch:=foot+X*.626+Z*.362+Y*(h+.292)
	Yard._turn(b,hatch,Y,[[-.153,.171],[.063,.174],[.077,.218],[.126,.212]],[STEEL,BLACK,OXIDE,HARD])
	Yard._wire(b,[hatch-X*.084+Y*.12,hatch-X*.084+Y*.181,hatch+X*.084+Y*.181,hatch+X*.084+Y*.12],.038,INK)

func _depot(p:Vector3):
	_wall(p,3.11,2.84)
	var body:=p+X*.404
	_vessel(body,2.07,BLUE)
	Yard._turn(b,body,Y,[[2.464,.274],[2.529,.295],[2.561,.191],[2.736,.191],[2.754,.263],[2.821,.267]],
		[OXIDE,HARD,INK,OXIDE,TEAL,HARD],12)
	var walk:=body+Y*2.476-X*.954
	var landing:=walk-Z*.141
	b.block(landing,Vector3(.722,.086,1.706),.064,INK)
	Yard._rib(b,landing+Y*.053,X*.337,-Z*.84,STEEL,9)
	rail(b,walk-X*.332-Z*.934,walk-X*.332+Z*.666)
	for side in [-1.,1.]:
		var elbow:Vector3=body-X*1.475+Z*.446*side+Y*1.449
		main(b,elbow-Y*1.288,elbow+Y*.051,.146,RED)
		main(b,elbow,elbow+X*.599,.152,OXIDE)
		b.beam(elbow+X*.291-Y*.264,elbow+X*.291+Y*1.012,.101,.117,STEEL)
		Yard._strut(b,elbow+X*.291+Y*.428,elbow+X*.491+Y*1.013,.075,HARD)
	Yard.tank_plate(b,body+Y*1.394,1.057,BLUE)
	# Tangent to the shell, with a pair of returns onto the landing.
	var normal:=Z.rotated(Y,-.707)
	var shoe:=body+normal*1.19+Y*.222
	_ladder(shoe,10,.193,-.707)
	for side:float in [-1.,1.]:
		var heel:=shoe+X.rotated(Y,-.707)*.142*side+Y*2.363-normal*.209
		var tab:=walk+Z*.661+Y*.036+X*.125*side
		Yard._strut(b,heel,tab,.032,INK)
	_light(p-X*1.261+Z*.607+Y*1.119)

func advance(time:float):
	# Independent induction drives, with a small load change as the
	# impeller draws. Never jump the shaft angle on a tide change.
	for i in impellers.size():
		var angle:=time*(1.672+.037*i)+.067*sin(time*1.39+.73*i)
		impellers[i].basis=Basis(X,Survey.RISE,Survey.FACE)*Basis(Z,-angle)
	for i in lamps.size():
		lamps[i].rotation.y=-(.732+i*1.25+time*(.578+.144*i))
	sluice.position.y=1.055+.421*aperture+.014*sin(time*.382)
	for i in drums.size():
		drums[i].rotation.z=(aperture*2.58+.067*sin(time*.382))*(1. if i else -1.)

func _harbour_lamp(p:Vector3):
	b.block(p+Y*.152,Vector3(.696,.398,.738),.119,INK)
	Yard._turn(b,p,Y,[[.271,.287],[.428,.287],[.529,.152],[1.247,.097],[1.37,.087],
		[1.49,.217],[1.56,.217]],[OXIDE,HARD,TEAL,CREAM,RED,INK])
	for j in 4:
		var d:=X.rotated(Y,TAU*j/4.)
		Yard._strut(b,p+d*.298+Y*.339,p+d*.073+Y*1.187,.051,STEEL)
	_projector(p+Y*1.846,3.668)

# The long western feed is an old, bolted casting. Amber valve handwheels
# sit above the shutoffs where the two shore lines meet the street main.
func _feed(p:Vector3,outfall:Vector3):
	_wall(p,5.21,4.48)
	for i in 3:
		var valve:=p+X*(i-1)*1.42+Y*.77
		var low:=valve+Z*1.49
		var high:=valve-Z*1.68
		main(b,high,low,.274,RED if i==1 else OXIDE)
		b.pipe(low-Y*.81,low+Y*.063,.307,STEEL)
		b.pipe(high-Y*.822,high+Y*.081,.311,STEEL)
		Yard._turn(b,valve,Y,[[-.112,.285],[.288,.278],[.331,.359],[.419,.356],[.461,.247],
			[.532,.164],[.642,.146],[.678,.186],[.726,.181],[.761,.076],[.984,.074]],
			[TEAL,INK,OXIDE,HARD,TEAL,BLUE,INK,STEEL,HARD,STEEL,INK],12)
		var wheel:=valve+Y*.891
		for j in 16:
			var d:=Z.rotated(Y,j*TAU/16.)
			var step:=Z.rotated(Y,(j+1)*TAU/16.)
			Yard._strut(b,wheel+d*.391,wheel+step*.391,.052,AMBER if j%7 else RED)
			if j%4==0:
				Yard._strut(b,wheel+d*.391,wheel-Y*.063,.045,RED)
				Yard._disk(b,valve+d*.312+Y*.433,Y,.039,BLACK,6)
		for side in [-1.,1.]:
			var saddle:Vector3=valve+side*Z*.844
			b.block(saddle-Y*.386,Vector3(.673,.358,.292),.052,INK)
			for sign_x in [-1.,1.]:
				var toe:Vector3=saddle+X*.309*sign_x
				Yard._strut(b,toe-Y*.358,toe+Y*.057,.064,STEEL)
		var end:=outfall+X*(i-1)*1.41+Z*(.22*i-.636)
		var elbow:=end+Y*(1.11-.14*i)
		var shore:=elbow+Z*6.28
		main(b,shore,elbow,.375,OXIDE)
		main(b,elbow+Y*.12,end+Y*.417,.369,STEEL)
		b.pipe(end+Y*.285,end+Y*.47,.492,BLACK)
		b.pipe(shore-Y*2.18,shore+Y*.147,.377,STEEL)
		b.pipe(shore+Y*.115,shore+Y*.234,.409,RED)
		# Rake piles support the cast-iron header where it clears the quay.
		for j in 3:
			var brace:=elbow+Z*(1.067+j*2.082)
			b.block(brace-Y*.376,Vector3(1.101,.19,.267),.063,OXIDE)
			for side in [-1.,1.]:
				var leg:Vector3=brace+X*.461*side
				b.beam(leg-Y*1.98,leg,.139,.141,INK)
				Yard._strut(b,leg-Y*1.193,brace-Y*.388,.092,STEEL)
				Yard._disk(b,leg+Y*.004,Y,.065,HARD,6)
		var line:=elbow+X*.42+Y*.221
		Yard._wire(b,[line-Y*.311,line,line+Z*6.263,line+Z*6.263-Y*.433],.077,STEEL)
		for j in 5:
			var tie:=line+Z*(.223+j*1.474)
			Yard._strut(b,tie,tie-X*.196,.047,HARD)
	rail(b,p-X*2.456-Z*2.038+Y*.247,p-X*2.456+Z*1.81+Y*.247)
	for side in [-1.,1.]:
		var root:Vector3=p+X*.738*side+Y*.283
		Yard._rib(b,root,-Z*1.873,-X*.209,BLUE,22)
		Yard._strut(b,root-Z*1.914,root+Z*1.914,.064,HARD)
	main(b,p-X*2.467-Z*1.68+Y*.716,p+X*2.438-Z*1.68+Y*.716,.338,STEEL)

# Twin chain hoists lift the debris screen on the north quay.
func _lock(p:Vector3):
	var lintel:=p+Y*2.806
	for i in [-1.,1.]:
		var foot:Vector3=p+X*3.48*i
		var high:=foot+Y*2.829
		for side in [-1.,1.]:
			var toe:Vector3=foot+Z*1.892*side
			# The hoist straddles a wet tank. Return each pile into the
			# sidewall and carry its cap above the water under the steel shoe.
			var pile:Vector3=toe+X*.084*i
			b.block(pile-Y*.407,Vector3(1.237,1.024,.952),.118,STEEL)
			b.block(pile+Y*.112,Vector3(1.266,.082,.989),.127,HARD)
			b.block(toe+Y*.252,Vector3(.965,.221,.83),.135,INK)
			b.block(toe+Y*.398,Vector3(.769,.119,.615),.068,STEEL)
			b.beam(toe+Y*.291,high,.239,.265,OXIDE)
			for sign_x in [-1.,1.]:
				var x:Vector3=X*.139*sign_x
				b.beam(toe+Y*.321+x,high+x,.059,.38,RED)
				Yard._strut(b,toe+Y*.391+x+Z*.136*side,high+x+Z*.136*side,.036,HARD)
			var knee:=toe.lerp(high,.473)
			Yard._strut(b,knee,high-X*1.041*i+Z*.241*side,.129,STEEL)
			Yard._strut(b,knee,high-Y*.563,.076,INK)
		b.block(high,Vector3(.688,.922,1.067),.093,OXIDE)
		Yard._rib(b,high+Z*.541,X*.304,Y*.341,STEEL,6)
		b.block(high+Y*.484,Vector3(.813,.111,1.149),.057,STEEL)
		_light(high+Y*.446+Z*.546)
		for edge:float in [-1.,1.]:
			var support:Vector3=high+X*(.395*i+.142*edge)+Z*2.074
			b.beam(support-Y*2.543,support+Y*.395,.059,.073,STEEL)
		_ladder(high+X*.395*i+Z*2.347-Y*2.684,14,.301)
		b.beam(high+X*.411*i+Z*2.218+Y*.39,high+X*.411*i+Y*.39,.383,.116,BLUE)
		rail(b,high+X*.571*i+Z*1.939+Y*.431,high+X*.571*i+Y*.431)
	# A lattice bridge, with a narrow access gallery above the rakes.
	for side in [-1.,1.]:
		var edge:Vector3=lintel+Z*.372*side
		for h in [-.228,.342]:
			var girder:Vector3=edge+Y*h
			b.beam(girder-X*3.946,girder+X*3.946,.184,.133,OXIDE)
			Yard._strut(b,girder-X*3.98+Y*.071,girder+X*3.978+Y*.071,.142,RED)
		for i in 20:
			var a:=edge+X*(i-10)*.331
			var offset:=Y*(.314 if i%2 else -.211)
			b.beam(a+offset,a+X*.331-offset+Y*.103,.089,.078,STEEL if i%4 else HARD)
	var walk:=lintel+Y*.377
	Yard._rib(b,walk,X*3.268,-Z*.314,BLUE,46)
	rail(b,walk-X*3.207-Z*.343,walk+X*3.207-Z*.343)
	_plate(lintel+Z*.487+Y*.342,"P02",.62)
	for j in 2:
		b.lead(lintel-X*3.429+Z*.427,lintel+X*3.42+Z*.429,.781-j*.336,.027)
	for i in 33:
		var a:=p+X*(i-16)*.202
		b.beam(a-Z*.767+Y*.094,a+Y*1.321,.062,.118,STEEL if i%5 else OXIDE)
		Yard._strut(b,a-Z*.695+Y*.094,a+Z*.073+Y*1.321,.023,HARD)
	b.beam(p-X*3.287+Y*1.306,p+X*3.287+Y*1.306,.236,.183,RED)
	for i in [-1.,1.]:
		var drum:Vector3=p+X*1.765*i+Y*3.434
		Yard._turn(b,drum,X,[[-.797,.153],[-.472,.157],[-.413,.302],[-.341,.308],[-.311,.213],
			[.311,.213],[.341,.308],[.413,.304],[.47,.141],[.641,.141]],
			[TEAL,STEEL,RED,HARD,INK,HARD,OXIDE,STEEL,TEAL],12)
		for j in 8:
			Yard._turn(b,drum+X*(j-3.5)*.076,X,[[0,.231],[.038,.231]],[STEEL],10,false)
		for j in [-1.,1.]:
			var bearing:Vector3=drum+X*.522*j
			b.block(bearing-Y*.154,Vector3(.179,.457,.467),.049,TEAL)
			var ring:Vector3=drum+X*.254*j+Z*.198
			Yard._wire(b,[ring,ring-Y*1.918,ring-Y*2.073-Z*.168],.049,BLACK)

func _accumulator(p:Vector3):
	_wall(p,3.329,4.734)
	for i in [-1.,1.]:
		var foot:Vector3=p+Z*1.115*i
		var h:float=1.42-.32*i
		_vessel(foot,h,TEAL if i<0 else Yard.MAIN)
		var crown:=foot+Y*(h+.556)
		b.pipe(crown-Y*.178,crown+Y*.042,.173,OXIDE)
		main(b,crown,crown-X*1.392,.112,RED)
		main(b,crown-X*1.392,foot-X*1.392,.112,RED)
		var riser:=foot+X*1.287
		main(b,riser+Y*.279,riser+Y*(h+.397),.083,STEEL)
		Yard._wire(b,[riser+Y*(h+.364),riser-X*.559+Y*(h+.364),riser-X*.559+Y*h],.093,BLUE)
		if i>0:
			_ladder(foot+Z*1.202+Y*.202,6)
		else:
			_ladder(foot+Z.rotated(Y,-.822)*1.207+Y*.202,8,.239,-.822)
	var edge:=p+X*1.487+Y*.247
	rail(b,edge-Z*2.137,edge+Z*2.137)
	main(b,edge-Z*1.109-X*.19+Y*.218,edge+Z*1.109-X*.19+Y*.218,.079,TEAL)
