extends RefCounted
## One set of rope, enamel and strap fittings on the Union winch and Board tow.
const Batch=preload("res://src/fieldworks.gd")
const Shop=preload("res://src/yard_steel.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const INK=Color("292728")
const CAST=Color("4b413b")
const TIMBER=Color("714d34")
const PINE=Color("ae8057")
const ZINC=Color("88877d")
const RUST=Color("9f4827")
const CLOTH=Color("c1a274")
const MILK=Color("e9d7ad")
const OCHRE=Color("ce8d37")
const BLUE=Color("406969")
const TAR=Color("393c3a")

static func drum(b:Batch,o:Vector3,r:float,axis:Vector3,half:float,c:Color):
	b.pipe(o-axis*half,o+axis*half,r*.81,TIMBER,18)
	for j in 11:
		var at:=o+axis*(half*(j-5)*.172)
		b.pipe(at-axis*half*.069,at+axis*half*.069,r*.847,CLOTH if j%3 else PINE,16)
	for side:float in [-1.,1.]:
		var face:=o+axis*half*side
		var d:=axis*side
		b.pipe(face-d*.042,face+d*.033,r,c,20)
		b.pipe(face+d*.032,face+d*.05,r*.79,CAST,20)
		for i in 6:
			var ray:=(X if absf(axis.x)<.7 else Z).rotated(axis,i*PI/3.)
			b.beam(face+.058*d,face+.058*d+ray*r*.755,r*.108,r*.115,c)
		b.pipe(face+d*.047,face+d*.092,r*.247,ZINC,10)

static func gang(level:int,branch:int)->MeshInstance3D:
	var b:=Batch.new()
	var twin:=branch==1
	for x:float in [-.56,.56]:
		for side:float in [-1.,1.]:
			var shoe:=Vector3(x,.053,side*.49)
			var cap:=Vector3(x*.71,1.08,side*.79*.49)
			b.block(shoe,Vector3(.27,.173,.29),.044,ZINC)
			b.beam(shoe,cap,.135,.128,TIMBER)
			b.beam(shoe+Y*.105,cap-X*x*1.43,.078,.072,PINE)
			b.beam(shoe+Y*.194,cap-Z*.762*side,.065,.073,CAST)
			b.block(shoe+Y*.16,Vector3(.169,.129,.163),.016,CAST)
		b.beam(Vector3(x*.8,1.055,-.61),Vector3(x*.8,1.055,.62),.111,.099,CAST)
	for j in 8:
		var o:=Vector3(0,1.131,j*.154-.532)
		b.block(o,Vector3(1.411,.077,.144),.011,PINE if j%3 else TIMBER)
	drum(b,Y*.628,.344,Z,.324,RUST)
	# Bolted hoist head, with a second running wheel on the twin branch.
	for side:float in [-1.,1.]:
		var a:=Vector3(.389,1.164,side*.399)
		var pin:=Vector3(.558,1.965,side*.307)
		b.beam(a,pin,.113,.114,PINE)
		b.beam(a-X*.641,pin,.098,.102,CAST)
		b.pipe(pin-Z*.057,pin+Z*.057,.067,OCHRE)
		for j in 3:
			var bar:=a+Z*.116*side-X*(.47*j)
			if j<2:b.beam(bar,bar+Y*.428,.031,.036,CAST)
		b.beam(a+Y*.409+Z*.116*side,a+Y*.409+Z*.116*side-X*.469,.034,.033,BRIGHT)
	b.pipe(Vector3(.561,1.963,-.42),Vector3(.561,1.963,.42),.041,ZINC)
	for j in (2 if twin else 1):
		var head:=Vector3(.56,1.969,(j-.5)*.224 if twin else 0.)
		drum(b,head,.196,Z,.062,OCHRE)
		b.beam(Vector3(.087,.671,head.z),head-X*.152,.024,.027,CLOTH)
		b.pipe(head+X*.149,head+X*.149-Y*.547,.012,INK)
		b.pipe(head+X*.149-Y*.53,head+X*.149-Y*.627,.047,RUST)
	# Cable operator under the canvas and ladder up the west face.
	for dx:float in [-.6,-.17]:
		for dz:float in [-.42,.42]:
			var at:=Vector3(dx,1.168,dz)
			b.beam(at,at+Y*(.607-dz*.106),.042,.046,ZINC)
	b.roof(Vector3(-.394,1.861,-.524),Z*1.071-Y*.171,.661,[BLUE,CAST,BLUE],false)
	b.block(Vector3(-.36,1.361,-.17),Vector3(.223,.288,.187),.034,BLUE)
	b.pipe(Vector3(-.358,1.491,-.17),Vector3(-.358,1.646,-.17),.087,TIMBER,8)
	b.pipe(Vector3(-.358,1.589,-.17),Vector3(-.358,1.665,-.17),.107,OCHRE,10,.065)
	for z:float in [.11,.409]:
		b.beam(Vector3(-.752,.019,z),Vector3(-.644,1.42,z),.032,.036,TAR)
	for i in 7:
		var start:=Vector3(-.744+i*.013,.13+.153*i,.113)
		b.beam(start,start+Z*.29,.032,.035,CLOTH)
	if level>1:
		for d:float in [-1.,1.]:
			var face:=Vector3(.118,.958,.626*d)
			Shop._panel(b,face,X*.418,Y*.118,.032,BLUE if twin else RUST)
			Shop._stamp(b,face+Z*.013,X*.281,Y*.067,"L 06")
	if level==3:
		if twin:
			drum(b,Vector3(.589,.493,0),.276,Z,.39,BLUE)
			b.beam(Vector3(.626,.663,.12),Vector3(.733,1.953,.12),.027,.03,CLOTH)
		else:
			for x:float in [-.482,.474]:
				b.beam(Vector3(x,1.137,.576),Vector3(x,1.987,.576),.058,.057,PINE)
			b.block(Vector3(0,1.832,.58),Vector3(1.102,.285,.084),.042,CAST)
			for i in 6:
				var a:=Vector3(-.454+i*.174,1.93,.634)
				b.beam(a,a-X*.104-Y*.202,.066,.028,OCHRE)
	return b.finish("LineGang")

const BRIGHT=Color("b59d79")

static func tractor()->MeshInstance3D:
	var b:=Batch.new()
	b.block(Y*.356,Vector3(1.629,.373,.829),.093,CAST)
	for s:float in [-1.,1.]:
		var side:=Z*s
		var y:=side*.411
		b.block(y+Y*.255,Vector3(1.62,.418,.216),.08,TAR)
		for j in 6:
			var p:=y+X*(j*.247-.614)+Y*.252
			b.pipe(p,p+side*.141,.17,INK,14)
			b.pipe(p+side*.14,p+side*.167,.106,OCHRE if j==5 else PINE,10)
			b.pipe(p+side*.164,p+side*.179,.051,CAST,8)
		for j in 17:
			var at:=y+X*((j-8)*.097)
			b.block(at+Y*.055,Vector3(.078,.072,.288),.015,INK)
			b.block(at+Y*.462,Vector3(.078,.065,.274),.015,CAST)
		b.block(y+Y*.544,Vector3(1.521,.061,.302),.019,CLAY)
	b.block(Vector3(.416,.694,0.),Vector3(.813,.368,.739),.103,RUST)
	b.block(Vector3(.416,.888,0.),Vector3(.741,.046,.626),.061,PINE)
	for i in 5:
		var q:=Vector3(.814,.547+i*.062,0.)
		b.beam(q-Z*.264,q+Z*.264,.051,.038,INK)
	b.block(Vector3(.862,.316,0.),Vector3(.086,.133,1.021),.018,TAR)
	for s:float in [-1.,1.]:
		var cheek:=Z*.363*s
		var light:=cheek+Y*.674+X*.801
		b.pipe(light,light+X*.051,.072,INK)
		b.pipe(light+X*.047,light+X*.063,.054,MILK)
		b.beam(cheek+Y*.637,cheek+Y*.998-X*.061,.051,.047,CAST)
		b.beam(cheek-X*.46+Y*.637,cheek-X*.46+Y*.976,.048,.052,CAST)
		var panel:=cheek-X*.223+Y*.685
		Shop._panel(b,panel,X*.25,Y*.124,.043,CLAY)
		for i in 3:
			var p:=panel+X*(i-1)*.084+Z*.058*s
			b.beam(p-X*.027-Y*.066,p+X*.027+Y*.066,.038,.029,MILK)
	b.block(Vector3(-.234,.738,0.),Vector3(.451,.512,.67),.056,INK)
	Shop._face(b,Vector3(-.031,.894,0.),Z*.284,Y*.089,Color("a7a27e"))
	b.block(Vector3(-.235,1.036,0),Vector3(.671,.079,.823),.061,OCHRE)
	drum(b,Vector3(-.648,.68,0.),.207,Z,.286,RUST)
	var stack:=Vector3(.092,.821,-.201)
	b.pipe(stack,stack+Y*.417,.062,INK,10)
	b.pipe(stack+Y*.386,stack+Y*.423,.094,CAST,10)
	return b.finish("ChainTractor")

const CLAY=Color("ac592f")

static func cart(second:bool)->MeshInstance3D:
	var b:=Batch.new()
	var coat:=Color("b97730") if second else Color("934731")
	b.block(Y*.288,Vector3(1.376,.11,.787),.046,CAST)
	b.pipe(Y*.161-Z*.489,Y*.161+Z*.489,.057,ZINC)
	for s:float in [-1.,1.]:
		for x:float in [-.405,.405]:
			var hub:=Vector3(x,.19,s*.322)
			var out:=Z*s
			b.pipe(hub,hub+out*.167,.181,INK,14)
			b.pipe(hub+out*.162,hub+out*.193,.107,RUST,10)
			b.pipe(hub+out*.193,hub+out*.21,.046,ZINC,8)
		var cheek:=Z*.375*s
		b.block(cheek+Y*.482,Vector3(1.322,.304,.072),.034,coat)
		for i in 4:
			b.block(cheek+Z*.051*s+X*(.35*i-.523)+Y*.48,Vector3(.046,.358,.036),.011,ZINC)
	var tank:=Y*.608
	Shop._turn(b,tank,X,[[-.627,.167],[-.533,.309],[-.36,.323],[.252,.327],[.54,.305],[.619,.223]],
		[CAST,PINE,coat,PINE,CAST],18)
	for s:float in [-1.,1.]:
		var at:=tank+X*.356*s
		b.pipe(at-X*.036,at+X*.036,.331,CAST,16)
		b.pipe(at-X*.006,at+X*.013,.335,ZINC,16)
	b.pipe(tank+Y*.302,tank+Y*.373,.138,INK,12)
	b.pipe(tank+Y*.372,tank+Y*.408,.148,MILK,12)
	return b.finish("Sledge")
