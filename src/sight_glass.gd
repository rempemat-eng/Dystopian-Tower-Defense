extends RefCounted
## Union instrument castings and enamel plates issued along the whole line.
## Physical plates have mounting screws and a cap height measured on
## the substrate. Player controls never attach to these meshes.
const Steel=preload("res://src/yard_steel.gd")
const B=preload("res://src/fieldworks.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const IRON=Color("323536")
const SEAT=Color("696357")
const CHALK=Color("d4cbab")
const BRASS=Color("b5804c")
const GLASS_Y=.295
const GLASS_H=.85
const GLASS_W=.15
const HOUSING=Vector3(.35,1.13,.151)
const LID=1.32

static func plate(b:B,p:Vector3,label:String,w:float,h:float,ink:Color,cap:float):
	b.block(p,Vector3(w,h,.036),.011,ink)
	for side:float in [-1.,1.]:
		var stud:=p+X*side*(w*.5-.032)
		b.pipe(stud+Z*.017,stud+Z*.028,.012,SEAT,6)
	Steel._stamp(b,p+Z*.021,X*(w*.5-.073),Y*cap*.5,label)

static func sight(b:B,p:Vector3,surface:Color):
	# Short two-bolt plinth. A pipe to the adjacent vessel feeds this
	# local level repeater. Its float travels in front of the glass.
	b.block(p+Y*.046,Vector3(.481,.174,.316),.021,SEAT)
	b.block(p+Y*.148,Vector3(.407,.046,.231),.019,IRON)
	for s:float in [-1.,1.]:
		b.pipe(p+Y*.151+X*.171*s+Z*.078,p+Y*.19+X*.171*s+Z*.078,.017,BRASS,6)
	b.block(p+Y*.755,HOUSING,.027,surface)
	b.block(p+Y*.187,Vector3(.371,.063,.181),.015,IRON)
	b.block(p+Y*1.306,Vector3(.376,.047,.176),.015,IRON)
	b.block(p+Y*.72+Z*.077,Vector3(.179,.88,.011),.003,IRON)
	for side:float in [-1.,1.]:
		var c:=p+X*.119*side+Z*.083
		for i in 11:
			var a:=c+Y*(GLASS_Y+i*.085)
			b.beam(a+X*side*.028,a-X*side*(.021 if i%5==0 else .004),.011,.012,CHALK)
		for y:float in [.241,1.231]:b.pipe(c+Y*y-Z*.014,c+Y*y,.016,BRASS,7)
	# Two lead-throughs with collars at the head and foot of the glass.
	for h:float in [.275,1.167]:
		b.pipe(p+Y*h-Z*.064,p+Y*h-Z*.128,.039,IRON,9)

static func level(liquid:Color)->B:
	var fill:=B.new()
	fill.block(Y*(GLASS_H*.5),Vector3(GLASS_W,GLASS_H,.034),.005,liquid)
	return fill

static func cage(b:B,seat:Vector3):
	b.pipe(seat,seat+Y*.042,.089,IRON,12)
	b.pipe(seat+Y*.037,seat+Y*.157,.062,Color("893a2d"),12)
	b.pipe(seat+Y*.15,seat+Y*.172,.077,IRON,12)
	for j in 5:
		var foot:=seat+X.rotated(Y,j*TAU/5.)*.074
		b.pipe(foot+Y*.037,foot+Y*.16,.006,SEAT,5)

static func light()->B:
	var dome:=B.new()
	dome.pipe(Y*.042,Y*.15,.068,Color("fb542b"),14)
	return dome

# One stamped carrier. Each brass shoe grips a lip of the housing
# without contacting the glass. The tank level drives the whole part.
static func rider(span:float,lip:float)->B:
	var part:=B.new()
	var steel:=Color("354448")
	part.block(Z*(lip+.022),Vector3(2.*span+.053,.035,.021),.008,steel)
	part.box(Z*(lip+.036),Vector3(2.*span+.024,.018,.009),Color("ede6cc"))
	for side:float in [-1.,1.]:
		var shoe:=X*side*(span+.016)
		part.block(shoe+Z*.004,Vector3(.021,.052,2.*lip+.027),.006,Color("e3b567"))
		part.pipe(shoe+Z*(lip+.026),shoe+Z*(lip+.051),.012,steel,6)
	return part
