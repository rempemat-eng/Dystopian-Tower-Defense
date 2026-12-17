extends RefCounted
## Public loading court. The apron is drive-through, no barrier across
## the wheel paths. The keeper and waiting-room bench sit south of it.
const B=preload("res://src/fieldworks.gd")
const Q=preload("res://src/regional/taps/quarter.gd")
const Ink=preload("res://src/yard_steel.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const AMBER=Color("ffb357")
const BONE=Color("bcaa86")
const COPPER=Color("a26b45")
const DAMAGED=Color("76584d")
const STONE=Color("807369")

static func _light(glow:B,p:Vector3,r:float):
	glow.pipe(p-Y*.131,p+Y*.136,.088,Color(AMBER,.95),10)
	glow.pool(p,Vector2(.367,.358),Color(AMBER,.46))
	glow.pool(Vector3(p.x,.051,p.z),Vector2(r*1.28,r*1.11),Color(AMBER,.466))
	glow.pool(Vector3(p.x,.055,p.z),Vector2(r*.68,r*.495),Color(AMBER,.322))

static func pole(b:B,glow:B,p:Vector3,h:float,d:Vector3):
	b.block(p+Y*.094,Vector3(.354,.261,.344),.06,Q.GRITSTONE)
	var c:=p+Y*h
	b.pipe(p+Y*.218,c,.074,Q.STRAP,9,.05)
	b.pipe(p+Y*.201,p+Y*.607,.097,Q.IRON,10)
	for y in [.213,.546]:
		var at:Vector3=p+Y*y
		b.pipe(at,at+Y*.037,.119,COPPER,12)
	var arm:=c+d*.504
	b.beam(c-d*.07,arm,.078,.068,Q.TIMBER)
	b.beam(c-Y*.369,arm-d*.123,.039,.044,Q.IRON)
	b.pipe(arm,arm-Y*.222,.02,Q.IRON,7)
	var light:=arm-Y*.386
	Q.lantern(b,light)
	_light(glow,light,1.527)

static func _drain(b:B,a:Vector3,end:Vector3):
	var n:=ceili(a.distance_to(end)/.119)
	var tangent:=a.direction_to(end).cross(Y)
	b.line(a,end,.168,Q.NIGHT)
	for j in n:
		var p:=a.lerp(end,(j+.5)/n)+Y*.003
		b.line(p-tangent*.078,p+tangent*.078,.032,Q.ASH)

static func court(b:B,glow:B):
	var apron:=Vector3(0.,.032,8.717)
	# A through-loading bay for returning water carts. Dressed pavers
	# run into both carriageways over the loose end of the asphalt.
	b.block(apron-Y*.018,Vector3(7.349,.036,2.823),.36,Q.STRAP)
	for j in 11:
		for k in 4:
			var p:=apron+X*(j-5.)*.641+Z*(k-1.5)*.652+Y*.002
			var c:=STONE.darkened(.093+.06*sin(j*2.4+k))
			b.box(p,Vector3(.633,.004,.636),c)
	for s:float in [-1.,1.]:
		var x:=X*s
		var guide:=apron+x*2.778+Y*.009
		for j in 2:
			var at:=guide+x*.325*j
			b.line(at-Z*1.104,at+Z*1.105,.056,BONE.darkened(.18))
		for k in 6:
			var c:=guide+Z*(k-2.5)*.353
			b.line(c+Z*.108-Y*.002,c+x*.31-Z*.115-Y*.002,.074,Q.TEA.darkened(.157))
		for z:float in [-1.,1.]:
			var beam:=guide+z*Z*1.163
			b.line(beam,beam-x*1.718,.049,BONE)
		var stow:=Vector3(s*1.382,.041,8.717)
		_drain(b,stow-Z*1.238,stow+Z*1.238)
		# Wet joining seam from the hose to the trough.
		for k in 5:
			var mark:=Vector3(s*1.854,.049,7.278)+X*(k*.116-.223)
			b.line(mark,mark+Z*(.396+.31*sin(.94*k)),.103,Q.ASH.darkened(.113))
		var turn:=apron+x*3.01+Y*.019
		for dz:float in [.48,-.48]:
			for k in 3:
				var length:=.61+.34*sin(k*4.+dz)
				var point:=turn+Z*(dz+k*.056)-x*1.64
				b.line(point,point-x*length,.043,STONE.darkened(.248))
		pole(b,glow,Vector3(2.124*s,0.,6.482),2.421,-x)
	# Repeated on one worn stencil between the drainage trenches.
	Ink._stamp(b,apron+Y*.014-Z*.481,X*.88,-Z*.205,"WATER")
	# Secondary curb at the public queue, with a meter-reader's lodge.
	var base:=Vector3(0.,.035,10.914)
	b.block(base,Vector3(6.476,.183,1.512),.157,STONE)
	b.block(base+Y*.621,Vector3(1.999,1.06,1.121),.062,Color("88654d"))
	var sill:=base+Y*.817+Z*.577
	b.box(sill,Vector3(1.626,.427,.053),Q.NIGHT)
	for j in 5:
		var pane:=sill+X*(j-2)*.294+Z*.037
		b.box(pane,Vector3(.276,.381,.022),AMBER.darkened(.17+.076*sin(j*4.)))
		glow.box(pane+Z*.015,Vector3(.259,.356,.009),Color(AMBER,.332))
	b.roof(base+Y*1.18-Z*.684,Z*1.407-Y*.069,2.284,[Q.LEAD,Q.SLATE,Q.LEAD])
	var plaque:=base+Y*.371+Z*.573
	b.box(plaque,Vector3(1.141,.297,.062),Q.JADE)
	Ink._stamp(b,plaque+Z*.034,X*.484,Y*.087,"TAP 16")
	for side:float in [-1.,1.]:
		var leg:=base+X*side*2.061-Y*.016
		b.block(leg+Y*.442,Vector3(1.529,.116,.446),.031,Q.TIMBER)
		for foot:float in [-1.,1.]:
			b.beam(leg+X*.51*foot,leg+Y*.421+X*.51*foot,.091,.261,Q.IRON)
		var end:=leg+X*.917*side+Z*.16
		b.pipe(end+Y*.1,end+Y*.683,.139,Q.IRON,12)
		b.pipe(end+Y*.606,end+Y*.663,.144,Q.TEA,12)

static func nameplate(b:B,p:Vector3,line:String,w:float):
	b.block(p,Vector3(w,.289,.121),.034,Q.NIGHT)
	b.box(p+Z*.068,Vector3(w-.039,.246,.022),Q.JADE)
	Ink._stamp(b,p+Z*.082,X*(w*.397),Y*.079,line)

# Small removable skids belong to specific yards. A tap-service gang
# wheels one away before a post is built in the same place.
static func handcart(b:B,p:Vector3,yaw:float,paint:Color):
	var u:=X.rotated(Y,yaw)
	var d:=Z.rotated(Y,yaw)
	var axle:=p+Y*.27
	b.pipe(axle-d*.619,axle+d*.619,.037,Q.IRON)
	for s:float in [-1.,1.]:
		var wheel:=axle+d*s*.538
		b.pipe(wheel-d*.049,wheel+d*.046,.27,Q.NIGHT,14)
		b.pipe(wheel+d*s*.046,wheel+d*s*.06,.175,Q.GRITSTONE,14)
		b.pipe(wheel+d*s*.06,wheel+d*s*.089,.065,COPPER)
		var tail:=p-u*.646+d*.404*s
		b.beam(tail,tail+Y*.391,.071,.069,Q.STRAP)
		b.beam(tail+Y*.372,tail+Y*.542-u*.881,.065,.054,Q.TIMBER)
		for j in 3:
			var rail:=p+d*.436*s+Y*(j*.158+.483)
			b.beam(rail-u*.761,rail+u*.512,.044,.097,paint.darkened(.042*j))
		for dx:float in [-.688,.444]:
			var post:=p+d*.458*s+u*dx
			b.beam(post+Y*.344,post+Y*.898,.061,.055,Q.STRAP)
	for j in 7:
		var strut:=p+u*(j*.179-.667)+Y*.358
		b.beam(strut-d*.457,strut+d*.457,.166,.104,Q.TIMBER.darkened(.074*cos(j)))
	for j in 3:
		var churn:=p+u*(j*.394-.491)+Y*.407
		var top:=churn+Y*(.543+.058*cos(j*2.7))
		b.pipe(churn,top,.181,Q.LEAD,12,.169)
		b.pipe(churn+Y*.048,churn+Y*.079,.185,Q.IRON,12)
		b.pipe(top,top+Y*.097,.164,Q.STONE,12,.085)
		b.pipe(top+Y*.075,top+Y*.13,.097,Q.IRON,12)
		b.pipe(top+Y*.126,top+Y*.157,.116,COPPER,12)

static func laundry(b:B,p:Vector3):
	for s:float in [-1.,1.]:
		var upright:=p+X*1.241*s
		b.beam(upright+Z*.444,upright-Z*.444,.164,.212,Q.IRON)
		b.beam(upright,upright+Y*1.83,.078,.087,Q.TIMBER)
		b.beam(upright+Z*.31,upright+Y*.445,.054,.063,STONE)
	var a:=p-X*1.241+Y*1.775
	var d:=p+X*1.241+Y*1.775
	b.lead(a,d,.112,.012)
	for i in 4:
		var shade:Color=[Q.JADE,STONE,Q.LIME,DAMAGED][i]
		var u:=(i+.5)*.25
		var mid:=a.lerp(d,u)-Y*(.112*4.*u*(1.-u))
		var lower:=mid-Y*(1.25-.114*cos(i*1.23))+Z*.161
		for k in 5:
			var at:=X*(k*.094-.235)
			var high:=mid+at
			var foot:=lower+at+Z*(.046*sin(k*1.352))
			var prev:=lower+at+X*.094+Z*.046*sin((k+1)*1.352)
			b.quad(high,high+X*.094,prev,foot,shade)
			if k in [0,4]:
				var pin:=high+X*.047
				b.pipe(pin-Y*.033,pin+Y*.095,.012,Q.STRAP,5)

# Only the rear parapets of the next street show above and below the
# approach. Keep the two gates and the incoming aqueduct entirely open.
static func skyline(b:B,glow:B):
	var group:=0
	for row in [[-32.,-23.,-13.949],[-17.9,-1.49,-13.937],[1.5,26.,-14.071],
			[-30.,-8.18,14.944],[9.25,25.,15.129]]:
		var p:float=row[0]
		while p<row[1]-1.798:
			var w:=minf(row[1]-p,3.482+.642*cos(group*3.5))
			var c:=Vector3(p+w*.5,0.,row[2]) + Z*.2*sin(group*1.195)
			var height:=1.36+.29*sin(group*.877)+(.196 if row[2]<0 else 0.)
			_tenement(b,glow,c,w-.063,3.18,height,group)
			group+=1
			p+=w
	for s:float in [-1.,1.]:
		for k in 5:
			var at:=Vector3(s*27.108,0.,-10.341+4.842*k)
			if s>0. and k<=1:continue
			_tenement(b,glow,at,3.167,4.66,1.79+.34*sin(k+1.79*s),group)
			group+=1

static func _tenement(b:B,glow:B,p:Vector3,w:float,d:float,h:float,k:int):
	var c:=p+Y*h
	var hue:Color=[Q.BRICK,Q.STRAP,Q.GRITSTONE,Q.TIMBER][k%4]
	b.block(p+Y*h*.5,Vector3(w,h+.046,d),.065,hue.darkened(.184))
	b.block(c,Vector3(w+.025,.15,d+.131),.032,Q.ASH)
	b.box(c+Y*.108,Vector3(w-.226,.116,d-.16),Q.SLATE.darkened(.034*(k%5)))
	var front:=p+Z*d*.5
	if w>2.017:
		for side:float in [-1.,1.]:
			var window:=front+X*side*w*.241+Y*h*.562+Z*.021
			b.box(window,Vector3(.722,.512,.081),Q.NIGHT)
			if k%4!=2:
				b.box(window+Z*.052,Vector3(.582,.422,.019),AMBER.darkened(.27))
				glow.box(window+Z*.068,Vector3(.541,.397,.017),Color(AMBER,.199))
			b.beam(window+Z*.083-Y*.204,window+Z*.083+Y*.204,.035,.026,Q.NIGHT)
	var edge:=c+X*w*.162-Z*d*.262
	if k%3:
		b.pipe(edge,edge+Y*.536,.334,hue,11)
		b.pipe(edge+Y*.469,edge+Y*.532,.343,Q.NIGHT,11)
		b.pipe(edge+Y*.531,edge+Y*.593,.316,STONE,11,.147)
	else:
		b.block(edge+Y*.237,Vector3(.384,.377,.557),.032,Q.NIGHT)
		b.block(edge+Y*.473,Vector3(.536,.137,.669),.034,Q.GRITSTONE)
	for j in 3:
		var joint:=c-X*w*.494+Z*((j-1)*d*.268)+Y*.169
		b.line(joint,joint+X*w*.99,.027,Q.GRITSTONE)

static func backlot(b:B,glow:B):
	# A washing yard walled on two sides. The opening is aligned with
	# the north lane. Cistern and drain never occupy the entry.
	var p:=Vector3(-4.207,0.,-9.39)
	b.block(p,Vector3(4.109,.131,3.587),.203,Q.GRITSTONE)
	var bath:=p-X*1.146+Z*.226
	b.block(bath+Y*.332,Vector3(1.495,.58,2.187),.071,STONE)
	b.block(bath+Y*.62,Vector3(1.601,.057,2.298),.057,Q.LIME)
	b.block(bath+Y*.659,Vector3(1.366,.043,2.023),.056,Q.JADE)
	for n in 11:
		var a:=bath+Y*.685+X*(.227*sin(n*4.77)-.16)+Z*(n*.159-.792)
		b.line(a,a+X*(.171+.086*cos(n*4.)),.016,Q.STONE)
	var face:=p+X*.875-Z*.37
	b.block(face+Y*.812,Vector3(2.151,1.572,2.357),.035,Q.GRITSTONE)
	b.roof(face+Y*1.958-Z*1.188,Z*2.583-Y*.386,2.275,[Q.BRICK,DAMAGED,Q.SLATE,Q.STRAP])
	Q.hearth(b,face+Z*1.166+Y*.543,.944,.61,1)
	b.beam(face+Y*1.773-Z*1.23,face+Y*1.778-Z*.043,.228,.33,Q.ASH)
	b.pipe(face+Z*1.151+Y*.243,bath+Y*.252,.067,Q.IRON,12)
	pole(b,glow,p+X*1.7+Z*1.351,2.17,-X)
	# Lofts face the market. Their outer stairs are masonry, not props
	# abandoned in the road verge.
	var q:=Vector3(15.73,0.,-10.066)
	_tenement(b,glow,q,5.497,2.234,1.65,6)
	Q.door(b,q+Z*1.143,1.378,1.404,Q.TIMBER)
	Q.awning(b,q+Z*1.127+Y*1.688,1.92,.576,Q.JADE)
	pole(b,glow,q+X*2.367+Z*1.332,2.192,-X)
	# A row of stoves outside the bathhouse, directly beside the fuel cart.
	var c:=Vector3(-23.639,0.,1.329)
	b.block(c+Y*.105,Vector3(2.152,.296,4.427),.171,Q.GRITSTONE)
	for i in 3:
		var stove:=c+Z*(1.311*(i-1))
		b.block(stove+Y*.563,Vector3(1.692,.673,1.221),.04,Q.BRICK)
		b.pipe(stove+Y*.852,stove+Y*1.102,.474,Q.NIGHT,14,.546)
		b.pipe(stove+Y*1.104,stove+Y*1.131,.483,Q.GRITSTONE,14,.11)
		b.pipe(stove+Y*1.125,stove+Y*1.226,.081,Q.IRON)
		for h in [.347,.609,.847]:
			b.box(stove+Y*h+X*.841,Vector3(.022,.029,1.167),Q.STRAP)
		var throat:=stove+Y*.538+X*.861
		b.box(throat,Vector3(.068,.401,.536),Q.NIGHT)
		glow.box(throat+X*.04,Vector3(.037,.226,.393),Color(AMBER,.45))
		if not i:
			b.pipe(stove-X*.687+Y*.88,stove-X*.687+Y*2.573,.127,Q.STRAP,10)
			b.pipe(stove-X*.687+Y*2.474,stove-X*.687+Y*2.617,.176,Q.IRON,10)

static func dividing_bay(b:B,glow:B):
	# The queue for can filling doubles back along the aqueduct, each
	# waiting lane paved in a different batch of reclaimed brick.
	for s:float in [-1.,1.]:
		var a:=Vector3(1.416*s,-.008,-12.266)
		var lane:=Vector3(1.570*s,-.008,-1.176)
		var supply:=Vector3(3.082*s,-.008,1.374)
		var last:=Vector3(2.67*s,-.008,5.407)
		for stretch in [[a,lane],[lane,supply],[supply,last]]:
			var left:Vector3=stretch[0]
			var right:Vector3=stretch[1]
			var dir:=left.direction_to(right)
			var rim:=dir.cross(Y)
			var n:=ceili(left.distance_to(right)/.409)
			for j in n:
				var first:=left.lerp(right,float(j)/n)
				var to:=left.lerp(right,(j+1.)/n)-dir*.013
				var paver:=STONE.lerp(Q.LEAD,.392+.123*sin(s*1.741*j))
				b.line(first,to,.931,paver)
				b.line(first+rim*.52*s,to+rim*.52*s,.074,Q.GRITSTONE)
				if j%7!=1:b.line(first-rim*.532*s,to-rim*.532*s,.096,Q.STONE.darkened(.119))
		for i in [4,6,8]:
			var c:=Vector3(.04+.464*s,1.43,-21.+20.671*i/9.)
			var arm:=c+X*.526*s
			b.beam(c-X*.058*s,arm,.059,.065,Q.TIMBER)
			b.beam(c-Y*.293,arm-X*.187*s,.05,.05,Q.STRAP)
			var bulb:=arm-Y*.229
			Q.lantern(b,bulb)
			_light(glow,bulb,1.06)
	# Dry runoff from buckets darkens the stone at the two stands.
	for center in [Vector3(-4.189,0.,4.267),Vector3(3.822,.0,4.927),Vector3(-15.16,.0,7.218),Vector3(10.829,.0,-1.21)]:
		var ring:=PackedVector3Array()
		for i in 20:
			var at:=TAU*i/20.
			var r:float=.714+.162*sin(at*4.+center.x)+.161*sin(at*3.+center.z)
			ring.append(Vector3(r*cos(at),.0,.676*r*sin(at)))
		for j in ring.size():
			var p:Vector3=center+ring[j]
			var q:Vector3=center+ring[(j+1)%ring.size()]
			b.triangle(center,p,q,Q.ASH)
			b.quad(p,q,q.lerp(center,.34)+Y*.003,p.lerp(center,.34)+Y*.003,Color("605655"))
			if j in [3,4,5,16,17]:
				b.line(p.lerp(center,.207)+Y*.008,q.lerp(center,.214)+Y*.008,.021,STONE)
