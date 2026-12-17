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
	glow.pool(Vector3(p.x,.051,p.z),Vector2(r,r*.873),Color(AMBER,.346))
	glow.pool(Vector3(p.x,.055,p.z),Vector2(r*.46,r*.38),Color(AMBER,.248))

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
	Ink._stamp(b,apron+Y*.014,X*.88,-Z*.205,"WATER")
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
