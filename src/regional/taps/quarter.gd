extends RefCounted
## Tap street shopfronts and the ridge of small roofs visible beyond
## the bounds. Walls use local lime and clinker. Slate and iron came
## back as ballast on the market wagons.
const B=preload("res://src/fieldworks.gd")
const Salvage=preload("res://src/regional/draw/quarter.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const GLOW=Color("fac172")
const NIGHT=Color("3a3339")
const ASH=Color("594e4e")
const STONE=Color("9a8b7e")
const LIME=Color("baab94")
const LEAD=Color("605f65")
const IRON=Color("403b42")
const BRICK=Color("875341")
const TIMBER=Color("745747")
const STRAP=Color("513f39")
const JADE=Color("56756e")
const TEA=Color("c79463")
const SLATE=Color("4f515d")
const WINDOW=Color("605e66")
const ROOFS=[Color("5a5961"),Color("4c5260"),Color("58585d"),Color("645c60"),Color("516263")]

static func lantern(b:B,c:Vector3):
	b.pipe(c-Y*.16,c+Y*.172,.096,GLOW,10)
	b.pipe(c+Y*.138,c+Y*.206,.145,IRON,10,.071)
	b.pipe(c-Y*.189,c-Y*.141,.102,IRON,10)
	for i in 4:
		var q:=c+X.rotated(Y,i*TAU/4.)*.091
		b.pipe(q-Y*.17,q+Y*.141,.013,STRAP,5)

static func hearth(b:B,foot:Vector3,span:float,high:float,kind:int):
	b.box(foot+Y*high*.5,Vector3(span,high,.118),NIGHT)
	b.box(foot+Y*high*.51+Z*.061,Vector3(span-.081,high-.126,.025),GLOW.darkened(.108*(kind%6)) if kind%3 else WINDOW)
	for s:float in [-1.,1.]:
		var side:=foot+X*(span*.5+.028)*s+Z*.059
		b.beam(side,side+Y*high,.08,.077,STRAP)
	b.beam(foot+Z*.091,foot+Z*.091+Y*high,.041,.047,IRON)
	b.beam(foot+Y*high*.68+Z*.091-X*span*.5,foot+Y*high*.68+Z*.091+X*span*.5,.039,.039,IRON)
	b.box(foot+Z*.069,Vector3(span+.188,.079,.229),LIME)
	b.box(foot+Y*high+Z*.025,Vector3(span+.224,.127,.16),STONE)

static func door(b:B,p:Vector3,span:float,h:float,paint:Color):
	b.block(p+Y*.029+Z*.163,Vector3(span+.466,.148,.584),.042,STONE)
	b.box(p+Y*(h*.5+.12),Vector3(span+.106,h+.083,.066),NIGHT)
	var count:=int(span*5.)
	for i in count:
		var q:=p+Y*(h*.5+.12)+Z*.069+X*span*((i+.5)/count-.5)
		b.box(q,Vector3(span/count-.013,h-.036,.061),paint.darkened(.05*(i%3)))
	for s:float in [-1.,1.]:
		var q:=p+X*s*span*.5
		b.beam(q+Z*.059,q+Z*.059+Y*(h+.19),.086,.11,TIMBER)
		for lift in [.437,h-.214]:
			var hinge:Vector3=q+Z*.109+Y*lift
			b.beam(hinge,hinge-X*s*span*.198,.049,.061,STRAP)
	b.box(p+Y*(h+.164),Vector3(span+.369,.16,.313),STONE)
	b.pipe(p+X*.19+Z*.136+Y*.841,p+X*.19+Z*.136+Y*1.008,.024,TEA,6)
	b.box(p+X*.19+Z*.105+Y*.917,Vector3(.075,.204,.054),STRAP)

static func awning(b:B,p:Vector3,w:float,d:float,paint:Color):
	# Bowed ex-sign cloth over the stall. Both ends sit on
	# brackets. A slit in each corner lets rain drain to the yard.
	var span:=d*Z-Y*.263
	var count:=maxi(3,ceili(w/.405))
	var dw:=X*w/count
	for i in count:
		var a:=p-X*w*.5+dw*i
		var hue:=paint if i%4 else LIME
		var m:=a+span*.57-Y*.084
		var c:=a+span
		b.quad(a,a+dw,m+dw,m,hue.darkened(.029*(i%5)))
		b.quad(m,m+dw,c+dw,c,hue.darkened(.014*(i%5)))
		b.quad(c,c+dw,c+dw*.98-Y*.132,c+dw*.013-Y*.148,hue.darkened(.18))
	for side:float in [-1.,1.]:
		var at:=p+X*(w*.5-.04)*side
		b.beam(at-Y*.753,at+span-Y*.043,.052,.057,IRON)
		b.beam(at,at+span,.041,.045,TIMBER)
	b.beam(p-X*w*.5+span,p+X*w*.5+span,.057,.062,STRAP)

static func dwelling(b:B,p:Vector3,r:Vector2,seed_:int):
	var count:=maxi(1,floori(r.x*2./2.05))
	var w:float=r.x*2./count
	for i in count:
		var k:=seed_+i
		var x:=p+X*(w*(i+.5)-r.x)
		var h:=1.82+(k%3)*.185
		var d:=r.y*2.-.554-(.124 if k%2 else 0.)
		var c:=x-Z*.183
		var facade:=c+Z*d*.5
		var plaster:Color=[Color("9d755d"),Color("867f75"),Color("896f68"),Color("af976e"),Color("9d8172")][k%5]
		b.block(c+Y*.053,Vector3(w-.011,.281,d+.17),.052,ASH)
		b.block(c+Y*.5*h,Vector3(w-.023,h,d),.044,plaster)
		b.block(c+Y*.278,Vector3(w-.021,.17,d+.039),.035,GRITSTONE)
		door(b,facade-X*w*.181,.734,1.376 if h<1.87 else 1.53,JADE if k%2 else TIMBER)
		hearth(b,facade+X*(.214*w)+Y*.737,minf(.746,w*.275),.65,k)
		for j in 4:
			var repair:=facade+X*(w*.394-j*.145)+Y*(.36+.093*(j%2))
			b.box(repair,Vector3(.14,.067,.019),BRICK.darkened(.084*(j%2)))
		b.block(c+Y*h,Vector3(w-.007,.164,d+.117),.024,LEAD)
		var top:=c+Y*(h+.129)
		var slate:Color=ROOFS[(k+1)%5]
		var roof:=Vector3(w-.019,.105,d+.084)
		b.block(top,roof,.021,slate)
		for j in 6:
			var seam:=top+Y*.054+Z*d*(j/6.-.5)
			b.line(seam-X*.48*w,seam+X*.48*w,.019,NIGHT)
			for m in 3:
				var offset:=seam+X*(m*.26-.31+.10*(j%2))*w
				b.line(offset,offset+Z*d*.153,.012,ASH)
		b.beam(top-X*.481*w-Z*.508*d,top+X*.481*w-Z*.508*d,.11,.136,STONE)
		var heel:=top+X*w*.19-Z*d*.126
		if k%3:
			# Collected rain in cut-down oil drums, strapped into cradles.
			b.block(heel+Y*.123,Vector3(.677,.151,.671),.035,IRON)
			b.pipe(heel+Y*.165,heel+Y*.703,.299,JADE if k%2 else BRICK,15)
			for off in [.193,.573,.716]:b.pipe(heel+Y*(off-.024),heel+Y*off,.314,STRAP,15)
			b.pipe(heel+Y*.701,heel+Y*.729,.239,SLATE,15)
			b.pipe(heel+Y*.728+X*.095,heel+Y*.795+X*.095,.051,IRON)
			var corner:=heel+X*(w*.305)+Y*.321
			var elbow:=corner+Z*(d*.629+.076)
			b.pipe(heel+Y*.321,corner,.042,GRITSTONE)
			b.pipe(corner,elbow,.042,GRITSTONE)
			b.pipe(elbow,elbow-Y*(h+.43),.042,GRITSTONE)
		else:
			Salvage._vent(b,heel+Y*.05,.628,.579)
		if w>2.3 and k%2==1:awning(b,facade-X*w*.176+Y*(h-.049),1.23,.373,BRICK)

const GRITSTONE=Color("79685f")

# The baths are the last municipal heat. Sawtooth glazing over the
# wash-room, a boiler lean-to outside and the last bucket under the tap.
static func baths(b:B,p:Vector3):
	b.block(p,Vector3(6.974,.268,3.686),.097,GRITSTONE)
	var boiler:=p-X*2.658-Z*.137
	for pos in [boiler-X*.321,boiler+X*.321]:
		b.pipe(pos+Y*.437-Z*.919,pos+Y*.437+Z*.876,.277,JADE,14)
		for j in range(-2,3):
			var c:Vector3=pos+Y*.436+Z*(j*.402)
			b.pipe(c-Z*.03,c+Z*.027,.302,IRON,14)
		for z:float in [-.561,.561]:b.box(pos+Y*.192+z*Z,Vector3(.444,.177,.15),BRICK)
		b.pipe(pos+Y*.44-Z*.988,pos+Y*.443+Z*.923,.099,TIMBER,12)
		b.pipe(pos+Y*.394-Z*.962,pos+Y*.896-Z*.962,.078,JADE,10)
	b.supply(boiler-X*.361+Y*.896-Z*.962,boiler+X*1.038+Y*.896-Z*.962,.081,.133,JADE)
	var body:=p+X*.686-Z*.193
	b.block(body+Y*1.071,Vector3(5.27,2.021,2.798),.094,Color("936957"))
	b.block(body+Y*.261,Vector3(5.369,.262,2.868),.069,GRITSTONE)
	b.block(body+Y*2.058,Vector3(5.42,.171,2.909),.057,LIME)
	b.block(body+Y*2.173,Vector3(5.48,.084,2.983),.039,SLATE)
	var facade:=body+Z*1.395
	for j in 3:
		var at:=facade-X*1.984+X*j*.997
		hearth(b,at+Y*.918,.714,.762,j+2)
		b.box(at+Y*.461,Vector3(.617,.124,.079),BRICK)
	door(b,facade+X*1.449,1.372,1.598,JADE)
	awning(b,facade+X*1.449+Y*1.974,1.837,.432,JADE)
	Salvage._rooflight(b,body+X*.794+Y*2.198,3.144,.852,false)
	Salvage._stack(b,body-X*1.873+Y*2.166-Z*.712,1.652,BRICK)
	Salvage._vent(b,body-X*1.877+Y*2.182+Z*.638,.912,.611)
	for n in 6:
		var c:=body+Y*2.231-Z*1.239+X*(n*.692-1.126)
		b.box(c,Vector3(.642,.056,.354),LEAD if n%2 else ASH)
	var seat:=p+Y*.437-X*2.691+Z*1.451
	b.block(seat,Vector3(1.334,.098,.397),.035,TIMBER)
	for s:float in [-1.,1.]:
		var a:=seat+X*s*.451
		b.box(a-Y*.146,Vector3(.092,.272,.292),STRAP)

static func cistern(b:B,p:Vector3):
	b.block(p,Vector3(4.829,.271,2.811),.177,GRITSTONE)
	var house:=p-X*1.093-Z*.18
	b.block(house+Y*1.123,Vector3(2.384,2.023,2.09),.059,Color("936957"))
	b.block(house+Y*2.164,Vector3(2.477,.169,2.173),.038,LEAD)
	door(b,house+Z*1.043-X*.461,.832,1.622,BRICK)
	hearth(b,house+Z*1.04+X*.602+Y*.891,.611,.721,9)
	for s:float in [-1.,1.]:
		var rise:=house+Y*2.578
		b.triangle(rise+X*s*1.174,rise+X*s*1.174+Z*1.03-Y*.379,rise+X*s*1.174-Z*1.03-Y*.379,ASH)
		b.roof(rise,Z*1.156*s-Y*.424,2.502,[BRICK,TIMBER,SLATE,GRITSTONE],s>0.)
	var tank:=p+X*1.326-Z*.197
	b.pipe(tank+Y*.122,tank+Y*1.58,.83,JADE,24)
	for h in [.269,.513,1.255,1.572]:b.pipe(tank+Y*h,tank+Y*(h+.042),.857,IRON,24)
	b.pipe(tank+Y*1.577,tank+Y*1.834,.876,LEAD,24,.224)
	b.pipe(tank+Y*1.793,tank+Y*1.987,.163,STRAP,12)
	b.pipe(tank+Y*1.971,tank+Y*2.026,.192,TIMBER,12,.127)
	b.supply(tank-X*.81+Y*.669,house+Y*.669+X*1.1,.098,.12)
	for h in [1.222,.77,.365]:
		var v:Vector3=tank+Z*.879+Y*h
		b.pipe(v-Z*.14,v+Z*.174,.061,IRON,9)
		b.pipe(v+Z*.174,v+Z*.174-Y*.139,.048,TIMBER,9)

static func market(b:B,p:Vector3):
	b.block(p,Vector3(9.262,.182,5.31),.128,GRITSTONE)
	# Locker doors on the northern wall open under a shared awning.
	for i in 3:
		var house:=p+X*((i-1)*2.945)-Z*1.493
		var paint:Color=[BRICK,JADE,Color("a18558")][i]
		b.block(house+Y*1.036,Vector3(2.91,2.033,1.79),.057,STONE.darkened(.12*i))
		door(b,house+Z*.901,1.876,1.455,paint)
		var peak:=house+Y*2.361
		for s:float in [-1.,1.]:
			b.triangle(peak+X*s*1.422,peak+X*s*1.422+Z*.873-Y*.311,peak+X*s*1.422-Z*.873-Y*.311,GRITSTONE)
			b.roof(peak,Z*s*.97-Y*.32,2.928,[paint,ASH,paint.darkened(.091),SLATE,paint],s>0.)
		awning(b,house+Y*1.919+Z*.883,2.834,.745,paint)
		# Counter canopies are separately supported by paired spindles.
		var c:=p+X*((i-1)*2.92)+Z*1.823
		b.block(c+Y*.421,Vector3(2.498,.72,.771),.069,STRAP)
		b.block(c+Y*.823,Vector3(2.571,.101,.95),.032,LIME)
		for s:float in [-1.,1.]:
			var post:=c+X*s*1.132
			b.beam(post+Y*.123,post+Y*1.876,.072,.072,TIMBER)
			b.beam(post+Y*1.799-Z*.74,post+Y*1.799+Z*.72,.061,.079,STRAP)
			b.beam(post+Y*1.173,post+Y*1.78+Z*.65,.059,.061,TIMBER)
			b.beam(post+Y*1.473,post+Y*1.79-Z*.61,.047,.048,STRAP)
		for j in 5:
			var piece:=c+X*(.524*(j-2))+Y*(1.836+.012*cos(j))
			var cloth:=paint if j%2 else LIME.darkened(.127*i)
			b.quad(piece-X*.263-Z*.783,piece+X*.263-Z*.783,piece+X*.263+Z*.748,piece-X*.263+Z*.748,cloth)
			b.box(piece+Z*.744-Y*.084,Vector3(.523,.182,.029),cloth.darkened(.131))
			var weight:=c+X*.323*(j-2)
			b.pipe(weight+Y*.866,weight+Y*(1.221+.114*sin(i+j)),.122,GRITSTONE if j%2 else TEA,8,.129)
	for j in range(16):
		var tile:=p+Y*.098+X*(j*.566-4.262)+Z*.689
		b.box(tile,Vector3(.555,.022,.729),STONE.darkened(.12+.026*cos(j*2.2)))
